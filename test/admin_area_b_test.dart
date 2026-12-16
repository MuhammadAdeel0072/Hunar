import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/worker_report.dart' show buildSimplePdf;
import 'package:hunar_near_me/features/admin/admin_ops.dart';
import 'package:hunar_near_me/features/admin/admin_ops2.dart';

void main() {
  group('announcement send', () {
    final users = <MapEntry<String, Map<String, dynamic>>>[
      const MapEntry('me', {'status': 'active', 'roles': ['customer']}),
      const MapEntry('c1', {'status': 'active', 'roles': ['customer']}),
      const MapEntry('w1', {'status': 'active', 'roles': ['worker']}),
      const MapEntry('both', {
        'status': 'active',
        'roles': ['customer', 'worker']
      }),
      const MapEntry('sus', {'status': 'suspended', 'roles': ['customer']}),
      // A deleted-status doc left by an interrupted account deletion
      // used to poison the whole notification batch (rules deny a
      // notification to it, batch is atomic) -> permission-denied.
      const MapEntry('del', {'status': 'deleted', 'roles': ['worker']}),
      const MapEntry('legacy', {'roles': ['customer']}),
    ];

    test('recipients exclude self, suspended and deleted', () {
      expect(
        announcementRecipients(users, segment: 'all', selfId: 'me'),
        ['c1', 'w1', 'both', 'legacy'],
      );
      expect(
        announcementRecipients(users, segment: 'customers', selfId: 'me'),
        ['c1', 'both', 'legacy'],
      );
      expect(
        announcementRecipients(users, segment: 'workers', selfId: 'me'),
        ['w1', 'both'],
      );
    });

    test('validation gives plain messages at the rules limits', () {
      expect(announcementValidationError('', 'x'), isNotNull);
      expect(announcementValidationError('x', '  '), isNotNull);
      expect(announcementValidationError('a' * 121, 'x'),
          contains('Title is too long'));
      expect(announcementValidationError('x', 'a' * 1001),
          contains('Message is too long'));
      expect(announcementValidationError('a' * 120, 'a' * 1000), isNull);
    });

    test('permission error is friendly, never a raw code', () {
      final e = FirebaseException(
          plugin: 'cloud_firestore', code: 'permission-denied');
      final msg = announcementErrorMessage(e, saved: false);
      expect(msg, contains('do not have permission'));
      expect(msg, isNot(contains('permission-denied')));
      expect(announcementErrorMessage(e, saved: true),
          contains('was saved'));
    });

    test('rules: admin claim can fan out, module aliases align', () {
      final rules = File('firestore.rules').readAsStringSync();
      // Console-provisioned SuperAdmin has unverified e-mail; the
      // notification create must not require contactVerified() for
      // an admin (typeBindingOk still gates by module/relationship).
      expect(rules, contains('allow create: if (contactVerified() || isAdmin())'));
      expect(rules, contains("m == 'announcements' ? 'support'"));
      expect(rules, contains("m == 'moderation' ? 'support'"));
      // Support admin can clear only the reported flag.
      expect(rules, contains(".hasOnly(['reported'])"));
    });

    test('announcement screen sends directly, no step-up', () {
      final src = File('lib/features/admin/admin_ops.dart').readAsStringSync();
      final screen = src.substring(src.indexOf('class AdminAnnouncementsScreen'));
      expect(screen.contains('ensureStepUp'), isFalse);
      expect(screen.contains('announcementRecipients'), isTrue);
      expect(screen.contains("type: 'announcement'"), isTrue);
    });
  });

  group('reports export', () {
    final rows = <Map<String, dynamic>>[
      {
        'id': 'r1',
        'type': 'chat',
        'status': 'open',
        'reason': 'spam, "abuse"',
        'reportedUserId': 'u2',
        'reporterId': 'u1',
        'chatId': 'c1',
        'createdAt': DateTime(2026, 12, 17),
      },
      {
        'id': 'r2',
        'type': 'chat',
        'status': 'resolved',
        'reason': 'fraud',
        'reportedUserId': 'u3',
        'reporterId': 'u1',
        'resolvedBy': 'admin1',
        'createdAt': DateTime(2026, 12, 16),
      },
    ];

    test('csv quotes cells and carries every field', () {
      final csv = adminReportsCsv(rows, filterLabel: 'All reports');
      expect(csv, contains('Hunar user reports,All reports'));
      expect(csv, contains('"spam, ""abuse"""'));
      expect(csv, contains('"r2","chat","resolved","fraud"'));
      expect(csv, contains('"admin1"'));
    });

    test('pdf lines summarize and build a valid pdf', () {
      final lines = adminReportsLines(rows, filterLabel: 'All reports');
      expect(lines.first, 'Hunar - User Reports');
      expect(lines[2], 'Total: 2 (open 1, resolved 1)');
      final pdf = buildSimplePdf(lines);
      expect(utf8.decode(pdf.take(8).toList()), '%PDF-1.4');
      expect(utf8.decode(pdf), contains('%%EOF'));
    });

    test('reports screen offers PDF + CSV export and reopen', () {
      final src =
          File('lib/features/admin/admin_ops2.dart').readAsStringSync();
      final reports = src.substring(
          src.indexOf('class AdminReportsScreen'),
          src.indexOf('// ------------------------------------------------------------ reported chats'));
      expect(reports, contains('Export PDF'));
      expect(reports, contains('Export CSV'));
      expect(reports, contains("'Reopen'"));
      expect(reports, contains('openReportedChatSheet'));
    });
  });

  group('moderation queues', () {
    test('newest first, undated last', () {
      final sorted = sortAdminRowsNewest([
        {'id': 'old', 'createdAt': DateTime(2026, 1, 1)},
        {'id': 'none'},
        {'id': 'new', 'createdAt': DateTime(2026, 12, 1)},
      ]);
      expect(sorted.map((m) => m['id']), ['new', 'old', 'none']);
    });

    test('reviews/reports/chats gate on the grantable support module', () {
      final src =
          File('lib/features/admin/admin_ops2.dart').readAsStringSync();
      expect(src.contains("module: 'moderation'"), isFalse);
      expect(src.contains("module: 'reports'"), isFalse);
      expect('module: \'support\','.allMatches(src).length,
          greaterThanOrEqualTo(3));
    });

    test('reported chats can be marked reviewed; disputes filter', () {
      final src =
          File('lib/features/admin/admin_ops2.dart').readAsStringSync();
      expect(src, contains("'Mark reviewed'"));
      expect(src, contains("update({'reported': false})"));
      final disputes =
          src.substring(src.indexOf('class AdminDisputesScreen'));
      expect(disputes, contains("('decided', 'Decided')"));
      expect(disputes, contains('Enter a decision reason'));
    });
  });
}
