// A professional's private record (FR-PRO-003, FR-PRO-014).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/worker_private.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart';

void main() {
  test('dismissed and quoted requests are remembered once', () {
    var lists = rememberRequest(null, 'dismissed', 'r1');
    lists = rememberRequest(lists, 'quoted', 'r2');
    lists = rememberRequest(lists, 'dismissed', 'r1');
    expect(lists, {
      'dismissed': ['r1'],
      'quoted': ['r2'],
    });
    expect(decidedRequests(lists), {'r1', 'r2'});
    expect(decidedRequests(null), isEmpty);
  });

  test('the oldest request is dropped when the list is full', () {
    Map<String, dynamic>? lists;
    for (var i = 0; i <= maxRememberedRequests; i++) {
      lists = rememberRequest(lists, 'dismissed', 'r$i');
    }
    final ids = lists!['dismissed'] as List;
    expect(ids, hasLength(maxRememberedRequests));
    expect(ids.first, 'r1');
    expect(ids.last, 'r$maxRememberedRequests');
  });

  test('old public data is found once, clean profiles are left alone', () {
    const exact = GeoPoint(33.70153, 73.04387);
    expect(publicLeftovers(const {'base': exact}), (base: exact, lists: false));
    expect(publicLeftovers(const {'declinedRequestIds': []}),
        (base: null, lists: true));
    expect(publicLeftovers(const {'base': GeoPoint(33.70, 73.04)}), isNull);
    expect(publicLeftovers(const {}), isNull);
  });

  test('a dismissed request leaves the list of new ones', () {
    bool open(Set<String> decided) => requestOpenForWorker(
        workerId: 'w1',
        worker: const {'status': 'approved', 'mainTrade': 'Electrician'},
        requestId: 'r1',
        request: const {
          'status': 'open',
          'customerId': 'c1',
          'category': 'Electrician'
        },
        decided: decided,
        now: DateTime(2026, 12, 25));
    expect(open(const {}), isTrue);
    expect(open(const {'r1'}), isFalse);
  });
}
