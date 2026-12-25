"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.auditRecord = auditRecord;
exports.notificationRecord = notificationRecord;
const firestore_1 = require("firebase-admin/firestore");
/** One audit entry, in the shape the app already writes and the rules check. */
function auditRecord(a) {
    return {
        action: a.action, actorId: a.actor.uid, actorRole: a.actor.role,
        workerId: a.workerId, amountPaisa: a.amountPaisa, reference: a.reference,
        ...(a.reason ? { reason: a.reason } : {}),
        createdAt: firestore_1.FieldValue.serverTimestamp(),
    };
}
/** An in-app notification, in the shape of notificationDocShape() in the app. */
function notificationRecord(n) {
    return {
        userId: n.userId, senderId: n.senderId, type: n.type,
        title: n.title.slice(0, 120), body: n.body.slice(0, 1000),
        ...(n.bookingId ? { bookingId: n.bookingId } : {}),
        read: false, createdAt: firestore_1.FieldValue.serverTimestamp(),
    };
}
