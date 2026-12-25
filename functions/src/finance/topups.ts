import { FieldValue } from "firebase-admin/firestore";
import { CallableRequest, HttpsError, onCall } from "firebase-functions/v2/https";
import { db } from "../shared/app";
import { auditRecord, notificationRecord } from "../shared/audit";
import { idInput, requireModule, textInput } from "../shared/auth";
import { credit, readBalances } from "./money";

/** Largest single top-up, as in firestore.rules. */
const MAX_TOP_UP_PAISA = 100_000_000;

export interface TopUpDecisionResult {
  ok: true;
  status: "approved" | "rejected";
  availablePaisa: number;
  alreadyApplied: boolean;
}

/**
 * An administrator approves or rejects a bank transfer. Approval credits
 * exactly the stored amount, once. It never changes the registration fee:
 * clearing a negative balance is not a fee payment.
 */
export const decideTopUp = onCall(async (req: CallableRequest): Promise<TopUpDecisionResult> => {
  const actor = await requireModule(req, "payments");
  const id = idInput(req.data, "fundingRequestId");
  const decision = textInput(req.data, "decision", 40);
  if (decision !== "approve" && decision !== "reject") {
    throw new HttpsError("invalid-argument", "decision must be approve or reject.");
  }
  const approve = decision === "approve";
  const reason = approve ? undefined : textInput(req.data, "reason", 1000);
  const status = approve ? "approved" : "rejected";

  return db.runTransaction(async (tx): Promise<TopUpDecisionResult> => {
    const ref = db.collection("walletFundingRequests").doc(id);
    const funding = (await tx.get(ref)).data();
    if (!funding) throw new HttpsError("not-found", "Top-up request not found.");
    const { workerId, amountPaisa: amount } = funding;
    if (typeof workerId !== "string" || !workerId
        || !Number.isSafeInteger(amount) || amount <= 0 || amount > MAX_TOP_UP_PAISA) {
      throw new HttpsError("failed-precondition", "The top-up request has no valid professional or amount.");
    }
    if (workerId === actor.uid) {
      throw new HttpsError("permission-denied", "You cannot decide your own top-up.");
    }
    if (funding.method !== "bank_transfer") {
      throw new HttpsError("failed-precondition", "Only bank transfers can be decided here.");
    }
    const walletRef = db.collection("wallets").doc(workerId);
    const before = readBalances((await tx.get(walletRef)).data());
    if (funding.status === status) {
      return { ok: true, status, availablePaisa: before.availablePaisa, alreadyApplied: true };
    }
    if (funding.status !== "pending") {
      throw new HttpsError("failed-precondition", "This top-up was already decided.");
    }

    const now = FieldValue.serverTimestamp();
    const after = approve ? credit(before, amount) : before;
    tx.update(ref, {
      status, reviewerId: actor.uid, reviewedAt: now, ...(reason ? { reason } : {}),
    });
    if (approve) {
      tx.set(walletRef, {
        workerId, ...after, currency: "PKR",
        lastOp: "bank_topup", lastOpRef: id, updatedAt: now,
      }, { merge: true });
      tx.create(db.collection("walletTransactions").doc(`${id}_credit`), {
        workerId, type: "bank_topup", amountPaisa: amount, currency: "PKR",
        status: "completed", reference: `${funding.reference ?? ""}`,
        fundingRequestId: id, actorId: actor.uid, createdAt: now,
      });
    }
    tx.set(db.collection("auditLog").doc(approve ? `wallet_topup_${id}` : `wallet_topup_reject_${id}`),
      auditRecord({
        action: approve ? "wallet_topup_approve" : "wallet_topup_reject",
        actor, workerId, amountPaisa: amount, reference: id, reason,
      }));
    tx.set(db.collection("notifications").doc(), notificationRecord({
      userId: workerId, senderId: actor.uid, type: "wallet_update",
      title: approve ? "Wallet top-up approved" : "Wallet top-up rejected",
      body: reason ?? `Rs. ${Math.trunc(amount / 100)} credited to your wallet.`,
    }));
    return { ok: true, status, availablePaisa: after.availablePaisa, alreadyApplied: false };
  }, { maxAttempts: 10 });
});
