# R1 data tools

Both need `npm ci` in `functions/` first. **A run on the live project needs the owner's approval each time.** Without `--live`, they refuse any project that is not a `demo-` emulator project. They use Google application default credentials; keep any service-account key outside this repository.

## Order of an R1 release

The new rules, the app and the data belong together. After a backup:

1. Turn on TOTP multi-factor authentication for the project (Firebase Authentication with Identity Platform).
2. Run the migration as a dry run, read the counts, then apply it.
3. Publish the app, then `firestore.rules` and `storage.rules`.
4. Set the minimum app version in Admin > System settings, so older versions ask for an update.
5. Every administrator signs in again and sets up an authenticator app. **Until then they have no access.** `--password-only` exempts one account (open decision OD-27).

## Migration

```
node scripts/r1/migrate.mjs --project <id> --live
node scripts/r1/migrate.mjs --project <id> --live --apply --operator <admin uid>
```

| Count | What changes |
|---|---|
| `addressesMadePrivate` | The exact address of a request moves to `requests/{id}/private/location`; the request keeps the area and a point rounded to about 1 km |
| `requestStatusesCorrected` | Requests still "booked" after their booking ended get the status that goes with the booking |
| `basePointsAndListsMadePrivate` | A professional's exact base point and lists of answered requests move to private documents |
| `mainTradesApproved` | An approved professional keeps the main trade only (decision D2), with a decision record. Other trades need an application |
| `ratingsRecalculated` | Averages count visible reviews only |
| `completedJobsCounted` | Completed bookings are added to the completed-job count on the profile |
| `tradesToReviewByHand` | Professionals whose main trade is no category, or who already applied for it. Nothing changes for them |

A second run changes nothing. It prints IDs and counts only. No wallet, ledger entry or commission is touched. To undo, restore the backup.

## Administrators

```
node scripts/r1/admin_roles.mjs list --project <id> --live
node scripts/r1/admin_roles.mjs set --project <id> --live --uid <uid> --role support --modules support,reports --operator <your uid> --reason "New colleague"
node scripts/r1/admin_roles.mjs disable --project <id> --live --uid <uid> --operator <your uid> --reason "Left the team"
```

`set` adds an administrator or replaces the role and modules. `disable` removes access, disables the account and signs it out. Both write an audit entry first. The last active super administrator cannot be removed or limited. Modules: see `MODULES` in the script; `superAdmin` has them all.
