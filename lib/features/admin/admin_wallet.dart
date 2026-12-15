import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/data/registration_fee.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/widgets/states.dart';
import 'admin_core.dart';

/// Admin funding queue: approve bank transfers exactly once
/// (transaction re-checks pending + deterministic ledger id).
class AdminWalletScreen extends StatelessWidget {
  const AdminWalletScreen({super.key});
  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'payments',
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Wallet funding')),
          body: const WalletFundingList(),
        ),
      );
}

/// Realtime wallet top-up queue, also embedded in Admin Payments
/// so worker-sent money is never hidden on a separate screen.
class WalletFundingList extends StatefulWidget {
  const WalletFundingList({super.key, this.shrinkWrap = false});
  final bool shrinkWrap;
  @override
  State<WalletFundingList> createState() => _WalletFundingListState();
}

class _WalletFundingListState extends State<WalletFundingList> {
  int _retry = 0;
  final _deciding = <String>{};

  Future<void> _decide(BuildContext c, String id, bool approve) async {
    if (!_deciding.add(id)) return;
    try {
      final db = FirebaseFirestore.instance;
      final adminUid = FirebaseAuth.instance.currentUser?.uid ?? '';
      String? reason;
      if (!approve) {
        final ctrl = TextEditingController();
        final ok = await showDialog<bool>(
            context: c,
            builder: (_) => AlertDialog(
                  title: const Text('Reject funding request'),
                  content: TextField(
                      controller: ctrl,
                      decoration:
                          const InputDecoration(labelText: 'Reason (required)')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Reject')),
                  ],
                ));
        if (ok != true || ctrl.text.trim().isEmpty) return;
        reason = ctrl.text.trim();
      }
      TopUpResult? topUp;
      String? toppedWorker;
      try {
        await db.runTransaction((tx) async {
          final ref = db.collection('walletFundingRequests').doc(id);
          final snap = await tx.get(ref);
          final m = snap.data() ?? {};
          if (m['status'] != 'pending' || m['method'] != 'bank_transfer') {
            throw StateError('already-decided');
          }
          final workerId = m['workerId'] as String;
          final amount = ((m['amountPaisa'] as num?) ?? 0).toInt();
          tx.update(ref, {
            'status': approve ? 'approved' : 'rejected',
            'reviewerId': adminUid,
            'reviewedAt': FieldValue.serverTimestamp(),
            if (reason != null) 'reason': reason,
          });
          if (approve) {
            final walletRef = db.collection('wallets').doc(workerId);
            final wallet = await tx.get(walletRef);
            final before = WalletBalances.from(wallet.data());
            topUp = applyTopUp(
                availablePaisa: before.availablePaisa, amountPaisa: amount);
            toppedWorker = workerId;
            final b = before.credit(amount);
            tx.set(walletRef, {
              'workerId': workerId,
              'availablePaisa': b.availablePaisa,
              'reservedPaisa': b.reservedPaisa,
              'currency': 'PKR',
              'updatedAt': FieldValue.serverTimestamp(),
            });
            tx.set(db.collection('walletTransactions').doc('${id}_credit'), {
              'workerId': workerId,
              'type': 'bank_topup',
              'amountPaisa': amount,
              'currency': 'PKR',
              'status': 'completed',
              'reference': m['reference'],
              'fundingRequestId': id,
              'actorId': adminUid,
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        });
        if (approve &&
            (topUp?.feeFullyCovered ?? false) &&
            toppedWorker != null) {
          try {
            await db.collection('workers').doc(toppedWorker).update({
              'feeStatus': 'verified',
              'updatedAt': FieldValue.serverTimestamp(),
            });
          } catch (_) {}
        }
        if (c.mounted) {
          final t = topUp;
          final msg = !approve
              ? 'Rejected.'
              : t != null && t.feeCoveredPaisa > 0
                  ? 'Credited. Rs. ${t.feeCoveredPaisa ~/ 100} covered the '
                      'negative amount; wallet balance '
                      'Rs. ${t.availablePaisa ~/ 100}.'
                  : 'Credited once.';
          ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg)));
        }
      } catch (e) {
        if (c.mounted) {
          ScaffoldMessenger.of(c).showSnackBar(SnackBar(
              content: Text(e is StateError
                  ? 'This request was already decided.'
                  : friendlyAdminError(e))));
        }
      }
    } finally {
      _deciding.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    if (!adminBackendReady) {
      return AdminBackendUnavailable(onRetry: () => setState(() => _retry++));
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey(_retry),
      stream: db
          .collection('walletFundingRequests')
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (_, snap) {
        if (snap.hasError) {
          logLoadError('admin wallet funding', snap.error!);
          return AdminLoadError(
              title: 'Could not load funding requests',
              error: snap.error,
              onRetry: () => setState(() => _retry++));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.data!.docs.isEmpty) {
          return widget.shrinkWrap
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No wallet top-ups waiting.'))
              : const FriendlyEmpty(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'No funding requests',
                  subtitle: 'Worker top-ups will appear here instantly.',
                );
        }
        final docs = [...snap.data!.docs]..sort((a, b) {
            final da = a.data()['createdAt'];
            final dbb = b.data()['createdAt'];
            if (da is Timestamp && dbb is Timestamp) {
              return dbb.compareTo(da);
            }
            return 0;
          });
        return ListView(
            shrinkWrap: widget.shrinkWrap,
            physics: widget.shrinkWrap
                ? const NeverScrollableScrollPhysics()
                : null,
            children: docs.map((d) {
              final m = d.data();
              return ListTile(
                title: Text(
                    'Wallet top-up • Rs. ${(((m['amountPaisa'] as num?) ?? 0) / 100).toStringAsFixed(0)}'),
                subtitle: Text(
                    '${m['method']} • Ref ${m['reference']} • ${m['senderName'] ?? ''}'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: const Icon(Icons.check),
                      tooltip: 'Approve',
                      onPressed: () => _decide(context, d.id, true)),
                  IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Reject',
                      onPressed: () => _decide(context, d.id, false)),
                ]),
              );
            }).toList());
      },
    );
  }
}
