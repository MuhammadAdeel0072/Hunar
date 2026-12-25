// Runs the compiled functions against the Firestore emulator only.
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';

if (!process.env.FIRESTORE_EMULATOR_HOST) {
  throw new Error('These tests write data. Run them with the Firestore emulator (npm run test:emulator).');
}

/** Each test file uses its own demo- project, so files cannot affect each other. */
export function setup(name) {
  const projectId = `demo-hunar-${name}`;
  process.env.GCLOUD_PROJECT = projectId;
  process.env.GOOGLE_CLOUD_PROJECT = projectId;
  // The emulator sets this to its own project, which would win over the two above.
  process.env.FIREBASE_CONFIG = JSON.stringify({ projectId });
  const require = createRequire(import.meta.url);
  const functions = require('../lib/index.js');
  const { db } = require('../lib/shared/app.js');

  const clear = async () => {
    const res = await fetch(`http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${projectId}/databases/(default)/documents`, { method: 'DELETE' });
    assert.equal(res.status, 200);
  };
  const put = async (docs) => {
    for (const [path, data] of Object.entries(docs)) await db.doc(path).set(data);
  };
  const read = async (path) => (await db.doc(path).get()).data();
  const list = async (name) => (await db.collection(name).get()).docs
    .map((d) => ({ id: d.id, ...d.data() }));
  /** Everything stored, to prove that a refused call changed nothing. */
  const snapshot = async () => {
    const all = {};
    for (const c of await db.listCollections()) all[c.id] = await list(c.id);
    return JSON.stringify(all);
  };
  const call = (fn, data, auth) => functions[fn].run({ data, auth, rawRequest: {}, acceptsStreaming: false });
  /** Asserts the error code and that no document changed. */
  const refused = async (code, run) => {
    const before = await snapshot();
    await assert.rejects(run, (e) => { assert.equal(e.code, code, e.message); return true; });
    assert.equal(await snapshot(), before);
  };
  return { functions, db, clear, put, read, list, call, refused };
}

export const admin = (uid, role = 'superAdmin', modules) => ({
  uid,
  token: {
    adminRole: role, firebase: { sign_in_second_factor: 'totp' },
    ...(modules ? { adminModules: modules } : {}),
  },
});
