# Phase 9 — Admin Dashboard & Support Management

Single branch `fix/hunar-lib-test-stabilization`, preserving Phase 1–8.
Firebase Spark only; rules prepared for owner manual publication, not deployed.

## Reused
- Admin dashboard with real Firestore counts, AdminGate module authorization,
  user/worker search, suspend/restore with reason + step-up (`adminSetUserStatus`),
  professional approvals/reject/resubmit workflow, categories/requests/disputes/
  settings/wallet admin modules, audit log.

## Implemented (gaps only)
- Dashboard: real open-disputes and open-tickets KPI counts with navigation.
- Support tickets: customers/professionals submit validated tickets
  (category/subject/description/priority) at `/support` from Help, track own
  tickets and admin replies. Previously users could not create tickets.
- Admin support: all/pending/resolved/closed filters, assign-to-me, respond
  (status pending + reply), resolve, close; each action writes immutable
  `supportTickets/{id}/history` entry (actor, action, note, server timestamp)
  plus admin audit log.
- Rules: owner-only validated creation, owner/admin read, support-module-only
  updates limited to status/reply/assignment/resolution fields, closed tickets
  immutable, history admin-create/owner-or-admin read, deny-by-default.

## Verification / identity note
Professional verification remains manual admin review of submitted profile
information. CNIC/identity verification is **deferred** under Spark pilot
(private document storage unavailable); no identity-verified claim is made.

## Limitations
- Rules not emulator-tested or published; owner publishes manually.
- Admin login is e-mail/password + custom claims (owner decision 2026-12-15; no authenticator step). Claims assignment remains owner-local.
- Ticket attachments deferred (Spark private storage).
- Counts use Firestore count queries; partial failures show existing note.
