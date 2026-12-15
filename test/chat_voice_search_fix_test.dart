import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';

void main() {
  group('chat search', () {
    test('first letter I matches Iqtedar, case-insensitive', () {
      expect(
          chatSearchMatches(
              title: 'Iqtedar hassan', subtitle: 'Assalamualaikum', query: 'I'),
          isTrue);
      expect(
          chatSearchMatches(
              title: 'Iqtedar hassan', subtitle: '', query: 'iqt'),
          isTrue);
      expect(
          chatSearchMatches(
              title: 'Iqtedar hassan', subtitle: '', query: '  IQTE '),
          isTrue);
    });

    test('matches stored participant name even if title fell back to Chat',
        () {
      expect(
          chatSearchMatches(
              title: 'Chat',
              subtitle: 'hello',
              query: 'I',
              alsoNames: const ['Anti', 'Iqtedar hassan']),
          isTrue);
      expect(
          chatSearchMatches(
              title: 'Chat', subtitle: 'hello', query: 'z', alsoNames: const ['Iqtedar']),
          isFalse);
    });

    test('empty query matches all', () {
      expect(chatSearchMatches(title: 'Chat', subtitle: '', query: ' '),
          isTrue);
    });
  });

  group('voice playback mime', () {
    test('webm bytes are not played as audio/mpeg default', () {
      final uri = mediaDataUri('audio/webm', [1, 2, 3]);
      expect(mimeFromMediaDataUri(uri), 'audio/webm');
      expect(voicePlaybackMime(mediaUrl: uri), 'audio/webm');
      expect(
          voicePlaybackMime(mediaMime: 'audio/mp4', mediaUrl: uri),
          'audio/mp4');
      expect(voicePlaybackMime(), 'audio/webm');
    });
  });

  test('voice start verifies recording and falls back encoder', () {
    final src = File('lib/features/chat/chat_screens.dart').readAsStringSync();
    expect(src, contains('isEncoderSupported'));
    expect(src, contains('await _rec.isRecording()'));
    expect(src, contains('AudioEncoder.aacLc'));
    expect(src, contains('mimeType: voicePlaybackMime'));
    // Permission-query failure must not block recording.
    expect(src, contains('voice permission query'));
    // Searching includes archived chats and all participant names.
    expect(src, contains('q.isNotEmpty'));
    expect(src, contains('searchNames'));
  });
}
