import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/build_flags.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/dispute_logic.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';

/// Stage 4 P2 + Stage 5 config regression tests. Pure logic runs
/// for real; Firestore/CI assertions are source-level (rules are
/// emulator-tested only via rules-tests/, not run here).
void main() {
  final rules = File('firestore.rules').readAsStringSync();
  String src(String p) => File(p).readAsStringSync();

  group('rating aggregate (atomic, duplicate-safe)', () {
    test('first review', () {
      final a = nextRatingAggregate(
          ratingAvg: 0, reviewCount: 0, ratingSum: 0, rating: 5);
      expect(a.reviewCount, 1);
      expect(a.ratingSum, 5);
      expect(a.ratingAvg, 5.0);
    });
    test('accumulates exactly via ratingSum', () {
      var a = nextRatingAggregate(
          ratingAvg: 0, reviewCount: 0, ratingSum: 0, rating: 5);
      a = nextRatingAggregate(
          ratingAvg: a.ratingAvg,
          reviewCount: a.reviewCount,
          ratingSum: a.ratingSum,
          rating: 4);
      a = nextRatingAggregate(
          ratingAvg: a.ratingAvg,
          reviewCount: a.reviewCount,
          ratingSum: a.ratingSum,
          rating: 4);
      expect(a.reviewCount, 3);
      expect(a.ratingSum, 13);
      expect(a.ratingAvg, 4.3);
    });
    test('legacy doc without ratingSum derives sum like rules', () {
      // ratingAvg 4.3 over 3 reviews -> derived sum 12.9, +5 = 17.9
      final a = nextRatingAggregate(
          ratingAvg: 4.3, reviewCount: 3, ratingSum: null, rating: 5);
      expect(a.reviewCount, 4);
      expect(a.ratingSum, closeTo(17.9, 1e-9));
      expect(a.ratingAvg, 4.5);
    });
    test('review submit is one transaction with aggregate', () {
      final s = src('lib/features/journey/journey_screens.dart');
      expect(s, contains('runTransaction'));
      expect(s, contains('nextRatingAggregate'));
      expect(s, contains("'lastReviewId': reviewDocId(widget.bookingId)"));
      expect(s, contains('if (existing.exists) return;'));
    });
    test('rules bind aggregate delta to the review document', () {
      expect(rules, contains("'lastReviewBookingId'"));
      expect(
          rules,
          contains(
              "request.resource.data.reviewCount\n             == resource.data.get('reviewCount', 0) + 1"));
      expect(
          rules, contains('existsAfter(/databases/\$(db)/documents/reviews/'));
      expect(rules, contains("!exists(/databases/\$(db)/documents/reviews/"));
      // worker cannot self-edit aggregate fields
      expect(rules,
          contains("'ratingSum',\n                      'lastReviewId'"));
      // reviewed flag: customer only, review must exist
      expect(
          rules,
          contains(
              "existsAfter(/databases/\$(db)/documents/reviews/\$('review_' + id))"));
    });
  });

  group('request extension UI (+24h once)', () {
    final now = DateTime.utc(2026, 12, 16, 12);
    Map<String, dynamic> req({bool used = false, DateTime? exp}) => {
          'status': 'open',
          'expiresAt': exp ?? now.add(const Duration(hours: 2)),
          'extensionUsed': used,
        };
    test('canExtendRequest gates', () {
      expect(canExtendRequest(req(), now), isTrue);
      expect(canExtendRequest(req(used: true), now), isFalse);
      expect(
          canExtendRequest(
              req(exp: now.subtract(const Duration(minutes: 1))), now),
          isFalse);
      expect(extendedDeadline(now), now.add(const Duration(hours: 24)));
    });
    test('waiting screen offers extension to owner only', () {
      final s = src('lib/features/request/request_screens.dart');
      expect(s, contains('Extend bidding by 24 hours'));
      expect(s, contains('canExtendRequest('));
      expect(s, contains("'extensionUsed': true"));
      expect(s, contains('extendedDeadline(expires)'));
    });
    test('rules enforce exact +24h once', () {
      expect(rules, contains("duration.value(24, 'h')"));
      expect(rules,
          contains("resource.data.get('extensionUsed', false) == false"));
    });
  });

  group('presence quota', () {
    test('heartbeat 3min, stale 7min', () {
      expect(presenceHeartbeat, const Duration(minutes: 3));
      expect(presenceStaleAfter, const Duration(minutes: 7));
      final now = DateTime.utc(2026, 12, 16, 12);
      expect(
          isPresenceOnline(
              online: true,
              lastSeen: now.subtract(const Duration(minutes: 6)),
              now: now),
          isTrue);
      expect(
          isPresenceOnline(
              online: true,
              lastSeen: now.subtract(const Duration(minutes: 8)),
              now: now),
          isFalse);
      expect(isPresenceOnline(online: false, lastSeen: now, now: now), isFalse);
    });
  });

  group('chat send dedupe', () {
    test('deterministic message id', () {
      expect(messageDocId('u1', '123'), 'msg_u1_123');
      expect(messageDocId('u1', '123'), messageDocId('u1', '123'));
      expect(messageDocId('u1', '124'), isNot(messageDocId('u1', '123')));
    });
    test('send path reuses stable clientId and checks existence', () {
      final s = src('lib/features/chat/chat_screens.dart');
      expect(s, contains('messageDocId(me, clientId)'));
      expect(s, contains('_pendingTextClientId'));
      expect(s, contains('clientId: q.clientId'));
      expect(s, contains('alreadySent'));
      expect(s, contains('dedupeEvent: clientId'));
      // no random-id message writes remain
      expect(s, isNot(contains("collection('messages').doc()")));
      expect(s, isNot(contains("collection('messages').add(")));
    });
    test('rules bind msg_ ids to sender+clientId', () {
      expect(rules, contains("mid.matches('msg_.*')"));
      expect(rules, contains("'msg_' + request.auth.uid + '_'"));
    });
    test('media limits unchanged and verified', () {
      expect(chatMediaMaxBytes, 650 * 1024);
      expect(mediaLimitBytes('video'), chatMediaMaxBytes);
      expect(rules, contains('mediaSize\', 0) <= 665600'));
      expect(rules, contains("mediaUrl', '').size() <= 900000"));
      final s = src('lib/features/chat/chat_screens.dart');
      // delete-for-everyone clears media (cleanup)
      expect(s, contains("'mediaUrl': ''"));
    });
  });

  group('bounded listeners', () {
    test('no whole-collection dashboard listeners', () {
      final s = src('lib/features/admin/admin_screens.dart');
      expect(s, isNot(contains('db.collection(c).snapshots()')));
      expect(s, contains('Timer.periodic(const Duration(minutes: 2)'));
      // exact fees aggregate, no 500-doc fold
      expect(s, contains("aggregate(sum('amount'))"));
      expect(s, contains('Category breakdown is based on the newest 500'));
    });
    test('key lists carry limits', () {
      expect(src('lib/core/widgets/chat_badge.dart'), contains('.limit(200)'));
      expect(
          src('lib/core/widgets/presence_host.dart'), contains('.limit(200)'));
      expect(src('lib/core/data/providers.dart'), contains('.limit(200)'));
      expect(src('lib/features/request/request_screens.dart'),
          contains('.limit(100)'));
      expect(src('lib/features/worker/worker_screens.dart'),
          contains("aggregate(sum('agreedPrice'), count())"));
      expect(src('lib/features/admin/admin_ops2.dart'),
          contains('500-request sample'));
    });
  });

  group('stage5 config', () {
    test('ADMIN_BUILD defaults true (owner: Admin on Pages/APK)', () {
      expect(kAdminBuild, isTrue);
    });
    // Workflow text without comments, so a comment cannot satisfy a check.
    String workflow(String name) => src('.github/workflows/$name')
        .replaceAll('\r\n', '\n')
        .split('\n')
        .where((l) => !l.trimLeft().startsWith('#'))
        .join('\n');

    test('CI runs on pull requests and can gate other workflows', () {
      final ci = workflow('ci.yml');
      expect(ci, contains('\n  pull_request:'));
      expect(ci, contains('\n  workflow_call:'));
      expect(ci, contains('- run: flutter analyze --no-fatal-infos'));
      expect(ci, contains('- run: flutter test\n'));
      expect(ci, contains('working-directory: rules-tests'));
      expect(ci, isNot(contains('continue-on-error')));
    });
    test('publishing workflows build only after the CI checks pass', () {
      for (final f in ['pages.yml', 'build-apk.yml']) {
        final y = workflow(f);
        expect(
            y, contains('  checks:\n    uses: ./.github/workflows/ci.yml\n'),
            reason: f);
        expect(y, contains('  build:\n    needs: checks\n'), reason: f);
        expect(y, contains('ADMIN_BUILD=true'), reason: f);
        expect(y, isNot(contains('continue-on-error')), reason: f);
        expect(y, isNot(contains('always()')), reason: f);
      }
      expect(workflow('pages.yml'), contains('  deploy:\n    needs: build\n'));
    });
    test('every workflow uses the pinned Flutter version', () {
      for (final f in ['ci.yml', 'pages.yml', 'build-apk.yml']) {
        final y = workflow(f);
        expect('subosito/flutter-action@'.allMatches(y).length,
            'flutter-version: 3.50.1'.allMatches(y).length,
            reason: f);
        expect(y, contains('flutter-version: 3.50.1'), reason: f);
      }
    });
    test('APK build is manual and publishes only a release-signed APK', () {
      final apk = workflow('build-apk.yml');
      expect(apk, contains('\non:\n  workflow_dispatch:\npermissions:'));
      expect(
          apk,
          contains('- name: Publish release\n'
              "        if: env.HUNAR_REQUIRE_RELEASE_SIGNING == 'true'\n"));
    });
    test('firebase config targets hunar-near-me-2026', () {
      expect(src('.firebaserc'), contains('hunar-near-me-2026'));
      final fj = src('firebase.json');
      expect(fj, contains('"storage"'));
      expect(fj, contains('storage.rules'));
      expect(src('storage.rules'), contains('Spark'));
    });
    test('gitignore covers secrets/artifacts/failures', () {
      final g = src('.gitignore');
      for (final pat in [
        '*service-account*.json',
        '*.aab',
        '*.apk',
        'test/failures/',
        '.firebase/',
      ]) {
        expect(g, contains(pat), reason: pat);
      }
    });
    test('signing fail-closed, no invented credentials', () {
      final g = src('android/app/build.gradle.kts');
      expect(g, contains('HUNAR_REQUIRE_RELEASE_SIGNING'));
      expect(g, contains('key.properties'));
      expect(g, contains('DEBUG-SIGNED'));
    });
    test('web manifest relative scope for Pages subpath', () {
      final m = src('web/manifest.json');
      expect(m, contains('"scope": "."'));
      expect(m, contains('"start_url": "."'));
    });
    test('iOS usage strings present', () {
      final p = src('ios/Runner/Info.plist');
      for (final k in [
        'NSCameraUsageDescription',
        'NSPhotoLibraryUsageDescription',
        'NSMicrophoneUsageDescription',
        'NSLocationWhenInUseUsageDescription',
      ]) {
        expect(p, contains(k), reason: k);
      }
    });
    test('no hardcoded legacy dev DB password in tracked config', () {
      expect(src('docker-compose.yml'), contains('\${POSTGRES_PASSWORD:?'));
      expect(src('backend/.env.example'), contains('<POSTGRES_PASSWORD>'));
      expect(src('scripts/setup-env.ps1'), contains('dbPassword'));
    });
    test('README accurate: Hunar, email-only, Spark, no TOTP claim', () {
      final r = src('README.md');
      expect(r, startsWith('# Hunar\n'));
      expect(r, contains('hunar-near-me-2026'));
      expect(r, contains('email/password with email verification only'));
      expect(r, isNot(contains('Hunar Near Me')));
      expect(src('START_HERE.txt'), contains('HUNAR - START HERE'));
    });
  });

  group('dead code removed (verified unused)', () {
    test('destinationsFor/bookingIsActive gone', () {
      expect(src('lib/core/actor_navigation.dart'),
          isNot(contains('destinationsFor')));
      expect(src('lib/core/data/booking_logic.dart'),
          isNot(contains('bookingIsActive')));
    });
  });
}
