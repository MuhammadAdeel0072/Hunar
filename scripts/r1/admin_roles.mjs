#!/usr/bin/env node
// Lists, adds, limits and disables administrators (FR-ADM-035). Only the owner
// runs this; the app can never give administrator access. See README.md.
import { fileURLToPath } from 'node:url';
import { functionsRequire, openApp, parseArgs } from '../r0/lib.mjs';

const { FieldValue } = functionsRequire('firebase-admin/firestore');

/** The modules in firestore.rules and functions/src/shared/auth.ts. */
export const MODULES = [
  'approvals', 'workers', 'payments', 'customers', 'users', 'bookings', 'requests', 'categories',
  'locations', 'support', 'moderation', 'reports', 'announcements', 'dashboard', 'analytics',
];

export async function listAdmins(auth) {
  const admins = [];
  let pageToken;
  do {
    const page = await auth.listUsers(1000, pageToken);
    for (const u of page.users) {
      const { adminRole, adminModules, adminPasswordOnly } = u.customClaims ?? {};
      if (!adminRole) continue;
      admins.push({
        uid: u.uid, email: u.email, role: adminRole, modules: adminModules ?? [], disabled: u.disabled === true,
        authenticator: (u.multiFactor?.enrolledFactors ?? []).length > 0, passwordOnly: adminPasswordOnly === true,
      });
    }
    pageToken = page.pageToken;
  } while (pageToken);
  return admins;
}

/**
 * action 'set' gives [role] with [modules]; 'disable' removes access and signs
 * the person out everywhere. The last active super administrator stays.
 */
export async function changeAdmin({ auth, db }, { action, uid, role, modules = [], passwordOnly = false, operator, reason }) {
  if (!operator) throw new Error('Name who runs this with --operator <admin uid>.');
  if (!reason) throw new Error('Give a reason with --reason "<text>".');
  if (!uid) throw new Error('Name the account with --uid <uid>.');
  if (action === 'set') {
    if (!/^[A-Za-z]{3,30}$/.test(role ?? '')) throw new Error('Name the role with --role, for example superAdmin or support.');
    const unknown = modules.filter((m) => !MODULES.includes(m));
    if (unknown.length) throw new Error(`Unknown modules: ${unknown.join(', ')}. Use: ${MODULES.join(', ')}.`);
    if (role !== 'superAdmin' && !modules.length) throw new Error('Name at least one module with --modules a,b.');
  }
  const user = await auth.getUser(uid);
  const others = (await listAdmins(auth)).filter((a) => a.uid !== uid && a.role === 'superAdmin' && !a.disabled);
  const wasSuper = user.customClaims?.adminRole === 'superAdmin';
  if (wasSuper && !others.length && (action === 'disable' || role !== 'superAdmin')) {
    throw new Error('This is the last active super administrator. Add another one first.');
  }
  const { adminRole, adminModules, adminPasswordOnly, ...rest } = user.customClaims ?? {};
  // Recorded first: access never changes without a trace.
  await db.collection('auditLog').add({
    action: action === 'set' ? 'admin_role_set' : 'admin_disabled', actorId: operator, target: `users/${uid}`, reason,
    before: { role: adminRole ?? null, modules: adminModules ?? [], passwordOnly: adminPasswordOnly === true },
    after: action === 'set' ? { role, modules, passwordOnly } : null,
    createdAt: FieldValue.serverTimestamp(),
  });
  if (action === 'set') {
    await auth.setCustomUserClaims(uid, {
      ...rest, adminRole: role, adminModules: modules, ...(passwordOnly ? { adminPasswordOnly: true } : {}),
    });
  } else {
    await auth.setCustomUserClaims(uid, rest);
    await auth.updateUser(uid, { disabled: true });
  }
  await auth.revokeRefreshTokens(uid);
}

async function main() {
  const [action, ...rest] = process.argv.slice(2);
  if (!['list', 'set', 'disable'].includes(action)) throw new Error('Use: admin_roles.mjs list | set | disable. See README.md.');
  const args = parseArgs(rest);
  const app = openApp(args);
  const auth = functionsRequire('firebase-admin/auth').getAuth(app);
  if (action === 'list') return console.table(await listAdmins(auth));
  await changeAdmin({ auth, db: functionsRequire('firebase-admin/firestore').getFirestore(app) }, {
    action, uid: args.uid, role: args.role, operator: args.operator, reason: args.reason,
    modules: typeof args.modules === 'string' ? args.modules.split(',').map((m) => m.trim()).filter(Boolean) : [],
    passwordOnly: args['password-only'] === true,
  });
  console.log('Done. The person must sign in again.');
}
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  main().catch((e) => { console.error(e.message); process.exitCode = 1; });
}
