/// Registration-fee flow (owner decision 2026-12-17): the one-time
/// fee stays Unpaid until the worker taps Pay through wallet; then
/// exactly the fee is deducted from the wallet balance and status
/// becomes Paid, with no Admin approval for the fee itself. Admin
/// approval of the worker alone gates Available for work. Legacy
/// workers charged negative at approval are never charged twice:
/// once top-ups bring the balance back to >= 0 they only mark Paid.
/// Money is integer paisa.
library;

/// Deterministic ledger id: charging twice is impossible because
/// the approval transaction checks this document first.
String registrationFeeLedgerId(String workerId) => 'regfee_$workerId';

/// Fee in paisa from settings/fees.registrationFee (PKR, default
/// 500, matching the existing fee settings screen).
int registrationFeePaisa(Map<String, dynamic>? settings) {
  // Tolerate a legacy float/string setting instead of throwing a
  // cast error that surfaces as a bare payment failure.
  final raw = settings?['registrationFee'];
  final num value = raw is num
      ? raw
      : raw is String
          ? (num.tryParse(raw.trim()) ?? 500)
          : 500;
  // Match rules feeSettingPaisa() exactly: int(registrationFee * 100).
  // Truncating PKR first made a fractional setting (500.50) charge
  // a different amount than rules bound, denying the payment.
  final paisa = (value * 100).toInt();
  return paisa < 0 ? 0 : paisa;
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

/// Whether Pay through wallet can run now.
bool canPayRegistrationFee(Map<String, dynamic> worker,
    {required int feePaisa,
    required int availablePaisa,
    required bool alreadyCharged}) {
  if (!shouldChargeRegistrationFee(worker, feePaisa: feePaisa)) return false;
  return alreadyCharged ? availablePaisa >= 0 : availablePaisa >= feePaisa;
}

/// Balance after a manual fee payment (2000 -> 1500 for Rs.500).
/// Legacy already-charged workers deduct nothing again.
int availableAfterManualRegistrationFee(
        {required int availablePaisa,
        required int feePaisa,
        required bool alreadyCharged}) =>
    alreadyCharged ? availablePaisa : availablePaisa - feePaisa;
