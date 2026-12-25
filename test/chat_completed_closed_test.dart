import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/auth/auth_validators.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';

void main() {
  group('chat closes when the service completes (owner 2026-12-16)', () {
    test('active booking statuses keep chat open', () {
      for (final s in [
        'awaiting_acceptance',
        'booked',
        'on_the_way',
        'in_progress',
        'done_by_worker',
      ]) {
        expect(chatClosedForBookingStatus(s), isFalse, reason: s);
      }
      expect(chatClosedForBookingStatus(null), isFalse);
    });

    test('completed and other closed statuses end the chat', () {
      for (final s in [
        'completed',
        'disputed',
        'cancelled',
        'declined',
        'expired',
      ]) {
        expect(chatClosedForBookingStatus(s), isTrue, reason: s);
      }
    });

    test('inbox visibility follows the linked booking status', () {
      const statuses = {'b1': 'completed', 'b2': 'in_progress'};
      // Bid-stage chat (no booking yet) is visible.
      expect(chatVisibleForBooking({'requestId': 'r1'}, statuses), isTrue);
      // Active booking chat is visible.
      expect(chatVisibleForBooking({'bookingId': 'b2'}, statuses), isTrue);
      // Completed booking chat is gone from the list.
      expect(chatVisibleForBooking({'bookingId': 'b1'}, statuses), isFalse);
      // Unknown status never hides a chat on a guess.
      expect(chatVisibleForBooking({'bookingId': 'bx'}, statuses), isTrue);
    });

    test('unread badge ignores completed-booking chats', () {
      final chats = [
        {
          'bookingId': 'b1',
          'unreadCounts': {'me': 4}
        },
        {
          'bookingId': 'b2',
          'unreadCounts': {'me': 2}
        },
        {
          'requestId': 'r1',
          'unreadCounts': {'me': 1}
        },
      ];
      expect(
          chatVisibleUnreadTotal(
              chats, 'me', {'b1': 'completed', 'b2': 'booked'}),
          3);
    });

    test('rules deny sends for a completed booking', () {
      final rules = File('firestore.rules')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(rules, contains('function bookingChatOpen'));
      expect(rules,
          contains("in ['completed', 'disputed', 'cancelled', 'declined',"));
      // Winning offer must not resurrect the closed chat.
      expect(
          rules,
          contains("in ['open', 'offered', 'awaiting_professional',\n"
              "                           'action_needed']"));
    });

    test('client hides room/inbox/badge and booking Chat button', () {
      final chat =
          File('lib/features/chat/chat_screens.dart').readAsStringSync();
      expect(chat, contains('chatVisibleForBooking'));
      expect(chat, contains('Service completed'));
      expect(chat, contains('_chatClosed'));
      final badge = File('lib/core/widgets/chat_badge.dart').readAsStringSync();
      expect(badge, contains('chatVisibleUnreadTotal'));
      final journey =
          File('lib/features/journey/journey_screens.dart').readAsStringSync();
      expect(journey, contains('chatClosedForBookingStatus(status)'));
    });
  });

  group('signup password: name-only is acceptable (owner check)', () {
    test('letters-only, digits-only and mixed 8-15 all pass', () {
      expect(AuthValidators.newPassword('abcdefgh'), isNull);
      expect(AuthValidators.newPassword('adeelkhan'), isNull);
      expect(AuthValidators.newPassword('12345678'), isNull);
      expect(AuthValidators.newPassword('adeel123'), isNull);
      expect(AuthValidators.newPassword('abcdefghijklmno'), isNull);
    });

    test('too short, too long and spaces still rejected', () {
      expect(AuthValidators.newPassword('adeel12'), contains('at least 8'));
      expect(AuthValidators.newPassword('abcdefghijklmnop'),
          contains('15 characters or less'));
      expect(AuthValidators.newPassword('adeel khan'), contains('spaces'));
    });
  });
}
