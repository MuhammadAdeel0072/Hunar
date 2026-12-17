import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/admin/admin_ops2.dart';

void main() {
  const dispute = {
    'bookingId': 'booking_abc123',
    'customerId': 'custUid123',
    'workerId': 'workUid456',
    'status': 'open',
    'reason': 'Work not done properly',
  };

  test('customer name resolves from user profile, never the uid', () {
    expect(
      disputePartyName(
        dispute: dispute,
        booking: const {'workerName': 'Ali Electrician'},
        userProfile: const {'name': 'Ahmed Customer'},
        isCustomer: true,
      ),
      'Ahmed Customer',
    );
  });

  test('worker name resolves booking first, then worker profile', () {
    expect(
      disputePartyName(
        dispute: dispute,
        booking: const {'workerName': 'Ali Electrician'},
        userProfile: const {'name': 'Ali User'},
        workerProfile: const {'displayName': 'Ali Pro'},
        isCustomer: false,
      ),
      'Ali Electrician',
    );
    expect(
      disputePartyName(
        dispute: dispute,
        booking: const {},
        workerProfile: const {'displayName': 'Ali Pro'},
        isCustomer: false,
      ),
      'Ali Pro',
    );
  });

  test('unresolved parties fall back to role labels, not ids', () {
    expect(disputePartyName(dispute: dispute, isCustomer: true), 'Customer');
    expect(disputePartyName(dispute: dispute, isCustomer: false), 'Worker');
    // A name field that somehow holds the uid is rejected too.
    expect(
      disputePartyName(
        dispute: {...dispute, 'customerName': 'custUid123'},
        isCustomer: true,
      ),
      'Customer',
    );
  });

  test('card title uses category, never the booking id', () {
    expect(disputeCardTitle(const {'category': 'Electrician'}),
        'Electrician dispute');
    expect(disputeCardTitle(null), 'Dispute');
    expect(disputeCardTitle(const {}), 'Dispute');
  });

  test('disputes screen shows names and keeps the decide action wired', () {
    final src =
        File('lib/features/admin/admin_ops2.dart').readAsStringSync();
    final section = src.substring(src.indexOf('class AdminDisputesScreen'));
    expect(section, contains('Customer: \${names.customer}'));
    expect(section, contains('Worker: \${names.worker}'));
    expect(section, isNot(contains("Customer: \${d.data()['customerId']")));
    expect(section, isNot(contains("Worker: \${d.data()['workerId']")));
    expect(section, isNot(contains("'Booking \${d.data()['bookingId']}'")));
    // Decision action: step-up, shared admin logic, busy guard.
    expect(section, contains('ensureStepUp(context)'));
    expect(section, contains("'adminDecideDispute'"));
    expect(section, contains('contains(d.id)'));
    expect(section, contains('Review and decide'));
  });
}
