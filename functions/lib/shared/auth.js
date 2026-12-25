"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.hasModule = hasModule;
exports.requireModule = requireModule;
exports.textInput = textInput;
exports.idInput = idInput;
const firestore_1 = require("firebase-admin/firestore");
const https_1 = require("firebase-functions/v2/https");
const app_1 = require("./app");
/** Same pairs as moduleAlias() in firestore.rules: keep both in step. */
const ALIAS = {
    customers: "users", users: "customers",
    bookings: "requests", requests: "bookings",
    approvals: "workers", workers: "approvals",
    dashboard: "analytics", analytics: "dashboard",
    announcements: "support", moderation: "support", reports: "support",
};
const SUPPORT_AREA = ["support", "moderation", "reports"];
function hasModule(role, modules, module) {
    if (typeof role !== "string" || role === "")
        return false;
    if (role === "superAdmin")
        return true;
    if (!Array.isArray(modules))
        return false;
    return modules.includes(module)
        || modules.includes(ALIAS[module] ?? module)
        || (SUPPORT_AREA.includes(module) && SUPPORT_AREA.some((m) => modules.includes(m)));
}
/**
 * Functions bypass the Security Rules, so this repeats their checks:
 * signed in with a second factor, administrator, module held, account not
 * suspended or deleted.
 */
async function requireModule(req, module) {
    if (!req.auth)
        throw new https_1.HttpsError("unauthenticated", "Sign in first.");
    const uid = req.auth.uid;
    const { adminRole: role, adminModules: modules, adminPasswordOnly } = req.auth.token;
    if (!hasModule(role, modules, module)) {
        if (typeof role === "string")
            await logDenied(uid, role, module);
        throw new https_1.HttpsError("permission-denied", "Your account does not have permission for this action.");
    }
    // A password alone is not enough (NFR-SEC-004). Only the owner can set
    // the adminPasswordOnly claim (OD-27).
    if (!req.auth.token.firebase?.sign_in_second_factor && adminPasswordOnly !== true) {
        throw new https_1.HttpsError("permission-denied", "Sign in with your authenticator code first.");
    }
    const status = (await app_1.db.collection("users").doc(uid).get()).get("status");
    if (status === "suspended" || status === "deleted") {
        throw new https_1.HttpsError("permission-denied", "Your account is not active.");
    }
    return { uid, role: role };
}
/** Refused administrator calls are recorded; a logging failure never changes the refusal. */
async function logDenied(actorId, actorRole, module) {
    try {
        await app_1.db.collection("auditLog").add({
            action: `denied:${module}`, actorId, actorRole, createdAt: firestore_1.FieldValue.serverTimestamp(),
        });
    }
    catch { /* the refusal still stands */ }
}
/** A required text input, trimmed. */
function textInput(data, field, max) {
    const v = data?.[field];
    const text = typeof v === "string" ? v.trim() : "";
    if (text === "")
        throw new https_1.HttpsError("invalid-argument", `Missing ${field}.`);
    if (text.length > max)
        throw new https_1.HttpsError("invalid-argument", `${field} must be ${max} characters or less.`);
    return text;
}
/** A required document ID: text that names one document, never a path. */
function idInput(data, field) {
    const id = textInput(data, field, 400);
    if (id.includes("/") || id === "." || id === ".." || /^__.*__$/.test(id)) {
        throw new https_1.HttpsError("invalid-argument", `Invalid ${field}.`);
    }
    return id;
}
