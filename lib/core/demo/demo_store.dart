import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// On-phone DEMO content (v5.1.1).
///
/// Why this exists: on a phone where the Firebase backend is not set up yet
/// (Firestore rules not deployed, collections empty, permission-denied), list
/// screens used to dead-end with "Could not load offers/chats". That must
/// never happen. When real data cannot load — or the user asks to preview —
/// screens show this clearly-labelled demo content instead, and demo actions
/// (accept an offer, counter, chat with auto-reply) work locally and persist
/// across app restarts via shared_preferences.
///
/// Demo items always carry `demo_` ids and a visible "Demo" label in the UI.
/// They are never mixed into real Firestore lists: a screen shows either real
/// data, a friendly empty state, or (on error / on request) demo content
/// under a demo banner. As soon as real data arrives it replaces the demo.

bool isDemoId(String? id) => id != null && id.startsWith('demo_');

class DemoOffer {
  DemoOffer({
    required this.id,
    required this.workerId,
    required this.workerName,
    required this.category,
    required this.price,
    required this.message,
    required this.etaMinutes,
    this.status = 'pending',
    this.counterPrice,
  });
  final String id, workerId, workerName, category, message;
  final int price, etaMinutes;
  String status; // pending | countered | accepted
  int? counterPrice;
}

class DemoMessage {
  DemoMessage({
    required this.text,
    required this.mine,
    required this.at,
    this.id = '',
    this.type = 'text',
    this.mediaName,
    this.durationMs,
    this.lat,
    this.lng,
    this.locationLabel,
    this.replyToText,
    Map<String, String>? reactions,
    this.starred = false,
    this.deletedForEveryone = false,
    this.deletedForMe = false,
    this.read = false,
  }) : reactions = reactions ?? {};
  String text;
  final bool mine;
  final DateTime at;
  final String id;
  final String type; // text|image|video|document|voice|location
  final String? mediaName;
  final int? durationMs;
  final double? lat, lng;
  final String? locationLabel;
  final String? replyToText;
  final Map<String, String> reactions;
  bool starred;
  bool deletedForEveryone;
  bool deletedForMe;
  bool read;
  Map<String, dynamic> toJson() => {
        't': text,
        'm': mine,
        'at': at.toIso8601String(),
        'id': id,
        'type': type,
        if (mediaName != null) 'mediaName': mediaName,
        if (durationMs != null) 'durationMs': durationMs,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (locationLabel != null) 'locationLabel': locationLabel,
        if (replyToText != null) 'replyToText': replyToText,
        'reactions': reactions,
        'starred': starred,
        'deletedForEveryone': deletedForEveryone,
        'deletedForMe': deletedForMe,
        'read': read,
      };
  factory DemoMessage.fromJson(Map<String, dynamic> j) => DemoMessage(
        text: j['t'] as String? ?? '',
        mine: j['m'] == true,
        at: DateTime.tryParse(j['at'] as String? ?? '') ?? DateTime.now(),
        id: j['id'] as String? ?? '',
        type: j['type'] as String? ?? 'text',
        mediaName: j['mediaName'] as String?,
        durationMs: (j['durationMs'] as num?)?.toInt(),
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        locationLabel: j['locationLabel'] as String?,
        replyToText: j['replyToText'] as String?,
        reactions: ((j['reactions'] as Map?) ?? const {})
            .map((k, v) => MapEntry('$k', '$v')),
        starred: j['starred'] == true,
        deletedForEveryone: j['deletedForEveryone'] == true,
        deletedForMe: j['deletedForMe'] == true,
        read: j['read'] == true,
      );
}

class DemoChat {
  DemoChat(
      {required this.id,
      required this.otherName,
      required this.service,
      required this.messages});
  final String id, otherName, service;
  final List<DemoMessage> messages;
  String get lastMessage => messages.isEmpty ? '' : messages.last.text;
}

class DemoRequest {
  const DemoRequest({
    required this.id,
    required this.category,
    required this.description,
    required this.price,
    required this.offerCount,
    required this.status,
    this.areaLabel = 'Johar Town, Lahore',
  });
  final String id, category, description, status, areaLabel;
  final int price, offerCount;
}

class DemoBooking {
  DemoBooking({
    required this.id,
    required this.category,
    required this.workerName,
    required this.price,
    this.status = 'booked',
  });
  final String id, category, workerName;
  final int price;
  String status;
  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'workerName': workerName,
        'price': price,
        'status': status,
      };
  factory DemoBooking.fromJson(Map<String, dynamic> j) => DemoBooking(
      id: j['id'] as String,
      category: j['category'] as String? ?? 'Service',
      workerName: j['workerName'] as String? ?? 'Worker',
      price: (j['price'] as num?)?.toInt() ?? 0,
      status: j['status'] as String? ?? 'booked');
}

class DemoNotification {
  const DemoNotification(this.title, this.body);
  final String title, body;
}

Worker _w(String id, String name, String service, String area, double rating,
        int reviews, int fee, double lat, double lng,
        {bool available = true, bool verified = true}) =>
    Worker(
        id: id,
        name: name,
        service: service,
        areaLabel: area,
        rating: rating,
        reviewCount: reviews,
        baseFee: fee,
        lat: lat,
        lng: lng,
        radiusKm: 12,
        available: available,
        verified: verified,
        isDemo: true);

/// Seeded demo workers around Johar Town / Gulberg, Lahore (default map
/// centre) so map markers, search, home and profiles are alive on the phone.
final demoWorkers = <Worker>[
  _w('demo_w_bilal', 'Bilal Hussain', 'Electrician', 'Johar Town, Lahore', 4.9,
      132, 500, 31.4697, 74.2728),
  _w('demo_w_ahmed', 'Ahmed Raza', 'Electrician', 'Wapda Town, Lahore', 4.7, 86,
      450, 31.4385, 74.2615),
  _w('demo_w_nadeem', 'Nadeem Akhtar', 'Plumber', 'Johar Town, Lahore', 4.8,
      104, 600, 31.4740, 74.2810),
  _w('demo_w_shahid', 'Shahid Mehmood', 'Plumber', 'Valencia Town, Lahore', 4.6,
      57, 550, 31.4210, 74.2400),
  _w('demo_w_usman', 'Usman Tariq', 'AC Repair', 'Gulberg, Lahore', 4.9, 210,
      1000, 31.5204, 74.3587),
  _w('demo_w_kamran', 'Kamran Ali', 'AC Repair', 'DHA Phase 5, Lahore', 4.5, 43,
      900, 31.4620, 74.4080,
      available: false),
  _w('demo_w_imran', 'Imran Sheikh', 'Mechanic', 'Johar Town, Lahore', 4.8, 167,
      700, 31.4650, 74.2650),
  _w('demo_w_waqas', 'Waqas Ahmad', 'Painter', 'Model Town, Lahore', 4.7, 74,
      800, 31.4830, 74.3260),
  _w('demo_w_faisal', 'Faisal Javed', 'Carpenter', 'Johar Town, Lahore', 4.9,
      98, 650, 31.4720, 74.2900),
  _w('demo_w_sana', 'Sana Fatima', 'Tutor', 'Gulberg, Lahore', 5.0, 61, 1200,
      31.5150, 74.3500),
  _w('demo_w_rubina', 'Rubina Bibi', 'Cleaning', 'Johar Town, Lahore', 4.8, 143,
      1500, 31.4600, 74.2750),
  _w('demo_w_hassan', 'Hassan Ali', 'Tailor', 'Wapda Town, Lahore', 4.6, 39,
      400, 31.4350, 74.2550),
  _w('demo_w_ali', 'Ali Hamza', 'Cook', 'DHA Phase 3, Lahore', 4.7, 52, 2000,
      31.4750, 74.3850),
  _w('demo_w_rashid', 'Rashid Minhas', 'Gardener', 'Model Town, Lahore', 4.5,
      28, 600, 31.4900, 74.3200),
];

/// Demo workers placed around [lat]/[lng] so pins and distances are
/// near the user in ANY city (v5.1.5 — seeds are Lahore, user may be
/// in Islamabad). Near Lahore the original seeds are returned.
List<Worker> demoWorkersNear(double lat, double lng) {
  const seedLat = 31.4697, seedLng = 74.2728;
  final dLat = lat - seedLat, dLng = lng - seedLng;
  if (dLat.abs() < 0.35 && dLng.abs() < 0.35) return demoWorkers;
  return [
    for (var i = 0; i < demoWorkers.length; i++)
      demoWorkers[i].copyWith(
        lat: lat + ((i % 5) - 2) * 0.012,
        lng: lng + ((i ~/ 5) - 1) * 0.014 + (i % 3) * 0.004,
        areaLabel: 'Near you',
      )
  ];
}

Worker? demoWorkerById(String id) {
  for (final w in demoWorkers) {
    if (w.id == id) return w;
  }
  return null;
}

const demoReviews = <(String, int, String)>[
  ('Ali Raza', 5, 'Very clean work, done on time. Highly recommended.'),
  ('Fatima Noor', 5, 'Polite behaviour and a reasonable price.'),
  ('Hassan Javed', 4, 'Good work; we will call again.'),
];

/// Persisted demo state: offer decisions, chat threads, bookings created by
/// accepting a demo offer, and demo booking status changes.
class DemoStore extends ChangeNotifier {
  DemoStore._();
  static final DemoStore instance = DemoStore._();

  static const _key = 'hunar_demo_state_v1';
  bool _loaded = false;
  Future<void>? _loading;

  final Map<String, String> _offerStatus = {};
  final Map<String, int> _offerCounter = {};
  final Map<String, List<DemoMessage>> _extraMessages = {};
  final Set<String> _pinnedChats = {};
  final Set<String> _mutedChats = {};
  final Set<String> _archivedChats = {};
  final Set<String> _blockedChats = {};
  final Set<String> _readChats = {};
  final List<DemoBooking> _bookings = [];
  final Map<String, String> _bookingStatus = {};
  final Map<String, Map<String, String>> _dynamicChats = {};
  final List<Map<String, dynamic>> _userRequests = [];
  final List<Map<String, dynamic>> _reviews = [];

  /// Persisted queue decisions, key `queue:itemId` -> decision
  /// (approved / rejected / resolved / accepted / declined / ...).
  /// v5.1.7: an item the user has decided on must disappear from its
  /// actionable queue immediately and never reappear on refresh,
  /// reopen or restart — so every demo queue filters its seed data
  /// through these decisions instead of holding a screen-local list.
  final Map<String, String> _queueDecisions = {};

  Future<void> ensureLoaded() {
    if (_loaded) return Future.value();
    return _loading ??= _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        (j['offerStatus'] as Map?)
            ?.forEach((k, v) => _offerStatus['$k'] = '$v');
        (j['offerCounter'] as Map?)
            ?.forEach((k, v) => _offerCounter['$k'] = (v as num).toInt());
        (j['messages'] as Map?)?.forEach((k, v) {
          _extraMessages['$k'] = (v as List)
              .whereType<Map>()
              .map((m) => DemoMessage.fromJson(m.cast<String, dynamic>()))
              .toList();
        });
        for (final b in (j['bookings'] as List? ?? const [])) {
          if (b is Map) {
            _bookings.add(DemoBooking.fromJson(b.cast<String, dynamic>()));
          }
        }
        (j['bookingStatus'] as Map?)
            ?.forEach((k, v) => _bookingStatus['$k'] = '$v');
        (j['dynamicChats'] as Map?)?.forEach((k, v) {
          if (v is Map) {
            _dynamicChats['$k'] = v.map((a, b) => MapEntry('$a', '$b'));
          }
        });
        for (final r in (j['userRequests'] as List? ?? const [])) {
          if (r is Map) _userRequests.add(r.cast<String, dynamic>());
        }
        for (final r in (j['reviews'] as List? ?? const [])) {
          if (r is Map) _reviews.add(r.cast<String, dynamic>());
        }
        (j['queueDecisions'] as Map?)
            ?.forEach((k, v) => _queueDecisions['$k'] = '$v');
        for (final (key, set) in [
          ('pinnedChats', _pinnedChats),
          ('mutedChats', _mutedChats),
          ('archivedChats', _archivedChats),
          ('blockedChats', _blockedChats),
          ('readChats', _readChats),
        ]) {
          set.addAll(((j[key] as List?) ?? const []).map((e) => '$e'));
        }
      }
    } catch (e) {
      debugPrint('DemoStore load failed: $e');
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _key,
          jsonEncode({
            'offerStatus': _offerStatus,
            'offerCounter': _offerCounter,
            'messages': _extraMessages
                .map((k, v) => MapEntry(k, v.map((m) => m.toJson()).toList())),
            'bookings': _bookings.map((b) => b.toJson()).toList(),
            'bookingStatus': _bookingStatus,
            'pinnedChats': _pinnedChats.toList(),
            'mutedChats': _mutedChats.toList(),
            'archivedChats': _archivedChats.toList(),
            'blockedChats': _blockedChats.toList(),
            'readChats': _readChats.toList(),
            'dynamicChats': _dynamicChats,
            'userRequests': _userRequests,
            'reviews': _reviews,
            'queueDecisions': _queueDecisions,
          }));
    } catch (e) {
      debugPrint('DemoStore save failed: $e');
    }
  }

  // ---- Queue decisions (v5.1.7) ----
  String? queueDecision(String queue, String itemId) =>
      _queueDecisions['$queue:$itemId'];

  bool isQueueDecided(String queue, String itemId) =>
      _queueDecisions.containsKey('$queue:$itemId');

  /// Records a decision and persists it, so the item is filtered out
  /// of its queue on every later build, refresh and app restart.
  void decideQueueItem(String queue, String itemId, String decision) {
    _queueDecisions['$queue:$itemId'] = decision;
    _save();
    notifyListeners();
  }

  /// Rolls a decision back (e.g. the backend action failed).
  void clearQueueDecision(String queue, String itemId) {
    if (_queueDecisions.remove('$queue:$itemId') != null) {
      _save();
      notifyListeners();
    }
  }

  // ---- Workers ----
  List<Worker> workersFor(String category) {
    final list = category == 'All'
        ? [...demoWorkers]
        : demoWorkers.where((w) => w.service == category).toList();
    return list;
  }

  // ---- Offers ----
  List<DemoOffer> offers({String? category}) {
    if (category != null && category != 'Electrician') {
      final ws = workersFor(category);
      if (ws.isNotEmpty) {
        final list = [
          for (var i = 0; i < ws.length && i < 3; i++)
            DemoOffer(
                id: 'demo_offer_${category}_$i',
                workerId: ws[i].id,
                workerName: ws[i].name,
                category: category,
                price: ws[i].baseFee,
                message: 'Hello, I am ${ws[i].name}. '
                    'I can do this $category job and will arrive on time.',
                etaMinutes: 25 + i * 15),
        ];
        for (final o in list) {
          o.status = _offerStatus[o.id] ?? o.status;
          o.counterPrice = _offerCounter[o.id];
        }
        list.sort((a, b) => a.price.compareTo(b.price));
        return list;
      }
    }
    final seed = [
      DemoOffer(
          id: 'demo_offer_1',
          workerId: 'demo_w_bilal',
          workerName: 'Bilal Hussain',
          category: 'Electrician',
          price: 500,
          message: 'Hello, I can arrive within 30 minutes. '
              'I will check both the fan and the wiring.',
          etaMinutes: 30),
      DemoOffer(
          id: 'demo_offer_2',
          workerId: 'demo_w_ahmed',
          workerName: 'Ahmed Raza',
          category: 'Electrician',
          price: 450,
          message: 'I am nearby and can come right away.',
          etaMinutes: 20),
      DemoOffer(
          id: 'demo_offer_3',
          workerId: 'demo_w_imran',
          workerName: 'Imran Sheikh',
          category: 'Electrician',
          price: 650,
          message: 'I will bring my tools; the work is guaranteed.',
          etaMinutes: 45),
    ];
    for (final o in seed) {
      o.status = _offerStatus[o.id] ?? o.status;
      o.counterPrice = _offerCounter[o.id];
    }
    seed.sort((a, b) => a.price.compareTo(b.price));
    return seed;
  }

  /// Offers still awaiting the customer's decision. Accepted and
  /// declined offers never come back into this list (v5.1.7).
  List<DemoOffer> pendingOffers({String? category}) =>
      offers(category: category)
          .where((o) => o.status == 'pending' || o.status == 'countered')
          .toList();

  /// Declining a demo offer removes it from the pending list for good.
  void declineOffer(DemoOffer offer) {
    _offerStatus[offer.id] = 'declined';
    _save();
    notifyListeners();
  }

  /// Accepting a demo offer creates a local demo booking (persisted).
  /// The accepted offer and every other offer on the same request
  /// leave the pending list immediately and stay gone (v5.1.7).
  DemoBooking acceptOffer(DemoOffer offer) {
    final siblings = offers(category: offer.category);
    if (siblings.any((o) => o.id == offer.id)) {
      for (final o in siblings) {
        if (o.id != offer.id &&
            (o.status == 'pending' || o.status == 'countered')) {
          _offerStatus[o.id] = 'declined';
        }
      }
    }
    _offerStatus[offer.id] = 'accepted';
    final booking = DemoBooking(
        id: 'demo_booking_${offer.id}',
        category: offer.category,
        workerName: offer.workerName,
        price: offer.counterPrice ?? offer.price);
    _bookings.removeWhere((b) => b.id == booking.id);
    _bookings.add(booking);
    _save();
    notifyListeners();
    return booking;
  }

  void counterOffer(DemoOffer offer, int price) {
    _offerStatus[offer.id] = 'countered';
    _offerCounter[offer.id] = price;
    _save();
    notifyListeners();
  }

  // ---- Requests / bookings ----
  void addUserRequest(
      {required String category,
      required String description,
      required int price,
      String areaLabel = ''}) {
    _userRequests.insert(0, {
      'id': 'demo_request_user_${DateTime.now().millisecondsSinceEpoch}',
      'category': category,
      'description': description,
      'price': price,
      'areaLabel': areaLabel,
    });
    _save();
    notifyListeners();
  }

  void addReview(String bookingId, int rating, String text) {
    _reviews.add({'bookingId': bookingId, 'rating': rating, 'text': text});
    _save();
    notifyListeners();
  }

  List<Map<String, dynamic>> get reviews => List.unmodifiable(_reviews);

  List<DemoRequest> requests() => [
        for (final r in _userRequests)
          DemoRequest(
              id: '${r['id']}',
              category: '${r['category']}',
              description: '${r['description']}',
              price: (r['price'] as num?)?.toInt() ?? 0,
              offerCount: 3,
              status: 'open',
              areaLabel: '${r['areaLabel'] ?? ''}'),
        const DemoRequest(
            id: 'demo_request_1',
            category: 'Electrician',
            description: 'Ceiling fan repair and switch board check needed',
            price: 500,
            offerCount: 3,
            status: 'open'),
        const DemoRequest(
            id: 'demo_request_2',
            category: 'Plumber',
            description: 'Bathroom leakage needs to be fixed',
            price: 800,
            offerCount: 1,
            status: 'open',
            areaLabel: 'Gulberg, Lahore'),
      ];

  static const workerRequestQueue = 'workerRequest';

  /// Incoming requests still awaiting this worker's decision.
  /// Accepted (offer made) and declined requests are filtered out
  /// from the persisted decisions, so they never reappear (v5.1.7).
  List<DemoRequest> workerRequests() => requests()
      .where((r) =>
          r.status == 'open' && !isQueueDecided(workerRequestQueue, r.id))
      .toList();

  void declineWorkerRequest(String requestId) =>
      decideQueueItem(workerRequestQueue, requestId, 'declined');

  /// Accepting an incoming demo request (making an offer) creates a
  /// local demo booking and removes the request from the queue.
  DemoBooking acceptWorkerRequest(DemoRequest request) {
    _queueDecisions['$workerRequestQueue:${request.id}'] = 'accepted';
    final booking = DemoBooking(
        id: 'demo_booking_worker_${request.id}',
        category: request.category,
        workerName: 'Bilal Hussain',
        price: request.price);
    _bookings.removeWhere((b) => b.id == booking.id);
    _bookings.add(booking);
    _save();
    notifyListeners();
    return booking;
  }

  List<DemoBooking> bookings() {
    final seed = [
      DemoBooking(
          id: 'demo_booking_seed',
          category: 'Plumber',
          workerName: 'Nadeem Akhtar',
          price: 800,
          status: 'booked'),
    ];
    final all = [..._bookings, ...seed];
    for (final b in all) {
      b.status = _bookingStatus[b.id] ?? b.status;
    }
    return all;
  }

  DemoBooking? bookingById(String id) {
    for (final b in bookings()) {
      if (b.id == id) return b;
    }
    return null;
  }

  void setBookingStatus(String id, String status) {
    _bookingStatus[id] = status;
    _save();
    notifyListeners();
  }

  // ---- Chats ----
  List<DemoChat> chats() {
    final now = DateTime.now();
    final seed = [
      DemoChat(
          id: 'demo_chat_bilal',
          otherName: 'Bilal Hussain',
          service: 'Electrician',
          messages: [
            DemoMessage(
                text: 'Hello, I am Bilal, an electrician.',
                mine: false,
                at: now.subtract(const Duration(hours: 2))),
            DemoMessage(
                text: 'Hello, I need a fan repaired.',
                mine: true,
                at: now.subtract(const Duration(hours: 2))),
            DemoMessage(
                text: 'All right, I will come today at 6 pm.',
                mine: false,
                at: now.subtract(const Duration(hours: 1))),
          ]),
      DemoChat(
          id: 'demo_chat_nadeem',
          otherName: 'Nadeem Akhtar',
          service: 'Plumber',
          messages: [
            DemoMessage(
                text: 'Please send a photo of the leaking area.',
                mine: false,
                at: now.subtract(const Duration(days: 1))),
          ]),
      DemoChat(
          id: 'demo_chat_sana',
          otherName: 'Sana Fatima',
          service: 'Tutor',
          messages: [
            DemoMessage(
                text: 'I need tuition for Class 10 maths.',
                mine: true,
                at: now.subtract(const Duration(days: 2))),
            DemoMessage(
                text: 'Of course, let us schedule a trial class tomorrow.',
                mine: false,
                at: now.subtract(const Duration(days: 2))),
          ]),
    ];
    for (final e in _dynamicChats.entries) {
      if (seed.any((c) => c.id == e.key)) continue;
      seed.add(DemoChat(
          id: e.key,
          otherName: e.value['name'] ?? 'Worker',
          service: e.value['service'] ?? '',
          messages: [
            DemoMessage(
                text: 'Hello, I am ${e.value['name'] ?? 'a worker'}. '
                    'Please share the job details. (Demo)',
                mine: false,
                at: now),
          ]));
    }
    for (final c in seed) {
      c.messages.addAll(_extraMessages[c.id] ?? const []);
    }
    return seed;
  }

  /// Every demo worker gets their OWN thread (v5.1.5 audit fix: chat
  /// previously fell back to Bilal's thread for 11 of 14 workers).
  String chatIdForWorker(String workerId, String name, {String service = ''}) {
    final existing = chats().where((c) => c.otherName == name).firstOrNull;
    if (existing != null) return existing.id;
    final id = 'demo_chat_${workerId.replaceAll('demo_w_', '')}';
    _dynamicChats[id] = {'name': name, 'service': service};
    _save();
    notifyListeners();
    return id;
  }

  DemoChat? chatById(String id) {
    for (final c in chats()) {
      if (c.id == id) return c;
    }
    return null;
  }

  // ---- Demo chat management (FR-CHAT-20) ----
  bool isPinnedChat(String id) => _pinnedChats.contains(id);
  bool isMutedChat(String id) => _mutedChats.contains(id);
  bool isArchivedChat(String id) => _archivedChats.contains(id);
  bool isBlockedChat(String id) => _blockedChats.contains(id);
  int demoUnread(String id) {
    if (_readChats.contains(id)) return 0;
    final c = chatById(id);
    if (c == null) return 0;
    return c.messages.where((m) => !m.mine && !m.read).length.clamp(0, 9);
  }

  void _toggle(Set<String> set, String id) {
    set.contains(id) ? set.remove(id) : set.add(id);
    _save();
    notifyListeners();
  }

  void togglePinChat(String id) => _toggle(_pinnedChats, id);
  void toggleMuteChat(String id) => _toggle(_mutedChats, id);
  void toggleArchiveChat(String id) => _toggle(_archivedChats, id);
  void toggleBlockChat(String id) => _toggle(_blockedChats, id);
  void markDemoChatRead(String id) {
    _readChats.add(id);
    _save();
    notifyListeners();
  }

  /// Sends a demo message and schedules a friendly auto-reply, so the chat
  /// thread feels alive on the phone. Both persist across restarts.
  void sendDemoMessage(String chatId, String text,
      {String type = 'text',
      String? mediaName,
      int? durationMs,
      double? lat,
      double? lng,
      String? locationLabel,
      String? replyToText}) {
    final list = _extraMessages.putIfAbsent(chatId, () => []);
    final msg = DemoMessage(
        id: 'demo_msg_${DateTime.now().microsecondsSinceEpoch}',
        text: text,
        mine: true,
        at: DateTime.now(),
        type: type,
        mediaName: mediaName,
        durationMs: durationMs,
        lat: lat,
        lng: lng,
        locationLabel: locationLabel,
        replyToText: replyToText,
        read: true);
    list.add(msg);
    _save();
    notifyListeners();
    if (_blockedChats.contains(chatId)) return;
    Future.delayed(const Duration(milliseconds: 1400), () {
      msg.read = true; // blue ticks once the demo worker "reads" it
      list.add(DemoMessage(
          id: 'demo_msg_r${DateTime.now().microsecondsSinceEpoch}',
          text: switch (type) {
            'image' => 'Got the photo; I understand the problem. (Demo reply)',
            'voice' => 'Listened to your voice note; all good. (Demo reply)',
            'location' =>
              'Got the location; I will come to this place. (Demo reply)',
            'document' => 'Got the document, thank you. (Demo reply)',
            _ => 'All right, understood. I will arrive on time. '
                '(Demo reply)',
          },
          mine: false,
          at: DateTime.now()));
      _readChats.remove(chatId);
      _save();
      notifyListeners();
    });
  }

  /// Mutates a persisted demo message (react/star/delete/edit). Seed
  /// messages are copied into the persisted list on first mutation.
  void mutateDemoMessage(
      String chatId, DemoMessage msg, void Function(DemoMessage) fn) {
    final list = _extraMessages.putIfAbsent(chatId, () => []);
    if (!list.contains(msg)) list.add(msg);
    fn(msg);
    _save();
    notifyListeners();
  }

  List<DemoNotification> notifications() => const [
        DemoNotification('New offer received',
            'Bilal Hussain sent an offer of Rs. 500. (Demo)'),
        DemoNotification('Booking confirmed',
            'Nadeem Akhtar will arrive this evening. (Demo)'),
        DemoNotification('Welcome to Hunar Near Me',
            'Find skilled professionals near you. (Demo)'),
      ];

  void _clearMemory() {
    _offerStatus.clear();
    _offerCounter.clear();
    _extraMessages.clear();
    _bookings.clear();
    _dynamicChats.clear();
    _userRequests.clear();
    _reviews.clear();
    _bookingStatus.clear();
    _pinnedChats.clear();
    _mutedChats.clear();
    _archivedChats.clear();
    _blockedChats.clear();
    _readChats.clear();
    _queueDecisions.clear();
  }

  /// Test hook: wipe persisted demo state.
  Future<void> resetForTest() async {
    _clearMemory();
    _loaded = true;
    _loading = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    notifyListeners();
  }

  /// Test hook: drop all in-memory state and reload from
  /// shared_preferences, simulating an app restart. Decided queue
  /// items must still be gone after this (v5.1.7).
  Future<void> reloadForTest() async {
    _clearMemory();
    _loaded = false;
    _loading = null;
    await ensureLoaded();
  }
}
