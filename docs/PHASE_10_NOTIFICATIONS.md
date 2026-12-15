# Phase 10 — Notifications

Spark pilot disposition (SDA/plan): in-app notifications IN PILOT
SCOPE; FCM receiving/token only; automated push sending and SMTP
DEFERRED — SPARK LIMITATION (no trusted sender; client-embedded
FCM server keys are prohibited).

## SRS requirements

| ID | Requirement | Pilot status |
|---|---|---|
| FR-NOTIF-001 | In-app centre, reverse-chron, pagination, read state, unread badge | Implemented: orderBy createdAt desc, Load-more pagination (50/page), read state, home unread badge |
| FR-NOTIF-002 | Push registration/delivery, permission, refresh, sign-out stops | Receiving implemented (below); delivery DEFERRED — no trusted sender on Spark |
| FR-NOTIF-003 | Event notifications bid/booking/chat/dispute/wallet | In-app types extended: chat_message wired; dispute/wallet/support/verification types + rules ready |
| FR-NOTIF-004 | Admin announcements | Reused (existing fan-out, chunked batches) |
| FR-NOTIF-005 | Preferences enforcement | Recipient-side centre/badge enforcement for offers/chat/bookings toggles; server-side send enforcement deferred with dispatcher; mandatory categories OD-NOTIF-02 pending |
| FR-NOTIF-006 | Deep links + mark-read | Shared deep-link mapping, mark-one + mark-all read persisted |
| FR-CUST-008 | Preference settings | Reused existing Settings toggles (persisted local + profile sync) |

## FCM receiving

`lib/core/data/fcm_service.dart`: permission request, token
registration at `users/{uid}/deviceTokens/{hash}` (owner-only
rules), `onTokenRefresh`, foreground `onMessage`, tap routing via
`onMessageOpenedApp` + `getInitialMessage`, background handler,
sign-out token deletion/invalidation. Android: POST_NOTIFICATIONS
already declared; default channel `hunar_default` meta-data added.
Web push skipped (needs VAPID config, not in pilot). iOS receiving
requires APNs key/capability in Apple/Firebase consoles — manual
owner setup, not code; unverified.

No sending infrastructure, server keys, or secrets in the app.
Push payloads, when a future approved backend sends them, must
carry only type + subject ids (deep-link data), no sensitive
content.

## Firestore

- `notifications/{id}`: type whitelist extended (chat/dispute/
  wallet/support/verification); recipient-only read; recipient
  read/readAt update only; deny-by-default preserved.
- `users/{uid}/deviceTokens/{id}`: owner-only read/write.
- Index: existing `notifications userId + createdAt desc` composite
  covers centre query; unread badge uses userId+read equality.
- Rules prepared for owner manual publication; not deployed,
  not emulator-tested.

## Limitations

Automated push delivery, server-side preference enforcement,
announcement delivery reconciliation beyond in-app fan-out, email
notifications (Auth links only), iOS APNs, and web push remain
deferred/manual. In-app notifications are client-written by the
acting party under rules shape validation (Spark limitation,
documented since Phase 6), not server-created.
