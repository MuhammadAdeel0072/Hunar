# Known Limitations

Spark pilot scope; not production-ready.

- No trusted server on Spark: Safepay crediting, push sending, scheduled expiry, tamper-proof audit, server rate limits unavailable/fail-closed or lazy.
- Identity is checked in person; the app stores only the result, never CNIC images or numbers (OD-29). Private media uploads and live tracking deferred (private storage). Chat media/profile/portfolio are capped base64 inside Firestore (650 KB raw, 900k-char rules cap); delete-for-everyone clears the media fields, but there is no server-side retention/erasure job, and deleted-for-me copies remain in the document for the other participant.
- Exact request addresses and base points are private documents. Records from older versions stay as they were until `scripts/r1/migrate.mjs` is applied.
- Admin login needs an authenticator code (SRS 2.0, FR-ADM-001). This replaces the password-only decision of 2026-12-15; the owner can exempt an account with the `adminPasswordOnly` claim until OD-27 is decided. TOTP must be turned on in the Firebase project. Claims are given only with `scripts/r1/admin_roles.mjs`.
- App Check enforcement OFF; web reCAPTCHA + iOS APNs not configured.
- Android release debug-signed until the owner provides an upload keystore (CI fails closed when signing secrets are configured but incomplete); no Play Store build. iOS: usage strings present, but no Podfile/APNs/macOS build verification.
- Latest Firestore rules not published by the owner yet; several Stage 2-4 client paths (rating aggregate, reviewed-flag binding, deterministic chat ids) require the new rules to be published together with the new build. Rules emulator tests exist as a scaffold in `rules-tests/` but have not been run (no Java/firebase-tools in the VM).
- Presence heartbeat is every 3 minutes (stale after 7) to cut Spark writes; a crashed app can look online for up to ~7 minutes.
- Bounded lists: chat inbox/badge/presence and worker jobs cap at 200, my-requests at newest 100, admin queues at 100; capped lists show a footer note where the UI lists items. Admin dashboard refreshes every 2 minutes (no whole-collection listeners); category breakdowns are a labelled 500-request sample, totals are exact aggregates.
- Dispute financial consequences/refunds/commission reversal: owner decision pending. Cancellation/no-show fees undecided.
- Payouts/withdrawals unavailable; wallet funding bank-transfer admin-verified or Safepay sandbox demo only.
- Golden tests show Windows/Linux rendering differences; CI gate (analyze + test, pinned Flutter 3.50.1) will block Pages/APK deploys until goldens are regenerated on the pinned SDK and reviewed.
- No load test or live E2E/UAT evidence yet. Legacy directories (`admin/`, `backend/`, `flutter_app/`, `otp-backend/`, `web-app/`) remain in-tree, report-only, pending owner deletion approval; the old hardcoded legacy dev DB password is in git history and must be treated as compromised/rotated locally.
