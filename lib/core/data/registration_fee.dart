/// Registration-fee ledger flow (owner decision 2026-12-15):
/// a worker is approved first; the registration fee is then charged
/// to the worker wallet ledger so the available balance goes
/// negative by the fee. The worker's first deposit/top-up covers
/// the negative amount and only the remainder shows as spendable
/// balance. Money is integer paisa.
library;

/// Deterministic ledger id: charging twice is impossible because
/// the approval transaction checks this document first.
String registrationFeeLedgerId(String workerId) => 'regfee_$workerId';

/// Fee in paisa from settings/fees.registrationFee (PKR, default
/// 500, matching the existing fee settings screen).
int registrationFeePaisa(Map<String, dynamic>? settings) {
  final raw = (settings?['registrationFee'] as num?) ?? 500;
  final pkr = raw.toInt();
  return (pkr < 0 ? 0 : pkr) * 100;
}

/// Charge only when the fee is required, not already verified and
/// the configured amount is positive.
bool shouldChargeRegistrationFee(Map<String, dynamic> worker,
    {required int feePaisa}) {
  if (feePaisa <= 0) return false;
  if (worker['feeRequired'] == false) return false;
  return '${worker['feeStatus'] ?? 'unpaid'}'.toLowerCase() != 'verified';
}

/// Available balance after charging the fee (may go negative).
int availableAfterRegistrationFee(
        {required int availablePaisa, required int feePaisa}) =>
    availablePaisa - feePaisa;

/// Result of a top-up against a possibly negative balance.
class TopUpResult {
  const TopUpResult({
    required this.availablePaisa,
    required this.feeCoveredPaisa,
    required this.feeFullyCovered,
  });

  /// Spendable remainder shown in the worker wallet.
  final int availablePaisa;

  /// Part of this deposit consumed by the outstanding fee.
  final int feeCoveredPaisa;

  /// True when this deposit cleared the whole outstanding fee.
  final bool feeFullyCovered;
}

TopUpResult applyTopUp(
    {required int availablePaisa, required int amountPaisa}) {
  final outstanding = availablePaisa < 0 ? -availablePaisa : 0;
  final covered = amountPaisa < outstanding ? amountPaisa : outstanding;
  final next = availablePaisa + amountPaisa;
  return TopUpResult(
    availablePaisa: next,
    feeCoveredPaisa: covered,
    feeFullyCovered: outstanding > 0 && next >= 0,
  );
}

/// Outstanding registration fee still owed, from the balance.
int outstandingFeePaisa(int availablePaisa) =>
    availablePaisa < 0 ? -availablePaisa : 0;
