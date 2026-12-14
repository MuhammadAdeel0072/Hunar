# Phase 6 — Booking, Scheduling & Chat

Branch `fix/hunar-lib-test-stabilization`. Existing booking/chat/
notification screens and collections reused; no redesign, no new
collections. Spark only: no Functions, push sending, payment,
escrow, or wallet/commission processing (Phase 7, waived in pilot).

## Requirement mapping
| ID | Status | Implementation |
|---|---|---|
| FR-BOOK-001 | Completed | Winner selection creates exactly one `booking_{requestId}` in `awaiting_acceptance` (Phase 5 transaction + deterministic id); agreed price/offer/schedule frozen on the booking |
| FR-BOOK-002 | DEFERRED — WAIVED FOR PILOT | Wallet/commission reserve on acceptance is Phase 7; acceptance collects nothing, customers pay professionals directly |
| FR-BOOK-003 | Completed | Professional declines while awaiting acceptance; timestamped, terminal, cannot later accept. Consequences/fees OD-17/OD-02 undecided, none invented |
| FR-BOOK-004 | Completed | Both parties see category, counterpart, frozen price, schedule, status, chat; rules party/admin only |
| FR-BOOK-005 | Completed | Professional-only booked → on_the_way → in_progress → completed; customer-forced progress/completion removed (client + rules) |
| FR-BOOK-006 | Partial | Customer follows authoritative status/timestamps/schedule/chat. Live tracking is Phase 8, deferred under Spark |
| FR-BOOK-007 | Completed (recording) | Either party cancels before work starts; actor via notification, server timestamp. Fees OD-02 undecided: none charged |
| FR-BOOK-008 | Completed | One authoritative booking status; My Requests Booked/Done tabs include awaiting/on-the-way and completed/disputed/declined/cancelled |
| FR-CUST-007 / FR-PROF-006-007 | Completed | Customer/professional booking lists and detail mirror the same status |
| FR-CHAT-001 | Completed | Chat requires bid (request) or booking context in UI + rules; losing/closed bids reject new messages in rules; winner chat continues via booking. Legacy chats with no context remain readable/messageable by participants (grandfathered, documented) |
| FR-CHAT-002 | Reused | Existing real-time ordered text chat, server timestamps |
| FR-CHAT-003 | DEFERRED — SPARK LIMITATION | Chat media needs private storage; existing media code untouched, not claimed pilot-complete |
| FR-CHAT-004 | Reused | Existing unread counts/read receipts/typing |
| FR-CHAT-005 | Reused | Existing block/report; admin moderation Phase 9 |
| FR-CHAT-006 | Completed (text) | Participant-only chat/messages in rules; support-admin read retained |
| FR-CHAT-007 | Completed | Real chat open failure shows error/retry; demo substitution removed from `openChat` |
| FR-DISP-001/003 (window) | Completed (window) | Professional marks COMPLETED immediately, server `completedAt`; customer dispute with reason within 12h (client + rules `request.time`); no auto-completion. Evidence/admin decision/commission hold are Phase 8 |
| FR-NOTIF-003 (in-app) | Completed | Booking/schedule/dispute events notify the other party; deterministic notification ids dedupe retries/double taps. Push is Phase 10/Spark-deferred |

## Lifecycle
`awaiting_acceptance → booked → on_the_way → in_progress → completed
→ disputed`; `awaiting_acceptance → declined`;
`awaiting_acceptance|booked|on_the_way → cancelled`.
Pure table in `lib/core/data/booking_logic.dart`, mirrored in
`firestore.rules`. Identity/agreed-price/schedule fields immutable
except consented reschedule. Duplicate taps guarded in UI and by
terminal-state rules.

## Scheduling
Request `scheduledAt` copied to booking at selection, stored as UTC
instant, displayed local. Either party proposes a future time before
work starts; the other accepts/rejects — never silently moved, no fee.

## Security / Spark
Rules: party-only reads, actor-specific transitions, immutable
`requestId/offerId/customerId/workerId/agreedPrice/createdAt`,
server-timestamped completion, 12h dispute check, chat creation only
for a matching bid/booking, losing-bid message closure, deny-default.
No new indexes required (existing booking/chat indexes reused).
Rules are prepared for owner manual publication; not deployed.
Limitation: notifications are client-written on Spark (shape/sender
validated by rules); no server dispatcher or tamper-proof audit.

## Manual Chrome verification
Pull branch, publish latest rules manually, `flutter run -d chrome`:
select winner (booking awaiting acceptance) → professional accepts →
on the way → start → mark completed → customer dispute within 12h;
decline path; cancel path; propose/accept/reject reschedule; chat
from offer and booking; losing-bid chat rejects sending; profile
Chat explains bid requirement.

## Tests
See final report for exact counts (Phase 6 + Phase 1–5/auth
regression, full suite, analyze). Known flaky chat goldens are
environment rendering, documented separately.
