import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue, GeoPoint } from "firebase-admin/firestore";
import { getAuth } from "firebase-admin/auth";
import { getMessaging } from "firebase-admin/messaging";
import { onCall, HttpsError, CallableRequest } from "firebase-functions/v2/https";
import { onDocumentCreated } from "firebase-functions/v2/firestore";

initializeApp();
const db = getFirestore();

/** Server-side permission check on EVERY admin call (SRS FR-ADM-M3). Hiding buttons in the app is never enough. */
function requireModule(req: CallableRequest, module: string) {
  const t = req.auth?.token as any;
  if (!t?.adminRole) throw new HttpsError("permission-denied", "Admin only");
  if (t.adminRole !== "superAdmin" && !(t.adminModules ?? []).includes(module)) {
    audit(req, "denied:" + module, {}); // refused calls are logged (TC-ADM-02)
    throw new HttpsError("permission-denied", "You do not have this module");
  }
}
function requireSuper(req: CallableRequest) {
  if ((req.auth?.token as any)?.adminRole !== "superAdmin") throw new HttpsError("permission-denied", "SuperAdmin only");
}
async function audit(req: CallableRequest, action: string, data: object) {
  await db.collection("auditLog").add({ actorId: req.auth?.uid ?? null, actorRole: (req.auth?.token as any)?.adminRole ?? null, action, ...data, at: FieldValue.serverTimestamp() });
}

export const approveWorker = onCall(async (req) => {
  requireModule(req, "approvals");
  const id = req.data.workerId as string;
  const w = (await db.collection("workers").doc(id).get()).data();
  if (!w) throw new HttpsError("not-found", "Worker not found");
  if (w.feeRequired && w.feeStatus !== "verified") throw new HttpsError("failed-precondition", "Fee not verified"); // FR-FEE-06
  await db.collection("workers").doc(id).update({ status: "approved", approvedAt: FieldValue.serverTimestamp() });
  await audit(req, "worker.approve", { workerId: id });
  return { ok: true };
});

export const rejectWorker = onCall(async (req) => {
  requireModule(req, "approvals");
  await db.collection("workers").doc(req.data.workerId).update({ status: "rejected", rejectReason: String(req.data.reason ?? "") });
  await audit(req, "worker.reject", { workerId: req.data.workerId });
  return { ok: true };
});

export const verifyPayment = onCall(async (req) => {
  requireModule(req, "payments");
  const ref = db.collection("feePayments").doc(req.data.paymentId);
  const p = (await ref.get()).data();
  if (!p) throw new HttpsError("not-found", "Payment not found");
  await ref.update({ status: "verified", reviewerId: req.auth!.uid, reviewedAt: FieldValue.serverTimestamp() });
  await db.collection("workers").doc(p.workerId).update({ feeStatus: "verified", status: "under_review" });
  await audit(req, "payment.verify", { paymentId: ref.id });
  return { ok: true };
});

export const rejectPayment = onCall(async (req) => {
  requireModule(req, "payments");
  const ref = db.collection("feePayments").doc(req.data.paymentId);
  await ref.update({ status: "rejected", reason: String(req.data.reason ?? ""), reviewerId: req.auth!.uid });
  await audit(req, "payment.reject", { paymentId: ref.id });
  return { ok: true };
});

/** SuperAdmin creates admin accounts and assigns modules (FR-ADM-M4). Roles live in custom claims. */
export const setAdminRole = onCall(async (req) => {
  requireSuper(req);
  const { uid, role, modules } = req.data as { uid: string; role: string; modules: string[] };
  await getAuth().setCustomUserClaims(uid, { adminRole: role, adminModules: modules });
  await audit(req, "admin.setRole", { uid, role, modules });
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
