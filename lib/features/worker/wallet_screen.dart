import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../core/data/journey_logic.dart' show feeStatusInfo, statusLabel;
import '../../core/data/registration_fee.dart';
import '../../core/data/wallet_logic.dart';
import '../../core/widgets/widgets.dart';
import '../../core/widgets/actor_nav.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/worker_section_badge.dart';
import '../../core/widgets/pull_to_refresh.dart';

/// Professional wallet: balances, ledger, bank-transfer funding
/// requests, Safepay request (fail-closed pending verification).
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletState();
}

class _WalletState extends State<WalletScreen> {
  static const _backendUrl =
      String.fromEnvironment('HUNAR_BACKEND_URL', defaultValue: '');
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _sender = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Opening Wallet clears its badge.
    markWorkerSectionSeen('wallet');
  }

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _submit(String method) async {
    final uid = _uid;
    final pkr = int.tryParse(_amount.text.trim()) ?? 0;
    if (uid == null || pkr <= 0) return _snack('Enter a valid amount.');
    if (method == 'bank_transfer' &&
        (_reference.text.trim().isEmpty || _sender.text.trim().isEmpty)) {
      return _snack('Transfer reference and sender name are required.');
    }
    if (method == 'safepay' && _backendUrl.isNotEmpty) {
      setState(() => _busy = true);
      try {
        final token = await FirebaseAuth.instance.currentUser?.getIdToken();
        final r = await http.post(
            Uri.parse('$_backendUrl/v1/wallet/topup/safepay/session'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode({'amountPaisa': pkr * 100}));
        final data = jsonDecode(r.body) as Map<String, dynamic>;
        final url = data['checkoutUrl'] as String?;
        if (r.statusCode >= 200 && r.statusCode < 300 && url != null) {
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          _snack(
              'Safepay Sandbox checkout opened. Balance credits only after verified webhook.');
        } else {
          _snack('Backend top-up failed (${r.statusCode}). No credit made.');
        }
      } catch (e) {
        _snack('Backend unreachable. Top-up stays pending_verification.');
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }
    final ref = method == 'bank_transfer'
        ? _reference.text.trim()
        : 'safepay-${DateTime.now().millisecondsSinceEpoch}';
    setState(() => _busy = true);
    try {
      await _db
          .collection('walletFundingRequests')
          .doc(fundingDocId(uid, ref))
          .set({
        'workerId': uid,
        'method': method,
        'amountPaisa': pkr * 100,
        'currency': 'PKR',
        'reference': ref,
        'senderName': _sender.text.trim(),
        'status': method == 'safepay' ? 'pending_verification' : 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      _snack(method == 'safepay'
          ? safepayBlockedReason
          : 'Sent to Admin for approval. You will see the balance here once approved.');
    } catch (e) {
      _snack('Could not submit (duplicate reference?).');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _payRegistrationFee() async {
    final uid = _uid;
    if (uid == null || _busy) return;
    setState(() => _busy = true);
    try {
      final result = await _db.runTransaction<String>((tx) async {
        final workerRef = _db.collection('workers').doc(uid);
        final walletRef = _db.collection('wallets').doc(uid);
        final ledgerRef = _db
            .collection('walletTransactions')
            .doc(registrationFeeLedgerId(uid));
        final worker = (await tx.get(workerRef)).data() ?? {};
        final wallet = await tx.get(walletRef);
        final settings =
            (await tx.get(_db.collection('settings').doc('fees'))).data();
        final alreadyCharged = (await tx.get(ledgerRef)).exists;
        final feePaisa = registrationFeePaisa(settings);
        final b = WalletBalances.from(wallet.data());
        if ('${worker['feeStatus'] ?? 'unpaid'}' == 'verified' ||
            worker['feeRequired'] == false) {
          return 'already-paid';
        }
        if (!canPayRegistrationFee(worker,
            feePaisa: feePaisa,
            availablePaisa: b.availablePaisa,
            alreadyCharged: alreadyCharged)) {
          return 'insufficient';
        }
        if (!alreadyCharged) {
          tx.set(walletRef, {
            'workerId': uid,
            'availablePaisa': availableAfterManualRegistrationFee(
                availablePaisa: b.availablePaisa,
                feePaisa: feePaisa,
                alreadyCharged: false),
            'reservedPaisa': b.reservedPaisa,
            'currency': 'PKR',
            'lastOp': 'registration_fee',
            'lastOpRef': 'registration_fee',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          tx.set(ledgerRef, {
            'workerId': uid,
            'type': 'registration_fee',
            'amountPaisa': feePaisa,
            'currency': 'PKR',
            'status': 'completed',
            'reference': 'registration_fee',
            'actorId': uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        tx.update(workerRef, {
          'feeStatus': 'verified',
          'feeVerifiedRef': 'wallet',
          'feePaidAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return 'paid';
      });
      _snack(switch (result) {
        'paid' => 'Registration fee paid through wallet.',
        'already-paid' => 'Registration fee is already paid.',
        _ => 'Wallet balance is not enough. Top up first, then pay.',
      });
    } catch (e) {
      _snack('Could not pay registration fee. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    return Scaffold(
      appBar: AppBar(
          leading: const AppBackButton(fallback: '/worker'),
          title: const Text('Wallet')),
      bottomNavigationBar: const WorkerNav(index: 4),
      body: uid == null
          ? const Center(child: Text('Sign in as a professional.'))
          : HunarPullToRefresh(
              onRefresh: () async {
                if (mounted) setState(() {});
              },
              child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: _db.collection('wallets').doc(uid).snapshots(),
                      builder: (_, snap) {
                        if (snap.hasError) {
                          return const Text('Wallet could not be loaded.');
                        }
                        if (!snap.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final b = WalletBalances.from(snap.data!.data());
                        String rs(int p) =>
                            'Rs. ${(p / 100).toStringAsFixed(2)}';
                        final due = b.availablePaisa < 0;
                        return Card(
                          color: AppColors.primary,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text('Available balance',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 13)),
                                  const SizedBox(height: AppSpace.xs),
                                  FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(rs(b.availablePaisa),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 30,
                                              fontWeight: FontWeight.w800))),
                                  if (due) ...[
                                    const SizedBox(height: AppSpace.sm),
                                    Text(
                                        'Due: ${rs(-b.availablePaisa)} — top-up covers this first.',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700)),
                                  ],
                                  const SizedBox(height: AppSpace.md),
                                  Text(
                                      'Reserved for jobs: ${rs(b.reservedPaisa)}\n'
                                      'Total: ${rs(b.totalPaisa)}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          height: 1.5)),
                                ]),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: _db.collection('workers').doc(uid).snapshots(),
                      builder: (_, ws) =>
                          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                        stream:
                            _db.collection('settings').doc('fees').snapshots(),
                        builder: (_, ss) => StreamBuilder<
                            DocumentSnapshot<Map<String, dynamic>>>(
                          stream:
                              _db.collection('wallets').doc(uid).snapshots(),
                          builder: (_, bs) => StreamBuilder<
                              DocumentSnapshot<Map<String, dynamic>>>(
                            stream: _db
                                .collection('walletTransactions')
                                .doc(registrationFeeLedgerId(uid))
                                .snapshots(),
                            builder: (_, ls) {
                              final worker = ws.data?.data() ?? {};
                              final fee = feeStatusInfo(worker);
                              final feePaisa =
                                  registrationFeePaisa(ss.data?.data());
                              final balance =
                                  WalletBalances.from(bs.data?.data())
                                      .availablePaisa;
                              final alreadyCharged = ls.data?.exists ?? false;
                              final canPay = canPayRegistrationFee(worker,
                                  feePaisa: feePaisa,
                                  availablePaisa: balance,
                                  alreadyCharged: alreadyCharged);
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                            'Registration fee (one-time): Rs. ${feePaisa ~/ 100}',
                                            style: AppType.bodyStrong),
                                        const SizedBox(height: 6),
                                        Text('Status: ${fee.label}',
                                            style: AppType.caption),
                                        if (!fee.isSettled) ...[
                                          const SizedBox(height: 12),
                                          PrimaryButton(
                                              label: 'Pay through wallet',
                                              loading: _busy,
                                              onPressed: canPay
                                                  ? _payRegistrationFee
                                                  : null),
                                          if (!canPay) ...[
                                            const SizedBox(height: 6),
                                            const Text(
                                                'Top up your wallet first; the fee is deducted from your balance.',
                                                style: AppType.caption),
                                          ],
                                        ],
                                      ]),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Top up wallet',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    const Text(
                        'Top up here. Admin approves the top-up, then you can pay the registration fee through wallet yourself.',
                        style: TextStyle(
                            color: AppColors.textSecondary, height: 1.35)),
                    const SizedBox(height: 16),
                    AppField(
                        controller: _amount,
                        hint: 'Amount (PKR)',
                        label: 'Amount (PKR)',
                        icon: Icons.payments_outlined,
                        keyboard: TextInputType.number),
                    const SizedBox(height: 12),
                    AppField(
                        controller: _reference,
                        hint: 'Bank transfer reference',
                        label: 'Bank transfer reference',
                        icon: Icons.receipt_long_outlined),
                    const SizedBox(height: 12),
                    AppField(
                        controller: _sender,
                        hint: 'Sender name',
                        label: 'Sender name',
                        icon: Icons.person_outline),
                    const SizedBox(height: 16),
                    PrimaryButton(
                        label: 'Submit bank-transfer request',
                        loading: _busy,
                        onPressed: () => _submit('bank_transfer')),
                    const SizedBox(height: 8),
                    OutlinedButton(
                        onPressed: _busy ? null : () => _submit('safepay'),
                        child: const Text('Request Safepay card top-up')),
                    const SizedBox(height: 8),
                    const Text(safepayBlockedReason,
                        style: TextStyle(
                            color: AppColors.textSecondary, height: 1.35)),
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Transactions'),
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _db
                          .collection('walletTransactions')
                          .where('workerId', isEqualTo: uid)
                          .orderBy('createdAt', descending: true)
                          .limit(50)
                          .snapshots(),
                      builder: (_, snap) {
                        if (snap.hasError)
                          return const Text('Ledger unavailable.');
                        if (!snap.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snap.data!.docs.isEmpty) {
                          return const Text('No transactions yet.');
                        }
                        return Column(
                            children: snap.data!.docs.map((d) {
                          final m = d.data();
                          final status = '${m['status'] ?? ''}';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpace.sm),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpace.lg),
                                child: Row(children: [
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(statusLabel(m['type']),
                                              style: AppType.bodyStrong),
                                          if ('${m['reference'] ?? ''}'
                                              .isNotEmpty)
                                            Text('Ref: ${m['reference']}',
                                                style: AppType.caption),
                                          if (status.isNotEmpty) ...[
                                            const SizedBox(height: AppSpace.xs),
                                            StatusBadge(
                                                label: statusLabel(status),
                                                tone: statusTone(status)),
                                          ],
                                        ]),
                                  ),
                                  const SizedBox(width: AppSpace.sm),
                                  Text(
                                      'Rs. ${(((m['amountPaisa'] as num?) ?? 0) / 100).toStringAsFixed(2)}',
                                      style: AppType.bodyStrong),
                                ]),
                              ),
                            ),
                          );
                        }).toList());
                      },
                    ),
                  ])),
    );
  }
}
