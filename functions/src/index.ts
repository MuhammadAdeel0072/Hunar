import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue, GeoPoint, Timestamp } from "firebase-admin/firestore";
import { getAuth } from "firebase-admin/auth";
import { getMessaging } from "firebase-admin/messaging";
import { createHash, randomBytes } from "node:crypto";
import { onCall, HttpsError, CallableRequest } from "firebase-functions/v2/https";
import { onDocumentCreated } from "firebase-functions/v2/firestore";

initializeApp();
const db = getFirestore();
const primaryAdminEmail = "maharyasirsumra42@gmail.com";

function requireAdmin(req: CallableRequest) {
  const t = req.auth?.token as any;
  if (
    t?.adminRole !== "superAdmin" ||
    t?.primaryAdmin !== true ||
    t?.email_verified !== true ||
    typeof t?.email !== "string" ||
    t.email.trim().toLowerCase() !== primaryAdminEmail
  ) {
    throw new HttpsError("permission-denied", "This account is not the designated admin");
  }
  return t;
}

function requestedDeviceId(req: CallableRequest): string {
  const value = (req.data as any)?.deviceId;
  if (typeof value !== "string" || !/^[a-f0-9]{16}$/i.test(value)) {
    throw new HttpsError("invalid-argument", "A valid Android device ID is required");
  }
  return value.toLowerCase();
}

async function requireDevice(req: CallableRequest) {
  const deviceId = requestedDeviceId(req);
  const uid = req.auth!.uid;
  const device = await db.collection("adminDevices").doc(uid).get();
  if (!device.exists) {
    throw new HttpsError("failed-precondition", "This admin account has no enrolled device");
  }
  if (device.get("deviceId") !== deviceId) {
    throw new HttpsError("failed-precondition", "Admin access is linked to another device. Transfer it from that device first.");
  }
}

/** Every admin operation is role-checked and bound to the enrolled Android device. */
async function requireModule(req: CallableRequest, module: string) {
  const t = requireAdmin(req);
  if (t.adminRole !== "superAdmin" && !(t.adminModules ?? []).includes(module)) {
    await audit(req, "denied:" + module, {});
    throw new HttpsError("permission-denied", "You do not have this module");
  }
  await requireDevice(req);
}
async function requireSuper(req: CallableRequest) {
  if (requireAdmin(req).adminRole !== "superAdmin") {
    throw new HttpsError("permission-denied", "SuperAdmin only");
  }
  await requireDevice(req);
}
async function audit(req: CallableRequest, action: string, data: object) {
  await db.collection("auditLog").add({ actorId: req.auth?.uid ?? null, actorRole: (req.auth?.token as any)?.adminRole ?? null, action, ...data, at: FieldValue.serverTimestamp() });
}

export const registerAdminDevice = onCall(async (req) => {
  requireAdmin(req);
  const deviceId = requestedDeviceId(req);
  const uid = req.auth!.uid;
  const ref = db.collection("adminDevices").doc(uid);
  const outcome = await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists) {
      transaction.create(ref, {
        deviceId,
        enrolledAt: FieldValue.serverTimestamp(),
        lastSeenAt: FieldValue.serverTimestamp(),
      });
      return "enrolled";
    }
    if (snapshot.get("deviceId") !== deviceId) {
      throw new HttpsError("failed-precondition", "Admin access is linked to another device. Transfer it from that device first.");
    }
    transaction.update(ref, { lastSeenAt: FieldValue.serverTimestamp() });
    return "existing";
  });
  if (outcome === "enrolled") await audit(req, "admin.device.enroll", {});
  return { enrolled: outcome === "enrolled" };
});

export const createAdminDeviceTransfer = onCall(async (req) => {
  await requireModule(req, "dashboard");
  const deviceId = requestedDeviceId(req);
  const code = randomBytes(4).toString("hex").toUpperCase();
  const expiresAt = Timestamp.fromMillis(Date.now() + 10 * 60 * 1000);
  await db.collection("adminDeviceTransfers").doc(req.auth!.uid).set({
    deviceId,
    codeHash: createHash("sha256").update(code).digest("hex"),
    expiresAt,
    createdAt: FieldValue.serverTimestamp(),
    usedAt: null,
    attempts: 0,
  });
  await audit(req, "admin.device.transfer.created", {});
  return { code, expiresAt: expiresAt.toDate().toISOString() };
});

export const transferAdminDevice = onCall(async (req) => {
  requireAdmin(req);
  const newDeviceId = requestedDeviceId(req);
  const code = (req.data as any)?.code;
  if (typeof code !== "string" || !/^[a-f0-9]{8}$/i.test(code)) {
    throw new HttpsError("invalid-argument", "Enter the 8-character transfer code");
  }
  const uid = req.auth!.uid;
  const deviceRef = db.collection("adminDevices").doc(uid);
  const transferRef = db.collection("adminDeviceTransfers").doc(uid);
  const codeHash = createHash("sha256").update(code.toUpperCase()).digest("hex");
  const outcome = await db.runTransaction(async (transaction) => {
    const [device, transfer] = await Promise.all([
      transaction.get(deviceRef),
      transaction.get(transferRef),
    ]);
    const transferData = transfer.data();
    if (!device.exists || !transferData || transferData.usedAt) {
      return "missing";
    }
    if (!(transferData.expiresAt instanceof Timestamp) ||
        transferData.expiresAt.toMillis() <= Date.now()) {
      return "expired";
    }
    if ((transferData.attempts ?? 0) >= 5) return "locked";
    if (transferData.codeHash !== codeHash) {
      const attempts = (transferData.attempts ?? 0) + 1;
      transaction.update(transferRef, {
        attempts,
        ...(attempts >= 5 ? { lockedAt: FieldValue.serverTimestamp() } : {}),
      });
      return attempts >= 5 ? "locked" : "incorrect";
    }
    if (device.get("deviceId") === newDeviceId) {
      return "same-device";
    }
    transaction.update(deviceRef, {
      deviceId: newDeviceId,
      transferredAt: FieldValue.serverTimestamp(),
    });
    transaction.update(transferRef, {
      usedAt: FieldValue.serverTimestamp(),
      newDeviceId,
    });
    return "transferred";
  });
  if (outcome === "missing") {
    throw new HttpsError("failed-precondition", "No active device transfer is available");
  }
  if (outcome === "expired") {
    throw new HttpsError("deadline-exceeded", "The transfer code expired. Create a new code on the old device.");
  }
  if (outcome === "locked") {
    throw new HttpsError("resource-exhausted", "Too many incorrect codes. Create a new code on the old device.");
  }
  if (outcome === "incorrect") {
    throw new HttpsError("permission-denied", "The transfer code is incorrect");
  }
  if (outcome === "same-device") {
    throw new HttpsError("failed-precondition", "This device is already enrolled");
  }
  await audit(req, "admin.device.transfer.completed", {});
  return { ok: true };
});

function hasModule(req: CallableRequest, module: string): boolean {
  const t = req.auth!.token as any;
  return t.adminRole === "superAdmin" || (t.adminModules ?? []).includes(module);
}

export const getAdminDashboard = onCall(async (req) => {
  await requireModule(req, "dashboard");
  const users = hasModule(req, "customers")
    ? db.collection("users").count().get().then((result) => result.data().count)
    : Promise.resolve(null);
  const approvals = hasModule(req, "approvals")
    ? db.collection("workers").where("status", "==", "under_review").count().get().then((result) => result.data().count)
    : Promise.resolve(null);
  const payments = hasModule(req, "payments")
    ? db.collection("feePayments").where("status", "==", "pending").count().get().then((result) => result.data().count)
    : Promise.resolve(null);
  const requests = hasModule(req, "bookings")
    ? db.collection("requests").orderBy("createdAt", "desc").limit(5).get().then((snapshot) =>
        snapshot.docs.map((doc) => {
          const data = doc.data();
          return {
            id: doc.id,
            category: data.category ?? "Service",
            proposedPrice: data.proposedPrice ?? 0,
            status: data.status ?? "unknown",
            notifiedCount: data.notifiedCount ?? 0,
          };
        }),
      )
    : Promise.resolve(null);
  const approvedWorkers = hasModule(req, "approvals")
    ? db.collection("workers").where("status", "==", "approved").count().get().then((result) => result.data().count)
    : Promise.resolve(null);
  const [userCount, workerCount, pendingApprovals, pendingPayments, recentRequests] = await Promise.all([
    users,
    approvedWorkers,
    approvals,
    payments,
    requests,
  ]);
  return { users: userCount, approvedWorkers: workerCount, pendingApprovals, pendingPayments, recentRequests };
});

export const listPendingWorkers = onCall(async (req) => {
  await requireModule(req, "approvals");
  const snapshot = await db.collection("workers")
    .where("status", "==", "under_review")
    .orderBy("createdAt", "desc")
    .limit(100)
    .get();
  return snapshot.docs.map((doc) => {
    const data = doc.data();
    return {
      id: doc.id,
      displayName: data.displayName ?? "",
      mainTrade: data.mainTrade ?? "",
      areaLabel: data.areaLabel ?? "",
    };
  });
});

export const listPendingPayments = onCall(async (req) => {
  await requireModule(req, "payments");
  const snapshot = await db.collection("feePayments")
    .where("status", "==", "pending")
    .orderBy("createdAt", "desc")
    .limit(100)
    .get();
  return snapshot.docs.map((doc) => {
    const data = doc.data();
    return {
      id: doc.id,
      workerName: data.workerName ?? "",
      amount: data.amount ?? 0,
      method: data.method ?? "",
      reference: data.reference ?? "",
    };
  });
});

export const listAdminCustomers = onCall(async (req) => {
  await requireModule(req, "customers");
  const snapshot = await db.collection("users")
    .where("roles", "array-contains", "customer")
    .limit(100)
    .get();
  return snapshot.docs.map((doc) => {
    const data = doc.data();
    return {
      id: doc.id,
      name: data.name ?? "",
      email: data.email ?? "",
      mobile: data.mobile ?? "",
    };
  });
});

export const listAdminRequests = onCall(async (req) => {
  await requireModule(req, "bookings");
  const snapshot = await db.collection("requests")
    .orderBy("createdAt", "desc")
    .limit(100)
    .get();
  return snapshot.docs.map((doc) => {
    const data = doc.data();
    return {
      id: doc.id,
      category: data.category ?? "Service",
      status: data.status ?? "unknown",
      description: data.description ?? "",
      proposedPrice: data.proposedPrice ?? 0,
    };
  });
});

export const listAdminWorkers = onCall(async (req) => {
  await requireModule(req, "approvals");
  const snapshot = await db.collection("workers")
    .orderBy("createdAt", "desc")
    .limit(100)
    .get();
  return snapshot.docs.map((doc) => {
    const data = doc.data();
    return {
      id: doc.id,
      displayName: data.displayName ?? "",
      mainTrade: data.mainTrade ?? "",
      areaLabel: data.areaLabel ?? "",
      status: data.status ?? "unknown",
      available: data.available === true,
      feeRequired: data.feeRequired === true,
      feeStatus: data.feeStatus ?? "not_required",
    };
  });
});

export const setAdminWorkerStatus = onCall(async (req) => {
  await requireModule(req, "approvals");
  const workerId = (req.data as any)?.workerId;
  const status = (req.data as any)?.status;
  if (typeof workerId !== "string" || !/^[A-Za-z0-9_-]{1,128}$/.test(workerId)) {
    throw new HttpsError("invalid-argument", "A worker ID is required");
  }
  if (status !== "approved" && status !== "suspended") {
    throw new HttpsError("invalid-argument", "Unsupported worker status");
  }
  const ref = db.collection("workers").doc(workerId);
  const worker = (await ref.get()).data();
  if (!worker) throw new HttpsError("not-found", "Worker not found");
  if (status === "approved" && worker.feeRequired && worker.feeStatus !== "verified") {
    throw new HttpsError("failed-precondition", "Worker fee must be verified before reactivation");
  }
  await ref.update({
    status,
    available: status === "approved" ? worker.available === true : false,
    ...(status === "approved"
      ? { approvedAt: FieldValue.serverTimestamp(), suspendedAt: FieldValue.delete() }
      : { suspendedAt: FieldValue.serverTimestamp() }),
  });
  await audit(req, `worker.${status === "approved" ? "reactivate" : "suspend"}`, { workerId });
  return { ok: true };
});

export const getAdminAnalytics = onCall(async (req) => {
  await requireModule(req, "dashboard");
  const collections = ["users", "workers", "requests", "chats", "feePayments"] as const;
  const totals = await Promise.all(collections.map(async (name) => {
    const result = await db.collection(name).count().get();
    return [name, result.data().count] as const;
  }));
  const [approvedWorkers, pendingWorkers, pendingPayments, openRequests] = await Promise.all([
    db.collection("workers").where("status", "==", "approved").count().get(),
    db.collection("workers").where("status", "==", "under_review").count().get(),
    db.collection("feePayments").where("status", "==", "pending").count().get(),
    db.collection("requests").where("status", "==", "open").count().get(),
  ]);
  return {
    ...Object.fromEntries(totals),
    approvedWorkers: approvedWorkers.data().count,
    pendingWorkers: pendingWorkers.data().count,
    pendingPayments: pendingPayments.data().count,
    openRequests: openRequests.data().count,
  };
});

export const listAdminAuditLog = onCall(async (req) => {
  await requireModule(req, "dashboard");
  const snapshot = await db.collection("auditLog")
    .orderBy("at", "desc")
    .limit(100)
    .get();
  return snapshot.docs.map((doc) => {
    const data = doc.data();
    const at = data.at;
    return {
      id: doc.id,
      action: data.action ?? "unknown",
      actorId: data.actorId ?? "",
      actorRole: data.actorRole ?? "",
      at: at instanceof Timestamp ? at.toDate().toISOString() : null,
    };
  });
});

export const approveWorker = onCall(async (req) => {
  await requireModule(req, "approvals");
  const id = req.data.workerId as string;
  const w = (await db.collection("workers").doc(id).get()).data();
  if (!w) throw new HttpsError("not-found", "Worker not found");
  if (w.feeRequired && w.feeStatus !== "verified") throw new HttpsError("failed-precondition", "Fee not verified"); // FR-FEE-06
  await db.collection("workers").doc(id).update({ status: "approved", approvedAt: FieldValue.serverTimestamp() });
  await audit(req, "worker.approve", { workerId: id });
  return { ok: true };
});

export const rejectWorker = onCall(async (req) => {
  await requireModule(req, "approvals");
  await db.collection("workers").doc(req.data.workerId).update({ status: "rejected", rejectReason: String(req.data.reason ?? "") });
  await audit(req, "worker.reject", { workerId: req.data.workerId });
  return { ok: true };
});

export const verifyPayment = onCall(async (req) => {
  await requireModule(req, "payments");
  const ref = db.collection("feePayments").doc(req.data.paymentId);
  const p = (await ref.get()).data();
  if (!p) throw new HttpsError("not-found", "Payment not found");
  await ref.update({ status: "verified", reviewerId: req.auth!.uid, reviewedAt: FieldValue.serverTimestamp() });
  await db.collection("workers").doc(p.workerId).update({ feeStatus: "verified", status: "under_review" });
  await audit(req, "payment.verify", { paymentId: ref.id });
  return { ok: true };
});

export const rejectPayment = onCall(async (req) => {
  await requireModule(req, "payments");
  const ref = db.collection("feePayments").doc(req.data.paymentId);
  await ref.update({ status: "rejected", reason: String(req.data.reason ?? ""), reviewerId: req.auth!.uid });
  await audit(req, "payment.reject", { paymentId: ref.id });
  return { ok: true };
});

/** Keep the single designated admin's claims intact; secondary admins are disabled. */
export const setAdminRole = onCall(async (req) => {
  await requireSuper(req);
  const uid = (req.data as any)?.uid;
  if (uid !== req.auth!.uid) {
    throw new HttpsError("permission-denied", "Secondary admin accounts are disabled");
  }
  await getAuth().setCustomUserClaims(uid, {
    adminRole: "superAdmin",
    adminModules: [],
    primaryAdmin: true,
  });
  await audit(req, "admin.setRole", { uid, role: "superAdmin", modules: [] });
  return { ok: true };
});

/** New request: find eligible workers (approved, available, radius covers the point), then notify (SRS 9.4). */
export const onRequestCreated = onDocumentCreated("requests/{id}", async (event) => {
  const r = event.data!.data();
  const point = r.geo as GeoPoint;
  const snap = await db.collection("workers").where("status", "==", "approved").where("mainTrade", "==", r.category).where("available", "==", true).get();
  const rad = (d: number) => (d * Math.PI) / 180;
  const km = (a: GeoPoint, b: GeoPoint) => {
    const dLat = rad(b.latitude - a.latitude), dLng = rad(b.longitude - a.longitude);
    const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.latitude)) * Math.cos(rad(b.latitude)) * Math.sin(dLng / 2) ** 2;
    return 6371 * 2 * Math.asin(Math.sqrt(h));
  };
  const eligible = snap.docs.filter((d) => km(point, d.data().base as GeoPoint) <= (d.data().radiusKm ?? 10));
  const batch = db.batch();
  eligible.forEach((d) => batch.set(db.collection("notifications").doc(), { userId: d.id, type: "new_request", requestId: event.params.id, createdAt: FieldValue.serverTimestamp() }));
  batch.update(event.data!.ref, { notifiedCount: eligible.length });
  await batch.commit();
  const tokens = (await Promise.all(eligible.map((d) => db.collection("users").doc(d.id).get()))).map((u) => u.data()?.fcmToken).filter(Boolean) as string[];
  if (tokens.length) await getMessaging().sendEachForMulticast({ tokens, notification: { title: "New request nearby", body: `${r.category} • Rs. ${r.proposedPrice}` }, data: { requestId: event.params.id }, android: { notification: { channelId: "requests" } } });
});
