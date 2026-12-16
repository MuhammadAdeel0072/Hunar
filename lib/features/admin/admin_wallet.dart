import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/data/notifications.dart';
import '../../core/data/registration_fee.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/data/journey_logic.dart' show statusLabel;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui_kit.dart';
import 'admin_core.dart';

/// Admin funding queue: approve bank transfers exactly once
/// (transaction re-checks pending + deterministic ledger id).
class AdminWalletScreen extends StatelessWidget {
  const AdminWalletScreen({super.key});
  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'payments',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Wallet funding', showBack: true),
          body: const WalletFundingList(),
          bottomNavigationBar: const AdminNav(index: 4),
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
            builder: (dialogContext) => AlertDialog(
                  title: const Text('Reject funding request'),
                  content: TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(
                          labelText: 'Reason (required)')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Reject')),
                  ],
                ));
        if (ok != true || ctrl.text.trim().isEmpty) return;
        reason = ctrl.text.trim();
      }
      TopUpResult? topUp;
      String? toppedWorker;
      String? decidedWorker;
      var decidedAmount = 0;
      try {
        await db.runTransaction((tx) async {
          // Firestore transactions: ALL reads before ANY write.
          // The old code updated the funding request first and
          // then read the wallet, which throws on every approve
          // ("something went wrong").
          final ref = db.collection('walletFundingRequests').doc(id);
          final snap = await tx.get(ref);
          final m = snap.data() ?? {};
          if (m['status'] != 'pending' || m['method'] != 'bank_transfer') {
            throw StateError('already-decided');
          }
          final workerId = '${m['workerId'] ?? ''}';
          if (workerId == adminUid) {
            throw StateError('self-decide');
          }
          final amount = ((m['amountPaisa'] as num?) ?? 0).toInt();
          decidedWorker = workerId;
          decidedAmount = amount;
          if (approve && (workerId.isEmpty || amount <= 0)) {
            throw StateError('invalid-funding-request');
          }
          DocumentSnapshot<Map<String, dynamic>>? wallet;
          DocumentSnapshot<Map<String, dynamic>>? ledger;
          if (approve) {
            wallet = await tx.get(db.collection('wallets').doc(workerId));
            ledger = await tx
                .get(db.collection('walletTransactions').doc('${id}_credit'));
            if (ledger.exists) throw StateError('already-decided');
          }
          tx.update(ref, {
            'status': approve ? 'approved' : 'rejected',
            'reviewerId': adminUid,
            'reviewedAt': FieldValue.serverTimestamp(),
            if (reason != null) 'reason': reason,
          });
          if (approve) {
            final walletRef = db.collection('wallets').doc(workerId);
            final before = WalletBalances.from(wallet?.data());
            topUp = applyTopUp(
                availablePaisa: before.availablePaisa, amountPaisa: amount);
            toppedWorker = workerId;
            final b = before.credit(amount);
            tx.set(
                walletRef,
                {
                  'workerId': workerId,
                  'availablePaisa': b.availablePaisa,
                  'reservedPaisa': b.reservedPaisa,
                  'currency': 'PKR',
                  'lastOp': 'bank_topup',
                  'lastOpRef': id,
                  'updatedAt': FieldValue.serverTimestamp(),
                },
                SetOptions(merge: true));
            tx.set(db.collection('walletTransactions').doc('${id}_credit'), {
              'workerId': workerId,
              'type': 'bank_topup',
              'amountPaisa': amount,
              'currency': 'PKR',
              'status': 'completed',
              'reference': '${m['reference'] ?? ''}',
              'fundingRequestId': id,
              'actorId': adminUid,
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
          // Audit record in the SAME transaction, deterministic id:
          // rules require it (getAfter) for the funding decision and
          // any wallet credit, so money cannot move unaudited.
          tx.set(
              db.collection('auditLog').doc(
                  approve ? 'wallet_topup_$id' : 'wallet_topup_reject_$id'),
              {
                'action':
                    approve ? 'wallet_topup_approve' : 'wallet_topup_reject',
                'actorId': adminUid,
                'workerId': workerId,
                'amountPaisa': amount,
                'reference': id,
                'createdAt': FieldValue.serverTimestamp(),
              });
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
        await sendNotification(
          userId: decidedWorker ?? '',
          type: 'wallet_update',
          title: approve ? 'Wallet top-up approved' : 'Wallet top-up rejected',
          body: approve
              ? 'Rs. ${decidedAmount ~/ 100} credited to your wallet.'
              : (reason ?? 'Your top-up request was rejected.'),
          dedupeEvent: 'topup_$id',
        );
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
              content: Text(switch (e) {
            StateError(message: 'already-decided') =>
              'This payment was already decided.',
            StateError(message: 'self-decide') =>
              'You cannot approve or reject your own wallet top-up. Another payments admin must decide it.',
            StateError(message: 'invalid-funding-request') =>
              'This payment has no valid worker or amount, so it cannot be approved.',
            FirebaseException(code: 'permission-denied') =>
              'Payment not ${approve ? 'approved' : 'rejected'}: your Admin account needs the payments module, or the published Firestore rules are older than the app. Publish the current firestore.rules and try again.',
            FirebaseException(code: 'failed-precondition') =>
              'Payment could not be processed because its state changed. Refresh and try again.',
            _ => friendlyAdminError(e),
          })));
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
          .limit(100) // bounded (Stage 4) queue page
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
          return SkeletonList(
              count: 2,
              padding: widget.shrinkWrap
                  ? const EdgeInsets.symmetric(horizontal: 16)
                  : AppSpace.page);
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
            physics:
                widget.shrinkWrap ? const NeverScrollableScrollPhysics() : null,
            padding: widget.shrinkWrap
                ? const EdgeInsets.fromLTRB(16, 8, 16, 0)
                : AppSpace.page,
            children: docs.map((d) {
              final m = d.data();
              final amount =
                  'Rs. ${(((m['amountPaisa'] as num?) ?? 0) / 100).toStringAsFixed(0)}';
              final sender = '${m['senderName'] ?? ''}';
              final busy = _deciding.contains(d.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Expanded(
                                child: Text('Wallet top-up',
                                    style: AppType.bodyStrong)),
                            Text(amount, style: AppType.price),
                          ]),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                              [
                                if (sender.isNotEmpty) 'From $sender',
                                statusLabel(m['method']),
                                'Ref ${m['reference']}',
                              ].join(' • '),
                              style: AppType.caption),
                          const SizedBox(height: AppSpace.md),
                          ActionRow(children: [
                            OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: const BorderSide(
                                        color: AppColors.danger)),
                                onPressed: busy
                                    ? null
                                    : () => _decide(context, d.id, false),
                                child: const Text('Reject')),
                            FilledButton(
                                onPressed: busy
                                    ? null
                                    : () async {
                                        if (await confirmAction(context,
                                                title: 'Approve $amount?',
                                                message:
                                                    'This adds $amount to the '
                                                    'professional\'s wallet. '
                                                    'Check the payment reference '
                                                    'first.',
                                                confirmLabel: 'Approve') &&
                                            context.mounted) {
                                          await _decide(context, d.id, true);
                                        }
                                      },
                                child: const Text('Approve')),
                          ]),
                        ]),
                  ),
                ),
              );
            }).toList());
      },
    );
  }
}
