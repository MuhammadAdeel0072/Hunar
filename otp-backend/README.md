# Hunar Near Me — Email OTP Backend

A small, **zero-dependency** Node.js service that emails a 6-digit
verification code (OTP) to any email address via
[Brevo](https://www.brevo.com/) transactional email, and verifies it.
Built to run on **Render's free tier**.

The Brevo API key lives only on this server. **Never put the Brevo key in
the Flutter app** — anyone could extract it from the APK and send email as
you. The app only calls this service's two endpoints.

## Endpoints

All responses are JSON. Errors look like
`{ "ok": false, "error": "<code>", "message": "<human readable>" }`
with a matching HTTP status. CORS allows any origin (`POST` + `GET`), so
the app and web clients can call it directly.

### `GET /health`

```json
{ "ok": true, "service": "hunar-otp-backend", "configured": true }
```

`configured: false` means `BREVO_API_KEY` and/or `BREVO_SENDER_EMAIL` are
missing on the server; sending then returns `503 not_configured` instead of
pretending to work.

### `POST /send-email-otp`

```bash
curl -X POST https://<your-service>.onrender.com/send-email-otp \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com"}'
```

```json
{ "ok": true, "message": "Verification code sent. Check your email inbox (and spam folder).",
  "expiresInSeconds": 300, "resendAfterSeconds": 60 }
```

The code itself is **never** returned by the API and never logged.

### `POST /verify-email-otp`

```bash
curl -X POST https://<your-service>.onrender.com/verify-email-otp \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","code":"123456"}'
```

```json
{ "ok": true, "verified": true, "email": "user@example.com" }
```

A successful verify **consumes** the code — it cannot be replayed.

### Error codes

| HTTP | `error`                | Meaning                                             |
|------|------------------------|-----------------------------------------------------|
| 400  | `invalid_email`        | Email address is missing/malformed                  |
| 400  | `invalid_code_format`  | Code is not exactly 6 digits                        |
| 400  | `no_active_code`       | No code pending for this email (request a new one)  |
| 400  | `invalid_json`         | Request body is not valid JSON                      |
| 401  | `invalid_code`         | Wrong code (`attemptsRemaining` included)           |
| 404  | `not_found`            | Unknown endpoint                                    |
| 405  | `method_not_allowed`   | Wrong HTTP method for the endpoint                  |
| 410  | `code_expired`         | Code older than 5 minutes                           |
| 413  | `body_too_large`       | Request body over 10 KB                             |
| 429  | `resend_cooldown`      | Wait 60s between sends (`retryAfterSeconds`)        |
| 429  | `rate_limited_email`   | Max 5 sends/hour for this email                     |
| 429  | `rate_limited_ip`      | Max 20 sends/hour from this IP                      |
| 429  | `too_many_attempts`    | 5 wrong guesses — code locked, request a new one    |
| 502  | `email_send_failed`    | Brevo rejected/unreachable; no code left verifiable |
| 503  | `not_configured`       | Brevo env vars missing on the server                |

## Security behaviour

- Codes are generated with `crypto.randomInt` and stored **only as a
  SHA-256 hash salted with the email** (`sha256("<email>:<code>")`) — the
  plaintext code exists only in the email and in memory during the send.
- Verification compares hashes with `crypto.timingSafeEqual`
  (constant-time).
- Code lifetime **5 minutes**, max **5 verify attempts**, **60-second**
  resend cooldown per email, rate limits **5/hour per email** and
  **20/hour per IP** (client IP taken from `X-Forwarded-For` behind
  Render's proxy).
- Requesting a new code invalidates the previous one.
- Neither the OTP nor the Brevo API key is ever logged or returned.

## Environment variables

| Variable             | Required | Notes                                             |
|----------------------|----------|---------------------------------------------------|
| `BREVO_API_KEY`      | yes      | Brevo transactional email API key (secret)        |
| `BREVO_SENDER_EMAIL` | yes      | A sender address verified in Brevo (see below)    |
| `BREVO_SENDER_NAME`  | no       | Display name, default `Hunar Near Me`             |
| `PORT`               | no       | Set automatically by Render; default `3000` local |

See `.env.example`. Never commit real values.

## Step 1 — Set up Brevo (free)

1. Create a free account at <https://www.brevo.com/>.
2. **Verify a sender**: Brevo dashboard → *Settings → Senders, Domains &
   Dedicated IPs → Senders → Add a sender*. Enter the address you want OTP
   mail to come from (e.g. your Gmail for testing, or
   `no-reply@yourdomain.com` if you have a domain — a verified domain with
   DKIM/SPF gives much better inbox delivery). Brevo emails that address a
   confirmation link; click it. Unverified senders are rejected by the API.
3. **Create an API key**: *Settings → SMTP & API → API Keys → Generate a new
   API key*. Copy it once and keep it secret — it goes into Render's
   environment variables in the next step, nowhere else.
4. Note your free-plan daily sending limit in the Brevo dashboard; OTP mail
   counts against it.

## Step 2 — Deploy on Render (free)

### Option A — Manual Web Service (recommended)

`render.yaml` in this folder is **not** auto-detected by Render, because
Render only reads a Blueprint file at the **repo root** (and this repo's
root is the Flutter app, so no root `render.yaml` was added, to avoid
conflicts). Create the service by hand instead — it takes two minutes:

1. Push this repo (including `otp-backend/`) to GitHub.
2. Render dashboard → **New → Web Service** → connect the GitHub repo.
3. Settings:
   - **Name**: `hunar-otp-backend` (your URL becomes
     `https://hunar-otp-backend.onrender.com`, or similar if taken)
   - **Root Directory**: `otp-backend`
   - **Runtime**: Node
   - **Build Command**: `npm install` (zero dependencies — finishes fast)
   - **Start Command**: `npm start`
   - **Instance Type / Plan**: **Free**
   - **Health Check Path**: `/health` (under *Advanced*)
4. **Environment variables** (add before first deploy, or right after):
   - `BREVO_API_KEY` = your Brevo API key
   - `BREVO_SENDER_EMAIL` = your verified Brevo sender address
   - `BREVO_SENDER_NAME` = `Hunar Near Me`
   - `NODE_VERSION` = `20`
5. **Create Web Service** and wait for the deploy to go live.
6. Verify:
   - Open `https://<your-service>.onrender.com/health` →
     `{"ok":true,...,"configured":true}`
   - Send yourself a code with the `curl` example above and check the
     inbox (and spam folder) for the green Hunar Near Me email.
   - Verify it with the second `curl` example.

### Option B — Render Blueprint

Copy `otp-backend/render.yaml` to the **repo root** as `render.yaml`
(it already sets `rootDir: otp-backend`, so it works unchanged from the
root), push, then in Render choose **New → Blueprint** and select the repo.
Render will prompt for the `sync: false` variables
(`BREVO_API_KEY`, `BREVO_SENDER_EMAIL`). If you use the Blueprint, do not
also set a Root Directory manually in the dashboard.

## Step 3 — Point the app at it

Use the Render URL as the OTP API base URL in the Flutter app:

```
POST https://<your-service>.onrender.com/send-email-otp    {"email": "..."}
POST https://<your-service>.onrender.com/verify-email-otp  {"email": "...", "code": "..."}
```

Handle the error codes in the table above (especially `resend_cooldown`
and `rate_limited_*` with `retryAfterSeconds` for the resend timer, and
`invalid_code` with `attemptsRemaining`).

## Free-tier & storage limitations (read this)

- **In-memory store**: pending codes, cooldowns and rate-limit counters
  live in process memory. A restart, redeploy, or crash clears them — a
  user mid-verification simply requests a new code. For the same reason,
  run **one instance only**; scaling to multiple instances would need a
  shared store (database/Redis).
- **Free-tier sleep**: Render free web services spin down after ~15 minutes
  without traffic. The next request wakes the service and can take
  **30–60 seconds**. Because codes expire in 5 minutes, the app should
  show a patient "sending…" state (and may ping `GET /health` when the
  login/register screen opens, so the service is awake by the time the
  user taps *Send code*). Do not retry `/send-email-otp` aggressively on a
  slow first response — the first request is probably still being
  processed, and a second one will hit the 60s cooldown.
- **Brevo free limits**: daily email quota applies; if sends start
  returning `502 email_send_failed`, check the Brevo dashboard (quota,
  sender verification, API key) and the Render logs — logs record the
  failure type only, never the code or key.

## Run locally

```bash
cd otp-backend
BREVO_API_KEY=... BREVO_SENDER_EMAIL=you@example.com npm start
# listening on http://localhost:3000 — try GET /health
```

Without the env vars the service still starts, `/health` reports
`configured: false`, and sends return `503 not_configured`.

## Tests

```bash
cd otp-backend
npm test
```

Uses the built-in `node:test` runner — no dependencies to install. Brevo
is mocked/injected; tests cover hash-only storage, expiry, attempt
lockout, cooldown, per-email and per-IP rate limits, code consumption,
wrong codes, CORS, the Brevo request shape, and the unconfigured state.

## Layout

```
otp-backend/
  server.js            HTTP server + endpoints (createServer is exported for tests)
  lib/otp-store.js     In-memory store, hashing, cooldown/rate-limit logic
  lib/brevo.js         Brevo API sender (fetch injectable for tests)
  lib/email-template.js  Green-branded OTP email (HTML + text)
  test/otp.test.js     node:test suite
  render.yaml          Render Blueprint (see deploy notes above)
  .env.example         Environment variable names (no real values)
```
