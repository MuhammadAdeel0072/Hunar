import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';

void main() {
  group('WhatsApp-style chat date separators', () {
    final now = DateTime(2026, 12, 16, 3, 13);

    test('labels: Today, Yesterday, specific date', () {
      expect(
          chatDateSeparatorLabel(DateTime(2026, 12, 16, 0, 1), now), 'Today');
      expect(
          chatDateSeparatorLabel(DateTime(2026, 12, 16, 23, 59), now), 'Today');
      expect(chatDateSeparatorLabel(DateTime(2026, 12, 15, 23, 59), now),
          'Yesterday');
      expect(chatDateSeparatorLabel(DateTime(2026, 12, 12, 10, 30), now),
          '12 Dec 2026');
      expect(
          chatDateSeparatorLabel(DateTime(2025, 1, 5, 9), now), '5 Jan 2025');
    });

    test('yesterday works across month and year boundaries', () {
      expect(
          chatDateSeparatorLabel(
              DateTime(2026, 11, 30, 22), DateTime(2026, 12, 1, 8)),
          'Yesterday');
      expect(
          chatDateSeparatorLabel(
              DateTime(2025, 12, 31, 23, 59), DateTime(2026, 1, 1, 0, 1)),
          'Yesterday');
      expect(
          chatDateSeparatorLabel(
              DateTime(2026, 2, 28, 12), DateTime(2026, 3, 1, 12)),
          'Yesterday');
    });

    test('grouping is by local calendar day, not 24-hour window', () {
      // Two minutes apart but different calendar days -> new group.
      expect(
          shouldShowChatDateSeparator(
            previousMessageAt: DateTime(2026, 12, 15, 23, 59),
            messageAt: DateTime(2026, 12, 16, 0, 1),
          ),
          isTrue);
      // Almost 24 hours apart but same calendar day -> same group.
      expect(
          shouldShowChatDateSeparator(
            previousMessageAt: DateTime(2026, 12, 16, 0, 1),
            messageAt: DateTime(2026, 12, 16, 23, 59),
          ),
          isFalse);
      // First visible message always gets a separator.
      expect(
          shouldShowChatDateSeparator(previousMessageAt: null, messageAt: now),
          isTrue);
    });

    test('a multi-day thread yields one separator per day, in order', () {
      final msgs = [
        DateTime(2026, 12, 12, 9),
        DateTime(2026, 12, 12, 18),
        DateTime(2026, 12, 15, 23, 59),
        DateTime(2026, 12, 16, 0, 1),
        DateTime(2026, 12, 16, 3),
      ];
      final labels = <String>[];
      for (var i = 0; i < msgs.length; i++) {
        if (shouldShowChatDateSeparator(
          previousMessageAt: i == 0 ? null : msgs[i - 1],
          messageAt: msgs[i],
        )) {
          labels.add(chatDateSeparatorLabel(msgs[i], now));
        }
      }
      expect(labels, ['12 Dec 2026', 'Yesterday', 'Today']);
    });

    test('UTC timestamps group by local day', () {
      // Same instant expressed in UTC must land on its local day.
      final local = DateTime(2026, 12, 16, 1, 30);
      expect(isSameChatLocalDay(local.toUtc(), local), isTrue);
      expect(chatDateSeparatorLabel(local.toUtc(), now), 'Today');
    });

    test('thread renders separator pill above each day group', () {
      final screens =
          File('lib/features/chat/chat_screens.dart').readAsStringSync();
      expect(screens, contains('_dateSeparator('));
      expect(screens, contains('shouldShowChatDateSeparator('));
      expect(screens, contains('chatDateSeparatorLabel(m.at, now)'));
    });

    test('chat header: DP right next to back arrow, minimal gap', () {
      final screens =
          File('lib/features/chat/chat_screens.dart').readAsStringSync();
      final header = screens.substring(
          screens.indexOf("leading: const AppBackButton(fallback: '/chats'),\n"
              '        // WhatsApp-style tight header'));
      expect(header, contains('leadingWidth: 44'));
      expect(header, contains('titleSpacing: 0'));
      expect(header, contains('const SizedBox(width: 8)'),
          reason: 'small DP-to-username gap');
    });
  });
}
