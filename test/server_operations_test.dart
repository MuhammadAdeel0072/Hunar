import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/build_flags.dart';
import 'package:hunar_near_me/core/data/server_operations.dart';
import 'package:hunar_near_me/core/data/wallet_logic.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';

void main() {
  group('backend choice', () {
    test('an unknown or missing setting means rules', () {
      expect(parseCriticalBackend('functions'), CriticalBackend.functions);
      for (final v in ['', 'rules', 'Functions', 'server', ' functions']) {
        expect(parseCriticalBackend(v), CriticalBackend.rules, reason: v);
      }
    });

    test('the default build uses rules and never the emulators', () {
      expect(criticalBackend, CriticalBackend.rules);
      expect(kUseEmulators, isFalse);
    });

    test('rules mode runs the direct write and does not call a function',
        () async {
      var called = false;
      final r = await runCriticalOperation('decideTopUp', const {},
          backend: CriticalBackend.rules,
          direct: () async => {'ok': 'direct'},
          call: (_, __) async {
            called = true;
            return {};
          });
      expect(r, {'ok': 'direct'});
      expect(called, isFalse);
    });

    test('functions mode never falls back to a direct write', () async {
      final failures = <Object>[
        FirebaseFunctionsException(code: 'permission-denied', message: 'No'),
        FirebaseFunctionsException(code: 'not-found', message: 'No function'),
        FirebaseFunctionsException(code: 'unavailable', message: 'Offline'),
        FirebaseFunctionsException(code: 'internal', message: 'internal'),
        TimeoutException('slow'),
        StateError('anything else'),
      ];
      for (final failure in failures) {
        var wrote = false;
        await expectLater(
            runCriticalOperation('adminBookingAction', const {},
                backend: CriticalBackend.functions,
                direct: () async {
                  wrote = true;
                  return {};
                },
                call: (_, __) async => throw failure),
            throwsA(isA<ServerOperationException>()),
            reason: '$failure');
        expect(wrote, isFalse, reason: '$failure');
      }
    });
  });

  group('result of a server call', () {
    Future<ServerOperationException> failWith(Object failure) async {
      try {
        await callServerOperation('decideTopUp', const {},
            call: (_, __) async => throw failure);
      } on ServerOperationException catch (e) {
        return e;
      }
      fail('expected a ServerOperationException');
    }

    test('no answer: the result is unknown and the user must refresh',
        () async {
      for (final failure in <Object>[
        TimeoutException('slow'),
        FirebaseFunctionsException(code: 'unavailable', message: 'x'),
        FirebaseFunctionsException(code: 'deadline-exceeded', message: 'x'),
        FirebaseFunctionsException(code: 'internal', message: 'internal'),
        const SocketException('reset'),
      ]) {
        final e = await failWith(failure);
        expect(e.resultUnknown, isTrue, reason: '$failure');
        expect(e.message, contains('Refresh'));
      }
    });

    test('a refusal is final and keeps the server wording', () async {
      final e = await failWith(FirebaseFunctionsException(
          code: 'failed-precondition',
          message: 'This top-up was already decided.'));
      expect(e.resultUnknown, isFalse);
      expect(e.code, 'failed-precondition');
      expect(e.message, 'This top-up was already decided.');
    });

    test('returns the function result as a plain map', () async {
      final r = await callServerOperation('decideTopUp', const {},
          call: (_, __) async => <Object?, Object?>{'ok': true, 'n': 1});
      expect(r, {'ok': true, 'n': 1});
    });
  });

  test('force-complete is refused before any write in rules mode', () async {
    await expectLater(
        adminCallableOrDirect('adminBookingAction',
            {'bookingId': 'b1', 'action': 'forceComplete', 'reason': 'x'}),
        throwsA(isA<AdminCallException>()
            .having((e) => e.code, 'code', 'failed-precondition')
            .having((e) => e.message, 'message', forceCompleteUnavailable)));
  });

  test('an operation the server audits is not audited twice', () {
    expect(auditedByServer('decideTopUp', CriticalBackend.functions), isTrue);
    expect(auditedByServer('decideTopUp', CriticalBackend.rules), isFalse);
    expect(
        auditedByServer('approveWorker', CriticalBackend.functions), isFalse);
  });

  test('commission matches the values shared with the server and rules', () {
    final cases =
        (jsonDecode(File('test-vectors/commission.json').readAsStringSync())
            as Map)['cases'] as List;
    expect(cases, isNotEmpty);
    for (final c in cases.cast<Map>()) {
      expect(
          commissionPaisa(
              agreedPricePkr: c['pricePkr'] as int, bps: c['bps'] as int),
          c['commissionPaisa'],
          reason: '$c');
    }
  });

  test('emulator mode cannot reach a release or the live project', () {
    expect(emulatorProblem(useEmulators: false, release: true, web: false),
        isNull);
    expect(
        emulatorProblem(useEmulators: true, release: false, web: true), isNull);
    expect(emulatorProblem(useEmulators: true, release: true, web: true),
        contains('release'));
    expect(emulatorProblem(useEmulators: true, release: false, web: false),
        contains('web'));
  });
}
