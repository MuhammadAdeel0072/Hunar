import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';

void main() {
  test('media data URI round-trips bytes (voice/image/file)', () {
    final bytes = List<int>.generate(1000, (i) => i % 256);
    final uri = mediaDataUri('audio/webm', bytes);
    expect(uri, startsWith('data:audio/webm;base64,'));
    expect(bytesFromMediaDataUri(uri), bytes);
    expect(bytesFromMediaDataUri('https://example.com/a.m4a'), isNull);
    expect(bytesFromMediaDataUri(null), isNull);
    expect(bytesFromMediaDataUri('data:audio/webm;base64,!!!'), isNull);
  });

  test('max media fits Firestore 1 MiB document as base64', () {
    final uri = mediaDataUri(
        'image/jpeg', List<int>.filled(chatMediaMaxBytes, 7));
    expect(uri.length, lessThan(900000));
    expect(mediaTooLargeMessage('document'), contains('650 KB'));
    expect(mediaTooLargeMessage('voice'), contains('voice note'));
  });

  test('message shape carries data URI in whitelisted mediaUrl', () {
    final shape = messageDocShape(
      senderId: 'u1',
      type: 'voice',
      mediaUrl: mediaDataUri('audio/mp4', [1, 2, 3]),
      mediaName: 'voice.m4a',
      mediaSize: 3,
      mediaMime: 'audio/mp4',
      durationMs: 2000,
      clientId: 'c1',
    );
    expect(shape['mediaUrl'], startsWith('data:audio/mp4;base64,'));
    expect(shape.containsKey('mediaPath'), isFalse);
    expect(jsonEncode(shape), contains('voice'));
  });

  test('emoji inserts at cursor and replaces selection', () {
    expect(insertEmojiAtCursor('hello', 5, 5, '😀'), ('hello😀', 7));
    expect(insertEmojiAtCursor('hello', 0, 0, '👍'), ('👍hello', 2));
    expect(insertEmojiAtCursor('hello', 1, 4, '❤️'), ('h❤️o', 1 + '❤️'.length));
    expect(insertEmojiAtCursor('hi', -1, -1, '🙏'), ('hi🙏', 4));
  });

  test('chat media no longer depends on Firebase Storage; calls untouched',
      () {
    final src =
        File('lib/features/chat/chat_screens.dart').readAsStringSync();
    expect(src, isNot(contains('FirebaseStorage')));
    expect(src, contains('mediaDataUri(q.mime, q.bytes)'));
    expect(src, contains('BytesSource'));
    expect(src, contains('Image.memory'));
    expect(src, contains('withData: true'));
    // Voice/video call buttons preserved exactly.
    expect(src, contains("tooltip: 'Voice call'"));
    expect(src, contains("tooltip: 'Video call'"));
    expect(src, contains('_openCall(video: false)'));
    expect(src, contains('_openCall(video: true)'));
  });
}
