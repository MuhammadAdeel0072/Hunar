import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/bidding_logic.dart';
import '../../core/data/booking_repository.dart';
import '../../core/data/lifecycle.dart';
import '../../core/data/notifications.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/widgets.dart';
import 'request_screens.dart' show RequestRepository;

/// Why the request needs the customer, from its last booking.
String recoveryMessage(Map<String, dynamic>? booking) {
  final name = '${booking?['workerName'] ?? ''}'.trim();
  final who = name.isEmpty ? 'The professional' : name;
  final reason =
      '${booking?['declineReason'] ?? booking?['cancelReason'] ?? ''}'.trim();
  final because = reason.isEmpty ? '' : ' Reason: $reason.';
  if (booking?['status'] == 'declined') {
    return '$who declined this booking.$because';
  }
  return switch (booking?['cancelledBy']) {
    'customer' => 'You cancelled the booking with '
        '${name.isEmpty ? 'the professional' : name}.',
    'professional' => '$who cancelled this booking.$because',
    _ => 'This booking was cancelled.',
  };
}

/// The three ways forward after a decline or cancellation (FR-CUS-025).
/// Nothing has to be entered again.
class RequestRecoveryCard extends StatefulWidget {
  const RequestRecoveryCard({
    super.key,
    required this.requestId,
    required this.request,
    required this.booking,
    required this.standby,
    this.onCancelRequest,
    this.onReopen,
  });
  final String requestId;
  final Map<String, dynamic> request;
  final Map<String, dynamic>? booking;

  /// Quotations that can still be selected.
  final int standby;
  final Future<void> Function()? onCancelRequest;

  /// Test hook; the default reopens the request in the database.
  final Future<void> Function()? onReopen;

  @override
  State<RequestRecoveryCard> createState() => _RequestRecoveryCardState();
}

class _RequestRecoveryCardState extends State<RequestRecoveryCard> {
  bool _busy = false;

  Future<void> _reopen() async {
    setState(() => _busy = true);
    try {
      await (widget.onReopen?.call() ??
          reopenRequest(widget.requestId, widget.request));
      if (mounted) {
        showAppMessage(context,
            'Request reopened. Professionals can send new quotations.');
      }
    } catch (e) {
      logLoadError('reopen request', e);
      if (mounted) {
        showAppMessage(
            context,
            e is StateError
                ? e.message
                : 'The request could not be reopened. Check your connection '
                    'and try again. Nothing was changed.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.tint,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('What would you like to do?', style: AppType.section),
            const SizedBox(height: AppSpace.sm),
            Text(recoveryMessage(widget.booking), style: AppType.body),
            const SizedBox(height: AppSpace.md),
            if (widget.standby > 0) ...[
              PrimaryButton(
                  label: 'Choose another professional (${widget.standby})',
                  onPressed: _busy
                      ? null
                      : () =>
                          context.push('/request/${widget.requestId}/offers')),
              const SizedBox(height: AppSpace.sm),
              OutlineButtonX(
                  label: _busy ? 'Reopening…' : 'Reopen for new quotations',
                  icon: Icons.refresh,
                  onPressed: _busy ? null : _reopen),
            ] else ...[
              PrimaryButton(
                  label: 'Reopen for new quotations',
                  loading: _busy,
                  onPressed: _busy ? null : _reopen),
              const SizedBox(height: AppSpace.sm),
              const Text('No other quotation is available right now.',
                  style: AppType.caption),
            ],
            const SizedBox(height: AppSpace.sm),
            const Text(
                'Your description, location and schedule are kept. '
                'You do not need to enter them again.',
                style: AppType.caption),
            if (widget.onCancelRequest != null)
              TextButton(
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.dangerText),
                  onPressed: _busy ? null : widget.onCancelRequest,
                  child: const Text('Cancel request')),
          ]),
        ),
      );
}

/// Matches the request again, reopens it and notifies the matches.
Future<void> reopenRequest(
    String requestId, Map<String, dynamic> request) async {
  final matched = await RequestRepository().matchesFor(requestId, request);
  await BookingRepository().reopen(
    requestId: requestId,
    matchedWorkerIds: matched,
    hours: (request['bidDurationHours'] as num?)?.toInt() ??
        defaultBidDurationHours,
  );
  final declined = (request['declinedWorkerIds'] as List?) ?? const [];
  await sendNotifications(
    matched.where((id) => !declined.contains(id)),
    type: 'new_request',
    title: 'New ${request['category'] ?? ''} request near you',
    body: '${request['description'] ?? ''}',
    requestId: requestId,
  );
}

/// [RequestRecoveryCard] with its booking and quotations loaded.
class RequestRecovery extends StatelessWidget {
  const RequestRecovery({
    super.key,
    required this.requestId,
    required this.request,
    this.onCancelRequest,
  });
  final String requestId;
  final Map<String, dynamic> request;
  final Future<void> Function()? onCancelRequest;

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: db.doc('bookings/${request['bookingId']}').snapshots(),
      builder: (_, booking) =>
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('offers')
            .where('requestId', isEqualTo: requestId)
            .limit(100)
            .snapshots(),
        builder: (_, offers) => RequestRecoveryCard(
          requestId: requestId,
          request: request,
          booking: booking.data?.data(),
          standby: (offers.data?.docs ?? const [])
              .where((d) => quoteSelectable(d.data(), request))
              .length,
          onCancelRequest: onCancelRequest,
        ),
      ),
    );
  }
}

/// A request that no longer accepts quotations: its true state and
/// what the customer can do next (FR-CUS-020).
class RequestStatusView extends StatelessWidget {
  const RequestStatusView({
    super.key,
    required this.requestId,
    required this.request,
    required this.onCancelRequest,
  });
  final String requestId;
  final Map<String, dynamic> request;
  final Future<void> Function() onCancelRequest;

  @override
  Widget build(BuildContext context) {
    final status = '${request['status'] ?? ''}';
    final label = myRequestStatusLabel(request, DateTime.now());
    final bookingId = request['bookingId'] as String?;
    return ListView(padding: AppSpace.page, children: [
      Card(
        child: ListTile(
          title:
              Text('${request['category'] ?? ''}', style: AppType.bodyStrong),
          subtitle: Text('${request['description'] ?? ''}'),
          trailing: StatusBadge(
              label: label,
              tone: status == 'action_needed'
                  ? AppTone.warning
                  : AppTone.neutral),
        ),
      ),
      const SizedBox(height: AppSpace.lg),
      if (status == 'action_needed')
        RequestRecovery(
            requestId: requestId,
            request: request,
            onCancelRequest: onCancelRequest)
      else if (bookingId != null && status != 'cancelled')
        PrimaryButton(
            label: 'View booking',
            onPressed: () => context.push('/booking/$bookingId'))
      else
        const Text('This request is closed.', textAlign: TextAlign.center),
    ]);
  }
}

/// Cancels an own request and closes its active quotations.
Future<bool> cancelOwnRequest(BuildContext context, String requestId) async {
  if (!await confirmAction(context,
      title: 'Cancel this request?',
      message: 'Professionals will no longer see it and current '
          'quotations will close.',
      cancelLabel: 'Keep request',
      confirmLabel: 'Cancel request',
      destructive: true)) {
    return false;
  }
  try {
    final db = FirebaseFirestore.instance;
    final me = FirebaseAuth.instance.currentUser?.uid;
    final offers = (await db
            .collection('offers')
            .where('requestId', isEqualTo: requestId)
            .limit(400)
            .get())
        .docs
        .where((o) => bidActive(o.data()) && o.data()['workerId'] != me)
        .toList();
    final batch = db.batch()
      ..update(db.collection('requests').doc(requestId), {
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
        'statusUpdatedAt': FieldValue.serverTimestamp(),
      });
    for (final o in offers) {
      batch.update(o.reference, {'status': 'cancelled'});
    }
    await batch.commit();
    for (final o in offers) {
      await sendNotification(
        userId: '${o.data()['workerId'] ?? ''}',
        type: 'offer_declined',
        title: 'Request cancelled by customer',
        body: 'The customer cancelled this request.',
        requestId: requestId,
        dedupeEvent: 'request_cancelled',
      );
    }
    if (context.mounted) showAppMessage(context, 'Request cancelled.');
    return true;
  } catch (e) {
    logLoadError('cancel request', e);
    if (context.mounted) {
      showAppMessage(
          context,
          'Request could not be cancelled. '
          'Check your connection and try again.');
    }
    return false;
  }
}
