# Phase 7 — Free Demo Setup ($0/month, university demonstration)

Status: demo implementation in `backend-demo/` (NestJS). NOT production.
Firebase stays Spark. Safepay Sandbox only; production is disabled in code
(`SAFEPAY_ENV=production` is rejected). No deployment/account created.

## Best free architecture
**Local NestJS backend on owner's Windows machine + Cloudflare Quick Tunnel**
for the Safepay webhook during the demo. No account, no card, $0.
Flutter (Chrome) calls backend via `--dart-define=HUNAR_BACKEND_URL=...`;
backend verifies Firebase ID token, creates Safepay sandbox session,
verifies webhook HMAC + reporter status, credits wallet exactly once
(Firestore transaction, deterministic ledger `safepay_{tracker}`).

## Free hosting comparison (researched 2026-12-15; verify before relying)
| Option | Genuinely free? | Limits relevant to webhooks |
|---|---|---|
| Local + Cloudflare Quick Tunnel | Yes, no account | Random hostname each run, no uptime guarantee, 200 in-flight then 429, no SSE. Demo only. Source: https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/ |
| Local + ngrok Free | Yes, account needed | 1 assigned dev domain, 3 endpoints, 20k req/mo, 1GB, interstitial page. Source: https://ngrok.com/docs/pricing-limits |
| Render Free | Yes | Spins down after 15 min idle, ~1 min wake, 750h/mo — webhook may time out; wake it before demo. |
| Railway Free | $1/mo credit (not a trial); separate one-time $5/30-day trial | Sleeps idle; credit exhausts. Trial ≠ permanent free. |
| Fly.io | No permanent free tier for new orgs; $1/7-day trial credit | Trial ≠ free tier; card needed beyond. Not $0 long-term. |

Conclusion: hosted free tiers sleep/exhaust; local+tunnel is most reliable
for a scheduled university demo. Safepay sandbox webhooks CAN work this
way while laptop+tunnel stay up; hostname changes each run, so update the
Safepay sandbox webhook endpoint (with owner approval) each demo session
and subscribe `payment.succeeded`/`payment.failed`.

## Local setup (PowerShell, Windows)
```powershell
cd D:\Hunar\backend-demo
npm install
Copy-Item .env.example .env
# Edit .env locally ONLY: SAFEPAY_API_KEY, SAFEPAY_SECRET_KEY,
# SAFEPAY_WEBHOOK_SECRET (sandbox values from Safepay dashboard),
# GOOGLE_APPLICATION_CREDENTIALS=D:\HunarAdminSetup\service-account.json
$env:PORT=3000; npm run build; npm start
# second terminal: tunnel (install cloudflared first)
cloudflared tunnel --url http://localhost:3000
# copy https://....trycloudflare.com URL, then Flutter:
cd D:\Hunar
flutter run -d chrome --dart-define=HUNAR_BACKEND_URL=https://YOUR-TUNNEL.trycloudflare.com
```
Env names only: PORT, SAFEPAY_ENV=sandbox, SAFEPAY_API_KEY,
SAFEPAY_SECRET_KEY, SAFEPAY_WEBHOOK_SECRET, SAFEPAY_CHECKOUT_BASE,
PUBLIC_BASE_URL, GOOGLE_APPLICATION_CREDENTIALS, FIREBASE_PROJECT_ID.
Never commit `.env`, never paste secret values in chat/Git/Flutter.

Safepay dashboard (owner, approval required before changes): Developer >
Endpoints -> set URL `https://YOUR-TUNNEL/v1/webhooks/safepay`, subscribe
payment.succeeded + payment.failed, copy shared secret into local .env.

## Operational vs pending
Operational in code: wallet balances/ledger, commission reserve/deduct/
release, insufficient-balance block, bank-transfer admin approve/reject,
backend health, ID-token + admin-claims guards, webhook HMAC verify,
idempotent credit, sandbox session creation.
Pending/unverified: live sandbox end-to-end (needs owner .env + tunnel +
dashboard webhook change), card enablement confirmation, exact Safepay
checkout URL parameters vs current account, rules tightening publish
(owner manual), Admin password/TOTP (deferred to end).
Fallback: without backend URL, Safepay request stays
`pending_verification`, no credit — never simulated as success.

## Demo checklist
Wallet screen; available/reserved; ledger; reserve on booking accept;
insufficient-balance rejection; deduct on completion; earnings record;
bank-transfer submit + admin approve/reject; Safepay sandbox checkout ->
webhook -> balance updates once (resend webhook: no double credit).

## Cleanup
Stop backend + tunnel (Ctrl+C), delete local `.env` if machine shared,
remove/rotate sandbox secrets if exposed, restore Safepay webhook endpoint.
