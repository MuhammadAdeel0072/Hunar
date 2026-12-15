# Known Limitations

Spark pilot scope; not production-ready.

- No trusted server on Spark: Safepay crediting, push sending, scheduled expiry, tamper-proof audit, server rate limits unavailable/fail-closed or lazy.
- CNIC/identity verification, private media uploads, chat media, live tracking deferred (private storage).
- Firestore rules cannot hide exact-location fields on readable documents; public/private split deferred.
- Admin login is e-mail/password + custom claims only (owner decision 2026-12-15); claims assignment/password reset remain owner-local.
- App Check enforcement OFF; web reCAPTCHA + iOS APNs not configured.
- Android release debug-signed; no release build/device verification yet. iOS no Podfile/APNs/macOS build.
- Latest Firestore rules not published; rules not emulator-tested.
- Dispute financial consequences/refunds/commission reversal: owner decision pending. Cancellation/no-show fees undecided.
- Payouts/withdrawals unavailable; wallet funding bank-transfer admin-verified or Safepay sandbox demo only.
- Golden tests show Windows/Linux rendering differences; one flaky chat golden.
- No CI, load test, or live E2E/UAT evidence yet.
