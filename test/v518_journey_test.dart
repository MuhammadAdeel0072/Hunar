import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/features/auth/auth_repository.dart';

import 'dual_auth_test.dart'
    show FakeEmailGateway, FakePhoneGateway, FakeProfileStore;
import 'package:hunar_near_me/features/auth/email_verification.dart';
import 'package:hunar_near_me/features/auth/profile_sync.dart';

void main() {
  group('worker visibility gate', () {
    test('only approved + available workers are visible to customers', () {
      expect(
          workerVisibleToCustomers({'status': 'approved', 'available': true}),
          isTrue);
      expect(
          workerVisibleToCustomers({'status': 'approved', 'available': false}),
          isFalse);
      expect(
          workerVisibleToCustomers(
              {'status': 'under_review', 'available': true}),
          isFalse);
      expect(workerVisibleToCustomers({'status': 'draft', 'available': true}),
          isFalse);
      expect(
          workerVisibleToCustomers({'status': 'suspended', 'available': true}),
          isFalse);
      expect(workerVisibleToCustomers(const {}), isFalse);
    });

    test('approval needs under_review; payment never blocks it', () {
      expect(
          workerApprovable({'status': 'under_review', 'feeStatus': 'verified'}),
          isTrue);
      // v5.1.10: pending/unpaid fees approve anyway (override).
      expect(
          workerApprovable({'status': 'under_review', 'feeStatus': 'pending'}),
          isTrue);
      expect(
          workerApprovable({'status': 'under_review', 'feeStatus': 'unpaid'}),
          isTrue);
      expect(workerApprovable({'status': 'under_review', 'feeRequired': false}),
          isTrue);
      expect(workerApprovable({'status': 'draft', 'feeStatus': 'verified'}),
          isFalse);
      expect(workerApprovable({'status': 'approved', 'feeStatus': 'verified'}),
          isFalse);
    });
  });

  group('notified workers (Spark: customer client computes the list)', () {
    ({String id, Map<String, dynamic> data}) w(
            String id, Map<String, dynamic> data) =>
        (id: id, data: data);

    final workers = [
      w('w1', {
        'status': 'approved',
        'available': true,
        'mainTrade': 'Electrician',
        'radiusKm': 10,
        'base': {'lat': 31.47, 'lng': 74.27},
      }),
      w('w2', {
        'status': 'approved',
        'available': false, // Available off: never notified
        'mainTrade': 'Electrician',
      }),
      w('w3', {
        'status': 'under_review', // not approved yet
        'available': true,
        'mainTrade': 'Electrician',
      }),
      w('w4', {
        'status': 'approved',
        'available': true,
        'mainTrade': 'Plumber', // wrong trade
      }),
      w('w5', {
        'status': 'approved',
        'available': true,
        'mainTrade': 'Electrician',
        'radiusKm': 5,
        'base': {'lat': 33.72, 'lng': 73.04}, // Islamabad: out of radius
      }),
      w('w6', {
        'status': 'approved',
        'available': true,
        'mainTrade': 'Electrician', // no base point yet: still notified
      }),
      w('cust', {
        'status': 'approved',
        'available': true,
        'mainTrade': 'Electrician', // the customer themselves
      }),
    ];

    test('trade, approval, availability, radius and self are honoured', () {
      final ids = eligibleNotifiedWorkerIds(
        workers: workers,
        category: 'Electrician',
        customerId: 'cust',
        lat: 31.47,
        lng: 74.27,
      );
      expect(ids, ['w1', 'w6']);
    });

    test('targeted request notifies only that worker', () {
      final ids = eligibleNotifiedWorkerIds(
        workers: workers,
        category: 'Electrician',
        customerId: 'cust',
        targetWorkerId: 'w6',
        lat: 31.47,
        lng: 74.27,
      );
      expect(ids, ['w6']);
    });

    test('list is capped at the rules limit of 50', () {
      final many = [
        for (var i = 0; i < 80; i++)
          w('w$i', {
            'status': 'approved',
            'available': true,
            'mainTrade': 'Electrician',
          })
      ];
      final ids = eligibleNotifiedWorkerIds(
          workers: many, category: 'Electrician', customerId: 'cust');
      expect(ids.length, 50);
    });
  });

  group('document shapes match firestore.rules', () {
    test('request: open, offerCount 0, notified count matches list', () {
      final r = requestDocShape(
        customerId: 'cust',
        category: 'Electrician',
        subService: 'Repair',
        description: 'Fan repair',
        location: const {'address': 'Johar Town'},
        geo: 'geo',
        proposedPrice: 500,
        notifiedWorkerIds: const ['w1', 'w2'],
        expiresAt: 'exp',
        createdAt: 'now',
      );
      expect(r['status'], 'open');
      expect(r['offerCount'], 0);
      expect(r['notifiedCount'], 2);
      expect(r['notifiedWorkerIds'], ['w1', 'w2']);
      expect(r.containsKey('assignedWorkerId'), isFalse);
      expect(r.containsKey('targetWorkerId'), isFalse);
    });

    test('offer: pending with positive price and ownership fields', () {
      final o = offerDocShape(
        requestId: 'r1',
        workerId: 'w1',
        workerName: 'Bilal',
        category: 'Electrician',
        price: 600,
        etaMinutes: 30,
        createdAt: 'now',
      );
      expect(o['status'], 'pending');
      expect(o['price'], greaterThan(0));
      expect(o['workerId'], 'w1');
      expect(o['requestId'], 'r1');
    });

    test('booking: awaiting acceptance with both participants and agreed price', () {
      final b = bookingDocShape(
        requestId: 'r1',
        customerId: 'cust',
        workerId: 'w1',
        workerName: 'Bilal',
        category: 'Electrician',
        agreedPrice: 550,
        createdAt: 'now',
      );
      expect(b['status'], 'awaiting_acceptance');
      expect(b['customerId'], 'cust');
      expect(b['workerId'], 'w1');
      expect(b['agreedPrice'], 550);
    });

    test('notification: whitelisted keys, unread, size caps', () {
      final n = notificationDocShape(
        userId: 'w1',
        senderId: 'cust',
        type: 'new_request',
        title: 't' * 200,
        body: 'b' * 2000,
        requestId: 'r1',
        createdAt: 'now',
      );
      expect(n['read'], isFalse);
      expect((n['title'] as String).length, 120);
      expect((n['body'] as String).length, 1000);
      expect(
          n.keys,
          containsAll([
            'userId',
            'senderId',
            'type',
            'title',
            'body',
            'requestId',
            'read',
            'createdAt'
          ]));
      expect(notificationTypes, contains(n['type']));
    });
  });

  group('profile repair', () {
    test('partial merge-write document needs repair', () {
      expect(profileNeedsRepair(null), isTrue);
      expect(profileNeedsRepair({'favouriteWorkerIds': []}), isTrue);
      expect(
          profileNeedsRepair({
            'name': 'Yasir',
            'roles': ['customer'],
          }),
          isTrue); // status/createdAt missing
      expect(
          profileNeedsRepair({
            'name': 'Yasir',
            'roles': ['customer'],
            'status': 'active',
            'createdAt': 'now',
          }),
          isFalse);
    });

    test('repair fills only missing pieces and keeps added roles', () {
      final fields = profileRepairFields(
        {
          'name': 'Yasir',
          'roles': ['customer', 'worker'],
          'favouriteWorkerIds': ['w1'],
        },
        name: 'Ignored',
        role: 'customer',
        createdAt: 'now',
      );
      expect(fields.containsKey('name'), isFalse);
      expect(fields.containsKey('roles'), isFalse);
      expect(fields['status'], 'active');
      expect(fields['createdAt'], 'now');
    });

    test('repair adds the joining role to a partial document', () {
      final fields = profileRepairFields(
        {'savedLocation': {}},
        name: 'Yasir',
        role: 'worker',
        createdAt: 'now',
      );
      expect(fields['name'], 'Yasir');
      expect(fields['roles'], ['worker']);
      expect(profileRepairableWithoutInput({'savedLocation': {}}), isFalse);
      expect(
          profileRepairableWithoutInput({
            'name': 'Yasir',
            'roles': ['customer'],
          }),
          isTrue);
    });

    test('repository repairs an incomplete profile on login', () async {
      final gateway = FakeEmailGateway()
        ..uidValue = 'uid-1'
        ..email = 'yasir@example.com'
        ..verified = true;
      final store = FakeProfileStore()
        ..user = {
          'name': 'Yasir',
          'roles': ['customer'],
          'favouriteWorkerIds': ['w1'],
        };
      final repo = AuthRepository(
        gateway: FakePhoneGateway(),
        emailService: EmailVerificationService(gateway: gateway),
        profileStore: store,
        pendingStore: MemoryPendingProfileStore(),
      );
      final profile = await repo.ensureProfileRepaired();
      expect(profile?['status'], 'active');
      expect(profile?['createdAt'], isNotNull);
      expect(store.user?['status'], 'active');
      expect(store.calls, contains('updateUser'));
      expect(profileNeedsRepair(store.user), isFalse);
    });
  });

  group('addresses and favourites persistence logic', () {
    test('addresses round-trip through the Firestore shape', () {
      final local = [
        {
          'label': 'Home',
          'address': 'Johar Town, Lahore',
          'lat': '31.47',
          'lng': '74.27'
        },
        {'label': 'Work', 'address': 'G-11, Islamabad'},
      ];
      final back = addressesFromFirestore(addressesToFirestore(local));
      expect(back, local);
      expect(addressesFromFirestore(null), isEmpty);
      expect(addressesFromFirestore('junk'), isEmpty);
      expect(
          addressesFromFirestore([
            {'label': 'Home', 'address': '  '},
            {'label': 'Home', 'address': 'Real address'},
          ]).length,
          1);
    });

    test('merge keeps Firestore rows first and never loses local rows', () {
      final merged = mergeAddresses(
        [
          {'label': 'Home', 'address': 'Local only'},
          {'label': 'Work', 'address': 'Same'},
        ],
        [
          {'label': 'Work', 'address': 'Same'},
          {'label': 'Home', 'address': 'From server'},
        ],
      );
      expect(merged.map((a) => a['address']),
          ['Same', 'From server', 'Local only']);
    });

    test('favourites merge as a union', () {
      expect(mergeFavourites({'w1'}, ['w2', 'w1', '']), {'w1', 'w2'});
      expect(mergeFavourites({'w1'}, null), {'w1'});
    });
  });
}
