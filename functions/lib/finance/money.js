"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.commissionPaisa = commissionPaisa;
exports.release = release;
exports.deduct = deduct;
exports.credit = credit;
exports.readBalances = readBalances;
const https_1 = require("firebase-functions/v2/https");
/** Commission rounded half up, as in wallet_logic.dart and firestore.rules. */
function commissionPaisa(agreedPricePkr, bps) {
    if (agreedPricePkr <= 0 || bps <= 0)
        return 0;
    return Math.floor((agreedPricePkr * bps + 50) / 100);
}
function checkAmount(amount) {
    if (!Number.isSafeInteger(amount) || amount < 0) {
        throw new https_1.HttpsError("failed-precondition", "The stored amount is not valid.");
    }
}
function checkReserve(w, amount) {
    checkAmount(amount);
    if (w.reservedPaisa < amount) {
        throw new https_1.HttpsError("failed-precondition", "The reserved commission is smaller than this booking's commission.");
    }
}
function release(w, amount) {
    checkReserve(w, amount);
    return { availablePaisa: w.availablePaisa + amount, reservedPaisa: w.reservedPaisa - amount };
}
function deduct(w, amount) {
    checkReserve(w, amount);
    return { availablePaisa: w.availablePaisa, reservedPaisa: w.reservedPaisa - amount };
}
function credit(w, amount) {
    checkAmount(amount);
    if (amount === 0)
        throw new https_1.HttpsError("failed-precondition", "The stored amount is not valid.");
    return { availablePaisa: w.availablePaisa + amount, reservedPaisa: w.reservedPaisa };
}
/**
 * Stored balances. A missing wallet is zero; an old decimal value is
 * truncated as the app and the rules do. Anything else is refused.
 */
function readBalances(data) {
    const read = (field) => {
        const v = data?.[field] ?? 0;
        if (typeof v !== "number" || !Number.isFinite(v)) {
            throw new https_1.HttpsError("failed-precondition", "The wallet record is not valid.");
        }
        return Math.trunc(v);
    };
    return { availablePaisa: read("availablePaisa"), reservedPaisa: read("reservedPaisa") };
}
