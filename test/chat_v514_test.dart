import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/features/chat/chat_models.dart';
import 'package:hunar_near_me/features/chat/chat_screens.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('chat room identity (FR-CHAT-01)', () {
    test('deterministic id is same from both sides, no duplicates', () {
      expect(chatIdForPair('cust1', 'work9'), 'cust1_work9');
      expect(chatIdForPair('work9', 'cust1'), 'cust1_work9');
    });

    test('chat doc shape matches rules contract', () {
      final d = chatDocShape(
          me: 'work9', otherUid: 'cust1', otherName: 'Ali', bookingId: 'b1');
      expect(d['participants'], ['cust1', 'work9']);
      expect(d['participantIds'], ['cust1', 'work9']);
      expect(d['customerId'], 'work9');
      expect(d['workerId'], 'cust1');
      expect(d['bookingId'], 'b1');
      for (final k in [
        'participantNames',
        'participantPhotos',
        'lastMessage',
        'lastSenderId',
        'unreadCounts',
        'typing',
        'pinnedBy',
        'mutedBy',
        'archivedBy',
        'blockedBy',
      ]) {
        expect(d.containsKey(k), isTrue, reason: k);
      }
    });

    test('message shape: types, reply, media, caps text at 4000', () {
      final m = messageDocShape(
          senderId: 'u1',
          type: 'image',
          text: 'x' * 5000,
          mediaUrl: 'https://x/y.jpg',
          replyToId: 'm0',
          replyToText: 'hello',
          clientId: 'c1');
      expect((m['text'] as String).length, 4000);
      expect(m['type'], 'image');
      expect(m['replyToText'], 'hello');
      expect(m['deletedForEveryone'], isFalse);
      expect(m['reactions'], isEmpty);
    });
  });

  group('ticks and windows (FR-CHAT-02/05/13)', () {
    test('queued -> sent -> delivered -> read', () {
      expect(
          tickStateFor(
              hasServerTimestamp: false,
              deliveredTo: const [],
              readBy: const [],
              otherUid: 'b'),
          TickState.queued);
      expect(
          tickStateFor(
              hasServerTimestamp: true,
              deliveredTo: const [],
              readBy: const [],
              otherUid: 'b'),
          TickState.sent);
      expect(
          tickStateFor(
              hasServerTimestamp: true,
              deliveredTo: const ['b'],
              readBy: const [],
              otherUid: 'b'),
          TickState.delivered);
      expect(
          tickStateFor(
              hasServerTimestamp: true,
              deliveredTo: const ['b'],
              readBy: const ['b'],
              otherUid: 'b'),
          TickState.read);
    });

    test('delete-for-everyone 60 min, edit 5 min', () {
      final t = DateTime(2026, 12, 13, 10);
      expect(
          canDeleteForEveryone(t, t.add(const Duration(minutes: 59))), isTrue);
      expect(
          canDeleteForEveryone(t, t.add(const Duration(minutes: 61))), isFalse);
      expect(canEditMessage(t, t.add(const Duration(minutes: 4))), isTrue);
      expect(canEditMessage(t, t.add(const Duration(minutes: 6))), isFalse);
    });

    test('media limits fit Spark Firestore message (no Storage)', () {
      for (final t in ['image', 'video', 'document', 'voice']) {
        expect(mediaLimitBytes(t), chatMediaMaxBytes);
      }
      // Base64 of the max raw size fits a 1 MiB Firestore document.
      expect(chatMediaMaxBytes * 4 ~/ 3, lessThan(1024 * 1024));
    });

    test('specific friendly errors, no raw code or rules guide', () {
      final e = chatErrorMessage(
          Exception('[cloud_firestore/permission-denied] denied'));
      expect(e, contains('Chat could not be opened'));
      expect(e, isNot(contains('Code:')));
      expect(e, isNot(contains('Firestore rules')));
      expect(chatErrorMessage(Exception('unavailable')),
          contains('No internet connection'));
    });

    test('previews label media', () {
      expect(messagePreview({'type': 'image'}), contains('Photo'));
      expect(messagePreview({'type': 'voice'}), contains('Voice'));
      expect(messagePreview({'type': 'text', 'text': 'hello'}), 'hello');
      expect(messagePreview({'type': 'text', 'deletedForEveryone': true}),
          contains('delete'));
    });
  });

  group('thread actions (live document shapes)', () {
    test('send shape carries reply; react/star/delete fields exist', () {
      final m = messageDocShape(
        senderId: 'cust1',
        type: 'text',
        text: 'The fan needs repairing',
        replyToId: 'm0',
        replyToText: 'Hello',
        clientId: 'c1',
      );
      expect(m['text'], 'The fan needs repairing');
      expect(m['replyToText'], 'Hello');
      expect(m['reactions'], isEmpty);
      expect(m['starredBy'], isEmpty);
      expect(m['deletedFor'], isEmpty);
      expect(m['deletedForEveryone'], isFalse);
      // Deleted messages preview as deleted, never as their text.
      expect(
          messagePreview({'type': 'text', 'text': 'secret',
            'deletedForEveryone': true}),
          'This message was deleted');
    });

    test('pin/mute/archive/block/unread are per-user live fields', () {
      final d = chatDocShape(me: 'cust1', otherUid: 'work9');
      for (final k in [
        'pinnedBy',
        'mutedBy',
        'archivedBy',
        'blockedBy',
      ]) {
        expect(d[k], isEmpty, reason: k);
      }
      expect(d['unreadCounts'], {'cust1': 0, 'work9': 0});
      // The live screen toggles exactly these fields on Firestore
      // and resets only my unread count when the thread is read.
      final screens =
          File('lib/features/chat/chat_screens.dart').readAsStringSync();
      for (final field in [
        "'pinnedBy'",
        "'mutedBy'",
        "'archivedBy'",
        "'blockedBy'",
        "'unreadCounts.\$me': 0",
        "'reactions.\$_uid'",
        "'starredBy'",
        "'deletedForEveryone': true",
      ]) {
        expect(screens, contains(field), reason: field);
      }
    });
  });

  Future<void> pumpAt(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        ProviderScope(child: MaterialApp(home: child)));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('360x740 chat inbox: backend unavailable, no sample chats',
      (tester) async {
    await pumpAt(tester, const ChatInboxScreen());
    expect(find.text('Chats'), findsWidgets);
    expect(find.text('Chats could not be loaded'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Bilal Hussain'), findsNothing);
    expect(find.textContaining('Demo'), findsNothing);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(ChatInboxScreen),
        matchesGoldenFile('goldens/chat_inbox_360.png'));
  });

  testWidgets(
      '360x740 chat thread without backend: could-not-load state, '
      'no auto-reply', (tester) async {
    await pumpAt(tester, const ChatRoomScreen(chatId: 'cust1_work9'));
    expect(find.text('Chat could not be loaded'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Bilal Hussain'), findsNothing);
    expect(find.textContaining('Demo reply'), findsNothing);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(ChatRoomScreen),
        matchesGoldenFile('goldens/chat_thread_360.png'));
  });

  testWidgets(
      'worker profile without backend: profile could not be loaded, '
      'no chat thread is faked', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(routes: [
      GoRoute(
          path: '/',
          builder: (_, __) =>
              const WorkerProfileScreen(workerId: 'worker_fixture_1')),
      GoRoute(
          path: '/chat/:id',
          builder: (_, s) => ChatRoomScreen(chatId: s.pathParameters['id']!)),
      GoRoute(path: '/request/new', builder: (_, __) => const Scaffold()),
    ]);
    await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Profile could not be loaded'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Bilal Hussain'), findsNothing);
    expect(find.byIcon(Icons.chat_bubble_outline), findsNothing);
    expect(find.byType(ChatRoomScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'chat thread without backend has no message actions to open',
      (tester) async {
    await pumpAt(tester, const ChatRoomScreen(chatId: 'cust1_work9'));
    expect(find.text('Chat could not be loaded'), findsOneWidget);
    expect(find.text('Reply'), findsNothing);
    expect(find.text('Delete for me'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
