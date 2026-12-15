# Hunar — Firestore Schema (Phase 1 foundation)

Branch: `fix/hunar-lib-test-stabilization`. This documents the **existing**
collections used by the app and protected by `firestore.rules`; it does not
introduce duplicate structures. Owner rules preserved: physical services
only, email verification only (no phone/SMS gate in the pilot design),
Customer / Professional / Administrator roles, customers pay professionals
directly, Hunar never holds service payments.

## Existing collections (reused)

| Area | Collection | Notes / access model |
|---|---|---|
| Users & roles | `users/{uid}` | Customer profile; owner or admin-module read; public roles only, no planted admin fields. Admin power is custom-claims only, never document fields. |
| Professional profiles | `workers/{uid}` | Professional profile, approval status, coarse discovery data. Phase 3: `categories[]` (1–10 live admin category names, selection order) plus `mainTrade` string mirror of the first category for legacy readers; submission requires a non-empty `categories[]` and a verified e-mail (rules). Exact base location must not be world-readable (Phase 11 hardening). See `PHASE_3_PROFILES_ONBOARDING.md`. |
| Categories & skills | `categories/{id}` | Admin-managed physical service categories; public read, admin write, soft-disable only. |
| Service requests | `requests/{id}` | Customer request, status, notified eligible professionals; exact address only to selected professional after acceptance. |
| Bids | `offers/{requestId}_{workerId}` | Phase 5: deterministic bid id (one bid doc per professional/request), price/message/status/counterPrice/counterAccepted; requests carry bidDurationHours/extensionUsed/publishedAt/expiresAt; bookings use deterministic `booking_{requestId}` + offerId. Admin presets in `settings/system` (bidDurationPresetsHours, defaultBidDurationHours). |
| Bookings & scheduling | `bookings/{id}` | Phase 6: deterministic `booking_{requestId}`, awaiting_acceptance → booked → on_the_way → in_progress → completed → disputed (12h window), declined/cancelled terminal; agreedPrice/offerId frozen, scheduledAt copied from request, proposedScheduledAt/proposedBy consented reschedule, server timestamps. Chats require requestId (bid) or bookingId context; losing bids reject new messages. Notifications use deterministic dedupe ids for subject events. |
| Conversations & messages | `chats/{id}`, `chats/{id}/messages/{mid}` | Text chat after a bid; participant-only access. Media deferred (Spark). |
| Reviews | `reviews/review_{bookingId}` | Phase 8: deterministic one-per-booking, own completed unreviewed booking, worker matches booking, rating 1–5. |
| Disputes | `disputes/dispute_{bookingId}`, `.../history/decision` | Phase 8: customer creates within 12h, commission deducted_frozen, admin decision + reason/maker/time, immutable history, no automatic refund/reversal. |
| Notifications | `notifications/{id}` | In-app notifications, whitelisted shape (incl. chat/dispute/wallet/support/verification types), recipient-only read/update of read flag. FCM receiving tokens at users/{uid}/deviceTokens (owner-only); FCM sending deferred. |
| Admin settings | `settings/{id}`, `appConfig/branding`, `content/{id}`, `announcements/{id}`, `locations/{id}`, `popularAreas/{id}` | Admin-module writes; branding/content public read. |
| Support / reports / audit | `supportTickets/{id}`, `reports/{id}`, `auditLog/{id}` | Reporter/owner + admin-module queues; audit log admin-create, super-admin read, immutable. |
| Legacy fee records | `feePayments/{id}` | Existing professional fee-payment records; owner/admin-payments only, admin verify/reject with field whitelist. Not a wallet. |
| Server-only | `adminSecrets`, `adminSessions`, `platform/**` | All client access denied. |

## Deferred collections (explicit deny in rules)

`wallets`, `walletTransactions`, and `transactions` remain explicitly
denied to all clients. Phase 7 wallet/commission and Phase 8 disputes
use their own collections/rules; Safepay crediting remains fail-closed
without trusted server verification.

## Security model

- Deny by default: catch-all `match /{document=**}` denies everything not
  explicitly allowed.
- Role-based authorization via Firebase Auth custom claims for admin
  modules; client-side role checks are never the security boundary.
- Ownership checks (`request.auth.uid`) and field whitelists
  (`affectedKeys().hasOnly(...)`) on sensitive updates.
- Known Phase 2 item: legacy `contactVerified()` also accepts a verified
  phone token. Pilot policy is email verification only; removing the phone
  path is Phase 2 identity work so existing accounts are migrated
  deliberately, not silently broken in Phase 1.

## Phase 7 wallet
- `wallets/{workerId}`: availablePaisa, reservedPaisa, currency PKR, updatedAt.
- `walletTransactions/{deterministicId}`: workerId, type, amountPaisa, currency, status, reference/bookingId/fundingRequestId, actorId, createdAt. Append-only.
- `walletFundingRequests/{workerId_reference}`: method bank_transfer|safepay, amountPaisa, reference, senderName, status pending|pending_verification|approved|rejected, reviewer fields.
- `settings/system.commissionBps`: global commission basis points, default 500 (5%).

## Phase 9 support tickets

`supportTickets/{id}`: userId, category, subject, description, priority, status (open/pending/in_progress/resolved/closed), reply, assignedTo, resolvedBy/At, createdAt/updatedAt. Immutable `history/{hid}` audit entries.
