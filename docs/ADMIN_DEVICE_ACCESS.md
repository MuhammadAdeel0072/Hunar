# Mobile admin device access

The admin dashboard is part of the Android app. The welcome screen does not show
an admin option; the regular login checks Firebase custom claims and sends only
authorised admin accounts to the dashboard.

## First-time setup

1. Assign the `superAdmin` custom claim to the trusted account using the Firebase
   Admin SDK. Do not add admin claims from the mobile app or a user profile.
2. Upgrade the Firebase project to the Blaze (pay-as-you-go) plan; deploying
   Cloud Functions requires it and may incur charges.
3. Deploy the Firebase Functions and Firestore rules from this project:

   ```powershell
   firebase deploy --only functions,firestore:rules
   ```

4. Sign into that account on the intended Android phone. Its first authorised
   admin session enrolls that phone automatically.

## Moving to a replacement phone

1. On the currently enrolled phone, open **Dashboard → Move admin to a new
   phone → Generate transfer code**.
2. On the replacement phone, install the app and sign in to the same admin
   account. Choose **Transfer access to this device**, then enter the code.
3. The code expires after 10 minutes, allows up to five incorrect attempts, and
   can be used once. After a successful transfer, the old phone loses admin
   access.

Keep the transfer code private. If the enrolled phone is lost, a trusted
Firebase operator must remove that account's `adminDevices/{uid}` document
using the Admin SDK before the replacement phone signs in. Deleting the binding
allows the next authorised phone to enroll, so only do this after verifying the
account owner.

## Device-binding limitation

The current binding compares Android's app-scoped `ANDROID_ID` supplied by the
app with the server-side enrollment. It blocks ordinary sign-ins from a second
phone, but it is not a cryptographic identity: a modified or rooted client may
be able to spoof it. Do not treat this as protection against a determined
attacker. For stronger assurance, add server-verified Play Integrity/App Check
and a hardware-backed Android Keystore key before production use.
