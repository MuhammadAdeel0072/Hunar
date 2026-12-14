import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/data/wallet_logic.dart';

/// Admin funding queue: approve bank transfers exactly once
/// (transaction re-checks pending + deterministic ledger id).
class AdminWalletScreen extends StatelessWidget {
  const AdminWalletScreen({super.key});

  Future<void> _decide(BuildContext c, String id, bool approve) async {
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
          final b = WalletBalances.from(wallet.data()).credit(amount);
          tx.set(walletRef, {
            'workerId': workerId,
            'availablePaisa': b.availablePaisa,
            'reservedPaisa': b.reservedPaisa,
            'currency': 'PKR',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          tx.set(db.collection('walletTransactions').doc('${id}_credit'), {
            'workerId': workerId,
            'type': 'bank_transfer_credit',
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
      if (c.mounted) {
        ScaffoldMessenger.of(c).showSnackBar(
            SnackBar(content: Text(approve ? 'Credited once.' : 'Rejected.')));
      }
    } catch (e) {
      if (c.mounted) {
        ScaffoldMessenger.of(c)
            .showSnackBar(SnackBar(content: Text('Failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet funding')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('walletFundingRequests')
            .orderBy('createdAt', descending: true)
            .limit(100)
            .snapshots(),
        builder: (_, snap) {
          if (snap.hasError) return const Center(child: Text('Unavailable.'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.data!.docs.isEmpty) {
            return const Center(child: Text('No funding requests.'));
          }
          return ListView(
              children: snap.data!.docs.map((d) {
            final m = d.data();
            return ListTile(
              title: Text(
                  '${m['method']} • Rs. ${(((m['amountPaisa'] as num?) ?? 0) / 100).toStringAsFixed(2)} • ${m['status']}'),
              subtitle:
                  Text('Worker ${m['workerId']}\nRef ${m['reference']}'),
              trailing: m['status'] == 'pending'
                  ? Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                          icon: const Icon(Icons.check),
                          onPressed: () => _decide(context, d.id, true)),
                      IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => _decide(context, d.id, false)),
                    ])
                  : null,
            );
          }).toList());
        },
      ),
    );
  }
}
