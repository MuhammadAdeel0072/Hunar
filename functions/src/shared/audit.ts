import { FieldValue } from "firebase-admin/firestore";
import { AdminActor } from "./auth";

/** One audit entry, in the shape the app already writes and the rules check. */
export function auditRecord(a: {
  action: string; actor: AdminActor; workerId: string;
  amountPaisa: number; reference: string; reason?: string;
}) {
  return {
    action: a.action, actorId: a.actor.uid, actorRole: a.actor.role,
    workerId: a.workerId, amountPaisa: a.amountPaisa, reference: a.reference,
    ...(a.reason ? { reason: a.reason } : {}),
    createdAt: FieldValue.serverTimestamp(),
  };
}

/** An in-app notification, in the shape of notificationDocShape() in the app. */
export function notificationRecord(n: {
  userId: string; senderId: string; type: string; title: string; body: string; bookingId?: string;
}) {
  return {
    userId: n.userId, senderId: n.senderId, type: n.type,
    title: n.title.slice(0, 120), body: n.body.slice(0, 1000),
    ...(n.bookingId ? { bookingId: n.bookingId } : {}),
    read: false, createdAt: FieldValue.serverTimestamp(),
  };
}
