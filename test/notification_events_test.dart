import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';

void main() {
  test('banner shows for every meaningful event type', () {
    for (final type in [
      'new_offer',
      'offer_countered',
      'offer_accepted',
      'offer_declined',
      'offer_withdrawn',
      'booking_update',
      'chat_message',
      'new_request',
      'wallet_update',
      'dispute_update',
      'support_update',
      'verification_update',
      'announcement',
    ]) {
      expect(
        shouldShowNotificationBanner(
          isInitialSnapshot: false,
          alreadySeen: false,
          notification: {'type': type, 'read': false},
        ),
        isTrue,
        reason: type,
      );
    }
  });

  test('every action notifies the other side (source guard)', () {
    String read(String p) => File(p).readAsStringSync();
    final journey = read('lib/features/journey/journey_screens.dart');
    final worker = read('lib/features/worker/worker_screens.dart');
    final request = read('lib/features/request/request_screens.dart') +
        read('lib/features/request/request_recovery.dart');
    final bookings = read('lib/core/data/booking_repository.dart');
    final chat = read('lib/features/chat/chat_screens.dart');
    final adminWallet = read('lib/features/admin/admin_wallet.dart');
    final adminCore = read('lib/features/admin/admin_core.dart');
    final adminOps2 = read('lib/features/admin/admin_ops2.dart');
    final rules = read('firestore.rules');

    // Customer accepts offer -> worker; counter -> worker;
    // decline -> worker; dispute -> worker; review -> worker;
    // booking lifecycle -> other party.
    expect(bookings, contains("type: 'offer_accepted'"));
    // Not selected and changed requests -> quoting professionals.
    expect(bookings, contains("title: 'Another professional was selected'"));
    expect(bookings, contains("type: 'request_updated'"));
    expect(journey, contains("type: 'offer_countered'"));
    expect(journey, contains("type: 'offer_declined'"));
    expect(journey, contains("'Dispute raised on your booking'"));
    expect(journey, contains('star review'));
    expect(journey, contains("type: 'booking_update'"));
    // Worker bid/edit -> customer; withdraw -> customer.
    expect(worker, contains("type: 'new_offer'"));
    expect(worker, contains("type: 'offer_withdrawn'"));
    // New request -> workers; cancel -> offered workers.
    expect(request, contains("type: 'new_request'"));
    expect(request, contains("title: 'Request cancelled by customer'"));
    // Chat message -> other side.
    expect(chat, contains("type: 'chat_message'"));
    // Admin wallet/fee/verification/dispute decisions -> user.
    expect(adminWallet, contains("type: 'wallet_update'"));
    expect(adminCore, contains("type: 'wallet_update'"));
    expect(adminCore, contains("title: 'Worker application approved'"));
    // Dispute decision notification is sent by the shared
    // admin_core logic; the disputes screen wires into it.
    expect(adminCore, contains("type: 'dispute_update'"));
    expect(adminOps2, contains("'adminDecideDispute'"));
    // Rules bind the new types to real relationships.
    expect(rules, contains("type == 'offer_declined'"));
    expect(rules, contains("type == 'offer_withdrawn'"));
  });
}
