// Shared by the R0 and R1 data tools. Nothing here prints names or contact details.
import { createRequire } from 'node:module';

/** The Admin SDK installed for functions/ (run `npm ci` there first). */
export const functionsRequire = createRequire(new URL('../../functions/package.json', import.meta.url));

/** Reads --name value pairs and --flags. */
export function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i++) {
    if (!argv[i].startsWith('--')) throw new Error(`Unexpected argument: ${argv[i]}`);
    const value = argv[i + 1];
    args[argv[i].slice(2)] = value === undefined || value.startsWith('--') ? true : argv[++i];
  }
  return args;
}

/**
 * Opens the project named with --project. A real project also needs --live,
 * so a forgotten emulator setting can never reach it by accident.
 */
export function openApp(args) {
  const projectId = args.project;
  if (typeof projectId !== 'string') throw new Error('Name the project with --project <id>.');
  const emulator = Boolean(process.env.FIRESTORE_EMULATOR_HOST);
  if (projectId.startsWith('demo-') !== emulator) {
    throw new Error(emulator
      ? 'The Firestore emulator is set, so use a demo- project.'
      : 'A demo- project needs FIRESTORE_EMULATOR_HOST.');
  }
  if (!emulator && args.live !== true) {
    throw new Error(`${projectId} is a live project. The owner must approve this run; then add --live.`);
  }
  const { initializeApp } = functionsRequire('firebase-admin/app');
  return initializeApp({ projectId }, `tools-${projectId}-${++opened}`);
}
let opened = 0;

/** The database of that project. */
export function openProject(args) {
  return functionsRequire('firebase-admin/firestore').getFirestore(openApp(args));
}

/** Reads a whole collection in pages, without photos and other large fields. */
export async function* all(db, name, fields) {
  let query = db.collection(name).orderBy('__name__').select(...fields).limit(500);
  for (;;) {
    const page = await query.get();
    yield* page.docs;
    if (page.size < 500) return;
    query = query.startAfter(page.docs.at(-1));
  }
}
