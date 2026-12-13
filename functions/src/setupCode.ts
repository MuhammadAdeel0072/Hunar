import * as crypto from "crypto";

/**
 * One-time owner claim (claimSuperAdmin).
 *
 * Only the SHA-256 hash of the owner's setup code lives in the code; the
 * plaintext code exists nowhere in this repository. The hash can be
 * overridden with the OWNER_SETUP_CODE_SHA256 environment variable (see
 * functions/.env.example) if the owner ever needs to rotate the code
 * before claiming.
 */
export const OWNER_SETUP_CODE_SHA256 =
  "d343d5cfc0fc86441d5d429e4471aa48ed724eecbcfd5fbe8e0223c999690eac";

/** Timing-safe comparison of a presented code against a hex SHA-256 hash. */
export function setupCodeMatches(code: string, hashHex: string): boolean {
  if (typeof code !== "string" || code.length === 0) return false;
  if (!/^[0-9a-fA-F]{64}$/.test(hashHex)) return false;
  const presented = crypto.createHash("sha256").update(code).digest();
  const expected = Buffer.from(hashHex, "hex");
  return presented.length === expected.length && crypto.timingSafeEqual(presented, expected);
}

export interface ClaimState {
  /** platform/owner document already exists (claim already completed). */
  ownerExists: boolean;
  /** Some account already carries the superAdmin custom claim. */
  superAdminExists: boolean;
}

/**
 * The claim is allowed exactly once: only while no owner has been recorded
 * and no superAdmin exists. Either fact alone seals the setup path forever.
 */
export function canClaim(state: ClaimState): boolean {
  return !state.ownerExists && !state.superAdminExists;
}
