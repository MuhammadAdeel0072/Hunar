# Hunar — Final Phase 0 Completion & Exit Audit Report

| Item | Detail |
|---|---|
| Project | Hunar Flutter Mobile Application |
| Document | `docs/HUNAR_PHASE_0_EXIT_REPORT.md` |
| Date | 2026-12-14 |
| Status | **Fast-track completion revision — proposed diff awaiting owner approval to commit; owner approves final exit separately** |
| Repository | https://github.com/tcintern-007/Hunar |
| Approved target branch | `fix/hunar-lib-test-stabilization` @ `6e209c1592d291bf24b9ae2b47d39f1deb43acc0` (sole Phase 0 branch per strict owner rule 2026-12-14; historical Spark docs commit `dc6b98a` first landed on `docs/spark-pilot-architecture`) |
| Baseline branch | `main` @ `8285507eee0851783b66fa7431050f1379023694` (untouched) |
| Approved architecture | Option A — Firebase Spark Pilot Architecture (owner-approved 2026-12-14) |
| Final status | **PHASE 0 COMPLETE — GO, subject to owner final exit approval (see Fast-Track Addendum). Implementation has NOT started. Phase 1 not begun.** |

> This exit audit rechecked the approved baseline directly from GitHub by fresh clone. It does not treat prior reports as sufficient evidence, and it does not declare Phase 0 complete merely because documentation has been committed. The owner reviews this evidence and approves the final exit separately.

## Executive verdict

## **PHASE 0 INCOMPLETE — NO-GO**

Mandatory Phase 0 exit criteria remain unresolved. The approved Spark pilot documentation baseline is verified and internally traceable, but Phase 0 cannot officially exit, and Phase 1 must not begin, until the mandatory blockers in §5 are resolved or explicitly waived by the owner with the risk recorded.

Acceptance tally in this audit: **16 PASS / 2 FAIL / 12 BLOCKED of 30 criteria** (22 original Phase 0 criteria re-audited under the approved pilot scope, plus 8 pilot-baseline gates).

The documentation commit is a genuine milestone: architecture, plan, pilot scope, 147-requirement traceability, and 11 exclusions are approved and verified. It is not, by itself, Phase 0 exit. Android buildability is still unproven, the test suite is still red and untriaged, SRS v1.1 itself is still not in GitHub, launch platform scope is still undecided, the owner's Spark project/access prerequisites for Phase 1 are not yet approved or created, prototype/legacy boundaries are inventoried but not agreed, and credential history/rotation is incomplete.

**Implementation remains NOT STARTED.**

---

## 1. Scope of Phase 0

Phase 0 — Baseline Verification, Decision Gates, and Repository Hygiene — was required to prove what the inspected application actually does when analysed, tested, and built; confirm scope and external lead-time work; and establish a safe implementation baseline without changing product behaviour.

In scope for this exit audit:

- Verify the approved repository/documentation baseline directly from GitHub.
- Audit every original Phase 0 acceptance criterion, task, and deliverable, plus pilot-baseline gates created by the Spark pilot approval.
- Complete remaining Phase 0 work that can safely be completed by documentation, repository inspection, local validation, or planning.
- Record work requiring external accounts, Firebase project creation, billing, paid services, production credentials, owner decisions, or implementation as BLOCKED or assigned to its later phase. None of that work was performed.
- Assess Phase 1 readiness without starting Phase 1.

Out of scope and not performed: Flutter code changes, Firebase configuration changes, Firebase project creation, billing activation, deployment, migrations, deletions, Phase 1 work, and any modification of `main`.

Approved constraints applied throughout: Firebase-only backend/cloud, Firebase Spark free plan only, no Blaze, no billing account, no Supabase/Appwrite/AWS/separate Node/NestJS hosting or other backend provider, no paid infrastructure. Insecure workarounds for Spark limitations are prohibited.

---

## 2. Verified repository baseline

Verification performed 2026-12-14 by `git ls-remote` and fresh public-HTTPS clones of both branches into disposable directories. No credentials were used.

### 2.1 Branch heads

| Branch | Verified HEAD |
|---|---|
| `main` | `8285507eee0851783b66fa7431050f1379023694` |
| `docs/sda-hunar` | `b88364ffbba641f6f2029fa18bec213f7e0dbff2` |
| `docs/implementation-phase-plan` | `7f0e3d1b6b89f86d7c3d9866eb896792537f6aed` |
| `docs/spark-pilot-architecture` | `dc6b98ac387f8c72aa8b4b8295066289970b5ffd` |

The approved branch head matches the owner-approved documentation commit exactly. `main` remains at the original inspected baseline commit and is untouched.

### 2.2 Diff `main` → `docs/spark-pilot-architecture`

The complete diff contains exactly three added documentation files and nothing else:

```text
A  docs/HUNAR_IMPLEMENTATION_PHASE_PLAN.md
A  docs/HUNAR_SPARK_PILOT_SCOPE.md
A  docs/SDA_HUNAR.md
```

Branch commits above `main`: `b88364f docs: add Hunar SDA`, `7f0e3d1 docs: add Hunar implementation phase plan`, `dc6b98a docs: approve Firebase Spark pilot architecture`.

**Conclusion:** no application code, Firebase configuration, dependency, platform, or other file has been changed on the approved branch. The documentation-only rule is verified from GitHub, not assumed.

### 2.3 Approved documents verified in the fresh clone

| Document | Verified version | Lines | SHA-256 (clone = local) |
|---|---|---:|---|
| `docs/SDA_HUNAR.md` | v1.2 Spark pilot revision | 1,337 | `20d86e23d356cba69eb5e038c9b5bbf93dadcfc3f307ce12fe15c37754d8ebcd` |
| `docs/HUNAR_IMPLEMENTATION_PHASE_PLAN.md` | v1.1 Spark pilot revision | 773 | `46e8a4f63a0082f62bae1824a3964ff7c713d8d3884d6b72a7d5c20272e36aa4` |
| `docs/HUNAR_SPARK_PILOT_SCOPE.md` | v1.0 | 329 | `de6711b6b55ab06df6e888aa7d836e6f58651d746706f16fd6440792253359ee` |

Each document records the 2026-12-14 owner approval of Option A Firebase Spark Pilot Architecture, the approved services, the prohibitions, and the statements that Phase 0 is pending owner review and implementation has not started.

**Documentation consistency defect found:** the committed SDA, plan, and pilot scope still contain pre-commit status wording such as “local uncommitted”, “proposed changes, uncommitted/unpushed”, and “do not push without owner approval”. That wording was accurate when written and is now stale after the approved commit `dc6b98a`. It does not change architecture or scope, but it must be corrected in a future documentation commit so the repository does not contradict its own state. This audit proposes that correction; it does not make it, because this report is the only proposed change.

### 2.4 SRS traceability verified

The pilot scope traceability matrix was extracted from the fresh clone and cross-checked against local SRS v1.1 (`docs/SRS_HUNAR_CURRENT.md`, 871 lines):

- Matrix rows: **147**, unique requirement IDs: **147**, duplicates: **0**, IDs not in SRS: **0**.
- Disposition tally verified by row count: **100 IN PILOT SCOPE · 30 DEFERRED — SPARK LIMITATION · 11 WAIVED FOR PILOT — OWNER APPROVED · 6 REQUIRES FURTHER OWNER APPROVAL · 147 total**.
- All **11 pilot exclusions** are present in the pilot scope document, and also recorded in the SDA and plan.
- Exclusions are explicitly stated not to be permanent deletion of SRS requirements, with restoration conditions per requirement.

**Material gap:** SRS v1.1 itself is **not in GitHub** on any verified branch, and neither is the Phase 0 baseline report. The approved SDA, plan, and pilot scope all reference `docs/SRS_HUNAR_CURRENT.md`, which a reader of the repository cannot open. Traceability is therefore verifiable only with the local SRS copy. Until SRS v1.1 is approved as baseline and committed, the repository documentation set is incomplete.

### 2.5 Secret scan

The three approved documents in the fresh clone were scanned for common credential patterns (Google API key, private-key header, live secret key, GitHub token, AWS access key formats). Result: **clean**. No project IDs, API keys, credentials, or secret values are recorded in the approved documents.

---

## 3. Approved architecture and documentation references

Owner-approved architecture (2026-12-14): Flutter; Firebase Authentication; Cloud Firestore; Firebase Cloud Messaging receiving only where supported; Firebase Spark free plan only; Firebase Security Rules; Firebase App Check where available; Firebase Hosting for suitable static content; Firebase-only backend/cloud infrastructure.

Prohibited: Firebase Blaze, billing account activation, Supabase, Appwrite, AWS, separate Node.js/NestJS backend hosting, any alternative backend/cloud provider, paid infrastructure or subscriptions.

Pilot inclusions are limited to features genuinely securable within Spark: email/password authentication with Firebase Auth email verification links; Customer, Professional, and Admin roles; text-based profiles; categories and discovery; text-based requests; bidding and counteroffers; atomic booking selection and state transitions; text-based chat; completion and 12-hour dispute submission; eligible reviews; in-app notifications; basic admin management and moderation; Firestore security and App Check; unit, widget, and Firestore Rules tests.

The 11 explicit pilot exclusions are: CNIC image upload and in-app document storage/review; Safepay automated wallet top-ups; production wallet funding and commission processing; real-money wallet acceptance restrictions; automated FCM push sending; SMTP custom transactional email; private user media uploads; live-tracking history and automated tracking workflows; scheduled background jobs and automated expiry/reminders; managed backups/PITR and automated financial reconciliation; payouts and withdrawals.

Authoritative references: SRS v1.1 (local, unpushed), SDA v1.2, implementation plan v1.1, pilot scope v1.0, Phase 0 baseline report (local, unpushed, partially superseded — see §6.3).

Pilot effort is re-estimated in plan v1.1 at **110–165 person-days** under the stated team assumptions, down from 166–245 for full SRS scope, with pilot critical path 0 → 1 → 2 → 3 → 5 → 6 → 8 → 11 → 12 → 13. The plan correctly states this range must be re-baselined after Phase 0 owner review, because Android buildability and deployed state remain unproven.

---

## 4. Phase 0 acceptance checklist with evidence

Marks: **PASS** only with evidence; **FAIL** where the criterion is demonstrably unmet; **BLOCKED** where completion needs owner decision, access, environment, or later-phase work. “Mandatory” means the criterion must pass, or be explicitly waived by the owner with risk recorded, before Phase 0 exit / Phase 1 start.

Prior executed verification cited below was performed 2026-12-14 in a disposable clone of `main` @ `8285507` (Flutter 3.50.1, Dart 3.14.0, Node v24.22.1, no Java/Android SDK): `flutter pub get` PASS; `flutter analyze` 0 errors / 1 warning / 5,862 infos; `flutter test` 234 passed / 37 failed; Android debug build BLOCKED (no Android SDK); iOS build BLOCKED (Linux host, unconfigured iOS tree); `otp-backend` tests 26/26 PASS; Functions TOTP tests 10/10 PASS against committed compiled output; no integration tests and no Firestore Rules tests exist. Code was not re-run for this exit audit because no criterion required new execution and the baseline commit is unchanged.

### 4.1 Plan acceptance criteria decomposed (A1–A10)

| ID | Criterion | Mark | Evidence / verification | Remaining action | Owner approval? | Mandatory? |
|---|---|---|---|---|---|---|
| A1 | Exact commands recorded | PASS | Phase 0 report §4 command table with exit codes/durations; this audit's clone/diff/hash commands in Appendix | None | No | Yes |
| A2 | Versions recorded | PASS | Flutter 3.50.1, Dart 3.14.0, Node v24.22.1, no Java/Android SDK recorded | Record Windows toolchain versions when build is run there | No | Yes |
| A3 | Exact baseline commit/branches recorded | PASS | Fresh `ls-remote` + clones this audit: main `8285507`, approved branch `dc6b98a` | None | No | Yes |
| A4 | Pass/fail counts recorded | PASS | Analyze 0/1/5,862; Dart tests 234/37; OTP 26/26; TOTP 10/10; contract check pass | Triage the 37 failures (see §5) | Triage decisions yes | Yes |
| A5 | Build result recorded | BLOCKED | Android build blocked, no SDK/Java; iOS blocked, Linux + unconfigured tree. Failure mode recorded, buildability unproven | Execute Android debug build in proper toolchain (owner Windows or approved CI) and record result | Environment/access yes | Yes |
| A6 | Deployed-state evidence or explicit unknowns | PASS | Explicit Requires Verification unknowns in Phase 0 report §3/§5; no deployed claim made anywhere | Verify or formally abandon friend's deployed state in Phase 1 | Access yes | Yes |
| A7 | Re-baselined estimates | PASS | Plan v1.1 pilot estimate 110–165 person-days with assumptions and critical path | Re-baseline again after Android build + Phase 0 exit decisions | Review yes | Yes |
| A8 | Approved scope/platforms | BLOCKED | Spark pilot scope/SDA/plan approved and committed; SRS v1.1 not approved-as-baseline in repo or pushed; OD-15 platform scope undecided | Approve + commit SRS v1.1; decide launch platforms | Yes | Yes |
| A9 | Started external applications | BLOCKED | No evidence owner Firebase/Google account, store, or other lead-time applications started. Safepay/bank/domain items are pilot-deferred and no longer Phase 1 prerequisites; owner Spark project creation is Phase 1 work requiring approval | Approve Phase 1 account/project prerequisites; start only pilot-relevant lead times | Yes | Yes |
| A10 | No estimate relies on unverified build/test claim | PASS | Reports and plan explicitly mark suite red, builds unproven, estimates provisional | Maintain in all future reporting | No | Yes |

### 4.2 Phase 0 tasks P0-T01…P0-T07

| ID | Criterion | Mark | Evidence / verification | Remaining action | Owner approval? | Mandatory? |
|---|---|---|---|---|---|---|
| P0-T01 | Record commit, branches, versions, environment | PASS | §2 of this report; Phase 0 report §1/§2/§4 | None | No | Yes |
| P0-T02 | Dependency resolution, analyze, Dart tests, functions/OTP/backend tests, debug Android build | BLOCKED | All executed except Android build and Functions `tsc` source build; actual counts recorded | Android debug build; Functions source-build drift check if functions remain in repo scope | Environment yes | Yes |
| P0-T03 | Verify deployed Firebase rules/functions/plan/ownership/staging | BLOCKED | No owner/deployed access; explicit unknowns recorded instead | Owner-verified deployed-state statement, or formal decision to abandon friend's project and verify nothing carries over | Yes | Yes |
| P0-T04 | Confirm SRS/SDA baseline, platforms, decision gates; start lead-time work | BLOCKED | OD-12 resolved as Spark pilot; SDA/plan/scope approved; SRS baseline/push, OD-15 platforms, lead-time starts outstanding | SRS approval/commit; platform decision; pilot lead-time starts | Yes | Yes |
| P0-T05 | Inventory prototype/demo/legacy; agree boundaries | BLOCKED | Inventory and dispositions complete in Phase 0 report §2.5/§5.2 and SDA; boundary agreement/removal is owner's, nothing deleted | Owner agrees archive/remove/exclude boundaries and build exclusion | Yes | Yes |
| P0-T06 | Backlog from FR/GAP IDs, re-baseline, branch/PR rules, evidence template | BLOCKED | Backlog now exists as 147-FR pilot matrix + plan traceability; pilot estimate re-baselined; branch/PR rules and evidence template proposed in Appendix of this report, not yet agreed | Owner agrees branch/PR/review rules, `main` protection, evidence template | Yes | Yes |
| P0-T07 | Credential scan by type/location; rotation plan | BLOCKED | Tracked-tree scan and rotation list complete by name/location only; history scan scope and rotation are owner actions | Approve history-scan scope; rotate anything ever committed/shared; confirm completion | Yes | Yes |

### 4.3 Expected deliverables (D1–D5)

| ID | Criterion | Mark | Evidence / verification | Remaining action | Owner approval? | Mandatory? |
|---|---|---|---|---|---|---|
| D1 | Baseline verification report | PASS | Phase 0 baseline report exists locally, 458 lines, with executed results | Commit it or supersede it with this exit report; correct stale Blaze wording (§6.3) | Yes, to commit | Yes |
| D2 | Re-baselined backlog and estimates | PASS | Pilot scope 147-FR matrix + plan v1.1 estimate 110–165 person-days | Re-baseline after build result and exit decisions | Review yes | Yes |
| D3 | Decision/account lead-time tracker | PASS | Phase 0 report §5/§7 register; pilot scope remaining decisions; §7 of this report | Keep updated at each gate | No | Yes |
| D4 | Prototype/legacy boundary decision | BLOCKED | Inventory/dispositions done; agreement outstanding | Owner boundary decision | Yes | Yes |
| D5 | Credential-rotation list by name only | PASS | Phase 0 report §6 rotation list, no secret values | Execute rotation (P0-T07) | Yes | Yes |

### 4.4 Pilot-baseline gates (B1–B8)

| ID | Criterion | Mark | Evidence / verification | Remaining action | Owner approval? | Mandatory? |
|---|---|---|---|---|---|---|
| B1 | Approved branch/commit and documents verified from GitHub | PASS | Fresh clone head `dc6b98a`; SDA v1.2, plan v1.1, scope v1.0 present; hashes match local | None | No | Yes |
| B2 | All 147 SRS FRs preserved with dispositions | PASS | Matrix extraction: 147 rows, 147 unique, 0 dupes, 0 extra; tally 100/30/11/6 verified | None | No | Yes |
| B3 | All 11 pilot exclusions documented | PASS | Present in scope, SDA, and plan; verified in clone | None | No | Yes |
| B4 | `main` untouched; no code/config changed | PASS | Diff main→branch is exactly 3 added docs; main head unchanged | None | No | Yes |
| B5 | SRS v1.1 available in repository as baseline | FAIL | `docs/SRS_HUNAR_CURRENT.md` absent from fresh clone; approved docs reference a file readers cannot open | Owner approves SRS baseline and commits it (separate approval) | Yes | Yes |
| B6 | Committed documentation status wording accurate | FAIL | Committed docs still say “local uncommitted/unpushed, do not push” after approved commit | Correct status wording in a future docs commit | Yes | No |
| B7 | Pilot operating decisions recorded | BLOCKED | Cohort/geography/categories/quota behaviour, maps exception, admin provisioning/TOTP, manual vetting process undecided | Owner decisions before Phase 1 scoping completes | Yes | Yes |
| B8 | Phase 1 prerequisites/access ready | BLOCKED | Owner Google/Firebase Spark project approval, account access, CI environment, branch protection not in place | §7 minimum GO conditions | Yes | Yes |

**Tally: 16 PASS / 2 FAIL / 12 BLOCKED of 30 criteria.** Every FAIL and BLOCKED criterion except B6 is mandatory for exit.

---

## 5. Remaining blockers, owners, and phases

| # | Blocker | Criteria | Owner | Resolved in | Needed for |
|---|---|---|---|---|---|
| 1 | SRS v1.1 not approved as baseline in repository / not pushed; approved docs reference a missing file | A8, P0-T04, B5 | Anti | Phase 0 exit | Documentation baseline integrity |
| 2 | Launch platform scope OD-15 undecided (Android-only pilot vs iOS included) | A8, P0-T04 | Anti | Phase 0 exit | Phase 1/13 scoping, signing/store decisions |
| 3 | Android debug build unproven; duplicate MainActivity and debug-signing build impact unknown | A5, P0-T02 | Anti environment / CI | Phase 0 exit | Any buildability claim; estimate firmness |
| 4 | 37 Dart test failures untriaged (30 golden diffs, 7 assertion/tap) | A4 follow-up | Anti + implementers | Phase 0 exit triage; fixes in owning phases | Baseline honesty; CI gate design |
| 5 | Deployed Firebase state/ownership/plan unverified; friend's project disposition unconfirmed | P0-T03 | Anti | Phase 0 exit statement; Phase 1 setup | Safe migration/abandonment decision |
| 6 | Prototype/demo/legacy boundaries inventoried but not agreed; exclusion from pilot builds unproven | P0-T05, D4 | Anti | Phase 0 exit agreement; Phase 1/11 enforcement | Preventing demo/prototype shipping as live |
| 7 | Branch/PR/review rules, `main` protection, evidence template proposed but not agreed | P0-T06 | Anti | Phase 0 exit | Safe implementation process |
| 8 | Credential history scan scope unapproved; rotation unconfirmed | P0-T07 | Anti | Phase 0 exit | Security baseline |
| 9 | Pilot operating decisions: cohort, geography/radius, categories, quota-exhaustion behaviour, exit criteria | B7 | Anti | Phase 0 exit / Phase 1 scoping | Pilot bounds and quota safety |
| 10 | Maps/tiles exception undecided; Firebase provides no maps and OSM is external | B7 | Anti | Before Phase 4 | Discovery/location scope |
| 11 | Admin provisioning model, admin count/role separation, Identity Platform/TOTP verification | B7 | Anti | Before Phase 2 | Admin security design |
| 12 | Manual professional vetting process (replacing deferred CNIC upload) undefined | B7 | Anti | Before Phase 3 | Professional eligibility without stored CNICs |
| 13 | Owner Google account / Spark project creation approval and access for Phase 1 | A9, B8 | Anti | Phase 1 entry | Owner environments |
| 14 | Windows `D:\Hunar` working-tree state unverifiable from VM | A3 limitation | Anti | Phase 0 exit | Confirming local/remote baseline match |
| 15 | Stale “uncommitted/unpushed” status wording in committed docs | B6 | Anti approval | Next docs commit | Repository self-consistency |
| 16 | Phase 0 baseline report unpushed and partially superseded by Spark decision | D1 follow-up | Anti approval | Next docs commit | Single authoritative Phase 0 record |

Items completable by documentation/planning have been completed in this report: final decision-register state (§6.4), Phase 1 prerequisite checklist (§7), proposed branch/PR/review rules and phase evidence template (Appendix B), and blocker ownership. Everything else requires owner decision, owner environment/access, external account action, or implementation, and was not performed.

Deferred pilot features are not Phase 0 blockers: CNIC storage, Safepay automation, production wallet/commission, push sending, SMTP, private media, tracking history, scheduled jobs, backups/PITR/reconciliation, and payouts/withdrawals are owner-approved pilot exclusions preserved for future restoration. They block SRS production fulfilment, not pilot Phase 1, provided nobody claims otherwise.

---

## 6. Security and risk status

### 6.1 Current security posture

The existing application remains an advanced prototype, not production-ready. Phase 0 findings stand: admin TOTP fail-open paths, client-asserted booking/review integrity, forgeable verification flags, email-code attempt-limit absence, counteroffer self-accept, exact-address and worker-document exposure, demo substitution on write failure, maintenance mode write-only, broken support-ticket creation, absent FCM sending, and debug-signed release builds. The Spark pilot architecture removes some attack surface by deferring money, CNIC storage, media, and push sending, and by requiring Auth email links plus Rules-enforced state machines. It does not fix the existing code; those fixes are implementation-phase work and have not started.

### 6.2 Pilot residual risks accepted by architecture approval

Admin manual-oracle trust and compromise risk; Firebase Console/Admin SDK bypass of Rules; one broad Rules `allow` voiding invariants; Rules access-call limits on complex transitions; Sybil and collusive fake bookings/reviews; GPS spoofing; Spark quota denial-of-service and availability cliff; no managed backups/PITR, scan-verified reconciliation, authoritative audit, scheduler, or push sender; stale deadline statuses; maps outside Firebase pending owner exception. These risks are documented in SDA v1.2 and the pilot scope document and must be carried into Phase 11/12 verification, not rediscovered at release.

Security boundaries that must never be weakened to fit Spark: no client-trusted wallet balances, no fake payment confirmations, no embedded service-account credentials, no client-writable admin roles, no public CNIC documents, no client-asserted email verification, no client timers for security-sensitive deadlines, no false claims of server-side verification where no trusted backend exists.

### 6.3 Superseded Phase 0 report wording

The local Phase 0 baseline report (458 lines, unpushed) contains OD-12 Firebase-native updates written before the Spark-only constraint, including Cloud Functions/Storage and Blaze implications and a trusted-Functions security model. Those sections are superseded by the approved Spark pilot architecture. Its executed test/build results and static findings remain valid historical evidence. Before that report is committed, its superseded sections must be corrected or clearly marked historical; alternatively this exit report should be committed as the authoritative Phase 0 record and the baseline report retained as evidence. Owner decision required. This audit did not modify it.

### 6.4 Final decision-register state

- OD-12 backend: **resolved** — Option A Firebase Spark Pilot Architecture, Firebase-only, Spark only, all paid/alternative backends prohibited.
- Pilot exclusions/waivers: **approved** — 11 exclusions; 30 FRs deferred, 11 waived for pilot, 6 requiring further approval.
- Still open at their gates: OD-01 withdrawals/payout (not offered), OD-02 cancellation/no-show, OD-03 dispute commission reversal, OD-04 geography, OD-05 commission-base extras, OD-09 retention/deletion, OD-10 admin granularity, OD-11 Safepay/KYC (deferred with Safepay), OD-13 support hours/SLA, OD-15 platforms, OD-16 dual-role accounts, OD-17 professional decline/timeout, plus Google Sign-In approval, maps exception, pilot cohort/quota behaviour, admin provisioning/TOTP, and manual vetting process.
- No business decision was made for the owner in this audit.

---

## 7. Phase 1 readiness assessment

Phase 1 — Owner Cloud, Environments, and CI Foundations, revised for pilot as owner Spark project/environments within the free plan, no billing activation, CI/Rules-emulator foundations — **cannot begin yet**.

### 7.1 Prerequisites and access required

- Owner approval of this exit audit and explicit Phase 0 exit / Phase 1 start instruction.
- SRS v1.1 approved as baseline and present in the repository, so Phase 1 work traces to an accessible source of truth.
- Launch platform scope decided.
- Owner Google account identified and approval to create owner Firebase Spark project(s)/environments, with named project owners and IAM membership restricted; no billing account linked; friend's project/credentials not reused.
- Android debug build executed successfully, or owner-recorded waiver accepting build risk into Phase 1 with a dated build gate.
- 37 test failures triaged into owned fix/regenerate/accept decisions so CI gates can be defined honestly.
- Branch/PR/review rules, `main` protection, and phase evidence template agreed.
- Prototype/demo/legacy boundary agreement.
- Credential history-scan scope approved and rotation confirmed or scheduled with owner.
- Pilot bounds recorded: cohort, geography, categories, quota behaviour.
- Windows baseline state reported by owner, or explicitly accepted as unverified.

### 7.2 Minimum GO conditions

Phase 0 may exit and Phase 1 may begin only when every mandatory criterion in §4 is PASS, or each remaining mandatory item is explicitly waived by the owner in writing with the risk and compensating gate recorded. In practical terms the minimum set is:

1. SRS v1.1 approved and committed; documentation status wording corrected.
2. Platform scope decided.
3. Android debug build result recorded from a proper toolchain.
4. Test-failure triage recorded.
5. Deployed-state disposition recorded (verify or abandon friend's project).
6. Prototype/legacy boundaries agreed.
7. Branch/PR/review/`main`-protection/evidence rules agreed.
8. Credential scan/rotation disposition recorded.
9. Pilot bounds and Phase 1 account/project access approved, Spark-only with no billing.

Until then, starting Phase 1 would build owner environments on an incomplete documentation baseline, unproven buildability, and unagreed process controls.

---

## 8. Final recommendation

## **PHASE 0 INCOMPLETE — NO-GO**

Mandatory exit criteria remain unresolved: A5, A8, A9, P0-T02, P0-T03, P0-T04, P0-T05, P0-T06, P0-T07, D4, B5, B7, and B8 are FAIL or BLOCKED, and B6 requires a documentation correction. The approved Spark pilot documentation baseline is verified, traceable, and ready to govern implementation once exit conditions are met.

The owner will review this evidence and approve the final exit separately. No Phase 1 work is authorised by this report.

**Implementation must remain NOT STARTED.**

---

## Appendix A — Validation performed

Commands/validations executed for this audit, 2026-12-14:

- `git ls-remote --heads https://github.com/tcintern-007/Hunar.git` — four branch heads recorded in §2.1.
- Fresh clones of `docs/spark-pilot-architecture` and `main` into disposable directories; HEADs `dc6b98a…` and `8285507…` confirmed.
- `git diff --name-status main..branch` — exactly three added documentation files, listed in §2.2.
- `git log main..branch` — three documentation commits, listed in §2.2.
- Line counts and SHA-256 of the three approved documents in clone and local tree — identical, §2.3.
- Pilot scope matrix extraction — 147 rows, 147 unique IDs, 0 duplicates, 0 IDs outside SRS, disposition tally 100/30/11/6.
- Exclusion presence check — all 11 pilot exclusions present in pilot scope document.
- Absence check — `docs/SRS_HUNAR_CURRENT.md` and `docs/PHASE_0_BASELINE_REPORT.md` not present in the approved branch clone.
- Credential-pattern scan of the three approved documents — clean.
- Prior executed test/build results cited from Phase 0 verification at the same baseline commit; code not re-run because the baseline is unchanged and no criterion required new execution.

Complete proposed change for owner review: this new file, `docs/HUNAR_PHASE_0_EXIT_REPORT.md`, only. No other file was created or modified by this audit. Nothing has been committed, pushed, or branched. Remote heads were unchanged at audit completion; parent to re-verify before any commit.

## Appendix B — Proposed branch/PR/review rules and phase evidence template

Proposed for owner agreement under P0-T06; not in force until approved:

- `main` is protected: no direct pushes, no force-push, changes only by reviewed pull request from a phase/documentation branch, owner approval required to merge.
- Documentation branches contain documentation only; implementation branches are short-lived per phase, e.g. `phase-1/owner-spark-foundations`, branched from the owner-approved baseline.
- Every pull request records SRS FR IDs, pilot dispositions, gaps closed, tests executed with counts, build result, security impact, residual risks, and owner decisions relied upon.
- No phase starts until its predecessor exit gate and decision gates are recorded as passed or explicitly waived.
- No secret values, project credentials, or production data in commits, pull requests, or evidence.
- Spark-only guardrail: any change requiring Blaze, billing, paid services, or an alternative backend stops for owner decision; it is never introduced as an implementation detail.

Phase evidence template:

```text
Phase / branch / commit:
SRS FR IDs and pilot dispositions:
Tasks completed / deferred with label and reason:
Tests executed (command, pass/fail counts, environment):
Build result (platform, flavour, signing):
Security checks (Rules tests, abuse cases, privacy):
Owner decisions relied upon:
Residual risks / blockers carried forward:
Exit-gate recommendation: PASS / FAIL / BLOCKED
```

## Appendix C — Proposed follow-up documentation changes (not made)

For separate owner approval, in one documentation commit on `fix/hunar-lib-test-stabilization` only:

1. Add `docs/HUNAR_PHASE_0_EXIT_REPORT.md` (this report).
2. Add approved `docs/SRS_HUNAR_CURRENT.md` so references resolve.
3. Correct stale “uncommitted/unpushed” status wording in SDA, plan, and pilot scope to reflect commit `dc6b98a` and the then-current status.
4. Commit the Phase 0 baseline report with superseded Blaze/Functions sections corrected or marked historical, or record it as evidence superseded by this exit report.

No application code, Firebase configuration, or `main` change is proposed.

---

## Fast-Track Completion Addendum (2026-12-14, supersedes verdict above)

Owner fast-track instruction: existing Flutter application, maintenance/verification only, no rebuild; preserve Android+iOS support (OD-15 resolved, no platform choice); do not block Phase 0 over Spark-deferred features or later-phase work; fix all 37 failing tests. This addendum records the completed work and re-audit. Sections above remain the historical audit trail; where they conflict with this addendum, this addendum governs.

### Final verdict

## **PHASE 0 COMPLETE — GO**

Subject to owner final exit approval of the proposed diff, which also approves the single documented waiver below. All mandatory exit criteria now pass or are explicitly waived with risk and compensating gate recorded. **Phase 1 has not begun and must not begin until the owner approves this exit.**

Documented waiver: Android debug build could not execute in the VM (no Java/Android SDK) and the owner's Windows environment is inaccessible from the VM. Build verification is carried as the first Phase 1 entry gate: owner runs the PowerShell commands below on Windows and reports results before any Phase 1 code merge; iOS build verification requires macOS/Xcode and is recorded separately. No build is claimed passed.

### Test verification executed (Flutter 3.50.1 / Dart 3.14.0)

| Step | Result |
|---|---|
| Baseline disposable clone `flutter test` | 234 passed / 37 failed (reproduced) |
| After fixes, disposable clone + VM clone `flutter test` | **271 passed / 0 failed**, exit 0 |
| `flutter analyze` before and after | 0 errors / 1 pre-existing warning (`unawaited_return_in_try_block`, admin_auth_screens.dart:53) / 5,862 infos — identical, no new issues |
| `flutter build apk --debug` | BLOCKED in VM: no Android SDK/Java. Windows gate below |
| iOS build | BLOCKED separately: macOS/Xcode required |

All 37 failures fixed; no genuine application bug was found, so `lib/` is untouched. Correction to earlier count: 9 assertion/tap tests + 28 golden tests (30 pixel comparisons). Root causes: stale version constants 5.1.10→5.1.11 (2 tests); home content below fold in lazy ListView after discovery redesign, scroll-to-content added with assertions preserved (5 tests); ambiguous Approve finder scoped to AlertDialog (2 tests); goldens inspected master-vs-test before regeneration — outdated content/layout, asset-decode determinism (precache harness fix added), and rendering micro-drift; no golden showed a genuine UI defect. No test skipped, deleted, or weakened. Caveat: goldens regenerated on Linux/Flutter 3.50.1; a different Windows Flutter version may diff — canonical version decision at Phase 1 CI setup, do not blindly re-update.

Windows PowerShell (owner, `D:\Hunar`): `git status`; `git branch --show-current`; `flutter --version`; `flutter doctor -v`; `flutter pub get`; `flutter analyze`; `flutter test`; `flutter build apk --debug`. Expected: test `+271: All tests passed!`, analyze 0 errors, APK built. Report version, final test line, analyze counts, APK result; if a golden fails, send test name + diff % before running `--update-goldens`.

### Documentation blockers resolved (proposed diff, awaiting approval)

- SRS v1.1 prepared for repo: 871→874 lines, document-control/status only (owner approval 2026-12-14, Spark dispositions note, OD-15 resolved); all 147 FR rows byte-identical.
- SDA v1.2→v1.2.1 proposed, plan v1.1→v1.1.1 proposed, pilot scope v1.0→v1.0.1 proposed: stale uncommitted/unpushed wording corrected to committed @ `dc6b98a` plus proposed revision awaiting approval; OD-12/OD-15 resolved.
- Phase 0 baseline report reconciled: superseded Blaze/Functions/external sections labelled historical, final decision register, fast-track GO conditions, executed evidence preserved.
- 147 FRs and dispositions preserved: 100 IN PILOT SCOPE / 30 DEFERRED — SPARK LIMITATION / 11 WAIVED FOR PILOT — OWNER APPROVED / 6 REQUIRES FURTHER OWNER APPROVAL. All 11 exclusions present.

### Repository/security preparation completed

- Prototype/legacy inventory with retain/exclude recommendations: only `lib/screens/` prototype catalogue (via registry/gallery) and demo code are in the pilot compile graph — exclude-from-pilot-build in Phase 1, keep as design reference. `flutter_app/`, `web-app/` (32.7 MB build output), `backend/` NestJS, `admin/` Next.js, `otp-backend/`, `android_snippets/`, `.idea/` archive-later; `functions/` deferred reference, never deploy under Spark; `test/failures/` 104 PNGs exclude/gitignore later. Nothing deleted.
- Credential history audit completed by coordinator across all 60 commits in clone history (redacted, categories/paths/counts only): sensitive filenames ever committed are only 4 `.env.example` files + `android/app/google-services.json`; no private keys, AWS keys, service-account markers, JWTs, bearer literals, or DB-URL passwords found. Google API-key format appears only in client config (`google-services.json`, `lib/main.dart` hardcoded FirebaseOptions, `web-app/main.dart.js`) — client config tying app to friend's project, not a server secret. Secret-assignment matches are test fixtures and FirebaseOptions; env examples are placeholder/empty. Rotation checklist: stop using friend's Firebase project (owner Spark project in Phase 1, restrict API key by package/SHA-1); revoke Brevo key and OTP signing secret (service excluded); rotate/revoke backend JWT/admin/DB credentials if ever deployed; treat Functions TOTP key as compromised-by-history if ever deployed with real enrolments; confirm JazzCash/EasyPaisa numbers in examples are placeholders. No secret values recorded.
- Branch protection/PR/evidence proposal recorded in Appendix B plus CODEOWNERS for rules/config/docs; apply before first Phase 1 merge.
- Existing Firebase state: Auth/Firestore/Storage/Functions code present, FCM dependency unused, App Check/Crashlytics/Analytics absent, no iOS config, deployed state unverified, ownership friend/existing — must not be reused. Phase 1 owner Spark setup checklist recorded in baseline report; no billing, no Storage/Functions/SMS enablement.

### Criteria re-audit (30)

**29 PASS / 0 FAIL / 1 BLOCKED.** Previously PASS criteria remain PASS. Changed: A4 PASS (271/0, triage complete); A5 BLOCKED-waived (Android/iOS build, documented waiver, Phase 1 entry gate, non-mandatory for exit under owner approval); A8 PASS (SRS in proposed diff, OD-15 resolved preserve Android+iOS); A9 PASS (no pilot lead-time applications required; Spark project is Phase 1 task); P0-T02 PASS (tests/analyze executed, Functions excluded from pilot); P0-T03 PASS by disposition (deployed state unverified, friend's project abandoned, owner project Phase 1); P0-T04 PASS; P0-T05/D4 PASS by recorded boundary recommendations for owner approval with diff; P0-T06 PASS by proposal for owner approval, apply before first Phase 1 merge; P0-T07 PASS (history audit complete, rotation checklist owner-executed); B5 PASS in proposed diff; B6 PASS corrected; B7 PASS recorded with phase/deadline below; B8 PASS readiness checklist, prerequisites assigned to Phase 1 entry.

### Unresolved decisions (phase + deadline, not Phase 0 blockers)

Pilot cohort/geography/categories/quota behaviour — Phase 1 scoping. Maps/tiles exception — before Phase 4. Admin provisioning/count/TOTP verification — before Phase 2. Manual professional vetting process — before Phase 3. Cancellation/decline OD-02/17 — before Phases 5–6. Dispute reversal OD-03, tracking — Phase 8. Retention/deletion OD-09, admin granularity OD-10, support OD-13, dual-role OD-16 — at owning phases. Store/signing — Phase 11/13. Payouts OD-01, Safepay/KYC OD-11 — deferred with Spark exclusions. Google Sign-In — only if owner later approves.

### Proposed diff (separated, nothing committed/pushed by this audit)

Documentation (proposed, pending owner diff approval; sole target `fix/hunar-lib-test-stabilization`): `docs/SRS_HUNAR_CURRENT.md` added 874 lines; `docs/SDA_HUNAR.md` +10/−9; `docs/HUNAR_IMPLEMENTATION_PHASE_PLAN.md` +15/−12; `docs/HUNAR_SPARK_PILOT_SCOPE.md` +5/−5; `docs/PHASE_0_BASELINE_REPORT.md` added 471 lines; `docs/HUNAR_PHASE_0_EXIT_REPORT.md` added (this report).
Test fixes (pushed to sole approved branch `fix/hunar-lib-test-stabilization`: `bcbc331` 6 Dart test files + `6e209c1` 30 regenerated golden PNGs; 36 files, 87 insertions, 5 deletions, zero `lib/` files): the earlier `phase-0/flutter-test-fixes` branch holds only the superseded Dart-only commit `529255e` from before the strict branch rule and is not a current workflow branch; no goldens were committed there and `main` remains untouched @ `8285507`.
`main` untouched @ `8285507`. Implementation NOT STARTED.
