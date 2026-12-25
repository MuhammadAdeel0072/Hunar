import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/data/notifications.dart';
import '../../core/data/registration_fee.dart';
import '../../core/data/server_operations.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/data/journey_logic.dart' show statusLabel;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui_kit.dart';
import 'admin_core.dart';
import '../../core/data/transactions.dart';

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
    if (mounted) setState(() {}); // disable this card's buttons now
    try {
      final db = FirebaseFirestore.instance;
      final adminUid = FirebaseAuth.instance.currentUser?.uid ?? '';
      String? reason;
      if (!approve) {
        final ctrl = TextEditingController();
        String? reasonError;
        final ok = await showDialog<bool>(
            context: c,
            builder: (dialogContext) => StatefulBuilder(
                  builder: (dialogContext, setDialogState) => AlertDialog(
                    title: const Text('Reject funding request'),
                    content: TextField(
                        controller: ctrl,
                        autofocus: true,
                        decoration: InputDecoration(
                            labelText: 'Reason (required)',
                            errorText: reasonError),
                        onChanged: (_) {
                          if (reasonError != null) {
                            setDialogState(() => reasonError = null);
                          }
                        }),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () {
                            // Keep the dialog open with a clear error
                            // instead of closing and doing nothing.
                            if (ctrl.text.trim().isEmpty) {
                              setDialogState(
                                  () => reasonError = 'A reason is required.');
                              return;
                            }
                            Navigator.pop(dialogContext, true);
                          },
                          child: const Text('Reject')),
                    ],
                  ),
                ));
        if (ok != true) return;
        reason = ctrl.text.trim();
      }
      // Money movement is a sensitive action: same fresh-password
      // step-up as fee-payment verify/reject (no re-ask while the
      // step-up is still fresh). This queue previously skipped it.
      if (!c.mounted || !await ensureStepUp(c) || !c.mounted) return;
      try {
        final r = await runCriticalOperation(
            'decideTopUp',
            {
              'fundingRequestId': id,
              'decision': approve ? 'approve' : 'reject',
              if (reason != null) 'reason': reason,
            },
            direct: () => _decideDirect(db, adminUid, id, reason: reason));
        if (c.mounted) {
          final covered = (r['coveredPaisa'] as num?) ?? 0;
          final balance = (r['availablePaisa'] as num?) ?? 0;
          ScaffoldMessenger.of(c).showSnackBar(SnackBar(
              content: Text(r['alreadyApplied'] == true
                  ? 'This payment was already decided.'
                  : !approve
                      ? 'Rejected.'
                      : covered > 0
                          ? 'Credited. Rs. ${covered ~/ 100} covered the '
                              'negative amount; wallet balance '
                              'Rs. ${balance ~/ 100}.'
                          : 'Credited once.')));
        }
      } catch (e) {
        if (c.mounted) {
          ScaffoldMessenger.of(c).showSnackBar(SnackBar(
              content: Text(switch (e) {
            ServerOperationException(:final message) => message,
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
      if (mounted) setState(() {});
    }
  }

  /// Free plan: one transaction checked by the rules. It approves when
  /// [reason] is null and rejects otherwise. It never changes the
  /// registration fee: clearing a negative balance is not a fee payment.
  Future<Map<String, dynamic>> _decideDirect(
      FirebaseFirestore db, String adminUid, String id,
      {String? reason}) async {
    final approve = reason == null;
    final decided = await db.runTransactionChecked((tx) async {
      // Firestore transactions: ALL reads before ANY write.
      final ref = db.collection('walletFundingRequests').doc(id);
      final m = (await tx.get(ref)).data() ?? {};
      if (m['status'] != 'pending' || m['method'] != 'bank_transfer') {
        throw StateError('already-decided');
      }
      final workerId = m['workerId'];
      final amount = m['amountPaisa'];
      if (workerId == adminUid) throw StateError('self-decide');
      // The rules bind the credit and audit to the stored amount
      // exactly, so refuse a bad amount instead of truncating it.
      if (workerId is! String ||
          workerId.isEmpty ||
          amount is! int ||
          amount <= 0) {
        throw StateError('invalid-funding-request');
      }
      final walletRef = db.collection('wallets').doc(workerId);
      final ledgerRef = db.collection('walletTransactions').doc('${id}_credit');
      var before = const WalletBalances(0, 0);
      if (approve) {
        before = WalletBalances.from((await tx.get(walletRef)).data());
        if ((await tx.get(ledgerRef)).exists) {
          throw StateError('already-decided');
        }
      }
      tx.update(ref, {
        'status': approve ? 'approved' : 'rejected',
        'reviewerId': adminUid,
        'reviewedAt': FieldValue.serverTimestamp(),
        if (!approve) 'reason': reason,
      });
      if (approve) {
        final after = before.credit(amount);
        tx.set(
            walletRef,
            {
              'workerId': workerId,
              'availablePaisa': after.availablePaisa,
              'reservedPaisa': after.reservedPaisa,
              'currency': 'PKR',
              'lastOp': 'bank_topup',
              'lastOpRef': id,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true));
        tx.set(ledgerRef, {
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
          db
              .collection('auditLog')
              .doc(approve ? 'wallet_topup_$id' : 'wallet_topup_reject_$id'),
          {
            'action': approve ? 'wallet_topup_approve' : 'wallet_topup_reject',
            'actorId': adminUid,
            'workerId': workerId,
            'amountPaisa': amount,
            'reference': id,
            'createdAt': FieldValue.serverTimestamp(),
          });
      final topUp = applyTopUp(
          availablePaisa: before.availablePaisa, amountPaisa: amount);
      return (workerId: workerId, amount: amount, topUp: topUp);
    });
    await sendNotification(
      userId: decided.workerId,
      type: 'wallet_update',
      title: approve ? 'Wallet top-up approved' : 'Wallet top-up rejected',
      body: approve
          ? 'Rs. ${decided.amount ~/ 100} credited to your wallet.'
          : reason,
      dedupeEvent: 'topup_$id',
    );
    return {
      'coveredPaisa': decided.topUp.feeCoveredPaisa,
      'availablePaisa': decided.topUp.availablePaisa,
    };
  }

  /// Extra wording for the approval question when the same transfer
  /// reference was sent by another professional.
  Future<String> _referenceWarning(Map<String, dynamic> m) async {
    try {
      final same = await FirebaseFirestore.instance
          .collection('walletFundingRequests')
          .where('reference', isEqualTo: m['reference'])
          .limit(20)
          .get();
      return referenceUsedByAnother(
              same.docs.map((d) => d.data()), m['workerId'])
          ? ' Warning: another professional sent the same reference.'
          : '';
    } catch (e) {
      logLoadError('top-up reference check', e);
      return ' Could not check whether this reference was used before.';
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
                                        final warning =
                                            await _referenceWarning(m);
                                        if (!context.mounted) return;
                                        if (await confirmAction(context,
                                                title: 'Approve $amount?',
                                                message:
                                                    'This adds $amount to the '
                                                    'professional\'s wallet. '
                                                    'Check the payment reference '
                                                    'first.$warning',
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
