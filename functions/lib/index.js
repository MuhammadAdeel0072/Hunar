"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.onRequestCreated = exports.adminModerateReview = exports.adminSendAnnouncement = exports.adminBookingAction = exports.adminSetUserStatus = exports.adminListAccounts = exports.adminCreateAccount = exports.claimSuperAdmin = exports.setAdminRole = exports.rejectPayment = exports.verifyPayment = exports.rejectWorker = exports.approveWorker = void 0;
const app_1 = require("firebase-admin/app");
const firestore_1 = require("firebase-admin/firestore");
const auth_1 = require("firebase-admin/auth");
const messaging_1 = require("firebase-admin/messaging");
const https_1 = require("firebase-functions/v2/https");
const firestore_2 = require("firebase-functions/v2/firestore");
const setupCode_1 = require("./setupCode");
(0, app_1.initializeApp)();
const db = (0, firestore_1.getFirestore)();
/** Modules a non-SuperAdmin admin can be granted (SRS FR-ADM-M4). */
const KNOWN_MODULES = ["approvals", "payments", "customers", "bookings", "categories", "locations", "support", "moderation", "reports"];
const ADMIN_ROLES = ["superAdmin", "operations", "paymentsReviewer", "supportAgent"];
async function audit(req, action, data) {
    await db.collection("auditLog").add({ actorId: req.auth?.uid ?? null, actorRole: req.auth?.token?.adminRole ?? null, action, ...data, at: firestore_1.FieldValue.serverTimestamp() });
}
/** Server-side permission check on EVERY admin call (SRS FR-ADM-M3). Hiding buttons in the app is never enough. */
async function requireModule(req, module) {
    const t = req.auth?.token;
    if (!t?.adminRole)
        throw new https_1.HttpsError("permission-denied", "Admin only");
    if (t.adminRole !== "superAdmin" && !(t.adminModules ?? []).includes(module)) {
        // Refused calls are logged (TC-ADM-02). Awaited so the entry is not lost
        // when the function instance freezes; a logging failure must not turn
        // the refusal into a different error.
        try {
            await audit(req, "denied:" + module, {});
        }
        catch { /* refusal still stands */ }
        throw new https_1.HttpsError("permission-denied", "You do not have this module");
    }
}
function requireSuper(req) {
    if (req.auth?.token?.adminRole !== "superAdmin")
        throw new https_1.HttpsError("permission-denied", "SuperAdmin only");
}
function reqString(req, field) {
    const v = req.data?.[field];
    if (typeof v !== "string" || v.trim() === "")
        throw new https_1.HttpsError("invalid-argument", `Missing ${field}`);
    return v;
}
function requireAdmin(req) {
    if (!req.auth?.token?.adminRole)
        throw new https_1.HttpsError("permission-denied", "Admin only");
}
function validateModules(modules) {
    if (!Array.isArray(modules) || modules.some((m) => typeof m !== "string" || !KNOWN_MODULES.includes(m))) {
        throw new https_1.HttpsError("invalid-argument", "modules must be a list of known module names");
    }
    return modules;
}
exports.approveWorker = (0, https_1.onCall)(async (req) => {
    await requireModule(req, "approvals");
      const id = reqString(req, "workerId");
    const ref = db.collection("workers").doc(id);
    const w = (await ref.get()).data();
    if (!w)
        throw new https_1.HttpsError("not-found", "Worker not found");
    if (!["under_review", "pending"].includes(w.status)) {
        throw new https_1.HttpsError("failed-precondition", `Worker is not awaiting approval (status: ${w.status ?? "unknown"})`);
    }
    // v5.1.10 (owner change): payment never blocks approval. Approving
    // with an unverified fee records the override on the worker
    // document and in the audit log; feeStatus itself never moves
    // here, so an override cannot fake a paid fee.
    const feeOverride = w.feeRequired !== false && w.feeStatus !== "verified";
    const feeStatusAtApproval = typeof w.feeStatus === "string" ? w.feeStatus : "unpaid";
    await ref.update({
        status: "approved",
        approvedAt: firestore_1.FieldValue.serverTimestamp(),
        updatedAt: firestore_1.FieldValue.serverTimestamp(),
        feeOverride,
        feeStatusAtApproval,
        approvedBy: req.auth.uid,
    });
    await audit(req, "worker.approve", { workerId: id, feeOverride, feeStatusAtApproval });
    return { ok: true, feeOverride, feeStatusAtApproval };
});
exports.rejectWorker = (0, https_1.onCall)(async (req) => {
    await requireModule(req, "approvals");
      const id = reqString(req, "workerId");
    const reason = reqString(req, "reason"); // FR-ADM-02: rejection carries a reason
    const ref = db.collection("workers").doc(id);
    const w = (await ref.get()).data();
    if (!w)
        throw new https_1.HttpsError("not-found", "Worker not found");
    if (!["under_review", "pending", "draft"].includes(w.status)) {
        throw new https_1.HttpsError("failed-precondition", `Worker cannot be rejected from status: ${w.status ?? "unknown"}`);
    }
    await ref.update({ status: "rejected", rejectReason: reason });
    await audit(req, "worker.reject", { workerId: id });
    return { ok: true };
});
exports.verifyPayment = (0, https_1.onCall)(async (req) => {
    await requireModule(req, "payments");
      const ref = db.collection("feePayments").doc(reqString(req, "paymentId"));
    const p = (await ref.get()).data();
    if (!p)
        throw new https_1.HttpsError("not-found", "Payment not found");
    if (p.status !== "pending")
        throw new https_1.HttpsError("failed-precondition", `Payment already ${p.status ?? "processed"}`);
    const workerRef = db.collection("workers").doc(p.workerId);
    const w = (await workerRef.get()).data();
    if (!w)
        throw new https_1.HttpsError("not-found", "Worker not found");
    await ref.update({ status: "verified", reviewerId: req.auth.uid, reviewedAt: firestore_1.FieldValue.serverTimestamp() });
    // Mark the fee verified and queue the profile for approval review, but
    // never demote a worker who is already approved.
    const workerUpdate = { feeStatus: "verified" };
    if (["draft", "pending", "rejected"].includes(w.status))
        workerUpdate.status = "under_review";
    await workerRef.update(workerUpdate);
    await audit(req, "payment.verify", { paymentId: ref.id, workerId: p.workerId });
    return { ok: true };
});
exports.rejectPayment = (0, https_1.onCall)(async (req) => {
    await requireModule(req, "payments");
      const reason = reqString(req, "reason"); // FR-FEE-04: rejection carries a reason
    const ref = db.collection("feePayments").doc(reqString(req, "paymentId"));
    const p = (await ref.get()).data();
    if (!p)
        throw new https_1.HttpsError("not-found", "Payment not found");
    if (p.status !== "pending")
        throw new https_1.HttpsError("failed-precondition", `Payment already ${p.status ?? "processed"}`);
    await ref.update({ status: "rejected", reason, reviewerId: req.auth.uid, reviewedAt: firestore_1.FieldValue.serverTimestamp() });
    const workerRef = db.collection("workers").doc(p.workerId);
    if ((await workerRef.get()).exists)
        await workerRef.update({ feeStatus: "rejected" });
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
exports.setAdminRole = (0, https_1.onCall)(async (req) => {
    requireSuper(req);
      const uid = reqString(req, "uid");
    const role = (req.data?.role ?? null);
    if (role !== null && !ADMIN_ROLES.includes(role)) {
        throw new https_1.HttpsError("invalid-argument", `Unknown admin role: ${role}`);
    }
    const modules = (req.data?.modules ?? []);
    if (!Array.isArray(modules) || modules.some((m) => typeof m !== "string" || !KNOWN_MODULES.includes(m))) {
        throw new https_1.HttpsError("invalid-argument", "modules must be a list of known module names");
    }
    if (uid === req.auth.uid && role !== "superAdmin") {
        throw new https_1.HttpsError("failed-precondition", "SuperAdmin cannot remove their own access");
    }
    const auth = (0, auth_1.getAuth)();
    const user = await auth.getUser(uid).catch(() => null);
    if (!user)
        throw new https_1.HttpsError("not-found", "User not found");
    // Merge with any other custom claims instead of wiping them.
    const claims = { ...(user.customClaims ?? {}) };
    if (role === null) {
        delete claims.adminRole;
        delete claims.adminModules;
    }
    else {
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
exports.claimSuperAdmin = (0, https_1.onCall)(async (req) => {
    if (!req.auth)
        throw new https_1.HttpsError("unauthenticated", "Sign in first, then claim owner setup");
    const uid = req.auth.uid;
    const setupCode = reqString(req, "setupCode");
    // Rate limit first, in a transaction so parallel guesses cannot slip past.
    const hourBucket = Math.floor(Date.now() / 3600000);
    const attemptsRef = db.collection("platform").doc("setupAttempts");
    const attemptKey = `${uid}_${hourBucket}`;
    const attempts = await db.runTransaction(async (tx) => {
        const snap = await tx.get(attemptsRef);
        const count = Number(snap.data()?.[attemptKey] ?? 0) + 1;
        tx.set(attemptsRef, { [attemptKey]: count, updatedAt: firestore_1.FieldValue.serverTimestamp() }, { merge: true });
        return count;
    });
    if (attempts > 5) {
        await audit(req, "owner.claimFailed", { reason: "rate_limited" });
        throw new https_1.HttpsError("resource-exhausted", "Too many setup attempts. Try again in an hour.");
    }
    const expectedHash = process.env.OWNER_SETUP_CODE_SHA256 || setupCode_1.OWNER_SETUP_CODE_SHA256;
    if (!(0, setupCode_1.setupCodeMatches)(setupCode, expectedHash)) {
        await audit(req, "owner.claimFailed", { reason: "bad_code" });
        throw new https_1.HttpsError("permission-denied", "Invalid setup code");
    }
    // An existing superAdmin (however created) seals the claim path.
    const auth = (0, auth_1.getAuth)();
    let superAdminExists = false;
    let pageToken;
    let scanned = 0;
    do {
        const page = await auth.listUsers(1000, pageToken);
        scanned += page.users.length;
        if (page.users.some((u) => u.customClaims?.adminRole === "superAdmin"))
            superAdminExists = true;
        pageToken = page.pageToken;
    } while (!superAdminExists && pageToken && scanned < 10000);
    // Transaction on platform/owner closes the race between two claimants.
    const ownerRef = db.collection("platform").doc("owner");
    const claimed = await db.runTransaction(async (tx) => {
        const owner = await tx.get(ownerRef);
        if (!(0, setupCode_1.canClaim)({ ownerExists: owner.exists, superAdminExists }))
            return false;
        tx.set(ownerRef, { superAdminUid: uid, claimedAt: firestore_1.FieldValue.serverTimestamp(), method: "setupCode" });
        return true;
    });
    if (!claimed) {
        await audit(req, "owner.claimFailed", { reason: "already_claimed" });
        throw new https_1.HttpsError("failed-precondition", "Owner setup already completed");
    }
    try {
        const user = await auth.getUser(uid);
        await auth.setCustomUserClaims(uid, {
            ...(user.customClaims ?? {}), adminRole: "superAdmin", adminModules: [],
        });
    }
    catch (e) {
        // Roll the owner record back so a transient failure cannot lock the
        // real owner out of claiming.
        await ownerRef.delete().catch(() => undefined);
        throw e;
    }
    await audit(req, "owner.claim", { uid });
    return { ok: true, role: "superAdmin" };
});
// ---------------------------------------------------------------------------
// Admin account management (SuperAdmin only).
// ---------------------------------------------------------------------------
exports.adminCreateAccount = (0, https_1.onCall)(async (req) => {
    requireSuper(req);
      const email = reqString(req, "email").trim().toLowerCase();
    const password = reqString(req, "password");
    const role = reqString(req, "role");
    if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email))
        throw new https_1.HttpsError("invalid-argument", "Invalid email address");
    if (password.length < 8)
        throw new https_1.HttpsError("invalid-argument", "Admin password must be at least 8 characters");
    if (!ADMIN_ROLES.includes(role))
        throw new https_1.HttpsError("invalid-argument", `Unknown admin role: ${role}`);
    const modules = role === "superAdmin" ? [] : validateModules(req.data?.modules ?? []);
    const auth = (0, auth_1.getAuth)();
    let user;
    try {
        user = await auth.createUser({ email, password });
    }
    catch (e) {
        if (e?.code === "auth/email-already-exists") {
            throw new https_1.HttpsError("already-exists", "An account with this email already exists. Use setAdminRole to grant it admin access instead.");
        }
        if (e?.code === "auth/invalid-email")
            throw new https_1.HttpsError("invalid-argument", "Invalid email address");
        if (e?.code === "auth/invalid-password")
            throw new https_1.HttpsError("invalid-argument", "Password is too weak");
        throw e;
    }
    try {
        await auth.setCustomUserClaims(user.uid, { adminRole: role, adminModules: modules });
    }
    catch (e) {
        await auth.deleteUser(user.uid).catch(() => undefined); // no half-created admin
        throw e;
    }
    await audit(req, "admin.createAccount", { uid: user.uid, email, role, modules });
    return { ok: true, uid: user.uid, email, role, modules };
});
exports.adminListAccounts = (0, https_1.onCall)(async (req) => {
    requireSuper(req);
    const auth = (0, auth_1.getAuth)();
    const admins = [];
    let pageToken;
    let scanned = 0;
    do {
        const page = await auth.listUsers(Math.min(1000, 1000 - scanned), pageToken);
        scanned += page.users.length;
        for (const u of page.users) {
            const role = u.customClaims?.adminRole;
            if (typeof role === "string" && ADMIN_ROLES.includes(role)) {
                admins.push({
                    uid: u.uid, email: u.email ?? null, role,
                    modules: u.customClaims?.adminModules ?? [],
                    disabled: u.disabled,
                });
            }
        }
        pageToken = page.pageToken;
    } while (pageToken && scanned < 1000);
    return { admins, scanned, truncated: Boolean(pageToken) };
});
/** Suspend / reactivate a customer or worker (customers or approvals module). */
exports.adminSetUserStatus = (0, https_1.onCall)(async (req) => {
    const t = req.auth?.token;
    if (!t?.adminRole)
        throw new https_1.HttpsError("permission-denied", "Admin only");
    const modules = t.adminModules ?? [];
    if (t.adminRole !== "superAdmin" && !modules.includes("customers") && !modules.includes("approvals")) {
        try {
            await audit(req, "denied:customers", {});
        }
        catch { /* refusal still stands */ }
        throw new https_1.HttpsError("permission-denied", "You do not have this module");
    }
      const uid = reqString(req, "uid");
    const status = reqString(req, "status");
    if (status !== "active" && status !== "suspended") {
        throw new https_1.HttpsError("invalid-argument", "status must be 'active' or 'suspended'");
    }
    const reason = typeof req.data?.reason === "string" ? req.data.reason : "";
    if (status === "suspended" && reason.trim() === "") {
        throw new https_1.HttpsError("invalid-argument", "Missing reason");
    }
    if (uid === req.auth.uid)
        throw new https_1.HttpsError("failed-precondition", "You cannot suspend your own account");
    const auth = (0, auth_1.getAuth)();
    const target = await auth.getUser(uid).catch(() => null);
    if (!target)
        throw new https_1.HttpsError("not-found", "User not found");
    if (target.customClaims?.adminRole === "superAdmin") {
        throw new https_1.HttpsError("failed-precondition", "The SuperAdmin account cannot be suspended");
    }
    if (target.customClaims?.adminRole && t.adminRole !== "superAdmin") {
        throw new https_1.HttpsError("permission-denied", "Only the SuperAdmin can suspend an admin account");
    }
    // Disabling the Auth account blocks sign-in and token refresh; the
    // profile/worker updates make the suspension visible in the app.
    await auth.updateUser(uid, { disabled: status === "suspended" });
    await db.collection("users").doc(uid).set({
        status, statusReason: reason, statusUpdatedAt: firestore_1.FieldValue.serverTimestamp(),
    }, { merge: true });
    const workerRef = db.collection("workers").doc(uid);
    const worker = (await workerRef.get()).data();
    if (worker) {
        if (status === "suspended") {
            const update = { available: false };
            if (worker.status === "approved") {
                update.status = "suspended";
                update.suspendedFrom = "approved";
            }
            await workerRef.update(update);
        }
        else if (worker.status === "suspended") {
            // Restore approval; the worker switches availability back on themselves.
            await workerRef.update({ status: "approved", suspendedFrom: firestore_1.FieldValue.delete() });
        }
    }
    await audit(req, status === "suspended" ? "user.suspend" : "user.reactivate", { uid, reason });
    return { ok: true, uid, status };
});
/** Admin cancels or force-completes a booking (bookings module). */
exports.adminBookingAction = (0, https_1.onCall)(async (req) => {
    await requireModule(req, "bookings");
      const bookingId = reqString(req, "bookingId");
    const action = reqString(req, "action");
    const reason = reqString(req, "reason");
    if (action !== "cancel" && action !== "forceComplete") {
        throw new https_1.HttpsError("invalid-argument", "action must be 'cancel' or 'forceComplete'");
    }
    const ref = db.collection("bookings").doc(bookingId);
    const booking = (await ref.get()).data();
    if (!booking)
        throw new https_1.HttpsError("not-found", "Booking not found");
    if (!["booked", "on_the_way", "in_progress"].includes(booking.status)) {
        throw new https_1.HttpsError("failed-precondition", `Booking cannot be ${action === "cancel" ? "cancelled" : "completed"} from status: ${booking.status ?? "unknown"}`);
    }
    const newStatus = action === "cancel" ? "cancelled" : "completed";
    await ref.update({
        status: newStatus,
        adminAction: action, adminReason: reason, adminActorId: req.auth.uid,
        ...(action === "cancel"
            ? { cancelledAt: firestore_1.FieldValue.serverTimestamp() }
            : { completedAt: firestore_1.FieldValue.serverTimestamp(), forcedComplete: true }),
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
                body: reason, read: false, createdAt: firestore_1.FieldValue.serverTimestamp(),
            });
        }
    }
    await batch.commit();
    await audit(req, `booking.${action}`, { bookingId, reason });
    return { ok: true, bookingId, status: newStatus };
});
/** Announcement to a segment (support module / SuperAdmin). In-app notifications. */
exports.adminSendAnnouncement = (0, https_1.onCall)(async (req) => {
    await requireModule(req, "support");
    const segment = reqString(req, "segment");
    const title = reqString(req, "title");
    const body = reqString(req, "body");
    const segmentValue = typeof req.data?.segmentValue === "string" ? req.data.segmentValue.trim() : "";
    if (!["all", "customers", "workers", "city", "category"].includes(segment)) {
        throw new https_1.HttpsError("invalid-argument", "segment must be all, customers, workers, city or category");
    }
    if ((segment === "city" || segment === "category") && segmentValue === "") {
        throw new https_1.HttpsError("invalid-argument", `Missing segmentValue for ${segment} segment`);
    }
    if (title.length > 120 || body.length > 1000) {
        throw new https_1.HttpsError("invalid-argument", "Title (max 120) or body (max 1000) is too long");
    }
    const CAP = 500;
    const recipientIds = new Set();
    const collect = (snap) => {
        for (const d of snap.docs) {
            if (d.data().status !== "suspended")
                recipientIds.add(d.id);
        }
    };
    const users = db.collection("users");
    if (segment === "all")
        collect(await users.limit(CAP).get());
    else if (segment === "customers")
        collect(await users.where("roles", "array-contains", "customer").limit(CAP).get());
    else if (segment === "workers")
        collect(await users.where("roles", "array-contains", "worker").limit(CAP).get());
    else if (segment === "city")
        collect(await users.where("city", "==", segmentValue).limit(CAP).get());
    else {
        // Category: users who listed the interest, plus workers in that trade
        // (worker profiles carry mainTrade; user profiles may not carry interests).
        collect(await users.where("interests", "array-contains", segmentValue).limit(CAP).get());
        const workers = await db.collection("workers").where("mainTrade", "==", segmentValue).limit(CAP).get();
        for (const d of workers.docs) {
            if (d.data().status === "approved")
                recipientIds.add(d.id);
        }
    }
    const recipients = [...recipientIds].slice(0, CAP);
    const announcementRef = db.collection("announcements").doc();
    await announcementRef.set({
        segment, segmentValue: segmentValue || null, title, body,
        sentBy: req.auth.uid, sentCount: recipients.length,
        createdAt: firestore_1.FieldValue.serverTimestamp(),
    });
    for (let i = 0; i < recipients.length; i += 400) {
        const batch = db.batch();
        for (const userId of recipients.slice(i, i + 400)) {
            batch.set(db.collection("notifications").doc(), {
                userId, type: "announcement", announcementId: announcementRef.id,
                title, body, read: false, createdAt: firestore_1.FieldValue.serverTimestamp(),
            });
        }
        await batch.commit();
    }
    await audit(req, "announcement.send", { segment, segmentValue, sent: recipients.length });
    return { ok: true, sent: recipients.length, announcementId: announcementRef.id };
});
/** Hide / unhide a review (moderation module). Hidden reviews leave public reads. */
exports.adminModerateReview = (0, https_1.onCall)(async (req) => {
    await requireModule(req, "moderation");
    const reviewId = reqString(req, "reviewId");
    const hidden = req.data?.hidden;
    if (typeof hidden !== "boolean")
        throw new https_1.HttpsError("invalid-argument", "hidden must be true or false");
    const ref = db.collection("reviews").doc(reviewId);
    if (!(await ref.get()).exists)
        throw new https_1.HttpsError("not-found", "Review not found");
    await ref.update({
        hidden, moderatedBy: req.auth.uid, moderatedAt: firestore_1.FieldValue.serverTimestamp(),
    });
    await audit(req, hidden ? "review.hide" : "review.unhide", { reviewId });
    return { ok: true, reviewId, hidden };
});
/** New request: find eligible workers (approved, available, radius covers the point), then notify (SRS 9.4). */
exports.onRequestCreated = (0, firestore_2.onDocumentCreated)("requests/{id}", async (event) => {
    const r = event.data.data();
    const point = r.geo;
    if (!point || typeof point.latitude !== "number" || typeof point.longitude !== "number")
        return;
    const snap = await db.collection("workers").where("status", "==", "approved").where("mainTrade", "==", r.category).where("available", "==", true).get();
    const rad = (d) => (d * Math.PI) / 180;
    const km = (a, b) => {
        const dLat = rad(b.latitude - a.latitude), dLng = rad(b.longitude - a.longitude);
        const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.latitude)) * Math.cos(rad(b.latitude)) * Math.sin(dLng / 2) ** 2;
        return 6371 * 2 * Math.asin(Math.sqrt(h));
    };
    const eligible = snap.docs.filter((d) => {
        const base = d.data().base;
        return !!base && typeof base.latitude === "number" && km(point, base) <= (d.data().radiusKm ?? 10);
    });
    const batch = db.batch();
    eligible.forEach((d) => batch.set(db.collection("notifications").doc(), { userId: d.id, type: "new_request", requestId: event.params.id, read: false, createdAt: firestore_1.FieldValue.serverTimestamp() }));
    // notifiedWorkerIds is what Firestore rules check so only notified workers
    // (plus the customer and bookings admins) can read this request.
    batch.update(event.data.ref, { notifiedCount: eligible.length, notifiedWorkerIds: eligible.map((d) => d.id) });
    await batch.commit();
    const tokens = [...new Set((await Promise.all(eligible.map((d) => db.collection("users").doc(d.id).get()))).map((u) => u.data()?.fcmToken).filter(Boolean))];
    if (tokens.length)
        await (0, messaging_1.getMessaging)().sendEachForMulticast({ tokens, notification: { title: "New request nearby", body: `${r.category} • Rs. ${r.proposedPrice}` }, data: { requestId: event.params.id }, android: { notification: { channelId: "requests" } } });
});
