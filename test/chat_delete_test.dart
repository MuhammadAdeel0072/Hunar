import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';

void main() {
  final screens =
      File('lib/features/chat/chat_screens.dart').readAsStringSync();
  final rules = File('firestore.rules').readAsStringSync();

  test('long-press menu has Delete for me and Delete for everyone', () {
    expect(screens, contains("title: const Text('Delete for me')"));
    expect(screens, contains("title: const Text('Delete for everyone')"));
    // Everyone-delete is own-message only, no 60-minute hiding.
    expect(screens, contains('if (m.mine && !m.deletedForEveryone)'));
    expect(screens, isNot(contains('within 60 minutes')));
  });

  test('delete for me hides only my side via deletedFor array', () {
    expect(screens, contains("'deletedFor': FieldValue.arrayUnion([_uid])"));
    expect(screens, contains("contains(me)")); // filtered from my list
  });

  test('delete for everyone clears content, placeholder shown', () {
    expect(screens, contains("'deletedForEveryone': true"));
    expect(screens, contains("'mediaUrl': ''"));
    expect(screens, contains('This message was deleted'));
    expect(messagePreview({'deletedForEveryone': true, 'text': 'hi'}),
        'This message was deleted');
  });

  test('preview only updated when deleted message was latest', () {
    expect(screens, contains('_isLatestMessage'));
    expect(screens, contains('if (wasLatest)'));
  });

  test('rules: sender-only delete-for-everyone, soft delete only', () {
    expect(rules, contains('soft delete only'));
    expect(rules,
        contains("resource.data.get('senderId', '') == request.auth.uid"));
    expect(rules, isNot(contains("duration.value(60, 'm')")));
  });
}
