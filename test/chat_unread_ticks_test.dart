import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';

void main() {
  group('chat unread badge', () {
    test('per-chat and total unread, label caps at 9+', () {
      final chats = [
        {
          'unreadCounts': {'me': 2, 'other': 5}
        },
        {
          'unreadCounts': {'me': 3}
        },
        {
          'unreadCounts': {'other': 9}
        },
        <String, dynamic>{},
        {
          'unreadCounts': {'me': -4}
        },
      ];
      expect(chatUnreadFor(chats[0], 'me'), 2);
      expect(chatUnreadTotal(chats, 'me'), 5);
      expect(chatBadgeLabel(1), '1');
      expect(chatBadgeLabel(9), '9');
      expect(chatBadgeLabel(10), '9+');
      expect(chatBadgeLabel(250), '9+');
    });
  });

  group('ticks: offline 1, online 2 grey, seen 2 blue', () {
    TickState tick(List<dynamic> delivered, List<dynamic> read) => tickStateFor(
        hasServerTimestamp: true,
        deliveredTo: delivered,
        readBy: read,
        otherUid: 'worker');
    test('recipient offline: sent only (one tick)', () {
      expect(tick([], []), TickState.sent);
    });
    test('recipient online/delivered: delivered (two grey)', () {
      expect(tick(['worker'], []), TickState.delivered);
    });
    test('recipient saw it: read (two blue) wins over delivered', () {
      expect(tick(['worker'], ['worker']), TickState.read);
      expect(tick([], ['worker']), TickState.read);
    });
    test('delivered marking only for incoming, not yet delivered', () {
      expect(shouldMarkDelivered(senderId: 'worker', me: 'me', deliveredTo: []),
          isTrue);
      expect(shouldMarkDelivered(senderId: 'me', me: 'me', deliveredTo: []),
          isFalse);
      expect(
          shouldMarkDelivered(
              senderId: 'worker', me: 'me', deliveredTo: ['me']),
          isFalse);
    });
  });

  group('presence freshness', () {
    final now = DateTime(2026, 12, 16, 3);
    test('fresh heartbeat online, stale/offline flag offline', () {
      expect(
          isPresenceOnline(
              online: true,
              lastSeen: now.subtract(const Duration(seconds: 30)),
              now: now),
          isTrue);
      expect(
          isPresenceOnline(
              online: true,
              lastSeen: now.subtract(const Duration(minutes: 7)),
              now: now),
          isTrue,
          reason: 'two missed 3-minute heartbeats are tolerated');
      expect(
          isPresenceOnline(
              online: true,
              lastSeen: now.subtract(const Duration(minutes: 7, seconds: 1)),
              now: now),
          isFalse);
      expect(isPresenceOnline(online: false, lastSeen: now, now: now), isFalse);
      expect(isPresenceOnline(online: true, lastSeen: null, now: now), isFalse);
    });
  });

  test('nav badge, presence host and rules wired', () {
    final nav = File('lib/core/widgets/actor_nav.dart').readAsStringSync();
    expect('ChatBadgeIcon'.allMatches(nav).length, greaterThanOrEqualTo(4),
        reason: 'customer + worker Chats icons, selected and not');
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('PresenceHost('));
    final host = File('lib/core/widgets/presence_host.dart').readAsStringSync();
    expect(host, contains("collection('presence')"));
    expect(host, contains("'deliveredTo': FieldValue.arrayUnion([me])"));
    expect(host.contains("'readBy'"), isFalse,
        reason: 'global host must never mark read (blue) — chat room only');
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('match /presence/{uid}'));
    final screens =
        File('lib/features/chat/chat_screens.dart').readAsStringSync();
    expect(screens, contains('chatBadgeLabel(r.unread)'));
    expect(screens, contains("await _chatRef.update({'unreadCounts.\$me': 0})"),
        reason: 'opening a chat clears its unread count');
  });
  group('delivered pass not gated on unreadCounts (live regression)', () {
    test('incoming last message triggers pass even with unread 0', () {
      expect(
          chatNeedsDeliveredPass({
            'lastSenderId': 'customer',
            'unreadCounts': {'worker': 0}
          }, 'worker'),
          isTrue);
      expect(
          chatNeedsDeliveredPass({
            'unreadCounts': {'worker': 2}
          }, 'worker'),
          isTrue);
      expect(chatNeedsDeliveredPass({'lastSenderId': 'worker'}, 'worker'),
          isFalse);
      expect(chatNeedsDeliveredPass({}, 'worker'), isFalse);
    });
    test('badge/presence streams self-heal and send is atomic', () {
      final badge = File('lib/core/widgets/chat_badge.dart').readAsStringSync();
      expect(badge, contains('authStateChanges'));
      expect(badge, contains('Timer(const Duration(seconds: 3)'));
      final host =
          File('lib/core/widgets/presence_host.dart').readAsStringSync();
      expect(host, contains('chatNeedsDeliveredPass'));
      expect(host, contains('_subscribeChats'));
      expect(host, isNot(contains('chatUnreadFor(data, me) <= 0')));
      final chat =
          File('lib/features/chat/chat_screens.dart').readAsStringSync();
      expect(chat, contains('batch.commit()'));
      expect(chat, contains("unreadCounts.\$other"));
    });
    test('voice replay: mime params stripped, fresh player per play', () {
      expect(
          voicePlaybackMime(mediaMime: 'audio/webm;codecs=opus'), 'audio/webm');
      expect(voicePlaybackMime(mediaMime: 'Audio/MP4'), 'audio/mp4');
      final chat =
          File('lib/features/chat/chat_screens.dart').readAsStringSync();
      expect(chat, contains('Fresh player per play'));
      expect(chat, contains('ReleaseMode.stop'));
    });
  });
}
