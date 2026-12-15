import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/data/registration_fee.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/widgets/states.dart';
import 'admin_core.dart';

/// Admin funding queue: approve bank transfers exactly once
/// (transaction re-checks pending + deterministic ledger id).
class AdminWalletScreen extends StatefulWidget {
  const AdminWalletScreen({super.key});
  @override
  State<AdminWalletScreen> createState() => _AdminWalletState();
}

class _AdminWalletState extends State<AdminWalletScreen> {
  int _retry = 0;
  final _deciding = <String>{};

  Future<void> _decide(BuildContext c, String id, bool approve) async {
    if (!_deciding.add(id)) return; // duplicate tap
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
          // First deposit covers any negative registration-fee
          // balance; only the remainder is spendable.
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
      // Fee fully covered by this deposit: mark it verified
      // (best-effort; older published rules only allow this from
      // feeStatus 'pending', so a denial never undoes the credit).
      if (approve && (topUp?.feeFullyCovered ?? false) && toppedWorker != null) {
        try {
          await db.collection('workers').doc(toppedWorker).update({
            'feeStatus': 'verified',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } catch (_) {/* credit already landed; fee state catches up */}
      }
      if (c.mounted) {
        final t = topUp;
        final msg = !approve
            ? 'Rejected.'
            : t != null && t.feeCoveredPaisa > 0
                ? 'Credited. Registration fee Rs. ${t.feeCoveredPaisa ~/ 100} '
                    'deducted; wallet balance Rs. ${t.availablePaisa ~/ 100}.'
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
    } finally {
      _deciding.remove(id);
    }
    } finally {
      _deciding.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'payments',
        builder: (context) {
          final db = FirebaseFirestore.instance;
          return Scaffold(
            appBar: AppBar(title: const Text('Wallet funding')),
            body: !adminBackendReady
                ? AdminBackendUnavailable(
                    onRetry: () => setState(() => _retry++))
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    key: ValueKey(_retry),
                    stream: db
                        .collection('walletFundingRequests')
                        .orderBy('createdAt', descending: true)
                        .limit(100)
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
                        return const FriendlyEmpty(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'No funding requests',
                          subtitle:
                              'Worker wallet funding requests will appear here as soon as they arrive.',
                        );
                      }
                      return ListView(
                          children: snap.data!.docs.map((d) {
                        final m = d.data();
                        return ListTile(
                          title: Text(
                              '${m['method']} • Rs. ${(((m['amountPaisa'] as num?) ?? 0) / 100).toStringAsFixed(2)} • ${m['status']}'),
                          subtitle: Text(
                              'Worker ${m['workerId']}\nRef ${m['reference']}'),
                          trailing: m['status'] == 'pending'
                              ? Row(mainAxisSize: MainAxisSize.min, children: [
                                  IconButton(
                                      icon: const Icon(Icons.check),
                                      onPressed: () =>
                                          _decide(context, d.id, true)),
                                  IconButton(
                                      icon: const Icon(Icons.close),
                                      onPressed: () =>
                                          _decide(context, d.id, false)),
                                ])
                              : null,
                        );
                      }).toList());
                    },
                  ),
          );
        },
      );
}
