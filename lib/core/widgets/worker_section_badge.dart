import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/notification_logic.dart' show notificationBadgeLabel;
import '../data/providers.dart' show firebaseReady;
import '../data/worker_badges.dart';

/// Red 1, 2, 3 ... 9+ badge over a Worker section label
/// ("My bids" / "Wallet"), realtime, cleared when opened
/// (opening marks the section seen).
class WorkerSectionBadge extends StatefulWidget {
  const WorkerSectionBadge(
      {super.key, required this.section, required this.child});

  /// 'bids' or 'wallet'.
  final String section;
  final Widget child;

  @override
  State<WorkerSectionBadge> createState() => _WorkerSectionBadgeState();
}

class _WorkerSectionBadgeState extends State<WorkerSectionBadge> {
  DateTime? _seenAt;
  bool _loaded = false;
  StreamSubscription<User?>? _authSub;

  String? get _uid =>
      firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

  @override
  void initState() {
    super.initState();
    // Opening My bids/Wallet marks seen and bumps the revision;
    // this badge sits on the Requests page behind it, so it must
    // reload its stamp or the count never clears.
    WorkerBadgeSeen.revision.addListener(_load);
    if (firebaseReady) {
      _authSub =
          FirebaseAuth.instance.authStateChanges().listen((_) => _load());
    }
    _load();
  }

  @override
  void dispose() {
    WorkerBadgeSeen.revision.removeListener(_load);
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final uid = _uid;
    if (uid == null) {
      if (mounted) {
        setState(() {
          _seenAt = null;
          _loaded = false;
        });
      }
      return;
    }
    var seen = await WorkerBadgeSeen.seenAt(widget.section, uid);
    if (seen == null) {
      // First run: baseline to now so old history already visible
      // in the list does not inflate the badge (phantom counts).
      await WorkerBadgeSeen.markSeen(widget.section, uid);
      seen = await WorkerBadgeSeen.seenAt(widget.section, uid);
    }
    if (mounted) {
      setState(() {
        _seenAt = seen;
        _loaded = true;
      });
    }
  }

  Widget _badged(int count) => Badge(
        isLabelVisible: count > 0,
        label: Text(notificationBadgeLabel(count)),
        child: widget.child,
      );

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    if (uid == null || !_loaded) return widget.child;
    final db = FirebaseFirestore.instance;
    if (widget.section == 'bids') {
      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('offers')
            .where('workerId', isEqualTo: uid)
            .limit(50)
            .snapshots(),
        builder: (_, snap) => _badged(snap.hasData
            ? bidFeedbackCount(snap.data!.docs.map((d) => d.data()), _seenAt)
            : 0),
      );
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db
          .collection('walletTransactions')
          .where('workerId', isEqualTo: uid)
          .limit(50)
          .snapshots(),
      builder: (_, ledger) => _badged(walletEventCount(
        ledger.hasData ? ledger.data!.docs.map((d) => d.data()) : const [],
        _seenAt,
      )),
    );
  }
}

/// Mark a Worker section seen (call when its screen opens).
Future<void> markWorkerSectionSeen(String section) async {
  if (!firebaseReady) return;
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid != null) await WorkerBadgeSeen.markSeen(section, uid);
}
