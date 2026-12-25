import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/models/models.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart'
    show AdminSession;
import 'package:hunar_near_me/features/auth/session_restore.dart'
    show sessionRestoreRoute;
import 'package:hunar_near_me/features/profile/account_deletion.dart'
    show deletionBlocker;

/// Stage 3 P1 regression tests. Pure logic runs for real; rules
/// assertions are source-level (no Firestore emulator in this
/// repo's setup — publish + two-account E2E still required).
void main() {
  final rules = File('firestore.rules').readAsStringSync();
  final storage = File('storage.rules').readAsStringSync();
  String src(String p) => File(p).readAsStringSync();

  group('A notification impersonation', () {
    test('every type is relationship-bound in rules', () {
      expect(rules, contains('function typeBindingOk()'));
      expect(rules, contains("request.resource.data.type == 'announcement'"));
      expect(rules, contains("hasModule('announcements')"));
      expect(rules, contains("nAnn().get('sentBy', '') == request.auth.uid"));
      expect(rules, contains("nAnn().get('segment', '') == 'customers'"));
      expect(rules, contains("request.resource.data.type == 'wallet_update'"));
      expect(rules, contains("hasModule('payments')"));
      expect(rules,
          contains("request.resource.data.type == 'verification_update'"));
      expect(rules, contains("hasModule('approvals')"));
      expect(rules, contains('in nReq().get(\'notifiedWorkerIds\', [])'));
      expect(rules, contains('nBooking().workerId == request.resource.data.userId'));
      expect(rules, contains("nChat().get('blockedBy', []).size() == 0"));
      expect(rules, contains("duration.value(15, 'm')"));
      expect(rules, contains('accountActive(request.resource.data.userId)'));
    });
  });

  group('B suspension enforcement', () {
    test('notSuspended gates creates/financial writes', () {
      expect(rules, contains('function notSuspended()'));
      // requests, offers, bookings, chats, messages, fee, funding
      expect('notSuspended()'.allMatches(rules).length,
          greaterThanOrEqualTo(15));
      expect(rules, contains("accountActive(request.resource.data.get('workerId', ''))"));
    });
  });

  group('C booking/offer relationship (Stage 2 verified)', () {
    test('customer cancel + admin force-complete settlement bound', () {
      expect(rules, contains("'commission_release'"));
      expect(rules, contains('adminBookingAction_forceComplete'));
      expect(rules, contains('ledgerAfterOk(id + \'_earnings_record\''));
      final admin = src('lib/features/admin/admin_core.dart');
      expect(admin, contains("case 'adminBookingAction':"));
    });
  });

  group('D chat security', () {
    test('ownership, block, support restriction in rules', () {
      expect(rules, contains('function listOwnOnly'));
      expect(rules, contains('function mapOwnOnly'));
      expect(rules, contains('function unreadOk'));
      expect(rules, contains("parentChat().get('blockedBy', []).size() == 0"));
      expect(rules, contains("resource.data.get('reported', false) == true"));
      expect(rules, contains("parentChat().get('reported', false) == true"));
      // Delete-for-everyone: sender-only, anytime (owner decision).
      expect(rules, contains('SENDER ONLY, at any time'));
      expect(rules,
          contains("resource.data.get('senderId', '') == request.auth.uid"));
    });
    test('storage chat path closed, profile reads own-only', () {
      expect(storage, contains('match /chats/{chatId}/{uid}/{file=**}'));
      expect(storage, contains('allow read, write: if false;'));
      expect(storage,
          contains('allow read: if signedIn() && request.auth.uid == uid;'));
    });
    test('client blocks both directions', () {
      final chat = src('lib/features/chat/chat_screens.dart');
      expect(chat, contains('_blockedByOther'));
      expect(chat, contains('bool get _sendBlocked'));
    });
  });

  group('E admin step-up', () {
    test('freshness + expiry are pure and bounded', () {
      final now = DateTime(2026, 12, 16, 12);
      expect(AdminSession.stepUpFreshAt(now, now), isTrue);
      expect(
          AdminSession.stepUpFreshAt(
              now, now.subtract(const Duration(minutes: 6))),
          isFalse);
      expect(AdminSession.stepUpFreshAt(now, null), isFalse);
      expect(
          AdminSession.expiredAt(
              now, now.subtract(const Duration(minutes: 31))),
          isTrue);
      expect(
          AdminSession.expiredAt(
              now, now.subtract(const Duration(minutes: 29))),
          isFalse);
    });
    test('genuine reauth, rebuild does not reset timeout', () {
      final admin = src('lib/features/admin/admin_core.dart');
      expect(admin, contains('reauthenticateWithCredential'));
      expect(admin, contains('EmailAuthProvider.credential'));
      expect(admin, contains('onPointerDown: (_) => AdminSession.touch()'));
      expect(admin, isNot(contains('no repeated password prompt')));
      // No touch() left in SecureScreen.build.
      final build = admin.substring(admin.indexOf('class _SecureState'));
      expect(build.contains('AdminSession.touch();\n    return'), isFalse);
    });
  });

  group('F session restore', () {
    Map<String, dynamic> profile(List<String> roles,
            {String status = 'active'}) =>
        {
          'name': 'Test User',
          'roles': roles,
          'status': status,
          'createdAt': 'ts',
        };
    test('signed-in routes by role, never Welcome', () {
      expect(
          sessionRestoreRoute(
              signedIn: false, emailVerified: false, profile: null),
          isNull);
      expect(
          sessionRestoreRoute(
              signedIn: true,
              emailVerified: true,
              profile: profile(['worker'])),
          '/worker');
      expect(
          sessionRestoreRoute(
              signedIn: true,
              emailVerified: true,
              profile: profile(['customer', 'worker'])),
          '/home');
      expect(
          sessionRestoreRoute(
              signedIn: true, emailVerified: false, profile: profile(['customer'])),
          '/verify-email');
      expect(
          sessionRestoreRoute(
              signedIn: true, emailVerified: true, profile: null),
          '/complete-profile');
      expect(
          sessionRestoreRoute(
              signedIn: true,
              emailVerified: true,
              profile: profile(['customer'], status: 'suspended')),
          'suspended');
      expect(
          sessionRestoreRoute(
              signedIn: true,
              emailVerified: true,
              profile: null,
              adminClaim: true,
              adminBuild: true),
          '/admin-login');
      expect(
          sessionRestoreRoute(
              signedIn: true,
              emailVerified: true,
              profile: null,
              adminClaim: true,
              adminBuild: false),
          isNull);
    });
    test('router entry is restore, verify Later cannot loop', () {
      expect(src('lib/core/router/app_router.dart'),
          contains('SessionRestoreScreen'));
      final verify = src('lib/features/auth/verify_email_screen.dart')
          .replaceAll('\r\n', '\n');
      // E-mail verification is mandatory (owner decision 2026-12-16):
      // "Verify later" signs out to login and never opens the app.
      final leave = verify.substring(verify.indexOf('void _leaveLater()'));
      expect(leave.substring(0, leave.indexOf('\n  }\n')),
          contains('_verifyLater();'));
      final later =
          verify.substring(verify.indexOf('Future<void> _verifyLater()'));
      final laterBody = later.substring(0, later.indexOf('\n  }\n'));
      expect(laterBody, contains('_service.signOut()'));
      expect(laterBody, contains("context.go('/login')"));
      expect(verify, isNot(contains("context.go('/categories')")));
    });
  });

  group('G targeted draft leak', () {
    test('clearTarget actually clears', () {
      const d = RequestDraft(category: 'Plumber', targetWorkerId: 'w1');
      expect(d.isTargeted, isTrue);
      expect(d.clearedTarget().targetWorkerId, isNull);
      expect(d.copyWith(price: 500).targetWorkerId, 'w1');
      expect(const RequestDraft().isTargeted, isFalse);
    });
    test('submit + cancel reset, generic entry clears stale target', () {
      final req = src('lib/features/request/request_screens.dart') +
          src('lib/features/request/request_form_screens.dart');
      expect('const RequestDraft()'.allMatches(req).length,
          greaterThanOrEqualTo(2));
      expect(req, contains('draft.clearedTarget()'));
      expect(src('lib/features/home/map_search_screen.dart'),
          contains('/request/new?targeted=1'));
      expect(src('lib/features/journey/journey_screens.dart'),
          contains('/request/new?targeted=1'));
    });
  });

  group('H deletion / prefill / become-worker', () {
    test('deletion blockers', () {
      expect(
          deletionBlocker(
              activeBookings: 1,
              openRequests: 0,
              pendingOffers: 0,
              walletAvailablePaisa: 0,
              walletReservedPaisa: 0),
          contains('active booking'));
      expect(
          deletionBlocker(
              activeBookings: 0,
              openRequests: 0,
              pendingOffers: 0,
              walletAvailablePaisa: 100,
              walletReservedPaisa: 0),
          contains('wallet balance'));
      expect(
          deletionBlocker(
              activeBookings: 0,
              openRequests: 0,
              pendingOffers: 0,
              walletAvailablePaisa: 0,
              walletReservedPaisa: 0),
          isNull);
    });
    test('deletion order: deactivate before Auth delete', () {
      final del = src('lib/features/profile/account_deletion.dart');
      expect(del.indexOf("'status': 'deleted'"),
          lessThan(del.indexOf('user.delete()')));
      expect(del, contains('reauthenticateWithCredential'));
      expect(rules, contains("request.resource.data.status == 'deleted'"));
    });
    test('cross-account prefill guards', () {
      expect(src('lib/features/auth/auth_repository.dart'),
          contains('pending.uid != _emailService.uid'));
      expect(src('lib/features/profile/local_profile.dart'),
          contains('_adoptOwner'));
    });
    test('become-worker failure surfaces, no navigation', () {
      final profile = src('lib/features/profile/profile_screen.dart');
      expect(profile, contains('Could not add the worker role'));
    });
  });

  group('functions / backend-demo / seed', () {
    test('owner claim removed locally', () {
      final fn = src('functions/src/index.ts');
      expect(fn, isNot(contains('export const claimSuperAdmin')));
      expect(fn, isNot(contains('setupCode')));
      final built = src('functions/lib/index.js');
      expect(built, isNot(contains('exports.claimSuperAdmin')));
      expect(built, isNot(contains('setupCode')));
    });
    test('leftover owner-claim helper cannot be reached', () {
      // setupCode.ts/.js still exist but are unused. Deleting them needs
      // owner approval; then also assert here that both are gone.
      const leftovers = [
        'functions/src/setupCode.ts',
        'functions/lib/setupCode.js',
      ];
      String code(String path) => src(path)
          .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
          .replaceAll(RegExp(r'//.*'), '');
      final claim = RegExp(
          'setupCode|canClaim|OWNER_SETUP_CODE|claimSuperAdmin',
          caseSensitive: false);
      final others = [
        for (final dir in ['functions/src', 'functions/lib', 'lib'])
          for (final f in Directory(dir).listSync(recursive: true))
            if (f is File && RegExp(r'\.(ts|js|dart)$').hasMatch(f.path))
              f.path.replaceAll(r'\', '/'),
      ].where((f) => !leftovers.contains(f)).toList();
      expect(
          others,
          containsAll([
            'functions/src/index.ts',
            'functions/lib/index.js',
            'lib/main.dart',
          ]));
      expect(others.where((f) => claim.hasMatch(f) || claim.hasMatch(code(f))),
          isEmpty,
          reason: 'nothing may import, export or call the owner claim');
      // The entry point is index.js, and the helper registers no endpoint
      // and touches no account by itself.
      expect(src('functions/package.json'), contains('"main": "lib/index.js"'));
      for (final f in leftovers.where((f) => File(f).existsSync())) {
        expect(code(f), isNot(contains('firebase')), reason: f);
      }
    });
    test('webhook binding, prod guard, CORS, seed project', () {
      expect(src('backend-demo/src/wallet.service.ts'),
          contains('webhookBindingOk'));
      expect(src('backend-demo/src/main.ts'), contains('assertSandboxEnv'));
      expect(src('backend-demo/src/main.ts'), contains('corsOrigins'));
      expect(src('scripts/seed_firestore.mjs'),
          contains("'hunar-near-me-2026'"));
      expect(src('scripts/seed_firestore.mjs'),
          isNot(contains("  'hunar-near-me';")));
    });
  });
}
