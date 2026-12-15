# Phase 5 — Service Requests & Bidding

Branch `fix/hunar-lib-test-stabilization`. Existing request/offer/booking/chat
screens, models and collections reused; no redesign, no new collections.
Spark only: no Functions/scheduled jobs; expiry enforced lazily at
read/write boundaries plus Firestore rules `request.time` checks.

## Requirement mapping
| ID | Status | Implementation |
|---|---|---|
| FR-REQ-001 | Completed | Live admin categories (Phase 3/4), description validation |
| FR-REQ-002 | Completed | Phase 4 location picker, optional schedule, past-schedule guard in logic |
| FR-REQ-003 | DEFERRED — SPARK LIMITATION | Request photos need private storage (no Storage on Spark) |
| FR-REQ-004 | Completed | Publish notifies approved/available/category/radius-eligible pros; honest failure, no demo substitution |
| FR-REQ-005 | Completed | Edit description / cancel before winner; cancel closes active bids; rules freeze category/location |
| FR-REQ-006 | Completed (lazy) | Effective expired status in lists; bids/selection rejected after deadline in client + rules; no scheduled job on Spark |
| FR-REQ-007 | Completed | My Requests tabs incl. derived expired |
| FR-REQ-008 | Partial | Notified-pro-only reads; worker feed shows coarse area only. Stored exact location still readable by notified pros (rules cannot hide fields) — public/private split deferred, documented Phase 4 |
| FR-BID-001 | Completed | Approved-only feed, category match, coarse area, bid count, time remaining |
| FR-BID-002 | Completed | Price/message/ETA; deterministic `offers/{requestId}_{workerId}` prevents duplicate active bids |
| FR-BID-003 | Completed | My Bids: edit price / withdraw before close |
| FR-BID-004 | Completed | Rules: customer, bidder, bookings admin only |
| FR-BID-005 | Completed | Offers sorted by price, profile/chat access (existing) |
| FR-BID-006/007 | Completed | Customer counter; pro accepts (price becomes counter) or rejects (original stands); unaccepted counter never booking price (client + rules) |
| FR-BID-008 | Completed | Firestore transaction re-reads request+bids; deterministic `booking_{requestId}`; exactly one winner/booking |
| FR-BID-009 | Completed | Losing active bids `not_selected` in same transaction; cancel closes bids `cancelled` |
| FR-BID-010 / FR-CONFIG-001 | Completed | Admin presets + default in System settings (`settings/system`), default 24h, one +24h extension (client + rules), countdown shown |
| FR-CHAT-001 | Partial | Chat from offers/My Bids only after bid; losing-bid message closure is Phase 6 |

## Lifecycles
Request: open → booked | cancelled | expired (derived). Extension once.
Bid: pending ⇄ countered → accepted | not_selected | declined | withdrawn | cancelled.

## Security
Rules: verified email, ownership, approved+category+notified bidder, not own
request, unexpired deadline, deterministic bid/booking ids, agreed price must
equal bid price or explicitly accepted counter, deny-by-default preserved.
Spark limitation: client computes notified list (capped/validated); no server
expiry job or tamper-proof audit.

## Manual Chrome verification
Pull branch, `flutter run -d chrome`: create request (check 24h countdown),
extend once (second attempt unavailable), bid as approved pro, duplicate bid
blocked, edit/withdraw, counter + accept/reject, accept winner (losers close,
one booking), expired request rejects bids.

## Tests
See final report for exact counts (phase5 + Phase 1–4/auth regression, analyze).
