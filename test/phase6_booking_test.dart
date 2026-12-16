import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/booking_logic.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';

void main() {
  bool t(String from, String to, {bool customer = false, bool worker = false}) =>
      bookingTransitionAllowed(
          from: from, to: to, isCustomer: customer, isWorker: worker);

  group('Phase 6 booking lifecycle', () {
    test('awaiting acceptance: worker accepts or declines only', () {
      expect(t('awaiting_acceptance', 'booked', worker: true), isTrue);
      expect(t('awaiting_acceptance', 'declined', worker: true), isTrue);
      expect(t('awaiting_acceptance', 'booked', customer: true), isFalse);
      expect(t('awaiting_acceptance', 'on_the_way', worker: true), isFalse);
      expect(t('declined', 'booked', worker: true), isFalse);
    });
    test('progress and immediate completion are professional-only', () {
      expect(t('booked', 'on_the_way', worker: true), isTrue);
      expect(t('on_the_way', 'in_progress', worker: true), isTrue);
      expect(t('in_progress', 'completed', worker: true), isTrue);
      expect(t('in_progress', 'completed', customer: true), isFalse);
      expect(t('booked', 'completed', worker: true), isFalse);
      expect(t('booked', 'done_by_worker', customer: true), isFalse);
      // No auto-completion / duplicate completion.
      expect(t('completed', 'completed', worker: true), isFalse);
    });
    test('cancellation before work, never after completion', () {
      expect(t('booked', 'cancelled', customer: true), isTrue);
      expect(t('on_the_way', 'cancelled', worker: true), isTrue);
      expect(t('in_progress', 'cancelled', customer: true), isFalse);
      expect(t('completed', 'cancelled', customer: true), isFalse);
      expect(t('cancelled', 'cancelled', customer: true), isFalse);
    });
    test('third parties and ambiguous actors rejected', () {
      expect(t('booked', 'on_the_way'), isFalse);
      expect(t('booked', 'on_the_way', customer: true, worker: true), isFalse);
      expect(t('booked', 'bogus', worker: true), isFalse);
    });
    test('booking shape: awaiting, frozen price, schedule, offer link', () {
      final b = bookingDocShape(
          requestId: 'r1',
          customerId: 'c1',
          workerId: 'w1',
          workerName: 'W',
          category: 'Plumber',
          agreedPrice: 1500,
          offerId: 'r1_w1',
          scheduledAt: '2026-12-20T10:00:00Z',
          createdAt: 'now');
      expect(b['status'], 'awaiting_acceptance');
      expect(b['agreedPrice'], 1500);
      expect(b['offerId'], 'r1_w1');
      expect(b['scheduledAt'], isNotNull);
    });
    test('history groups include Done for both parties', () {
      for (final s in ['completed', 'disputed', 'cancelled', 'declined']) {
        expect(bookingHistoryGroup(s), 'done', reason: s);
      }
      for (final s in ['awaiting_acceptance', 'booked', 'in_progress']) {
        expect(bookingHistoryGroup(s), 'active', reason: s);
      }
    });
  });

  group('Phase 6 scheduling and dispute window', () {
    final now = DateTime.utc(2026, 12, 15, 12);
    test('schedule must be future, timezone-safe UTC instant', () {
      expect(scheduleValid(now.add(const Duration(hours: 1)), now), isTrue);
      expect(scheduleValid(now.subtract(const Duration(hours: 1)), now), isFalse);
      expect(scheduleValid(null, now), isFalse);
    });
    test('reschedule only before work, different future time', () {
      final cur = now.add(const Duration(days: 1));
      expect(
          rescheduleProposalValid(
              status: 'booked',
              current: cur,
              proposed: cur.add(const Duration(hours: 2)),
              now: now),
          isTrue);
      expect(
          rescheduleProposalValid(
              status: 'in_progress',
              current: cur,
              proposed: cur.add(const Duration(hours: 2)),
              now: now),
          isFalse);
      expect(
          rescheduleProposalValid(
              status: 'booked', current: cur, proposed: cur, now: now),
          isFalse);
    });
    test('dispute window: +11:59 and +12:00 open, +12:01 closed', () {
      expect(
          disputeWindowOpen(
              now, now.add(const Duration(hours: 11, minutes: 59))),
          isTrue);
      expect(disputeWindowOpen(now, now.add(const Duration(hours: 12))), isTrue);
      expect(
          disputeWindowOpen(
              now, now.add(const Duration(hours: 12, minutes: 1))),
          isFalse);
      expect(disputeWindowOpen(null, now), isFalse);
    });
  });

  group('Phase 6 chat and notifications', () {
    test('losing bids close chat, active/winner keep it', () {
      for (final s in ['not_selected', 'declined', 'withdrawn', 'cancelled']) {
        expect(chatClosedForOfferStatus(s), isTrue, reason: s);
      }
      for (final s in ['pending', 'countered', 'accepted']) {
        expect(chatClosedForOfferStatus(s), isFalse, reason: s);
      }
    });
    test('notification id deterministic for dedupe', () {
      final a = notificationDocId(
          userId: 'w1', type: 'booking_update', subjectId: 'booking_r1', event: 'completed');
      final b = notificationDocId(
          userId: 'w1', type: 'booking_update', subjectId: 'booking_r1', event: 'completed');
      final c = notificationDocId(
          userId: 'w1', type: 'booking_update', subjectId: 'booking_r1', event: 'cancelled');
      expect(a, b);
      expect(a, isNot(c));
    });
    test('rules mirror lifecycle, chat context, immutable price', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains("status == 'awaiting_acceptance'"));
      expect(rules, contains("'agreedPrice', 'createdAt', 'status', 'scheduledAt'"));
      expect(rules, contains("duration.value(12, 'h')"));
      expect(rules, contains('Losing/closed bids reject new messages'));
      expect(rules, contains('FR-CHAT-001: a chat exists only for a bid'));
      final chat = File('lib/features/chat/chat_screens.dart').readAsStringSync();
      expect(chat, contains('Chat opens after a professional bids'));
      expect(chat, isNot(contains('chatIdForWorker(otherUid')));
    });
  });
}
