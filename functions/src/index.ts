import * as crypto from "crypto";
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue, GeoPoint, Timestamp } from "firebase-admin/firestore";
import { getAuth } from "firebase-admin/auth";
import { getMessaging } from "firebase-admin/messaging";
import { onCall, HttpsError, CallableRequest } from "firebase-functions/v2/https";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import {
  generateTotpSecret, verifyTotp, generateBackupCodes, hashBackupCode,
  matchBackupCode, sha256Hex, encryptSecret, decryptSecret, BackupCodeEntry,
} from "./totp";
import { OWNER_SETUP_CODE_SHA256, setupCodeMatches, canClaim } from "./setupCode";

initializeApp();
const db = getFirestore();

/** Modules a non-SuperAdmin admin can be granted (SRS FR-ADM-M4). */
const KNOWN_MODULES = ["approvals", "payments", "customers", "bookings", "categories", "locations", "support", "moderation", "reports"];
const ADMIN_ROLES = ["superAdmin", "operations", "paymentsReviewer", "supportAgent"];

async function audit(req: CallableRequest, action: string, data: object) {
  await db.collection("auditLog").add({ actorId: req.auth?.uid ?? null, actorRole: (req.auth?.token as any)?.adminRole ?? null, action, ...data, at: FieldValue.serverTimestamp() });
}

/** Server-side permission check on EVERY admin call (SRS FR-ADM-M3). Hiding buttons in the app is never enough. */
async function requireModule(req: CallableRequest, module: string) {
  const t = req.auth?.token as any;
  if (!t?.adminRole) throw new HttpsError("permission-denied", "Admin only");
  if (t.adminRole !== "superAdmin" && !(t.adminModules ?? []).includes(module)) {
    // Refused calls are logged (TC-ADM-02). Awaited so the entry is not lost
    // when the function instance freezes; a logging failure must not turn
    // the refusal into a different error.
    try { await audit(req, "denied:" + module, {}); } catch { /* refusal still stands */ }
    throw new HttpsError("permission-denied", "You do not have this module");
  }
}
function requireSuper(req: CallableRequest) {
  if ((req.auth?.token as any)?.adminRole !== "superAdmin") throw new HttpsError("permission-denied", "SuperAdmin only");
}
function reqString(req: CallableRequest, field: string): string {
  const v = req.data?.[field];
  if (typeof v !== "string" || v.trim() === "") throw new HttpsError("invalid-argument", `Missing ${field}`);
  return v;
}
function requireAdmin(req: CallableRequest) {
  if (!(req.auth?.token as any)?.adminRole) throw new HttpsError("permission-denied", "Admin only");
}
function validateModules(modules: unknown): string[] {
  if (!Array.isArray(modules) || modules.some((m) => typeof m !== "string" || !KNOWN_MODULES.includes(m))) {
    throw new HttpsError("invalid-argument", "modules must be a list of known module names");
  }
  return modules as string[];
}

// ---------------------------------------------------------------------------
// TOTP step-up (private Admin build). An admin who has enrolled TOTP must
// present a short-lived stepUpToken (from adminTotpVerify) on sensitive
// calls. An admin who has NOT enrolled yet is allowed through so first-time
// setup is never locked out; the Admin app forces enrollment on first login,
// after which this check applies. Secrets live in adminSecrets/{uid}, which
// Firestore rules deny to every client; only these functions (Admin SDK)
// can read them. If TOTP_ENC_KEY (base64, 32 bytes) is configured the secret
// is additionally AES-256-GCM encrypted at rest; without it the secret is
// stored as-is inside that rules-locked collection. Setting the key is
// strongly recommended (see functions/.env.example) but not required, so a
// missing env step cannot block the owner from securing the account.
// ---------------------------------------------------------------------------
function totpEncKey(): Buffer | null {
  const raw = process.env.TOTP_ENC_KEY;
  if (!raw) return null;
  const key = Buffer.from(raw, "base64");
  if (key.length !== 32) {
    throw new HttpsError("failed-precondition", "TOTP_ENC_KEY is configured but is not base64 for 32 bytes");
  }
  return key;
}
/** Fields to store a secret under `prefix` ("secret" / "pendingSecret"). */
function secretFields(prefix: string, secret: string): Record<string, unknown> {
  const key = totpEncKey();
  return key
    ? { [`${prefix}Enc`]: encryptSecret(secret, key), [`${prefix}Plain`]: FieldValue.delete() }
    : { [`${prefix}Plain`]: secret, [`${prefix}Enc`]: FieldValue.delete() };
}
function readSecret(data: FirebaseFirestore.DocumentData, prefix: string): string | null {
  if (typeof data[`${prefix}Enc`] === "string") {
    const key = totpEncKey();
    if (!key) throw new HttpsError("failed-precondition", "TOTP_ENC_KEY not configured but an encrypted TOTP secret exists");
    return decryptSecret(data[`${prefix}Enc`], key);
  }
  return typeof data[`${prefix}Plain`] === "string" ? data[`${prefix}Plain`] : null;
}

const STEP_UP_MS = 10 * 60 * 1000;
async function requireStepUp(req: CallableRequest) {
  const uid = req.auth!.uid;
  const secretDoc = await db.collection("adminSecrets").doc(uid).get();
  if (!secretDoc.exists || secretDoc.data()?.enrolled !== true) return; // not enrolled yet
  const token = req.data?.stepUpToken;
  if (typeof token !== "string" || token === "") {
    throw new HttpsError("permission-denied", "Step-up verification required: enter your authenticator code");
  }
  const ref = db.collection("adminSessions").doc(sha256Hex(token));
  const session = (await ref.get()).data();
  const expiresAt = session?.expiresAt as Timestamp | undefined;
  if (!session || session.uid !== uid || !expiresAt || expiresAt.toMillis() <= Date.now()) {
    if (session && expiresAt && expiresAt.toMillis() <= Date.now()) await ref.delete().catch(() => undefined);
    throw new HttpsError("permission-denied", "Step-up verification expired: enter your authenticator code again");
  }
}

export const approveWorker = onCall(async (req) => {
  await requireModule(req, "approvals");
  await requireStepUp(req);
  const id = reqString(req, "workerId");
  const ref = db.collection("workers").doc(id);
  const w = (await ref.get()).data();
  if (!w) throw new HttpsError("not-found", "Worker not found");
  if (!["under_review", "pending"].includes(w.status)) {
    throw new HttpsError("failed-precondition", `Worker is not awaiting approval (status: ${w.status ?? "unknown"})`);
  }
  // v5.1.10 (owner change): payment never blocks approval. Approving
  // with an unverified fee records the override on the worker
  // document and in the audit log; feeStatus itself never moves
  // here, so an override cannot fake a paid fee.
  const feeOverride = w.feeRequired !== false && w.feeStatus !== "verified";
  const feeStatusAtApproval = typeof w.feeStatus === "string" ? w.feeStatus : "unpaid";
  await ref.update({
    status: "approved",
    approvedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
    feeOverride,
    feeStatusAtApproval,
    approvedBy: req.auth!.uid,
  });
  await audit(req, "worker.approve", { workerId: id, feeOverride, feeStatusAtApproval });
  return { ok: true, feeOverride, feeStatusAtApproval };
});

export const rejectWorker = onCall(async (req) => {
  await requireModule(req, "approvals");
  await requireStepUp(req);
  const id = reqString(req, "workerId");
  const reason = reqString(req, "reason"); // FR-ADM-02: rejection carries a reason
  const ref = db.collection("workers").doc(id);
  const w = (await ref.get()).data();
  if (!w) throw new HttpsError("not-found", "Worker not found");
  if (!["under_review", "pending", "draft"].includes(w.status)) {
    throw new HttpsError("failed-precondition", `Worker cannot be rejected from status: ${w.status ?? "unknown"}`);
  }
  await ref.update({ status: "rejected", rejectReason: reason });
  await audit(req, "worker.reject", { workerId: id });
  return { ok: true };
});

export const verifyPayment = onCall(async (req) => {
  await requireModule(req, "payments");
  await requireStepUp(req);
  const ref = db.collection("feePayments").doc(reqString(req, "paymentId"));
  const p = (await ref.get()).data();
  if (!p) throw new HttpsError("not-found", "Payment not found");
  if (p.status !== "pending") throw new HttpsError("failed-precondition", `Payment already ${p.status ?? "processed"}`);
  const workerRef = db.collection("workers").doc(p.workerId);
  const w = (await workerRef.get()).data();
  if (!w) throw new HttpsError("not-found", "Worker not found");
  await ref.update({ status: "verified", reviewerId: req.auth!.uid, reviewedAt: FieldValue.serverTimestamp() });
  // Mark the fee verified and queue the profile for approval review, but
  // never demote a worker who is already approved.
  const workerUpdate: Record<string, unknown> = { feeStatus: "verified" };
  if (["draft", "pending", "rejected"].includes(w.status)) workerUpdate.status = "under_review";
  await workerRef.update(workerUpdate);
  await audit(req, "payment.verify", { paymentId: ref.id, workerId: p.workerId });
  return { ok: true };
});

export const rejectPayment = onCall(async (req) => {
  await requireModule(req, "payments");
  await requireStepUp(req);
  const reason = reqString(req, "reason"); // FR-FEE-04: rejection carries a reason
  const ref = db.collection("feePayments").doc(reqString(req, "paymentId"));
  const p = (await ref.get()).data();
  if (!p) throw new HttpsError("not-found", "Payment not found");
  if (p.status !== "pending") throw new HttpsError("failed-precondition", `Payment already ${p.status ?? "processed"}`);
  await ref.update({ status: "rejected", reason, reviewerId: req.auth!.uid, reviewedAt: FieldValue.serverTimestamp() });
  const workerRef = db.collection("workers").doc(p.workerId);
  if ((await workerRef.get()).exists) await workerRef.update({ feeStatus: "rejected" });
  await audit(req, "payment.reject", { paymentId: ref.id, workerId: p.workerId });
  return { ok: true };
});

/**
 * SuperAdmin creates admin accounts and assigns modules (FR-ADM-M4). Roles
 * live in custom claims, so no client can grant itself admin power. Passing
 * role: null removes admin access. The SuperAdmin cannot demote or remove
 * their own account, so the platform can never be left without an owner
 * (FR-ADM-M5).
 */
export const setAdminRole = onCall(async (req) => {
  requireSuper(req);
  await requireStepUp(req);
  const uid = reqString(req, "uid");
  const role = (req.data?.role ?? null) as string | null;
  if (role !== null && !ADMIN_ROLES.includes(role)) {
    throw new HttpsError("invalid-argument", `Unknown admin role: ${role}`);
  }
  const modules = (req.data?.modules ?? []) as unknown;
  if (!Array.isArray(modules) || modules.some((m) => typeof m !== "string" || !KNOWN_MODULES.includes(m))) {
    throw new HttpsError("invalid-argument", "modules must be a list of known module names");
  }
  if (uid === req.auth!.uid && role !== "superAdmin") {
    throw new HttpsError("failed-precondition", "SuperAdmin cannot remove their own access");
  }
  const auth = getAuth();
  const user = await auth.getUser(uid).catch(() => null);
  if (!user) throw new HttpsError("not-found", "User not found");
  // Merge with any other custom claims instead of wiping them.
  const claims: Record<string, unknown> = { ...(user.customClaims ?? {}) };
  if (role === null) {
    delete claims.adminRole;
    delete claims.adminModules;
  } else {
    claims.adminRole = role;
    claims.adminModules = role === "superAdmin" ? [] : modules;
  }
  await auth.setCustomUserClaims(uid, claims);
  await audit(req, "admin.setRole", { uid, role, modules: role === "superAdmin" ? [] : modules });
  return { ok: true };
});

// ---------------------------------------------------------------------------
// One-time owner claim. The first (and only) SuperAdmin is claimed with a
// setup code whose SHA-256 hash is baked into setupCode.ts (env-overridable);
// the plaintext code is nowhere in this repo. Once platform/owner exists or
// any superAdmin claim exists, this path is sealed forever. Every attempt,
// success or failure, is rate-limited (5/hour/account) and audited.
// ---------------------------------------------------------------------------
export const claimSuperAdmin = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Sign in first, then claim owner setup");
  const uid = req.auth.uid;
  const setupCode = reqString(req, "setupCode");

  // Rate limit first, in a transaction so parallel guesses cannot slip past.
  const hourBucket = Math.floor(Date.now() / 3_600_000);
  const attemptsRef = db.collection("platform").doc("setupAttempts");
  const attemptKey = `${uid}_${hourBucket}`;
  const attempts = await db.runTransaction(async (tx) => {
    const snap = await tx.get(attemptsRef);
    const count = Number(snap.data()?.[attemptKey] ?? 0) + 1;
    tx.set(attemptsRef, { [attemptKey]: count, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    return count;
  });
  if (attempts > 5) {
    await audit(req, "owner.claimFailed", { reason: "rate_limited" });
    throw new HttpsError("resource-exhausted", "Too many setup attempts. Try again in an hour.");
  }

  const expectedHash = process.env.OWNER_SETUP_CODE_SHA256 || OWNER_SETUP_CODE_SHA256;
  if (!setupCodeMatches(setupCode, expectedHash)) {
    await audit(req, "owner.claimFailed", { reason: "bad_code" });
    throw new HttpsError("permission-denied", "Invalid setup code");
  }

  // An existing superAdmin (however created) seals the claim path.
  const auth = getAuth();
  let superAdminExists = false;
  let pageToken: string | undefined;
  let scanned = 0;
  do {
    const page = await auth.listUsers(1000, pageToken);
    scanned += page.users.length;
    if (page.users.some((u) => u.customClaims?.adminRole === "superAdmin")) superAdminExists = true;
    pageToken = page.pageToken;
  } while (!superAdminExists && pageToken && scanned < 10000);

  // Transaction on platform/owner closes the race between two claimants.
  const ownerRef = db.collection("platform").doc("owner");
  const claimed = await db.runTransaction(async (tx) => {
    const owner = await tx.get(ownerRef);
    if (!canClaim({ ownerExists: owner.exists, superAdminExists })) return false;
    tx.set(ownerRef, { superAdminUid: uid, claimedAt: FieldValue.serverTimestamp(), method: "setupCode" });
    return true;
  });
  if (!claimed) {
    await audit(req, "owner.claimFailed", { reason: "already_claimed" });
    throw new HttpsError("failed-precondition", "Owner setup already completed");
  }

  try {
    const user = await auth.getUser(uid);
    await auth.setCustomUserClaims(uid, {
      ...(user.customClaims ?? {}), adminRole: "superAdmin", adminModules: [],
    });
  } catch (e) {
    // Roll the owner record back so a transient failure cannot lock the
    // real owner out of claiming.
    await ownerRef.delete().catch(() => undefined);
    throw e;
  }
  await audit(req, "owner.claim", { uid });
  return { ok: true, role: "superAdmin" };
});

// ---------------------------------------------------------------------------
// TOTP enrollment / verification (authenticator app, RFC 6238).
// ---------------------------------------------------------------------------
export const adminTotpStatus = onCall(async (req) => {
  requireAdmin(req);
  const doc = (await db.collection("adminSecrets").doc(req.auth!.uid).get()).data();
  const backup = (doc?.backupCodes ?? []) as BackupCodeEntry[];
  return {
    enrolled: doc?.enrolled === true,
    backupCodesRemaining: backup.filter((b) => !b.used).length,
  };
});

export const adminTotpEnrollStart = onCall(async (req) => {
  requireAdmin(req);
  const uid = req.auth!.uid;
  const ref = db.collection("adminSecrets").doc(uid);
  const existing = (await ref.get()).data();
  if (existing?.enrolled === true) {
    throw new HttpsError("failed-precondition", "TOTP already enrolled. A SuperAdmin must reset it before re-enrolling.");
  }
  const secret = generateTotpSecret();
  const expiresAt = Timestamp.fromMillis(Date.now() + 10 * 60 * 1000);
  await ref.set({
    enrolled: false,
    ...secretFields("pendingSecret", secret),
    pendingExpiresAt: expiresAt,
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  const account = (req.auth!.token as any).email ?? uid;
  const otpauthUri =
    `otpauth://totp/Hunar%20Near%20Me:${encodeURIComponent(account)}` +
    `?secret=${secret}&issuer=Hunar%20Near%20Me&algorithm=SHA1&digits=6&period=30`;
  await audit(req, "totp.enrollStart", {});
  return { secret, otpauthUri, expiresAt: expiresAt.toDate().toISOString() };
});

export const adminTotpEnrollConfirm = onCall(async (req) => {
  requireAdmin(req);
  const code = reqString(req, "code");
  const ref = db.collection("adminSecrets").doc(req.auth!.uid);
  const doc = (await ref.get()).data();
  if (!doc || doc.enrolled === true) {
    throw new HttpsError("failed-precondition", "No pending TOTP enrollment. Start enrollment first.");
  }
  const pendingExpiresAt = doc.pendingExpiresAt as Timestamp | undefined;
  if (!pendingExpiresAt || pendingExpiresAt.toMillis() <= Date.now()) {
    throw new HttpsError("failed-precondition", "Enrollment expired. Start enrollment again.");
  }
  const secret = readSecret(doc, "pendingSecret");
  if (!secret) throw new HttpsError("failed-precondition", "No pending TOTP enrollment. Start enrollment first.");
  const step = verifyTotp(secret, code, Date.now(), -1);
  if (step === null) throw new HttpsError("permission-denied", "Invalid authenticator code");
  const backupCodes = generateBackupCodes(8);
  await ref.set({
    enrolled: true,
    ...secretFields("secret", secret),
    pendingSecretEnc: FieldValue.delete(),
    pendingSecretPlain: FieldValue.delete(),
    pendingExpiresAt: FieldValue.delete(),
    backupCodes: backupCodes.map((c) => ({ hash: hashBackupCode(c), used: false })),
    // The confirming code is consumed: it cannot be replayed for step-up,
    // so the next step-up needs the following 30-second code.
    lastUsedStep: step,
    verifyCount: 0,
    enrolledAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  await audit(req, "totp.enroll", {});
  // Plaintext backup codes are returned exactly once, here; only hashes are stored.
  return { ok: true, backupCodes };
});

export const adminTotpVerify = onCall(async (req) => {
  requireAdmin(req);
  const code = reqString(req, "code");
  const uid = req.auth!.uid;
  const ref = db.collection("adminSecrets").doc(uid);
  const now = Date.now();
  // Rate limit (5 attempts / 10 min), replay check and backup-code
  // consumption happen in one transaction. The outcome is returned rather
  // than thrown inside the transaction, so a failed attempt still commits
  // its counter increment.
  const outcome = await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const doc = snap.data();
    if (!doc || doc.enrolled !== true) return { ok: false, reason: "not_enrolled" as const };
    const windowStart = Number(doc.verifyWindowStart ?? 0);
    const inWindow = now - windowStart < STEP_UP_MS;
    const count = (inWindow ? Number(doc.verifyCount ?? 0) : 0) + 1;
    const update: Record<string, unknown> = {
      verifyWindowStart: inWindow ? windowStart : now,
      verifyCount: count,
      updatedAt: FieldValue.serverTimestamp(),
    };
    if (count > 5) {
      tx.set(ref, update, { merge: true });
      return { ok: false, reason: "rate_limited" as const };
    }
    const secret = readSecret(doc, "secret");
    const step = secret ? verifyTotp(secret, code, now, Number(doc.lastUsedStep ?? -1)) : null;
    if (step !== null) {
      update.lastUsedStep = step;
      tx.set(ref, update, { merge: true });
      return { ok: true, method: "totp" as const };
    }
    const backup = ((doc.backupCodes ?? []) as BackupCodeEntry[]).map((b) => ({ ...b }));
    const idx = matchBackupCode(backup, code);
    if (idx >= 0) {
      backup[idx].used = true;
      update.backupCodes = backup;
      tx.set(ref, update, { merge: true });
      return { ok: true, method: "backup" as const };
    }
    tx.set(ref, update, { merge: true });
    return { ok: false, reason: "bad_code" as const };
  });
  if (!outcome.ok) {
    await audit(req, "totp.verifyFailed", { reason: outcome.reason });
    if (outcome.reason === "not_enrolled") {
      throw new HttpsError("failed-precondition", "TOTP is not enrolled for this account");
    }
    if (outcome.reason === "rate_limited") {
      throw new HttpsError("resource-exhausted", "Too many code attempts. Wait 10 minutes and try again.");
    }
    throw new HttpsError("permission-denied", "Invalid authenticator code");
  }
  const stepUpToken = crypto.randomBytes(32).toString("base64url");
  const expiresAt = Timestamp.fromMillis(now + STEP_UP_MS);
  await db.collection("adminSessions").doc(sha256Hex(stepUpToken)).set({
    uid, createdAt: FieldValue.serverTimestamp(), expiresAt,
  });
  await audit(req, "totp.verify", { method: outcome.method });
  return { ok: true, stepUpToken, expiresAt: expiresAt.toDate().toISOString() };
});

/** SuperAdmin resets an admin's TOTP (lost phone). Own step-up required if enrolled. */
export const adminTotpReset = onCall(async (req) => {
  requireSuper(req);
  await requireStepUp(req);
  const uid = reqString(req, "uid");
  await db.collection("adminSecrets").doc(uid).delete();
  const sessions = await db.collection("adminSessions").where("uid", "==", uid).get();
  const batch = db.batch();
  sessions.docs.forEach((d) => batch.delete(d.ref));
  await batch.commit();
  await audit(req, "totp.reset", { uid });
  return { ok: true };
});

// ---------------------------------------------------------------------------
// Admin account management (SuperAdmin only, step-up for creation).
// ---------------------------------------------------------------------------
export const adminCreateAccount = onCall(async (req) => {
  requireSuper(req);
  await requireStepUp(req);
  const email = reqString(req, "email").trim().toLowerCase();
  const password = reqString(req, "password");
  const role = reqString(req, "role");
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) throw new HttpsError("invalid-argument", "Invalid email address");
  if (password.length < 8) throw new HttpsError("invalid-argument", "Admin password must be at least 8 characters");
  if (!ADMIN_ROLES.includes(role)) throw new HttpsError("invalid-argument", `Unknown admin role: ${role}`);
  const modules = role === "superAdmin" ? [] : validateModules(req.data?.modules ?? []);
  const auth = getAuth();
  let user;
  try {
    user = await auth.createUser({ email, password });
  } catch (e: any) {
    if (e?.code === "auth/email-already-exists") {
      throw new HttpsError("already-exists", "An account with this email already exists. Use setAdminRole to grant it admin access instead.");
    }
    if (e?.code === "auth/invalid-email") throw new HttpsError("invalid-argument", "Invalid email address");
    if (e?.code === "auth/invalid-password") throw new HttpsError("invalid-argument", "Password is too weak");
    throw e;
  }
  try {
    await auth.setCustomUserClaims(user.uid, { adminRole: role, adminModules: modules });
  } catch (e) {
    await auth.deleteUser(user.uid).catch(() => undefined); // no half-created admin
    throw e;
  }
  await audit(req, "admin.createAccount", { uid: user.uid, email, role, modules });
  return { ok: true, uid: user.uid, email, role, modules };
});

export const adminListAccounts = onCall(async (req) => {
  requireSuper(req);
  const auth = getAuth();
  const admins: object[] = [];
  let pageToken: string | undefined;
  let scanned = 0;
  do {
    const page = await auth.listUsers(Math.min(1000, 1000 - scanned), pageToken);
    scanned += page.users.length;
    for (const u of page.users) {
      const role = u.customClaims?.adminRole;
      if (typeof role === "string" && ADMIN_ROLES.includes(role)) {
        admins.push({
          uid: u.uid, email: u.email ?? null, role,
          modules: (u.customClaims?.adminModules as string[] | undefined) ?? [],
          disabled: u.disabled,
        });
      }
    }
    pageToken = page.pageToken;
  } while (pageToken && scanned < 1000);
  return { admins, scanned, truncated: Boolean(pageToken) };
});

/** Suspend / reactivate a customer or worker (customers or approvals module). */
export const adminSetUserStatus = onCall(async (req) => {
  const t = req.auth?.token as any;
  if (!t?.adminRole) throw new HttpsError("permission-denied", "Admin only");
  const modules: string[] = t.adminModules ?? [];
  if (t.adminRole !== "superAdmin" && !modules.includes("customers") && !modules.includes("approvals")) {
    try { await audit(req, "denied:customers", {}); } catch { /* refusal still stands */ }
    throw new HttpsError("permission-denied", "You do not have this module");
  }
  await requireStepUp(req);
  const uid = reqString(req, "uid");
  const status = reqString(req, "status");
  if (status !== "active" && status !== "suspended") {
    throw new HttpsError("invalid-argument", "status must be 'active' or 'suspended'");
  }
  const reason = typeof req.data?.reason === "string" ? req.data.reason : "";
  if (status === "suspended" && reason.trim() === "") {
    throw new HttpsError("invalid-argument", "Missing reason");
  }
  if (uid === req.auth!.uid) throw new HttpsError("failed-precondition", "You cannot suspend your own account");
  const auth = getAuth();
  const target = await auth.getUser(uid).catch(() => null);
  if (!target) throw new HttpsError("not-found", "User not found");
  if (target.customClaims?.adminRole === "superAdmin") {
    throw new HttpsError("failed-precondition", "The SuperAdmin account cannot be suspended");
  }
  if (target.customClaims?.adminRole && t.adminRole !== "superAdmin") {
    throw new HttpsError("permission-denied", "Only the SuperAdmin can suspend an admin account");
  }
  // Disabling the Auth account blocks sign-in and token refresh; the
  // profile/worker updates make the suspension visible in the app.
  await auth.updateUser(uid, { disabled: status === "suspended" });
  await db.collection("users").doc(uid).set({
    status, statusReason: reason, statusUpdatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  const workerRef = db.collection("workers").doc(uid);
  const worker = (await workerRef.get()).data();
  if (worker) {
    if (status === "suspended") {
      const update: Record<string, unknown> = { available: false };
      if (worker.status === "approved") {
        update.status = "suspended";
        update.suspendedFrom = "approved";
      }
      await workerRef.update(update);
    } else if (worker.status === "suspended") {
      // Restore approval; the worker switches availability back on themselves.
      await workerRef.update({ status: "approved", suspendedFrom: FieldValue.delete() });
    }
  }
  await audit(req, status === "suspended" ? "user.suspend" : "user.reactivate", { uid, reason });
  return { ok: true, uid, status };
});

/** Admin cancels or force-completes a booking (bookings module). */
export const adminBookingAction = onCall(async (req) => {
  await requireModule(req, "bookings");
  await requireStepUp(req);
  const bookingId = reqString(req, "bookingId");
  const action = reqString(req, "action");
  const reason = reqString(req, "reason");
  if (action !== "cancel" && action !== "forceComplete") {
    throw new HttpsError("invalid-argument", "action must be 'cancel' or 'forceComplete'");
  }
  const ref = db.collection("bookings").doc(bookingId);
  const booking = (await ref.get()).data();
  if (!booking) throw new HttpsError("not-found", "Booking not found");
  if (!["booked", "on_the_way", "in_progress"].includes(booking.status)) {
    throw new HttpsError("failed-precondition", `Booking cannot be ${action === "cancel" ? "cancelled" : "completed"} from status: ${booking.status ?? "unknown"}`);
  }
  const newStatus = action === "cancel" ? "cancelled" : "completed";
  await ref.update({
    status: newStatus,
    adminAction: action, adminReason: reason, adminActorId: req.auth!.uid,
    ...(action === "cancel"
      ? { cancelledAt: FieldValue.serverTimestamp() }
      : { completedAt: FieldValue.serverTimestamp(), forcedComplete: true }),
  });
  if (typeof booking.requestId === "string") {
    const requestRef = db.collection("requests").doc(booking.requestId);
    const request = (await requestRef.get()).data();
    if (request && !["cancelled", "completed"].includes(request.status)) {
      await requestRef.update({ status: newStatus });
    }
  }
  const batch = db.batch();
  for (const userId of [booking.customerId, booking.workerId]) {
    if (typeof userId === "string") {
      batch.set(db.collection("notifications").doc(), {
        userId, type: `booking_admin_${action}`, bookingId,
        title: action === "cancel" ? "Booking cancelled by admin" : "Booking completed by admin",
        body: reason, read: false, createdAt: FieldValue.serverTimestamp(),
      });
    }
  }
  await batch.commit();
  await audit(req, `booking.${action}`, { bookingId, reason });
  return { ok: true, bookingId, status: newStatus };
});

/** Announcement to a segment (support module / SuperAdmin). In-app notifications. */
export const adminSendAnnouncement = onCall(async (req) => {
  await requireModule(req, "support");
  const segment = reqString(req, "segment");
  const title = reqString(req, "title");
  const body = reqString(req, "body");
  const segmentValue = typeof req.data?.segmentValue === "string" ? req.data.segmentValue.trim() : "";
  if (!["all", "customers", "workers", "city", "category"].includes(segment)) {
    throw new HttpsError("invalid-argument", "segment must be all, customers, workers, city or category");
  }
  if ((segment === "city" || segment === "category") && segmentValue === "") {
    throw new HttpsError("invalid-argument", `Missing segmentValue for ${segment} segment`);
  }
  if (title.length > 120 || body.length > 1000) {
    throw new HttpsError("invalid-argument", "Title (max 120) or body (max 1000) is too long");
  }
  const CAP = 500;
  const recipientIds = new Set<string>();
  const collect = (snap: FirebaseFirestore.QuerySnapshot) => {
    for (const d of snap.docs) {
      if (d.data().status !== "suspended") recipientIds.add(d.id);
    }
  };
  const users = db.collection("users");
  if (segment === "all") collect(await users.limit(CAP).get());
  else if (segment === "customers") collect(await users.where("roles", "array-contains", "customer").limit(CAP).get());
  else if (segment === "workers") collect(await users.where("roles", "array-contains", "worker").limit(CAP).get());
  else if (segment === "city") collect(await users.where("city", "==", segmentValue).limit(CAP).get());
  else {
    // Category: users who listed the interest, plus workers in that trade
    // (worker profiles carry mainTrade; user profiles may not carry interests).
    collect(await users.where("interests", "array-contains", segmentValue).limit(CAP).get());
    const workers = await db.collection("workers").where("mainTrade", "==", segmentValue).limit(CAP).get();
    for (const d of workers.docs) {
      if (d.data().status === "approved") recipientIds.add(d.id);
    }
  }
  const recipients = [...recipientIds].slice(0, CAP);
  const announcementRef = db.collection("announcements").doc();
  await announcementRef.set({
    segment, segmentValue: segmentValue || null, title, body,
    sentBy: req.auth!.uid, sentCount: recipients.length,
    createdAt: FieldValue.serverTimestamp(),
  });
  for (let i = 0; i < recipients.length; i += 400) {
    const batch = db.batch();
    for (const userId of recipients.slice(i, i + 400)) {
      batch.set(db.collection("notifications").doc(), {
        userId, type: "announcement", announcementId: announcementRef.id,
        title, body, read: false, createdAt: FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
  await audit(req, "announcement.send", { segment, segmentValue, sent: recipients.length });
  return { ok: true, sent: recipients.length, announcementId: announcementRef.id };
});

/** Hide / unhide a review (moderation module). Hidden reviews leave public reads. */
export const adminModerateReview = onCall(async (req) => {
  await requireModule(req, "moderation");
  const reviewId = reqString(req, "reviewId");
  const hidden = req.data?.hidden;
  if (typeof hidden !== "boolean") throw new HttpsError("invalid-argument", "hidden must be true or false");
  const ref = db.collection("reviews").doc(reviewId);
  if (!(await ref.get()).exists) throw new HttpsError("not-found", "Review not found");
  await ref.update({
    hidden, moderatedBy: req.auth!.uid, moderatedAt: FieldValue.serverTimestamp(),
  });
  await audit(req, hidden ? "review.hide" : "review.unhide", { reviewId });
  return { ok: true, reviewId, hidden };
});

/** New request: find eligible workers (approved, available, radius covers the point), then notify (SRS 9.4). */
export const onRequestCreated = onDocumentCreated("requests/{id}", async (event) => {
  const r = event.data!.data();
  const point = r.geo as GeoPoint | undefined;
  if (!point || typeof point.latitude !== "number" || typeof point.longitude !== "number") return;
  const snap = await db.collection("workers").where("status", "==", "approved").where("mainTrade", "==", r.category).where("available", "==", true).get();
  const rad = (d: number) => (d * Math.PI) / 180;
  const km = (a: GeoPoint, b: GeoPoint) => {
    const dLat = rad(b.latitude - a.latitude), dLng = rad(b.longitude - a.longitude);
    const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.latitude)) * Math.cos(rad(b.latitude)) * Math.sin(dLng / 2) ** 2;
    return 6371 * 2 * Math.asin(Math.sqrt(h));
  };
  const eligible = snap.docs.filter((d) => {
    const base = d.data().base as GeoPoint | undefined;
    return !!base && typeof base.latitude === "number" && km(point, base) <= (d.data().radiusKm ?? 10);
  });
  const batch = db.batch();
  eligible.forEach((d) => batch.set(db.collection("notifications").doc(), { userId: d.id, type: "new_request", requestId: event.params.id, read: false, createdAt: FieldValue.serverTimestamp() }));
  // notifiedWorkerIds is what Firestore rules check so only notified workers
  // (plus the customer and bookings admins) can read this request.
  batch.update(event.data!.ref, { notifiedCount: eligible.length, notifiedWorkerIds: eligible.map((d) => d.id) });
  await batch.commit();
  const tokens = [...new Set((await Promise.all(eligible.map((d) => db.collection("users").doc(d.id).get()))).map((u) => u.data()?.fcmToken).filter(Boolean) as string[])];
  if (tokens.length) await getMessaging().sendEachForMulticast({ tokens, notification: { title: "New request nearby", body: `${r.category} • Rs. ${r.proposedPrice}` }, data: { requestId: event.params.id }, android: { notification: { channelId: "requests" } } });
});
