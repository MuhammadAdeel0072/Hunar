import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/support_logic.dart';

void main() {
  group('Phase 9 support tickets', () {
    test('validation', () {
      expect(validateTicket(category: 'booking', subject: 'Help needed', description: 'My booking has an issue today', priority: 'high'), isNull);
      expect(validateTicket(category: 'x', subject: 'Help', description: 'long enough description', priority: 'low'), isNotNull);
      expect(validateTicket(category: 'other', subject: 'Hi', description: 'long enough description', priority: 'low'), isNotNull);
      expect(validateTicket(category: 'other', subject: 'Hello', description: 'short', priority: 'low'), isNotNull);
    });
    test('transitions and filters', () {
      expect(ticketTransitionAllowed('open', 'in_progress'), isTrue);
      expect(ticketTransitionAllowed('open', 'resolved'), isTrue);
      expect(ticketTransitionAllowed('closed', 'open'), isFalse);
      expect(ticketTransitionAllowed('resolved', 'closed'), isTrue);
      expect(ticketMatchesFilter({'status': 'in_progress'}, 'pending'), isTrue);
      expect(ticketMatchesFilter({'status': 'closed'}, 'open'), isFalse);
    });
    test('history entry audit fields', () {
      final e = ticketHistoryEntry(action: 'resolved', actorId: 'admin1', note: 'done');
      expect(e['actorId'], 'admin1');
      expect(e['action'], 'resolved');
    });
  });
  group('Phase 9 rules and reuse guards', () {
    final rules = File('firestore.rules').readAsStringSync();
    test('ticket ownership and admin-only update', () {
      expect(rules, contains("request.resource.data.userId == request.auth.uid"));
      expect(rules, contains("hasModule('support')"));
      expect(rules, contains("match /history/{hid}"));
      expect(rules, contains("'pending', 'in_progress', 'resolved', 'closed'"));
    });
    test('dashboard real dispute/ticket counts, user ticket route', () {
      final admin = File('lib/features/admin/admin_screens.dart').readAsStringSync();
      expect(admin, contains("collection('disputes')"));
      expect(admin, contains("collection('supportTickets')"));
      expect(admin, contains('Open disputes'));
      final router = File('lib/core/router/app_router.dart').readAsStringSync();
      expect(router, contains("path: '/support'"));
    });
    test('existing verification/suspension reused, no CNIC claim', () {
      final people = File('lib/features/admin/admin_people.dart').readAsStringSync();
      expect(people, contains('adminSetUserStatus'));
      final doc = File('docs/PHASE_9_ADMIN_SUPPORT.md').readAsStringSync();
      expect(doc, contains('CNIC'));
      expect(doc, contains('deferred'));
    });
  });
}
