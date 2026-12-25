import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../build_flags.dart';

/// Where money decisions run. One build uses one backend, so an operation
/// is never tried in both places.
enum CriticalBackend {
  /// Free plan: a direct write checked by the Firestore rules.
  rules,

  /// A Cloud Function, which settles in one server transaction.
  functions,
}

/// Anything other than exactly `functions` is the safe default.
CriticalBackend parseCriticalBackend(String value) =>
    value == 'functions' ? CriticalBackend.functions : CriticalBackend.rules;

final CriticalBackend criticalBackend = parseCriticalBackend(kCriticalBackend);

/// Operations that have a reviewed function (functions/src/index.ts).
const criticalOperations = {'adminBookingAction', 'decideTopUp'};

/// True when the server writes the audit entry itself.
bool auditedByServer(String name, [CriticalBackend? backend]) =>
    (backend ?? criticalBackend) == CriticalBackend.functions &&
    criticalOperations.contains(name);

const forceCompleteUnavailable =
    'Force complete needs the Hunar server, which is not switched on yet. '
    'You can cancel the booking instead.';

const _unknownResult =
    'No answer from the server, so the result is not known. Refresh and check '
    'the record before you try again.';

class ServerOperationException implements Exception {
  const ServerOperationException(this.code, this.message,
      {this.resultUnknown = false});
  final String code;
  final String message;

  /// The server may or may not have applied the change.
  final bool resultUnknown;
  @override
  String toString() => message;
}

typedef ServerCall = Future<Object?> Function(
    String name, Map<String, dynamic> data);

Future<Object?> _callFunction(String name, Map<String, dynamic> data) async =>
    (await FirebaseFunctions.instance
            .httpsCallable(name)
            .call<Object?>(data)
            .timeout(const Duration(seconds: 30)))
        .data;

/// Calls one function. A clear refusal keeps the server's wording. With no
/// clear answer the change may already be made, so the message asks the
/// user to refresh rather than repeat it.
Future<Map<String, dynamic>> callServerOperation(
    String name, Map<String, dynamic> data,
    {ServerCall call = _callFunction}) async {
  const refusals = {
    'unauthenticated',
    'permission-denied',
    'invalid-argument',
    'not-found',
    'failed-precondition',
  };
  try {
    final result = await call(name, data);
    return result is Map
        ? {for (final e in result.entries) '${e.key}': e.value}
        : <String, dynamic>{};
  } on FirebaseFunctionsException catch (e) {
    debugPrint('server operation $name failed: ${e.code}');
    if (refusals.contains(e.code)) {
      throw ServerOperationException(
          e.code, e.message ?? 'The server refused this action.');
    }
    throw ServerOperationException(e.code, _unknownResult, resultUnknown: true);
  } catch (e) {
    debugPrint('server operation $name failed: $e');
    throw const ServerOperationException('unknown', _unknownResult,
        resultUnknown: true);
  }
}

/// Runs a money decision on the backend of this build. A failed function
/// call never falls back to [direct]: the server may already have settled.
Future<Map<String, dynamic>> runCriticalOperation(
  String name,
  Map<String, dynamic> data, {
  required Future<Map<String, dynamic>> Function() direct,
  CriticalBackend? backend,
  ServerCall call = _callFunction,
}) =>
    (backend ?? criticalBackend) == CriticalBackend.functions
        ? callServerOperation(name, data, call: call)
        : direct();
