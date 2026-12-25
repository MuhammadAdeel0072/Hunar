import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/states.dart' show logLoadError;
import 'request_details.dart' show roundedPoint;

/// What a professional keeps private: the exact base point and the
/// requests they passed on or answered (FR-PRO-003, FR-PRO-014). Their
/// public profile holds a rounded point only.
class WorkerPrivate {
  WorkerPrivate(this.uid, [FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;
  final String uid;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get profile =>
      _db.collection('workers').doc(uid);
  DocumentReference<Map<String, dynamic>> get _base =>
      profile.collection('private').doc('location');
  DocumentReference<Map<String, dynamic>> get _requests =>
      profile.collection('private').doc('requests');

  Future<bool> hasBase() async => (await _base.get()).data()?['geo'] != null;

  /// Saves the base point; [draft] is used when no profile exists yet.
  Future<void> saveBase(
      {required double lat,
      required double lng,
      required String areaLabel,
      required Map<String, dynamic> draft}) async {
    final exists = (await profile.get()).exists;
    final public = {
      'base': roundedPoint(lat, lng),
      if (areaLabel.isNotEmpty) 'areaLabel': areaLabel,
    };
    final batch = _db.batch();
    exists
        ? batch.update(profile, public)
        : batch.set(profile, {...draft, ...public});
    batch.set(_base, _place(GeoPoint(lat, lng)));
    await batch.commit();
  }

  Map<String, dynamic> _place(GeoPoint p) =>
      {'geo': p, 'updatedAt': FieldValue.serverTimestamp()};

  /// Requests that no longer belong in the list of new ones.
  Stream<Set<String>> decided() =>
      _requests.snapshots().map((d) => decidedRequests(d.data()));

  Future<void> dismiss(String requestId) async =>
      _requests.set(await _with('dismissed', requestId));

  /// Adds the quoted request to [batch], which also sends the offer.
  Future<void> addQuoted(WriteBatch batch, String requestId) async =>
      batch.set(_requests, await _with('quoted', requestId));

  Future<Map<String, dynamic>> _with(String list, String id) async =>
      rememberRequest((await _requests.get()).data(), list, id);

  /// Moves what an older app version stored publicly. Safe to repeat.
  Future<void> tidy(Map<String, dynamic> public) async {
    final move = publicLeftovers(public);
    if (move == null) return;
    try {
      final batch = _db.batch();
      if (move.base case final base?) {
        if (!await hasBase()) batch.set(_base, _place(base));
      }
      if (move.lists) {
        var lists = (await _requests.get()).data();
        for (final id in (public['declinedRequestIds'] as List?) ?? const []) {
          lists = rememberRequest(lists, 'dismissed', '$id');
        }
        for (final id in (public['offeredRequestIds'] as List?) ?? const []) {
          lists = rememberRequest(lists, 'quoted', '$id');
        }
        if (lists != null) batch.set(_requests, lists);
      }
      batch.update(profile, {
        if (move.base case final base?)
          'base': roundedPoint(base.latitude, base.longitude),
        if (move.lists) ...{
          'declinedRequestIds': FieldValue.delete(),
          'offeredRequestIds': FieldValue.delete(),
        },
      });
      await batch.commit();
    } catch (e) {
      logLoadError('tidy professional record', e);
    }
  }
}

/// The newest requests kept in each private list.
const maxRememberedRequests = 400;

Set<String> decidedRequests(Map<String, dynamic>? private) => {
      for (final list in ['dismissed', 'quoted'])
        ...((private?[list] as List?) ?? const []).map((e) => '$e'),
    };

/// [private] with [id] added to [list], the oldest dropped first.
Map<String, dynamic> rememberRequest(
    Map<String, dynamic>? private, String list, String id) {
  List<String> ids(String name) =>
      ((private?[name] as List?) ?? const []).map((e) => '$e').toList();
  final next = [...ids(list).where((e) => e != id), id];
  return {
    'dismissed': ids('dismissed'),
    'quoted': ids('quoted'),
    list: next.length > maxRememberedRequests
        ? next.sublist(next.length - maxRememberedRequests)
        : next,
  };
}

/// What must leave the public profile, or null when it is clean.
({GeoPoint? base, bool lists})? publicLeftovers(Map<String, dynamic> public) {
  final base = public['base'];
  final exact =
      base is GeoPoint && roundedPoint(base.latitude, base.longitude) != base;
  final lists = public.containsKey('declinedRequestIds') ||
      public.containsKey('offeredRequestIds');
  return exact || lists ? (base: exact ? base : null, lists: lists) : null;
}
