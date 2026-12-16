# Firestore rules emulator tests (Stage 6 scaffold)

Status: **scaffold, not yet run.** The VM used for Stages 4-6
has no Java and no firebase-tools, so these tests have never
executed. Do not claim rules are emulator-verified until someone
runs them and records the result.

## Run (Windows or any machine with Java 11+)

```powershell
cd rules-tests
npm install
npm test
```

`npm test` starts the Firestore emulator (port 8080, from the
root `firebase.json`) via `firebase emulators:exec` and runs
`rules.test.mjs` against the real `../firestore.rules`.
No production project is touched: the emulator is local and the
project id is only a namespace.

## Coverage in this scaffold

- Rating aggregate transaction (Stage 4): exact delta succeeds;
  inflated aggregate fails; duplicate review fails; worker
  cannot edit own rating fields.
- Request +24h extension: exact extension succeeds once;
  second extension and non-+24h expiry fail.
- Chat deterministic message id: `msg_{uid}_{clientId}` succeeds;
  mismatched `msg_` id fails; non-participant send fails.
- Reviewed flag: worker cannot flip it; customer cannot flip it
  without the review document.

Extend this file (money binding, suspension, notifications)
before relying on it as a CI gate; then wire it into
`.github/workflows/ci.yml` with a Java setup step.
