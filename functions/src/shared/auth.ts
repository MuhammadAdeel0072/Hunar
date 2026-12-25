import { FieldValue } from "firebase-admin/firestore";
import { CallableRequest, HttpsError } from "firebase-functions/v2/https";
import { db } from "./app";

export type AdminModule =
  | "approvals" | "workers" | "payments" | "customers" | "users"
  | "bookings" | "requests" | "categories" | "locations" | "support"
  | "moderation" | "reports" | "announcements" | "dashboard" | "analytics";

export interface AdminActor {
  uid: string;
  role: string;
}

/** Same pairs as moduleAlias() in firestore.rules: keep both in step. */
const ALIAS: Partial<Record<AdminModule, AdminModule>> = {
  customers: "users", users: "customers",
  bookings: "requests", requests: "bookings",
  approvals: "workers", workers: "approvals",
  dashboard: "analytics", analytics: "dashboard",
  announcements: "support", moderation: "support", reports: "support",
};
const SUPPORT_AREA = ["support", "moderation", "reports"];

export function hasModule(role: unknown, modules: unknown, module: AdminModule): boolean {
  if (typeof role !== "string" || role === "") return false;
  if (role === "superAdmin") return true;
  if (!Array.isArray(modules)) return false;
  return modules.includes(module)
    || modules.includes(ALIAS[module] ?? module)
    || (SUPPORT_AREA.includes(module) && SUPPORT_AREA.some((m) => modules.includes(m)));
}

/**
 * Functions bypass the Security Rules, so this repeats their checks:
 * signed in with a second factor, administrator, module held, account not
 * suspended or deleted.
 */
export async function requireModule(req: CallableRequest, module: AdminModule): Promise<AdminActor> {
  if (!req.auth) throw new HttpsError("unauthenticated", "Sign in first.");
  const uid = req.auth.uid;
  const { adminRole: role, adminModules: modules, adminPasswordOnly } = req.auth.token as Record<string, unknown>;
  if (!hasModule(role, modules, module)) {
    if (typeof role === "string") await logDenied(uid, role, module);
    throw new HttpsError("permission-denied", "Your account does not have permission for this action.");
  }
  // A password alone is not enough (NFR-SEC-004). Only the owner can set
  // the adminPasswordOnly claim (OD-27).
  if (!req.auth.token.firebase?.sign_in_second_factor && adminPasswordOnly !== true) {
    throw new HttpsError("permission-denied", "Sign in with your authenticator code first.");
  }
  const status = (await db.collection("users").doc(uid).get()).get("status");
  if (status === "suspended" || status === "deleted") {
    throw new HttpsError("permission-denied", "Your account is not active.");
  }
  return { uid, role: role as string };
}

/** Refused administrator calls are recorded; a logging failure never changes the refusal. */
async function logDenied(actorId: string, actorRole: string, module: string) {
  try {
    await db.collection("auditLog").add({
      action: `denied:${module}`, actorId, actorRole, createdAt: FieldValue.serverTimestamp(),
    });
  } catch { /* the refusal still stands */ }
}

/** A required text input, trimmed. */
export function textInput(data: unknown, field: string, max: number): string {
  const v = (data as Record<string, unknown> | null)?.[field];
  const text = typeof v === "string" ? v.trim() : "";
  if (text === "") throw new HttpsError("invalid-argument", `Missing ${field}.`);
  if (text.length > max) throw new HttpsError("invalid-argument", `${field} must be ${max} characters or less.`);
  return text;
}

/** A required document ID: text that names one document, never a path. */
export function idInput(data: unknown, field: string): string {
  const id = textInput(data, field, 400);
  if (id.includes("/") || id === "." || id === ".." || /^__.*__$/.test(id)) {
    throw new HttpsError("invalid-argument", `Invalid ${field}.`);
  }
  return id;
}
