"use strict";
const { test } = require("node:test");
const assert = require("node:assert/strict");
const crypto = require("node:crypto");
const {
  base32Encode, base32Decode, generateTotpSecret, totpCode, verifyTotp,
  generateBackupCodes, hashBackupCode, matchBackupCode,
  encryptSecret, decryptSecret,
} = require("../lib/totp");
const { setupCodeMatches, canClaim, OWNER_SETUP_CODE_SHA256 } = require("../lib/setupCode");

// RFC 6238 Appendix B: secret is the ASCII string "12345678901234567890".
const RFC_SECRET_B32 = "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ";

test("base32 round-trips and matches the RFC secret encoding", () => {
  assert.equal(base32Encode(Buffer.from("12345678901234567890", "ascii")), RFC_SECRET_B32);
  assert.equal(base32Decode(RFC_SECRET_B32).toString("ascii"), "12345678901234567890");
  // Lowercase / spaces / padding are accepted.
  assert.equal(base32Decode("gezd gnbv gy3t qojq gezd gnbv gy3t qojq====").toString("ascii"),
    "12345678901234567890");
  const random = crypto.randomBytes(20);
  assert.deepEqual(base32Decode(base32Encode(random)), random);
});

test("generated secrets are 160-bit (32 base32 chars)", () => {
  const s = generateTotpSecret();
  assert.equal(s.length, 32);
  assert.equal(base32Decode(s).length, 20);
});

// RFC 6238 vectors are 8-digit; we use the low 6 digits.
test("RFC 6238 test vectors (6-digit)", () => {
  assert.equal(totpCode(RFC_SECRET_B32, 59 * 1000), "287082");        // 94287082
  assert.equal(totpCode(RFC_SECRET_B32, 1111111109 * 1000), "081804"); // 07081804
  assert.equal(totpCode(RFC_SECRET_B32, 1234567890 * 1000), "005924"); // 89005924
  assert.equal(totpCode(RFC_SECRET_B32, 2000000000 * 1000), "279037"); // 69279037
});

test("verifyTotp accepts the current step and +/-1 window", () => {
  const t = 1234567890 * 1000;
  const step = Math.floor(t / 30000);
  assert.equal(verifyTotp(RFC_SECRET_B32, totpCode(RFC_SECRET_B32, t), t, -1), step);
  assert.equal(verifyTotp(RFC_SECRET_B32, totpCode(RFC_SECRET_B32, t - 30000), t, -1), step - 1);
  assert.equal(verifyTotp(RFC_SECRET_B32, totpCode(RFC_SECRET_B32, t + 30000), t, -1), step + 1);
});

test("verifyTotp rejects codes outside the window and malformed codes", () => {
  const t = 1234567890 * 1000;
  assert.equal(verifyTotp(RFC_SECRET_B32, totpCode(RFC_SECRET_B32, t - 60000), t, -1), null);
  assert.equal(verifyTotp(RFC_SECRET_B32, totpCode(RFC_SECRET_B32, t + 60000), t, -1), null);
  assert.equal(verifyTotp(RFC_SECRET_B32, "12345", t, -1), null);
  assert.equal(verifyTotp(RFC_SECRET_B32, "abcdef", t, -1), null);
  assert.equal(verifyTotp(RFC_SECRET_B32, "", t, -1), null);
});

test("verifyTotp replay protection: a used step can never verify again", () => {
  const t = 1234567890 * 1000;
  const code = totpCode(RFC_SECRET_B32, t);
  const step = verifyTotp(RFC_SECRET_B32, code, t, -1);
  assert.notEqual(step, null);
  // Same code, same moment, after recording lastUsedStep.
  assert.equal(verifyTotp(RFC_SECRET_B32, code, t, step), null);
  // The previous step's code is also dead once a later step was used.
  assert.equal(verifyTotp(RFC_SECRET_B32, totpCode(RFC_SECRET_B32, t - 30000), t, step), null);
  // The next step's code still works.
  assert.equal(verifyTotp(RFC_SECRET_B32, totpCode(RFC_SECRET_B32, t + 30000), t, step), step + 1);
});

test("backup codes: 8 unique codes, hash-only storage, single use", () => {
  const codes = generateBackupCodes(8);
  assert.equal(codes.length, 8);
  assert.equal(new Set(codes).size, 8);
  for (const c of codes) assert.match(c, /^[A-Z2-9]{4}-[A-Z2-9]{4}$/);
  const entries = codes.map((c) => ({ hash: hashBackupCode(c), used: false }));
  // Stored form never contains the plaintext.
  assert.ok(!JSON.stringify(entries).includes(codes[0].replace("-", "")));
  const idx = matchBackupCode(entries, codes[3].toLowerCase());
  assert.equal(idx, 3);
  entries[idx].used = true; // what adminTotpVerify does in its transaction
  assert.equal(matchBackupCode(entries, codes[3]), -1); // single-use
  assert.equal(matchBackupCode(entries, "AAAA-AAAA"), -1);
  // Hyphen/case variations of a live code still match.
  assert.equal(matchBackupCode(entries, codes[0].replace("-", "").toLowerCase()), 0);
});

test("secret encryption round-trips and fails with the wrong key", () => {
  const key = crypto.randomBytes(32);
  const encoded = encryptSecret(RFC_SECRET_B32, key);
  assert.ok(!encoded.includes(RFC_SECRET_B32));
  assert.equal(decryptSecret(encoded, key), RFC_SECRET_B32);
  assert.throws(() => decryptSecret(encoded, crypto.randomBytes(32)));
});

test("setupCodeMatches accepts only the code behind the hash", () => {
  const hash = crypto.createHash("sha256").update("correct horse").digest("hex");
  assert.equal(setupCodeMatches("correct horse", hash), true);
  assert.equal(setupCodeMatches("wrong horse", hash), false);
  assert.equal(setupCodeMatches("", hash), false);
  assert.equal(setupCodeMatches("correct horse", "not-a-hash"), false);
  // The baked-in owner hash is a well-formed SHA-256 hex digest.
  assert.match(OWNER_SETUP_CODE_SHA256, /^[0-9a-f]{64}$/);
  assert.equal(setupCodeMatches("anything-else", OWNER_SETUP_CODE_SHA256), false);
});

test("canClaim: claim allowed only before any owner/superAdmin exists", () => {
  assert.equal(canClaim({ ownerExists: false, superAdminExists: false }), true);
  assert.equal(canClaim({ ownerExists: true, superAdminExists: false }), false);
  assert.equal(canClaim({ ownerExists: false, superAdminExists: true }), false);
  assert.equal(canClaim({ ownerExists: true, superAdminExists: true }), false);
});
