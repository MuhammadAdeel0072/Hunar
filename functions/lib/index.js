"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.onRequestCreated = exports.setAdminRole = exports.rejectPayment = exports.verifyPayment = exports.rejectWorker = exports.approveWorker = void 0;
const app_1 = require("firebase-admin/app");
const firestore_1 = require("firebase-admin/firestore");
const auth_1 = require("firebase-admin/auth");
const messaging_1 = require("firebase-admin/messaging");
const https_1 = require("firebase-functions/v2/https");
const firestore_2 = require("firebase-functions/v2/firestore");
(0, app_1.initializeApp)();
const db = (0, firestore_1.getFirestore)();
/** Server-side permission check on EVERY admin call (SRS FR-ADM-M3). Hiding buttons in the app is never enough. */
function requireModule(req, module) {
    const t = req.auth?.token;
    if (!t?.adminRole)
        throw new https_1.HttpsError("permission-denied", "Admin only");
    if (t.adminRole !== "superAdmin" && !(t.adminModules ?? []).includes(module)) {
        audit(req, "denied:" + module, {}); // refused calls are logged (TC-ADM-02)
        throw new https_1.HttpsError("permission-denied", "You do not have this module");
    }
}
function requireSuper(req) {
    if (req.auth?.token?.adminRole !== "superAdmin")
        throw new https_1.HttpsError("permission-denied", "SuperAdmin only");
}
async function audit(req, action, data) {
    await db.collection("auditLog").add({ actorId: req.auth?.uid ?? null, actorRole: req.auth?.token?.adminRole ?? null, action, ...data, at: firestore_1.FieldValue.serverTimestamp() });
}
exports.approveWorker = (0, https_1.onCall)(async (req) => {
    requireModule(req, "approvals");
    const id = req.data.workerId;
    const w = (await db.collection("workers").doc(id).get()).data();
    if (!w)
        throw new https_1.HttpsError("not-found", "Worker not found");
    if (w.feeRequired && w.feeStatus !== "verified")
        throw new https_1.HttpsError("failed-precondition", "Fee not verified"); // FR-FEE-06
    await db.collection("workers").doc(id).update({ status: "approved", approvedAt: firestore_1.FieldValue.serverTimestamp() });
    await audit(req, "worker.approve", { workerId: id });
    return { ok: true };
});
exports.rejectWorker = (0, https_1.onCall)(async (req) => {
    requireModule(req, "approvals");
    await db.collection("workers").doc(req.data.workerId).update({ status: "rejected", rejectReason: String(req.data.reason ?? "") });
    await audit(req, "worker.reject", { workerId: req.data.workerId });
    return { ok: true };
});
exports.verifyPayment = (0, https_1.onCall)(async (req) => {
    requireModule(req, "payments");
    const ref = db.collection("feePayments").doc(req.data.paymentId);
    const p = (await ref.get()).data();
    if (!p)
        throw new https_1.HttpsError("not-found", "Payment not found");
    await ref.update({ status: "verified", reviewerId: req.auth.uid, reviewedAt: firestore_1.FieldValue.serverTimestamp() });
    await db.collection("workers").doc(p.workerId).update({ feeStatus: "verified", status: "under_review" });
    await audit(req, "payment.verify", { paymentId: ref.id });
    return { ok: true };
});
exports.rejectPayment = (0, https_1.onCall)(async (req) => {
    requireModule(req, "payments");
    const ref = db.collection("feePayments").doc(req.data.paymentId);
    await ref.update({ status: "rejected", reason: String(req.data.reason ?? ""), reviewerId: req.auth.uid });
    await audit(req, "payment.reject", { paymentId: ref.id });
    return { ok: true };
});
/** SuperAdmin creates admin accounts and assigns modules (FR-ADM-M4). Roles live in custom claims. */
exports.setAdminRole = (0, https_1.onCall)(async (req) => {
    requireSuper(req);
    const { uid, role, modules } = req.data;
    await (0, auth_1.getAuth)().setCustomUserClaims(uid, { adminRole: role, adminModules: modules });
    await audit(req, "admin.setRole", { uid, role, modules });
    return { ok: true };
});
/** New request: find eligible workers (approved, available, radius covers the point), then notify (SRS 9.4). */
exports.onRequestCreated = (0, firestore_2.onDocumentCreated)("requests/{id}", async (event) => {
    const r = event.data.data();
    const point = r.geo;
    const snap = await db.collection("workers").where("status", "==", "approved").where("mainTrade", "==", r.category).where("available", "==", true).get();
    const rad = (d) => (d * Math.PI) / 180;
    const km = (a, b) => {
        const dLat = rad(b.latitude - a.latitude), dLng = rad(b.longitude - a.longitude);
        const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.latitude)) * Math.cos(rad(b.latitude)) * Math.sin(dLng / 2) ** 2;
        return 6371 * 2 * Math.asin(Math.sqrt(h));
    };
    const eligible = snap.docs.filter((d) => km(point, d.data().base) <= (d.data().radiusKm ?? 10));
    const batch = db.batch();
    eligible.forEach((d) => batch.set(db.collection("notifications").doc(), { userId: d.id, type: "new_request", requestId: event.params.id, createdAt: firestore_1.FieldValue.serverTimestamp() }));
    batch.update(event.data.ref, { notifiedCount: eligible.length });
    await batch.commit();
    const tokens = (await Promise.all(eligible.map((d) => db.collection("users").doc(d.id).get()))).map((u) => u.data()?.fcmToken).filter(Boolean);
    if (tokens.length)
        await (0, messaging_1.getMessaging)().sendEachForMulticast({ tokens, notification: { title: "New request nearby", body: `${r.category} • Rs. ${r.proposedPrice}` }, data: { requestId: event.params.id }, android: { notification: { channelId: "requests" } } });
});
