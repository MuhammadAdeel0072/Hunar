# Firestore rules emulator tests

CI (`.github/workflows/ci.yml`) runs these on every pull request and
before every published build. They cover only part of the rules so
far; see the coverage list below.

## Run (Windows or any machine with Java 11+)

```powershell
cd rules-tests
npm ci
npm test
```

`npm test` starts the Firestore emulator (port 8080, from the
root `firebase.json`) via `firebase emulators:exec` and runs
every `*.test.mjs` file against the real `../firestore.rules`.
No production project is touched: the emulator is local, and Firebase
keeps `demo-` project ids such as `demo-hunar` away from live projects.

## Coverage

- Rating aggregate transaction (Stage 4): exact delta succeeds;
  inflated aggregate fails; duplicate review fails; worker
  cannot edit own rating fields.
- Request +24h extension: exact extension succeeds once;
  second extension and non-+24h expiry fail.
- Chat deterministic message id: `msg_{uid}_{clientId}` succeeds;
  mismatched `msg_` id fails; non-participant send fails.
- Reviewed flag: worker cannot flip it; customer cannot flip it
  without the review document.
- Registration fee paid from the wallet: the balance must cover the
  fee and the amount must equal the configured fee; a refused payment
  changes nothing.

- Trades (`trades.test.mjs`): identity first, one decision for each
  trade, required checks or a logged exception, no work in a trade
  that is not approved, own cases refused.
- Administrators (`admin.test.mjs`): second factor, and every change
  bound to an audit entry of the same write.
- Money, lifecycle, privacy and request details have a file each.

Not covered: Storage rules and notifications.
