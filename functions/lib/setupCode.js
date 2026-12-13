"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.OWNER_SETUP_CODE_SHA256 = void 0;
exports.setupCodeMatches = setupCodeMatches;
exports.canClaim = canClaim;
const crypto = __importStar(require("crypto"));
/**
 * One-time owner claim (claimSuperAdmin).
 *
 * Only the SHA-256 hash of the owner's setup code lives in the code; the
 * plaintext code exists nowhere in this repository. The hash can be
 * overridden with the OWNER_SETUP_CODE_SHA256 environment variable (see
 * functions/.env.example) if the owner ever needs to rotate the code
 * before claiming.
 */
exports.OWNER_SETUP_CODE_SHA256 = "d343d5cfc0fc86441d5d429e4471aa48ed724eecbcfd5fbe8e0223c999690eac";
/** Timing-safe comparison of a presented code against a hex SHA-256 hash. */
function setupCodeMatches(code, hashHex) {
    if (typeof code !== "string" || code.length === 0)
        return false;
    if (!/^[0-9a-fA-F]{64}$/.test(hashHex))
        return false;
    const presented = crypto.createHash("sha256").update(code).digest();
    const expected = Buffer.from(hashHex, "hex");
    return presented.length === expected.length && crypto.timingSafeEqual(presented, expected);
}
/**
 * The claim is allowed exactly once: only while no owner has been recorded
 * and no superAdmin exists. Either fact alone seals the setup path forever.
 */
function canClaim(state) {
    return !state.ownerExists && !state.superAdminExists;
}
