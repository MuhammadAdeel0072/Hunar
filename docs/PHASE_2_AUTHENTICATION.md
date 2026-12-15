# Phase 2 — Authentication & Email Verification

Status: implemented locally on `fix/hunar-lib-test-stabilization`
(starting commit `4ee8647`), uncommitted pending owner review.
Firebase project `hunar-near-me-2026`, Spark only. No Blaze, no
deployed Cloud Functions, no paid infrastructure.

## Email-only verification

Email verification link (Firebase Authentication Email/Password) is
the only verification channel for Customer and Professional accounts:

- Sign-up, login, and forgot-password screens no longer offer
  phone/SMS method choices. Mobile number is an optional contact
  field only; it is never a verification or login credential.
- `/otp` and `/add-mobile` routes are removed; no UI route reaches
  phone OTP. Legacy phone/OTP code remains in the tree unreachable
  (deprecated) pending a later cleanup phase — it is not wired to
  any screen.
- Verify-email screen primary action is the Firebase verification
  link (send/resend + "I have verified"). The legacy e-mail OTP-code
  actions are removed from the UI; that backend path is deprecated.
- Router: signed-out users hitting protected routes go to `/login`;
  signed-in but email-unverified users are redirected to
  `/verify-email` for every protected route except `/verify-email`
  and `/complete-profile`.
- Firestore rules: `contactVerified()` is now `emailVerified()`
  only — a phone token alone never satisfies verification. Optional
  contact `mobile` on the user document no longer requires a phone
  token (string, max 20 chars). Admin custom-claims checks,
  ownership checks, field whitelists, and deny-by-default catch-all
  (including deferred wallet/dispute collections) are unchanged.

Owner action: paste the updated `firestore.rules` into Firebase
Console and publish (rules deployment is owner-manual per Phase 1
decision). Until published, the previously published rules remain
in force.

## Administrator provisioning on Spark (no Cloud Functions)

Admin authority lives only in Firebase custom claims
(`adminRole`, `adminModules`), which clients cannot set. On Spark,
claims are provisioned by the owner running the Firebase Admin SDK
locally — free, no Blaze, no deployed Functions:

1. Firebase Console → Project settings → Service accounts →
   Generate new private key. Store the JSON key **outside** this
   repository (never commit it; it is a full-access credential).
2. Create the admin user first in Firebase Console →
   Authentication → Add user (admin email + strong password), and
   mark the email verified there if needed.
3. On the owner's machine, with Node.js installed:

   ```bash
   npm install firebase-admin
   GOOGLE_APPLICATION_CREDENTIALS=/path/outside/repo/service-account.json \
   ADMIN_UID=<uid-from-authentication-tab> \
   node set-admin-claims.js
   ```

   `set-admin-claims.js` (owner-local template, not committed with
   any credential):

   ```js
   const admin = require('firebase-admin');
   admin.initializeApp({ credential: admin.credential.applicationDefault() });
   (async () => {
     const uid = process.env.ADMIN_UID;
     if (!uid) throw new Error('Set ADMIN_UID');
     await admin.auth().setCustomUserClaims(uid, {
       adminRole: 'superAdmin',
       adminModules: ['users', 'workers', 'requests', 'categories',
         'locations', 'support', 'moderation', 'reports', 'settings',
         'payments', 'announcements', 'analytics'],
     });
     console.log('Admin claims set for', uid);
   })();
   ```

4. Admin signs out/in (or token refreshes) so the new claims appear
   in the ID token. Firestore rules enforce claims independently of
   UI visibility; no client can self-assign admin.

## Admin authentication — owner decision 2026-12-15

The owner removed authenticator-app verification completely. Admin
login is Firebase e-mail/password plus custom claims
(`adminRole`/`adminModules`) only:

- No 6-digit code screen, enrollment, recovery/reset, or
  `adminTotpStatus`/`adminTotpVerify` callable dependency.
- Login works on Firebase Spark without deployed Cloud Functions.
- Ordinary accounts without an `adminRole` claim are denied;
  module access still follows `adminModules`, and Firestore rules
  enforce claims independently of the UI.
- Session lock/background lock remains; unlocking and sensitive
  actions reauthenticate with the Admin password.
- Admin Settings includes Change Password: current password
  reauthentication, strong new password (at least 10 characters
  with letters and numbers), confirmation, then Firebase Auth
  `updatePassword`. Passwords are never stored in Firestore or
  logged.
- Claims assignment for the owner's account remains an owner-local
  Admin SDK step (see provisioning above); the app cannot
  self-assign claims.

## Verification

Focused tests in `test/phase2_auth_test.dart` and
`test/admin_v512_test.dart` cover router redirects, e-mail-only UI,
password+claims Admin login, unauthorized denial, logout/session
lock, and Admin password change. Flutter toolchain was not available in the VM
session, so `flutter analyze`/`flutter test` were not run there;
owner Windows run pending. No APK/iOS builds performed (deferred
to after all phases). Golden files not regenerated.
