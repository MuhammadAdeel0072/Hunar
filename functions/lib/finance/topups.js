"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.decideTopUp = void 0;
const firestore_1 = require("firebase-admin/firestore");
const https_1 = require("firebase-functions/v2/https");
const app_1 = require("../shared/app");
const audit_1 = require("../shared/audit");
const auth_1 = require("../shared/auth");
const money_1 = require("./money");
/** Largest single top-up, as in firestore.rules. */
const MAX_TOP_UP_PAISA = 100_000_000;
/**
 * An administrator approves or rejects a bank transfer. Approval credits
 * exactly the stored amount, once. It never changes the registration fee:
 * clearing a negative balance is not a fee payment.
 */
exports.decideTopUp = (0, https_1.onCall)(async (req) => {
    const actor = await (0, auth_1.requireModule)(req, "payments");
    const id = (0, auth_1.idInput)(req.data, "fundingRequestId");
    const decision = (0, auth_1.textInput)(req.data, "decision", 40);
    if (decision !== "approve" && decision !== "reject") {
        throw new https_1.HttpsError("invalid-argument", "decision must be approve or reject.");
    }
    const approve = decision === "approve";
    const reason = approve ? undefined : (0, auth_1.textInput)(req.data, "reason", 1000);
    const status = approve ? "approved" : "rejected";
    return app_1.db.runTransaction(async (tx) => {
        const ref = app_1.db.collection("walletFundingRequests").doc(id);
        const funding = (await tx.get(ref)).data();
        if (!funding)
            throw new https_1.HttpsError("not-found", "Top-up request not found.");
        const { workerId, amountPaisa: amount } = funding;
        if (typeof workerId !== "string" || !workerId
            || !Number.isSafeInteger(amount) || amount <= 0 || amount > MAX_TOP_UP_PAISA) {
            throw new https_1.HttpsError("failed-precondition", "The top-up request has no valid professional or amount.");
        }
        if (workerId === actor.uid) {
            throw new https_1.HttpsError("permission-denied", "You cannot decide your own top-up.");
        }
        if (funding.method !== "bank_transfer") {
            throw new https_1.HttpsError("failed-precondition", "Only bank transfers can be decided here.");
        }
        const walletRef = app_1.db.collection("wallets").doc(workerId);
        const before = (0, money_1.readBalances)((await tx.get(walletRef)).data());
        if (funding.status === status) {
            return { ok: true, status, availablePaisa: before.availablePaisa, alreadyApplied: true };
        }
        if (funding.status !== "pending") {
            throw new https_1.HttpsError("failed-precondition", "This top-up was already decided.");
        }
        const now = firestore_1.FieldValue.serverTimestamp();
        const after = approve ? (0, money_1.credit)(before, amount) : before;
        tx.update(ref, {
            status, reviewerId: actor.uid, reviewedAt: now, ...(reason ? { reason } : {}),
        });
        if (approve) {
            tx.set(walletRef, {
                workerId, ...after, currency: "PKR",
                lastOp: "bank_topup", lastOpRef: id, updatedAt: now,
            }, { merge: true });
            tx.create(app_1.db.collection("walletTransactions").doc(`${id}_credit`), {
                workerId, type: "bank_topup", amountPaisa: amount, currency: "PKR",
                status: "completed", reference: `${funding.reference ?? ""}`,
                fundingRequestId: id, actorId: actor.uid, createdAt: now,
            });
        }
        tx.set(app_1.db.collection("auditLog").doc(approve ? `wallet_topup_${id}` : `wallet_topup_reject_${id}`), (0, audit_1.auditRecord)({
            action: approve ? "wallet_topup_approve" : "wallet_topup_reject",
            actor, workerId, amountPaisa: amount, reference: id, reason,
        }));
        tx.set(app_1.db.collection("notifications").doc(), (0, audit_1.notificationRecord)({
            userId: workerId, senderId: actor.uid, type: "wallet_update",
            title: approve ? "Wallet top-up approved" : "Wallet top-up rejected",
            body: reason ?? `Rs. ${Math.trunc(amount / 100)} credited to your wallet.`,
        }));
        return { ok: true, status, availablePaisa: after.availablePaisa, alreadyApplied: false };
    }, { maxAttempts: 10 });
});
