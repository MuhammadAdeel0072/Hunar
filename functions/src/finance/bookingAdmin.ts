import { FieldValue } from "firebase-admin/firestore";
import { CallableRequest, HttpsError, onCall } from "firebase-functions/v2/https";
import { db } from "../shared/app";
import { auditRecord, notificationRecord } from "../shared/audit";
import { idInput, requireModule, textInput } from "../shared/auth";
import { Balances, commissionPaisa, deduct, readBalances, release } from "./money";

type Action = "cancel" | "forceComplete";
const ACCEPTED = ["booked", "on_the_way", "in_progress"];

export interface BookingActionResult {
  ok: true;
  bookingId: string;
  status: string;
  alreadyApplied: boolean;
}

/**
 * An administrator cancels or force-completes a booking. The booking,
 * wallet, ledger, request, audit entry and notifications change together
 * or not at all, using the same record IDs as the app's direct writes, so
 * the two paths can never settle one booking twice.
 */
export const adminBookingAction = onCall(async (req: CallableRequest): Promise<BookingActionResult> => {
  const actor = await requireModule(req, "bookings");
  const bookingId = idInput(req.data, "bookingId");
  const action = textInput(req.data, "action", 40) as Action;
  if (action !== "cancel" && action !== "forceComplete") {
    throw new HttpsError("invalid-argument", "action must be cancel or forceComplete.");
  }
  const reason = textInput(req.data, "reason", 1000);
  const cancel = action === "cancel";
  const newStatus = cancel ? "cancelled" : "completed";

  return db.runTransaction(async (tx): Promise<BookingActionResult> => {
    const bookingRef = db.collection("bookings").doc(bookingId);
    const booking = (await tx.get(bookingRef)).data();
    if (!booking) throw new HttpsError("not-found", "Booking not found.");
    const { workerId, customerId } = booking;
    if (typeof workerId !== "string" || !workerId || typeof customerId !== "string" || !customerId) {
      throw new HttpsError("failed-precondition", "The booking record is not valid.");
    }
    if (actor.uid === workerId || actor.uid === customerId) {
      throw new HttpsError("permission-denied", "You cannot decide your own booking.");
    }
    if (booking.status === newStatus && booking.adminAction === action) {
      return { ok: true, bookingId, status: newStatus, alreadyApplied: true };
    }
    const accepted = ACCEPTED.includes(booking.status);
    if (!accepted && !(cancel && booking.status === "awaiting_acceptance")) {
      throw new HttpsError("failed-precondition",
        `This booking cannot be ${newStatus} from status ${booking.status ?? "unknown"}.`);
    }
    // Commission is reserved exactly when the professional has accepted.
    // Any other combination is an inconsistent record: change nothing.
    if (accepted !== (booking.commissionState === "reserved")) {
      throw new HttpsError("failed-precondition",
        "The commission on this booking does not match its status. It needs a manual check.");
    }

    const price = booking.agreedPrice;
    const bps = booking.commissionBps;
    const commission = accepted ? booking.commissionPaisa : 0;
    if (accepted && !(Number.isSafeInteger(price) && price > 0
        && Number.isInteger(bps) && bps >= 0 && bps <= 5000
        && commission === commissionPaisa(price, bps))) {
      throw new HttpsError("failed-precondition",
        "The commission on this booking is not correct. It needs a manual check.");
    }

    const ledger = db.collection("walletTransactions");
    const type = cancel ? "commission_release" : "commission_deduction";
    const walletRef = db.collection("wallets").doc(workerId);
    const requestRef = typeof booking.requestId === "string" && booking.requestId
      ? db.collection("requests").doc(booking.requestId) : null;
    let balances: Balances | undefined;
    if (accepted) {
      const before = readBalances((await tx.get(walletRef)).data());
      balances = cancel ? release(before, commission) : deduct(before, commission);
    }
    const request = requestRef ? (await tx.get(requestRef)).data() : undefined;
    const offerRef = typeof booking.offerId === "string" && booking.offerId
      ? db.collection("offers").doc(booking.offerId) : null;
    const offer = offerRef ? (await tx.get(offerRef)).data() : undefined;

    const now = FieldValue.serverTimestamp();
    if (balances) {
      tx.set(walletRef, {
        workerId, ...balances, currency: "PKR",
        lastOp: type, lastOpRef: bookingId, updatedAt: now,
      }, { merge: true });
      const entry = {
        workerId, currency: "PKR", status: "completed", reference: bookingId,
        bookingId, actorId: actor.uid, createdAt: now,
      };
      // create() fails if the entry exists, so nothing can settle twice.
      tx.create(ledger.doc(`${bookingId}_${type}`), {
        ...entry, type, amountPaisa: commission, commissionBps: bps, agreedPricePkr: price,
      });
      if (!cancel) {
        tx.create(ledger.doc(`${bookingId}_earnings_record`), {
          ...entry, type: "earnings_record", amountPaisa: price * 100,
        });
      }
    }
    tx.update(bookingRef, {
      status: newStatus, statusUpdatedAt: now,
      adminAction: action, adminReason: reason, adminActorId: actor.uid,
      ...(balances ? { commissionState: cancel ? "released" : "deducted" } : {}),
      ...(cancel ? { cancelledAt: now } : { completedAt: now, forcedComplete: true }),
    });
    // The request follows its latest booking (SRS 11.16). After a
    // cancellation the customer chooses another professional or reopens.
    if (requestRef && request && (request.bookingId ?? bookingId) === bookingId
        && ["awaiting_professional", "booked"].includes(request.status)) {
      tx.update(requestRef, {
        status: cancel ? "action_needed" : "completed", statusUpdatedAt: now,
        ...(cancel && accepted ? { round: (request.round ?? 1) + 1 } : {}),
      });
    }
    if (cancel && offerRef && offer?.status === "accepted") {
      tx.update(offerRef, { status: accepted ? "cancelled" : "pending" });
    }
    tx.set(db.collection("auditLog").doc(`booking_admin_${cancel ? "cancel" : "complete"}_${bookingId}`),
      auditRecord({
        action: `adminBookingAction_${action}`, actor, workerId,
        amountPaisa: commission, reference: bookingId, reason,
      }));
    for (const userId of [customerId, workerId]) {
      tx.set(db.collection("notifications").doc(), notificationRecord({
        userId, senderId: actor.uid, type: "booking_update", bookingId, body: reason,
        title: cancel ? "Booking cancelled by admin" : "Booking completed by admin",
      }));
    }
    return { ok: true, bookingId, status: newStatus, alreadyApplied: false };
  }, { maxAttempts: 10 });
});
