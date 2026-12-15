/// Phase 7 wallet/commission pure logic. Money is integer paisa.
const defaultCommissionBps = 500; // 5%
int commissionBps(Object? raw) {
  final v = raw is num ? raw.toInt() : defaultCommissionBps;
  return v < 0 ? 0 : (v > 5000 ? 5000 : v);
}

/// Half-up rounding: agreedPrice PKR -> commission paisa.
int commissionPaisa({required int agreedPricePkr, required int bps}) {
  if (agreedPricePkr <= 0 || bps <= 0) return 0;
  final numerator = agreedPricePkr * 100 * bps;
  return (numerator + 5000) ~/ 10000;
}

/// Commission credit: a worker may go negative down to -Rs. 250.
/// Beyond that, offers/acceptance are blocked until a top-up
/// covers the negative amount (remainder stays in the wallet).
const walletCreditLimitPaisa = 25000; // Rs. 250

/// Reason offers are blocked at this balance, or null if allowed.
String? offerBlockedReason(int availablePaisa) =>
    availablePaisa <= -walletCreditLimitPaisa
        ? 'Offer not sent: your wallet is Rs. ${(-availablePaisa) ~/ 100} '
            'negative (limit -Rs. 250). Top up your wallet first — '
            'the deposit covers the negative amount first.'
        : null;

class WalletBalances {
  const WalletBalances(this.availablePaisa, this.reservedPaisa);
  final int availablePaisa;
  final int reservedPaisa;
  int get totalPaisa => availablePaisa + reservedPaisa;
  factory WalletBalances.from(Map<String, dynamic>? m) => WalletBalances(
      ((m?['availablePaisa'] as num?) ?? 0).toInt(),
      ((m?['reservedPaisa'] as num?) ?? 0).toInt());
  bool canReserve(int amount) =>
      amount >= 0 && availablePaisa - amount >= -walletCreditLimitPaisa;
  WalletBalances reserve(int amount) {
    if (!canReserve(amount)) throw StateError('wallet-credit-limit');
    return WalletBalances(availablePaisa - amount, reservedPaisa + amount);
  }

  WalletBalances deduct(int amount) {
    if (amount < 0 || reservedPaisa < amount) {
      throw StateError('insufficient-reserved');
    }
    return WalletBalances(availablePaisa, reservedPaisa - amount);
  }

  WalletBalances release(int amount) {
    if (amount < 0 || reservedPaisa < amount) {
      throw StateError('insufficient-reserved');
    }
    return WalletBalances(availablePaisa + amount, reservedPaisa - amount);
  }

  WalletBalances credit(int amount) {
    if (amount <= 0) throw StateError('invalid-amount');
    return WalletBalances(availablePaisa + amount, reservedPaisa);
  }
}

String fundingDocId(String uid, String reference) =>
    '${uid}_${reference.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}';
String ledgerDocId(String bookingId, String type) => '${bookingId}_$type';

/// Safepay can never credit on Spark: no trusted webhook verifier.
bool safepayCanCredit({required bool serverVerified}) => false;
const safepayBlockedReason =
    'Card top-up pending trusted server verification (unavailable on Firebase Spark). No balance has been credited.';
