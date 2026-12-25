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

/// True only when `settings/fees.registrationFeeEnabled` is exactly true and
/// the amount is valid. A missing or invalid setting means no fee, and no
/// amount is assumed (FR-ADM-018). Same test as feeSettingOk() in the rules.
bool registrationFeeEnabled(Map<String, dynamic>? settings) {
  final paisa = registrationFeePaisa(settings);
  return settings?['registrationFeeEnabled'] == true &&
      paisa > 0 &&
      paisa <= 10000000;
}

/// Amount in paisa from settings/fees.registrationFee (PKR); 0 when it is
/// missing or not a number. Matches feeSettingPaisa() in the rules exactly:
/// int(registrationFee * 100).
int registrationFeePaisa(Map<String, dynamic>? settings) {
  final raw = settings?['registrationFee'];
  if (raw is! num || !raw.isFinite) return 0;
  final paisa = (raw * 100).toInt();
  return paisa < 0 ? 0 : paisa;
}

/// Why the amount typed in Fee settings cannot be saved, or null.
String? registrationFeeInputError(String text, {required bool enabled}) {
  final value = text.trim();
  if (value.isEmpty) {
    return enabled ? 'Enter the fee amount before you switch it on.' : null;
  }
  final fee = int.tryParse(value);
  if (fee == null || fee < 0 || fee > 100000) {
    return 'Enter a whole amount from 0 to 100000.';
  }
  if (enabled && fee == 0)
    return 'Enter an amount above 0, or switch the fee off.';
  return null;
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

/// Result of a top-up against a possibly negative balance. A negative
/// balance comes from commission, so clearing it never pays the
/// registration fee.
class TopUpResult {
  const TopUpResult({
    required this.availablePaisa,
    required this.feeCoveredPaisa,
  });

  /// Spendable remainder shown in the worker wallet.
  final int availablePaisa;

  /// Part of this deposit that covered the negative balance.
  final int feeCoveredPaisa;
}

TopUpResult applyTopUp(
    {required int availablePaisa, required int amountPaisa}) {
  final outstanding = availablePaisa < 0 ? -availablePaisa : 0;
  return TopUpResult(
    availablePaisa: availablePaisa + amountPaisa,
    feeCoveredPaisa: amountPaisa < outstanding ? amountPaisa : outstanding,
  );
}

/// True when another professional already sent this transfer reference. A
/// warning only: two banks can issue the same reference.
bool referenceUsedByAnother(
        Iterable<Map<String, dynamic>> requests, Object? workerId) =>
    requests.any((r) => r['workerId'] != workerId);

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
