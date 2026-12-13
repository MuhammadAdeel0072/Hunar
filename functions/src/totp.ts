import * as crypto from "crypto";

/**
 * TOTP (RFC 6238) + backup-code + secret-encryption helpers.
 * Pure functions only (no Firestore/Auth), so they can be unit-tested
 * directly against the RFC test vectors. See functions/test/.
 */

const BASE32_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";

/** RFC 4648 base32, uppercase, no padding (authenticator-app convention). */
export function base32Encode(buf: Buffer): string {
  let bits = 0;
  let value = 0;
  let out = "";
  for (const byte of buf) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      out += BASE32_ALPHABET[(value >>> (bits - 5)) & 31];
      bits -= 5;
    }
  }
  if (bits > 0) out += BASE32_ALPHABET[(value << (5 - bits)) & 31];
  return out;
}

/** Accepts lowercase, spaces and padding, as users/authenticators produce. */
export function base32Decode(input: string): Buffer {
  const clean = input.toUpperCase().replace(/[\s=]/g, "");
  let bits = 0;
  let value = 0;
  const bytes: number[] = [];
  for (const ch of clean) {
    const idx = BASE32_ALPHABET.indexOf(ch);
    if (idx === -1) throw new Error(`Invalid base32 character: ${ch}`);
    value = (value << 5) | idx;
    bits += 5;
    if (bits >= 8) {
      bytes.push((value >>> (bits - 8)) & 0xff);
      bits -= 8;
    }
  }
  return Buffer.from(bytes);
}

/** 160-bit secret, base32-encoded (32 chars). */
export function generateTotpSecret(): string {
  return base32Encode(crypto.randomBytes(20));
}

function hotp(secretBytes: Buffer, step: number): string {
  const counter = Buffer.alloc(8);
  counter.writeBigUInt64BE(BigInt(step));
  const digest = crypto.createHmac("sha1", secretBytes).update(counter).digest();
  const offset = digest[digest.length - 1] & 0x0f;
  const binary =
    ((digest[offset] & 0x7f) << 24) |
    ((digest[offset + 1] & 0xff) << 16) |
    ((digest[offset + 2] & 0xff) << 8) |
    (digest[offset + 3] & 0xff);
  return String(binary % 1_000_000).padStart(6, "0");
}

export const TOTP_STEP_MS = 30_000;

export function totpStep(timeMs: number): number {
  return Math.floor(timeMs / TOTP_STEP_MS);
}

/** 6-digit code for a base32 secret at a point in time. */
export function totpCode(secret: string, timeMs: number): string {
  return hotp(base32Decode(secret), totpStep(timeMs));
}

/**
 * Verify a code with a +/-1 step window (clock skew). Returns the matched
 * step, or null. Replay protection: a step <= lastUsedStep is rejected, so
 * the same code can never be used twice.
 */
export function verifyTotp(
  secret: string,
  code: string,
  timeMs: number,
  lastUsedStep = -1,
): number | null {
  const clean = String(code).replace(/\s/g, "");
  if (!/^\d{6}$/.test(clean)) return null;
  let secretBytes: Buffer;
  try {
    secretBytes = base32Decode(secret);
  } catch {
    return null;
  }
  const current = totpStep(timeMs);
  for (const step of [current - 1, current, current + 1]) {
    if (step <= lastUsedStep) continue;
    const expected = hotp(secretBytes, step);
    if (crypto.timingSafeEqual(Buffer.from(expected), Buffer.from(clean))) {
      return step;
    }
  }
  return null;
}

// ---------------------------------------------------------------------------
// Backup codes: 8 single-use codes. Only SHA-256 hashes are ever stored.
// ---------------------------------------------------------------------------

// Unambiguous alphabet (no 0/O, 1/I/L) so codes survive being read aloud.
const BACKUP_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";

export function normalizeBackupCode(code: string): string {
  return String(code).toUpperCase().replace(/[^A-Z0-9]/g, "");
}

export function hashBackupCode(code: string): string {
  return crypto.createHash("sha256").update(normalizeBackupCode(code)).digest("hex");
}

export function generateBackupCodes(count = 8): string[] {
  const codes: string[] = [];
  while (codes.length < count) {
    const bytes = crypto.randomBytes(8);
    let raw = "";
    for (const b of bytes) raw += BACKUP_ALPHABET[b % BACKUP_ALPHABET.length];
    const formatted = `${raw.slice(0, 4)}-${raw.slice(4)}`;
    if (!codes.includes(formatted)) codes.push(formatted);
  }
  return codes;
}

export interface BackupCodeEntry {
  hash: string;
  used: boolean;
}

/**
 * Index of the unused entry matching `code`, or -1. The caller must mark
 * that entry used in the same transaction, which makes each code single-use.
 */
export function matchBackupCode(entries: BackupCodeEntry[], code: string): number {
  const hash = Buffer.from(hashBackupCode(code), "hex");
  for (let i = 0; i < entries.length; i++) {
    if (entries[i].used) continue;
    const stored = Buffer.from(entries[i].hash, "hex");
    if (stored.length === hash.length && crypto.timingSafeEqual(stored, hash)) return i;
  }
  return -1;
}

export function sha256Hex(value: string): string {
  return crypto.createHash("sha256").update(value).digest("hex");
}

// ---------------------------------------------------------------------------
// Secret-at-rest encryption (AES-256-GCM). Used when TOTP_ENC_KEY is set.
// Format: v1.<iv b64>.<authTag b64>.<ciphertext b64>
// ---------------------------------------------------------------------------

export function encryptSecret(plaintext: string, key: Buffer): string {
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv("aes-256-gcm", key, iv);
  const ciphertext = Buffer.concat([cipher.update(plaintext, "utf8"), cipher.final()]);
  const tag = cipher.getAuthTag();
  return ["v1", iv.toString("base64"), tag.toString("base64"), ciphertext.toString("base64")].join(".");
}

export function decryptSecret(encoded: string, key: Buffer): string {
  const parts = encoded.split(".");
  if (parts.length !== 4 || parts[0] !== "v1") throw new Error("Unknown encrypted-secret format");
  const decipher = crypto.createDecipheriv("aes-256-gcm", key, Buffer.from(parts[1], "base64"));
  decipher.setAuthTag(Buffer.from(parts[2], "base64"));
  return Buffer.concat([
    decipher.update(Buffer.from(parts[3], "base64")),
    decipher.final(),
  ]).toString("utf8");
}
