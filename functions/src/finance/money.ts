import { HttpsError } from "firebase-functions/v2/https";

/** Money is whole paisa. */
export interface Balances {
  availablePaisa: number;
  reservedPaisa: number;
}

/** Commission rounded half up, as in wallet_logic.dart and firestore.rules. */
export function commissionPaisa(agreedPricePkr: number, bps: number): number {
  if (agreedPricePkr <= 0 || bps <= 0) return 0;
  return Math.floor((agreedPricePkr * bps + 50) / 100);
}

function checkAmount(amount: number) {
  if (!Number.isSafeInteger(amount) || amount < 0) {
    throw new HttpsError("failed-precondition", "The stored amount is not valid.");
  }
}
function checkReserve(w: Balances, amount: number) {
  checkAmount(amount);
  if (w.reservedPaisa < amount) {
    throw new HttpsError("failed-precondition", "The reserved commission is smaller than this booking's commission.");
  }
}

export function release(w: Balances, amount: number): Balances {
  checkReserve(w, amount);
  return { availablePaisa: w.availablePaisa + amount, reservedPaisa: w.reservedPaisa - amount };
}
export function deduct(w: Balances, amount: number): Balances {
  checkReserve(w, amount);
  return { availablePaisa: w.availablePaisa, reservedPaisa: w.reservedPaisa - amount };
}
export function credit(w: Balances, amount: number): Balances {
  checkAmount(amount);
  if (amount === 0) throw new HttpsError("failed-precondition", "The stored amount is not valid.");
  return { availablePaisa: w.availablePaisa + amount, reservedPaisa: w.reservedPaisa };
}

/**
 * Stored balances. A missing wallet is zero; an old decimal value is
 * truncated as the app and the rules do. Anything else is refused.
 */
export function readBalances(data: Record<string, unknown> | undefined): Balances {
  const read = (field: string) => {
    const v = data?.[field] ?? 0;
    if (typeof v !== "number" || !Number.isFinite(v)) {
      throw new HttpsError("failed-precondition", "The wallet record is not valid.");
    }
    return Math.trunc(v);
  };
  return { availablePaisa: read("availablePaisa"), reservedPaisa: read("reservedPaisa") };
}
