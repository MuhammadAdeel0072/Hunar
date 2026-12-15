# Pilot Launch Checklist

Owner approval required before any launch step. Firebase Spark; Safepay Sandbox only.

## Blockers (must close)
- [ ] Publish latest `firestore.rules` manually in Firebase Console; verify no compile errors
- [ ] Assign SuperAdmin claims to the owner's account locally (Admin SDK script); verify Admin e-mail/password login
- [ ] Create Android release keystore (owner-held, outside repo), configure signing, build APK/AAB, device test
- [ ] Live Chrome + Android device UAT: customer, professional, admin journeys
- [ ] Decide pilot scope: wallet funding via bank-transfer only, or Safepay sandbox demo backend running
- [ ] If Safepay in pilot: local backend + tunnel, update sandbox webhook + subscribe payment events, end-to-end test
- [ ] App Check: register debug tokens; decide enforcement after testing
- [ ] iOS pilot only: macOS/Xcode, Podfile, APNs entitlement/key, signing/provisioning, build + device test

## Pilot operations (manual)
- [ ] Seed/verify service categories in admin
- [ ] Approve pilot professionals manually (no CNIC/identity claim)
- [ ] Monitor support tickets, disputes (12h window), bank-transfer queue daily
- [ ] Commission stays deducted during disputes until admin decision; no invented refunds
- [ ] Customers pay professionals directly; Hunar never holds service payments

## Rollback/recovery
- Revert to previous branch commit; republish previous rules version from Console history; disable pilot accounts via admin suspension; stop demo backend/tunnel. No production data migration exists in pilot scope.
