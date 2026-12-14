# Phase 7 — External Backend Plan (Option B, planning only)

Status: PROPOSED. Nothing here is implemented, deployed, or approved for
infrastructure creation. Firebase remains Spark; no Blaze/billing.

## Implemented vs proposed
Implemented (Phase 7 local): wallet/ledger in integer paisa, 5% default
admin-configurable commission (`settings/system.commissionBps`), reserve on
booking acceptance, deduct on completion, release on cancel/decline, dispute
does not reverse, bank-transfer pending/admin-approve-once, Safepay
fail-closed `pending_verification` only.
Proposed: NestJS trusted backend below. Current client transactions are not
a trusted server; production financial processing requires this backend.

Safepay sandbox findings (verified in dashboard, no secrets viewed):
account "Hunar" TEST MODE, public+secret keys present under Developer > API,
one webhook endpoint pointing to localhost with no subscribed events,
card enablement not explicitly confirmable. Do not change dashboard yet.

## Architecture
```
Flutter app --(Firebase ID token)--> NestJS backend --Admin SDK--> Firestore (Spark)
    |                                   |  ^ webhook (HMAC)        wallets/ledger/
    +-- hosted checkout redirect --> Safepay ------------------+   funding/bookings
Admin UI --(ID token + admin claims)--> NestJS (financial ops only)
```
Components: AuthGuard (verify ID token, claims), PaymentsModule (Safepay
session/status), WebhooksController (raw body, HMAC, idempotency),
WalletModule (credit/reserve/deduct/release in Firestore transactions),
BankTransfersModule, AdminFinanceModule, AuditModule. Stateless; Firestore
is the only datastore (no extra DB cost). Secrets only in host env/secret
manager: SAFEPAY_API_KEY, SAFEPAY_SECRET_KEY, SAFEPAY_WEBHOOK_SECRET,
FIREBASE_SERVICE_ACCOUNT (or workload identity), separate sandbox/prod sets.

## API proposal (all authenticated except webhook)
- POST /v1/wallet/topup/safepay/session {amountPaisa} -> {checkoutUrl, orderId}
  Server validates amount bounds, creates funding doc pending, calls Safepay.
- POST /v1/webhooks/safepay (raw body, X-SFPY-SIGNATURE) -> 200
- GET /v1/wallet/topup/:orderId/status (server re-checks Safepay reporter)
- POST /v1/admin/bank-transfers/:id/approve|reject (admin claims, reason)
- POST /v1/bookings/:id/accept (reserve commission) /complete (deduct)
  — migrate from client transaction to backend in Phase B of migration.
- PATCH /v1/admin/settings/commission (admin, bounded bps, audit log)

Auth flow: app sends ID token; backend `verifyIdToken`, derives UID/role
from token+claims only, never trusts client UID/amount/status/rate; re-reads
booking/wallet/settings server-side before every financial mutation.

## Safepay flow (official docs)
Server creates tracker via POST /order/payments/v3/ with merchant_api_key,
amount in minor units, intent; auth header X-SFPY-MERCHANT-SECRET; then
passport token + hosted checkout URL; redirect is UI only; webhook
payment.succeeded/failed is source of truth; status re-check via
GET /reporter/api/v1/payments/{tracker} (TRACKER_ENDED = success).
Webhook: verify X-SFPY-SIGNATURE HMAC over raw body with shared secret
(Developer > Endpoints) using official SDK constructEvent, constant-time
compare; subscribe payment.succeeded + payment.failed (+ refund events if
refunds approved later). Sandbox https://sandbox.api.getsafepay.com,
production https://api.getsafepay.com, checkout https://getsafepay.com/checkout/pay.
Sources: https://safepay.helpscoutdocs.com/article/173-asp-net-integration-guide
https://safepay.alihamas.pk/docs/payments/get-started/express-checkout
https://safepay-docs.netlify.app/developers/webhooks/verify-hmac-signatures/
Note: newer Raastwire webhook signing (HMAC-SHA256 timestamp.body) differs;
confirm exact scheme for card checkout with Safepay before implementation.

Idempotent credit: funding doc keyed by orderId/tracker; transaction checks
status pending -> credited once, writes ledger entry deterministic ID
`safepay_{tracker}`, increments wallet; duplicate webhook returns 200 no-op.
Mismatch amount/currency/tracker -> reject + audit, no credit.

## Wallet/commission sequences
Reserve: transaction reads booking+wallet+rate; insufficient -> 409, booking
unchanged; else available-=commission, reserved+=commission, ledger reserve.
Deduct: reserved-=commission, ledger deduction + earnings record, once via
deterministic IDs. Release on cancel/decline. Dispute: no reversal.
Bank transfer: pro submits reference (deterministic doc), admin approve in
transaction credits once, reject requires reason, reviewer+timestamp audit.

## Rules changes needed (prepare, do not publish)
Clients: read own wallet/ledger/funding; create funding pending only;
NO writes to wallets, walletTransactions, commission settings, funding
status/amount, booking financial fields. All financial writes Admin SDK only
(bypasses rules). Deny-by-default preserved. This closes current residual
client-manipulation risk.

## Hosting comparison (researched 2026-12-15, verify before purchase)
| Option | Free | Sleep/cold start | Always-on cost | Webhook suitability |
|---|---|---|---|---|
| Render | free web service 750h/mo | spins down 15min idle, ~1min wake | ~$7/mo starter | Free risky: webhook may timeout/retry; paid suitable |
| Railway | $1/mo credit, $5 trial | sleeps 5-10min idle | ~$5/mo Hobby + usage | Free not reliable; paid suitable |
| Fly.io | trial/$5 usage w/ card (sources conflict) | machines can auto-stop | ~$2-4/mo small machine | Suitable if min machines=1; more ops |
All support HTTPS + env secrets. Recommendation: sandbox/dev on free tier
acceptable with retry tolerance; production payments need always-on paid
instance (~$5-7/mo) — free sleeping hosts are NOT reliable enough alone;
Safepay retries help but delayed credit + timeouts harm trust.
Sources: https://dev.to/abhijais1/free-nodejs-and-python-hosting-in-2026-what-each-free-tier-allows-5me
https://expresstech.io/render-vs-railway-vs-fly-io-2026-pricing-showdown/
https://stacksfree.com/blog/railway-vs-render-vs-flyio-free-tier-2026/

## Secret management
Owner enters secrets directly in host dashboard; never chat/Git/Flutter.
Separate sandbox/production; rotate on exposure; least-privilege service
account; audit access; .env.example names only.

## Deployment checklist (approval-gated)
1 Owner approves host + cost. 2 Create backend repo/service. 3 Set sandbox
secrets. 4 Deploy, health check. 5 Point sandbox webhook to backend HTTPS,
subscribe events. 6 Sandbox end-to-end tests incl duplicate webhook.
7 Rules tightening review + owner manual publish. 8 Production keys +
webhook, small live test. 9 Monitoring/alerts, reconciliation report.

## Risks/mitigations
Fake success -> webhook HMAC + reporter re-check only. Duplicate events ->
deterministic IDs/transactions. Host sleep -> always-on prod + retries +
status polling. Secret leak -> rotation, env-only. Balance drift -> ledger
as source, reconciliation job (backend cron) wallet=sum(ledger). Admin abuse
-> claims + audit log + TOTP issue remains deferred separately.

## Migration
A: backend Safepay credit + bank approval; client funding stays pending.
B: move reserve/deduct to backend; tighten rules. C: production cutover
after sandbox proof. Rollback: disable top-up UI flag; ledger unchanged.
