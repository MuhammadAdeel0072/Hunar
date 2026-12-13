# Hunar Near Me v5.1 — Traceability and Honest Limits

Product: Hunar Near Me, a mobile marketplace to find, compare, negotiate, book
and track local skilled workers anywhere in Pakistan.
Specification: Software Requirements Specification v5.1 (Final), CR-02 applied,
dated 7 December 2026. Supersedes SRS v5.0.
Course context: MAD, BSSE 5-2, Faculty of Computing, Riphah International
University, Islamabad. Team: M. Yasir (SAP 63281) and Shoaib Pervaiz
(SAP 66384). Supervisor: Mr. M. Usman.

This document maps SRS v5.1 requirements to the v5.1 implementation **as it
exists in the project repository**, and states honest limits. The v5.1 build is
based on the existing repository: the Flutter app at the repo root (Riverpod,
go_router, Firebase Auth/Firestore/Storage/Messaging/Functions, package
`pk.hunarnearme.hunar_near_me`), with 176 generated screens plus Firebase-wired
feature screens for the core journeys. Build/test evidence is marked with
measured results from actual runs on 12 Dec 2026; **no deployment or SMS results are
claimed here, and no SMS has been sent or anything deployed by this document.**

## 1. Deliverables (SRS v5.1) and where they live in the repo

| SRS v5.1 deliverable | Repository location | State |
|---|---|---|
| Android mobile application (Flutter): customer + worker + role-gated Admin mode in the same app | Repo root (`lib/`, `android/`) | 176 generated screens present (UI-only, hidden dev gallery); Core journeys wired to Firebase across 36 wired route entries (welcome, dual email/mobile registration + OTP/verify-email, login, forgot-password, location, home/search/categories, worker profile, request/offers/booking/chat/review, worker dashboard/profile/fee/requests/jobs, notifications, profile, Admin mode dashboard/approvals/payments/categories/settings/support). The 176 generated SCR screens remain UI-only design screens, reachable only via the hidden dev gallery routes (/gallery, /screen/:id); they are not claimed as working screens. |
| Backend REST/realtime API | Firebase platform: Cloud Firestore + Cloud Functions (`functions/`, TypeScript) + `firestore.rules` | Admin callables, fee/approval gates, request notification trigger and audit log implemented; deployed only when the project owner runs the deploy (section 7) |
| Separate web admin panel | — | **Removed from scope by CR-02.** The `admin/` folder in the repo is the legacy Next.js panel and is not part of v5.1 |

Legacy folders kept in the repo for reference only, **not** v5.1 deliverables:
`backend/` (NestJS API), `admin/` (Next.js web admin), `flutter_app/` (older
duplicate Flutter app). Nothing should be built, deployed or demoed from them
for v5.1, and older documents in `docs/` describing that stack are marked
legacy.

## 2. Change Request CR-02 — what changed from v5.0

SRS v5.0 delivered administration as a separate web application. CR-02 (owner
decision, SRS section 0.1) moves it into the Flutter app:

| Area | v5.0 | v5.1 (CR-02) |
|---|---|---|
| Admin surface | Separate web admin panel (Next.js/React) | Admin mode inside the Flutter app; web admin application removed from scope |
| Admin modules | FR-ADM-01 to FR-ADM-22 in web panel | Same modules delivered in Admin mode |
| Control model | Web panel roles | SuperAdmin (project owner, one account) holds full control; Operations, Payments Reviewer and Support Agent see only modules the SuperAdmin grants them |
| Admin login | Separate web login (old FR-AUTH-11) | Mobile number + password + TOTP code from an authenticator app (FR-ADM-M2); FR-AUTH-11 rewritten accordingly |
| Admin screens | Web admin screens | SCR-122 to SCR-160 are Admin mode screens in the mobile app (39 screens) |
| Total screens | 176 | 176 (unchanged): customer/worker/shared SCR-001–SCR-121 and SCR-161–SCR-176 (137) + Admin mode SCR-122–SCR-160 (39) |
| Removed | — | Web admin stack, desktop browser compatibility (Chrome/Edge/Firefox/Safari), WCAG admin web rules, separate web push for admin |
| Admin alerts | Web push | FCM push ("Admin alerts" channel) + in-app realtime events |
| Security hardening | Web session model | Server-side permission checks on every admin call, step-up confirmation for sensitive actions, 30-minute inactivity lock, FLAG_SECURE on admin screens, recommended private Admin build (decision D-19) |

Security note from SRS section 6.21: because Admin mode ships inside the same
APK as the customer app, anyone can decompile the APK and read the admin
screens. Therefore all admin data and actions are protected on the server
(custom claims, per-call module checks, Firestore rules, audit log); the app is
only a presentation layer, and no secret or admin-power API key is hard-coded
in the app.

## 3. Admin mode traceability (CR-02) — repo mapping

Admin power lives in Firebase **custom claims** (`adminRole`, `adminModules`)
set only by the `setAdminRole` Cloud Function (SuperAdmin only). Firestore rules
and every admin callable check those claims server-side.

| Requirement | SRS statement (summary) | Repo implementation mapping | State |
|---|---|---|---|
| FR-ADM-M1 | Admin mode role-gated in the app; normal users do not see it | Admin routes/screens gated on the `adminRole` claim; rules and functions refuse non-admins regardless of UI | Implemented in code; device confirmation pending |
| FR-ADM-M2 | Admin sign-in: mobile + password + 6-digit TOTP (QR setup, backup codes) | Mobile + password via Firebase Auth; step-up confirmation in app before sensitive calls. **Server-verified TOTP is not yet implemented** — recorded as a gap, not claimed | Partial — TOTP gap open |
| FR-ADM-M3 | Every admin screen/API call checked on server against role and permissions | `requireModule()` in `functions/src/index.ts` on every admin callable; module checks in `firestore.rules`; refused calls audit-logged | Implemented in code |
| FR-ADM-M4 | SuperAdmin creates admins, assigns role/modules, can remove/suspend; no self-escalation | `setAdminRole` callable: SuperAdmin only, role/module allowlists, removal supported, SuperAdmin cannot demote/remove themselves; clients cannot write claims | Implemented in code |
| FR-ADM-M5 | Only SuperAdmin: admin accounts/roles, settings, provider keys, fee/merchant settings, audit log; SuperAdmin cannot be deleted | `setAdminRole` SuperAdmin-only; `auditLog` readable by SuperAdmin only, client writes denied. Fee/merchant settings screens are UI-only until wired — [coordinator to confirm] | Partial |
| FR-ADM-M6 / FR-SENS-02 | Sensitive actions require step-up (TOTP or password re-entry) | App asks for step-up confirmation before approve/verify calls; server does not yet verify a step-up token — recorded as a gap | Partial — server step-up gap open |
| FR-ADM-M7 / FR-AUTH-11 | Admin session ends after 30 minutes inactivity; background lock | [coordinator to confirm from app inventory] | To confirm |
| FR-ADM-M8 / MOB-36 | FLAG_SECURE on Admin mode screens | Android snippet present in repo (`android_snippets/`); [coordinator to confirm applied in the shipped build] | To confirm |
| FR-ADM-M9 / FR-ADM-18 | Immutable audit log of admin actions | `auditLog` collection written only by Cloud Functions (approve/reject/verify/setRole and refused calls); client write = denied, read = SuperAdmin only | Implemented in code |
| FR-ADM-M10 | Reports (CSV/Excel/PDF) via share sheet | UI-only until wired — [coordinator to confirm] | UI-only |
| FR-ADM-M11 | Admin pushes on "Admin alerts" channel | FCM sending exists in Cloud Functions for request alerts; admin channel [coordinator to confirm] | Partial |
| FR-ADM-M12 | Admin mode on phones/tablets, dense tables as cards | Admin screens present in the 176-screen catalogue | UI present; wiring per inventory placeholder |

Admin roles (SRS section 6.20): SuperAdmin (owner, one account, everything);
Operations (granted modules, usually approvals/categories/locations/bookings);
Payments Reviewer (fee payment queue, evidence viewer, reconciliation export);
Support Agent (tickets, reports, chat disputes, review moderation).
Customer/Worker accounts get no Admin entry and the server refuses their admin
calls.

Worker approval and fee gates (FR-ADM-02, FR-FEE-04–06) are enforced
server-side: `approveWorker` refuses unless the worker is awaiting review and
the fee is verified (or an admin has explicitly set `feeRequired=false` for a
zero-fee case, FR-FEE-02); `verifyPayment`/`rejectPayment` act only on pending
payments and record reviewer and reason; Firestore rules stop a worker from
setting their own `status`, `feeStatus`, `feeRequired`, rating or verified
badge.

## 4. OTP traceability (FR-AUTH-03) — Firebase Phone Auth

SRS FR-AUTH-03 (M): "The mobile number is verified by a 6-digit OTP. The OTP
expires in 5 minutes, allows 5 attempts per hour, and has a 60-second resend
delay." Related: FR-AUTH-04 (login mobile + password; forgot password via OTP),
FR-AUTH-14 (one active account per mobile number and role), FR-AUTH-16 (OTP
field masked), SCR-011 (OTP verification screen).

Owner decision (12 December 2026): OTP is delivered by **Firebase Phone Auth**
as the primary route. Whatever mobile number a user enters, the code is sent by
real SMS to that number. There is no selective/pre-fed number list and no demo
or shown OTP in the production flow. Firebase test phone numbers exist in the
console for development only and are explicitly **not** the production method.

| Requirement element | Repo implementation |
|---|---|
| 6-digit code to any entered number | App calls Firebase `verifyPhoneNumber` with the entered number in `+92` format; Google generates, sends and verifies the code. No number allowlist exists in the app |
| Password login after verification (FR-AUTH-04) | After OTP verification a password is linked to the same Firebase account, so later logins use mobile + password |
| Expiry / attempts / resend delay | Enforced by Firebase Phone Auth (code validity window, attempt limits, abuse throttling) plus the app's 60-second resend delay. Exact SRS figures (5 minutes / 5 attempts per hour) are provider-controlled under this route — recorded as a deviation of mechanism, not of user-visible behaviour |
| Phone-verified identity downstream | Firestore rules require a `phone_number` claim in the auth token before a client can create a profile, worker record, request, offer or fee payment, and the profile's mobile must equal the verified number. A bare e-mail/password account therefore cannot write marketplace data without proving a number |
| Fail-closed | If the Firebase project is not configured (Phone provider off, no Blaze billing, fingerprints missing), OTP sending fails with an error. The app never falls back to showing or accepting a demo code |
| Cost / billing | Blaze plan required. Pakistan SMS rate $0.20 per SMS sent, first 10 SMS per day not billed (official Identity Platform pricing checked 12 Dec 2026). 1,000 OTP ≈ $200 before the daily free allowance. Daily cap 3,000 SMS without Identity Platform upgrade |
| Setup burden on owner | Real SMS goes live only after the owner, in their own Firebase project: confirms/replaces `android/app/google-services.json`, enables Phone (and Email/Password), upgrades to Blaze with a budget alert, registers SHA-1 + SHA-256 signing fingerprints, and deploys rules/functions. Step-by-step Roman Urdu guide: `HunarNearMe-v5.1-OTP-Setup-RomanUrdu.md` |

Documented alternative only (not implemented in this build): Pakistan local SMS
gateways are cheaper per SMS (research notes: VeevoTech Rs. 2–3.5/SMS with free
testing credits and optional masking Rs. 3,000 setup + Rs. 2,000/year; SendPK
Short Code OTP Rs. 4.80/SMS, minimum Rs. 10,000 package + NTN/authorization,
template approval required by its current API docs). Switching to a gateway
would mean building a server-side OTP flow; it is recorded here as an option,
not as current behaviour.


### User change request — dual verification (12 Dec 2026)

SRS v5.1 registration is mobile + OTP + password (FR-AUTH-01..04). On
12 Dec 2026 the owner directed that **email verification is an equal
first-class path**: register/login/verify by email (verification-link mail)
OR by mobile number (SMS OTP), user's choice, both linkable on one account
in Profile/Settings. Implemented in v5.1: choice at registration, email
path creates the Firestore profile only after `emailVerified`, mobile path
unchanged (any number, auto SMS), both login options, forgot-password via
email link or SMS code, profile `authMethods` + `emailVerified` +
`phoneVerified` flags, worker submit-for-review requires at least one
verified contact (email OR phone) with the FR-FEE-06 fee gate unchanged.
Firestore rules accept either verified contact (`contactVerified()`).
Known Firebase limit: one password provider per account, so after a
mobile account verifies a real e-mail, password login uses that e-mail
(mobile stays a verified OTP contact). Real mail/SMS delivery depends on
the owner's Firebase project: Email/Password + Phone providers enabled,
Blaze billing + SHA fingerprints for SMS, mail templates for e-mail.

## 5. Screen wiring state

All 176 SRS screens exist in the app. Core journeys are wired to Firebase
(phone-OTP registration/login, location, home/search of approved workers,
service request creation, Admin mode dashboard/approvals/payment review).
The remaining screens are UI-only until wired journey by journey.

Wired: 36 route entries covering the core journeys listed above. UI-only: the 176 generated SCR design screens (hidden dev gallery only). Full route-by-route inventory was kept with the build notes.

A UI-only screen must never be demoed as a working feature.

## 6. Honest limits

| Area | Limit |
|---|---|
| Real SMS OTP | Needs the owner's Firebase console work: Phone provider enabled, Blaze billing with a card, SHA-1/SHA-256 fingerprints registered for the signing key in use, and `google-services.json` from the owner's own project. Code alone cannot send SMS, and free unlimited OTP to any number does not exist. Until that is done, OTP sending fails closed — no demo code is shown |
| Firebase test numbers | Development-only selective numbers with fixed codes. Not a production method and must not be presented as real OTP |
| Admin TOTP / step-up | Server-verified TOTP (FR-ADM-M2) and server-verified step-up tokens (FR-ADM-M6) are not yet implemented; current protection is custom claims + per-call module checks + audit log + in-app step-up prompt. Recorded as open gaps |
| Push notifications (FCM) | Sending code exists in Cloud Functions, but delivery needs the owner's Firebase project configured, FCM tokens registered by the app, and a real device to verify with the app closed |
| Voice/video calls | Call media needs a TURN server and two real devices; Firebase does not provide call media. Signalling/UI presence does not prove media works on restrictive networks |
| Maps / geocoding | Production map tiles and geocoding need a billed, restricted Maps API key owned by the project owner; development configuration is not the production setup |
| Payments | Registration fee is manual: EasyPaisa/JazzCash transfer outside the app, admin verifies against the merchant statement (screenshot alone is not proof, FR-FEE-05). No live gateway, held payments or refunds in this release; nothing simulated may be presented as a live payment |
| Nearby search | Firestore has no spatial index; approved workers of a category are distance-filtered in code. Fine at launch scale; geohash indexing is the scaling step |
| Worker document privacy | Firestore rules cannot hide individual fields: anything stored on an approved worker document is publicly readable. Exact phone/CNIC/payment evidence must stay off that document (private subcollection / restricted Storage). Storage rules are not yet in the repo and must be added before uploads go live (FR-FEE-07) |
| Legacy folders | `backend/`, `admin/`, `flutter_app/` are out of scope for v5.1 (CR-02). Their presence in the repo does not make their features part of this deliverable |
| Secrets in repo | Filename scan (12 Dec 2026): no real `.env`, service-account JSON or keystore found; only `admin/.env.example` and `backend/.env.example` templates (legacy folders) and `android/app/google-services.json` (project identifier, not a secret). Templates should still be excluded from any source package unless confirmed placeholder-only |
| Physical device proof | Local builds/tests are not proof on a physical Samsung phone. OTP SMS delivery, push, Admin mode and the full approval loop each need real-device confirmation with the owner's Firebase configuration |

## 7. Deployment and remaining user steps

Deploying requires the project owner's own Firebase login — nobody else can do
it for them:

```bash
firebase login
firebase use <your-project-id>
firebase deploy --only firestore:rules
cd functions && npm install && npm run build && cd ..
firebase deploy --only functions
```

Owner checklist:

- [ ] Confirm `android/app/google-services.json` belongs to your Firebase
      project; if not, download yours from Project settings → Your apps and
      replace it, then rebuild the APK.
- [ ] Firebase Console → Authentication → Sign-in method: enable **Phone** and
      **Email/Password**.
- [ ] Upgrade the project to **Blaze** billing and set a budget alert.
- [ ] Register **SHA-1 and SHA-256** fingerprints (Project settings → Your
      apps → Android app `pk.hunarnearme.hunar_near_me` → Add fingerprint) for
      the key signing the APK; repeat for your release key when you sign with
      it, and re-download `google-services.json` afterwards.
      SHA-1 4A:3F:85:9A:18:C4:88:26:F9:13:87:C4:CE:E0:DA:20:17:06:2E:5A / SHA-256 FC:FB:BF:45:92:29:31:5A:5B:04:DF:98:B3:7F:CA:1E:8F:FB:6B:A8:2D:FB:1D:61:0E:A4:A0:3A:D8:F4:72:42 (debug signing key of the delivered APK)
- [ ] Create Cloud Firestore (production mode) if not already created.
- [ ] Deploy rules and functions with the commands above.
- [ ] Register your own account in the app, set its SuperAdmin custom claim
      once from a trusted machine (README section "First admin"), sign back in.
- [ ] Test OTP on your own number, then on a second family member's number
      that was never pre-fed anywhere — both must receive a real SMS.
- [ ] Confirm on your physical phone: registration, worker approval loop
      (fee submit → admin verify → approve → worker searchable), request
      creation, Admin mode access for SuperAdmin and refusal for a normal user.
- [ ] Before any public launch: server-verified admin TOTP/step-up, Storage
      rules for uploads/payment evidence, production Maps key, TURN server for
      calls, and removal of any Firebase test phone numbers.
- [ ] Never commit `.env` files, service-account keys or keystores; rotate any
      secret that was ever shared.

## 8. Verification evidence

Measured 12 Dec 2026 on the build machine (not a physical phone):

- Flutter analyze: 0 errors, 0 warnings (5,638 info lints, almost all
  prefer-const in the generated UI-only screens).
- Flutter test: 48/48 pass, including fake-gateway tests proving any entered
  PK number (03/+92/92 formats) is normalized to +92 E.164 and passed to
  Firebase verifyPhoneNumber, dual email/mobile registration + login +
  linking states, resend cooldowns and honest error mapping. Tests send no
  real SMS or e-mail.
- Cloud Functions: `npm ci` + `npm run build` (tsc) pass. Firestore rules
  were reviewed and hardened (dual verified-contact gate, fee gate,
  participant-only chat/offers/requests); rules emulator test not run.
- 360x740 widget/golden checks: welcome, register (method choice), OTP,
  verify-email, add-mobile, login, forgot-password, location — no overflow.
  Golden renders use the test font, so they prove layout, not final visuals.
- Physical Samsung phone checks: NOT done yet — owner's step after Firebase
  console setup.

APK built 12 Dec 2026: HunarNearMe-v5.1.apk, package
pk.hunarnearme.hunar_near_me, versionName 5.1.0, versionCode 6, minSdk 24,
targetSdk 36, 63.8 MB, debug-signed (release signing with the owner's own
key is still required before Play Store; register that key's fingerprints
too). Signing fingerprints of this APK (register in Firebase console):
SHA-1 4A:3F:85:9A:18:C4:88:26:F9:13:87:C4:CE:E0:DA:20:17:06:2E:5A
SHA-256 FC:FB:BF:45:92:29:31:5A:5B:04:DF:98:B3:7F:CA:1E:8F:FB:6B:A8:2D:FB:1D:61:0E:A4:A0:3A:D8:F4:72:42
Firebase project ownership: not yet confirmed by owner (google-services.json
was already in the repo). Rules/functions deployed: no — owner's Firebase
login required. Real SMS received on two different numbers: not yet — needs
Phone provider + Blaze + fingerprints above. Real verification e-mail:
not yet — needs Email/Password provider enabled.

No claim in this document should be read as "deployed" or "SMS/e-mail sent"
until the owner's Firebase console steps and two-number test are done.
