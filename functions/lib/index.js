"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.decideTopUp = exports.adminBookingAction = void 0;
// Only functions reviewed in docs/R0_IMPLEMENTATION_PLAN.md are exported,
// so nothing else can be deployed. The older functions are kept unexported
// in legacy.ts until the stage that rebuilds them. Its adminBookingAction
// does not settle commission and must never be deployed.
//
// Owner-claim path REMOVED (Stage 3 security): no endpoint can mint a
// SuperAdmin. If a claimSuperAdmin function was ever deployed, delete it
// when this codebase is first deployed.
var bookingAdmin_1 = require("./finance/bookingAdmin");
Object.defineProperty(exports, "adminBookingAction", { enumerable: true, get: function () { return bookingAdmin_1.adminBookingAction; } });
var topups_1 = require("./finance/topups");
Object.defineProperty(exports, "decideTopUp", { enumerable: true, get: function () { return topups_1.decideTopUp; } });
