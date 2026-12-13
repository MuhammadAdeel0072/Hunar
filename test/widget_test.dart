import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';

import 'package:hunar_near_me/main.dart';
import 'package:hunar_near_me/screens/scr_001_welcome.dart';
import 'package:hunar_near_me/features/location/location_picker.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_login_screen.dart';
import 'package:hunar_near_me/features/admin/admin_device.dart';
import 'package:hunar_near_me/features/chat/chat_screens.dart';
import 'package:hunar_near_me/features/home/home_screens.dart';
import 'package:hunar_near_me/features/profile/profile_repository.dart';
import 'package:hunar_near_me/screens/scr_173_video_call.dart';

import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/router/app_router.dart';

void main() {
  test('Missing admin Cloud Functions show the required Firebase setup', () {
    final message = adminDeviceAccessErrorMessage(
      FirebaseFunctionsException(
        code: 'not-found',
        message: 'NOT_FOUND',
      ),
    );

    expect(message, contains('Blaze plan'));
    expect(message, contains('registerAdminDevice'));
  });

  testWidgets('App opens on the Welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HunarApp()));
    await tester.pumpAndSettle();
    expect(find.text('Find trusted skilled professionals near you'),
        findsOneWidget);
    expect(find.byKey(const Key('hunar-brand-logo')), findsOneWidget);
    expect(find.text('Admin sign in'), findsOneWidget);
    expect(find.textContaining('اردو'), findsNothing);
    expect(find.text('Urdu'), findsNothing);
  });

  testWidgets('Home screen renders when location is selected',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider('Electrician').overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Services'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Location selection continues through search and request',
      (WidgetTester tester) async {
    const conversation = ChatConversation(
      id: 'chat-1',
      customerId: 'customer-1',
      workerId: 'worker-1',
      customerName: 'Customer One',
      workerName: 'Worker One',
      participantIds: ['customer-1', 'worker-1'],
      lastMessage: 'Can you help with my fan?',
    );
    final chatRepository = _FakeChatRepository(
      conversation: conversation,
      userId: 'customer-1',
      messages: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider('Electrician').overrideWith((ref) async => []),
          chatRepositoryProvider.overrideWithValue(chatRepository),
          chatUserIdProvider.overrideWithValue('customer-1'),
        ],
        child: const HunarApp(),
      ),
    );
    appRouter.go('/home');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose your location'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm location'), findsOneWidget);

    expect(find.byTooltip('Go back'), findsOneWidget);
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Services'), findsOneWidget);

    await tester.tap(find.text('Choose your location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();
    expect(find.text('Services'), findsOneWidget);

    await tester.tap(find.text('Search service or place'));
    await tester.pumpAndSettle();
    expect(
      find.text(
          'No approved, available workers match this service and location yet.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Post a request'));
    await tester.pumpAndSettle();
    expect(find.text('New request'), findsOneWidget);
    await tester.enterText(
        find.byType(TextField).first, 'Please fix my ceiling fan');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('What price do you offer?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    appRouter.go('/home');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle();
    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('Worker One'), findsOneWidget);
    await tester.tap(find.text('Worker One'));
    await tester.pumpAndSettle();
    expect(find.text('Send a message to start the chat.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Customer profile can be edited', (WidgetTester tester) async {
    final repository = _FakeProfileRepository(
      _customerProfile().copyWith(language: 'ur'),
    );
    appRouter.go('/screen/69');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
        child: const HunarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sana Malik'), findsOneWidget);
    expect(find.text('+92 300 1234567'), findsNWidgets(2));
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Urdu'), findsNothing);

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('profile-name-field')), 'Sana Ahmed');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.profile.name, 'Sana Ahmed');
    expect(repository.profile.language, 'en');
    expect(find.text('Sana Ahmed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Worker profile can edit work details',
      (WidgetTester tester) async {
    final repository = _FakeProfileRepository(_workerProfile());
    appRouter.go('/screen/37');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
        child: const HunarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Electrician'), findsNWidgets(2));
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('profile-name-field')), 'Ali Raza');
    await tester.enterText(
        find.byKey(const Key('profile-service-field')), 'Solar installer');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.profile.name, 'Ali Raza');
    expect(repository.profile.mainTrade, 'Solar installer');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Worker can set a base location and availability',
      (WidgetTester tester) async {
    final repository = _FakeProfileRepository(
      _workerProfile().copyWith(workerStatus: 'approved'),
    );
    appRouter.go('/screen/37');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
        child: const HunarApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Edit profile'));
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-name-field')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Service base location'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Service base location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();

    final availabilitySwitch = find.byType(SwitchListTile);
    await tester.scrollUntilVisible(
      availabilitySwitch,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(availabilitySwitch);
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.profile.baseLocation, isNotNull);
    expect(repository.profile.available, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chat inbox lists customer-worker conversations',
      (WidgetTester tester) async {
    final repository = _FakeChatRepository(
      conversation: const ChatConversation(
        id: 'chat-1',
        customerId: 'customer-1',
        workerId: 'worker-1',
        customerName: 'Customer One',
        workerName: 'Worker One',
        participantIds: ['customer-1', 'worker-1'],
        lastMessage: 'Can you help with my fan?',
      ),
      userId: 'customer-1',
      messages: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatRepositoryProvider.overrideWithValue(repository),
          chatUserIdProvider.overrideWithValue('customer-1'),
        ],
        child: const MaterialApp(home: ChatInboxScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('Worker One'), findsOneWidget);
    expect(find.text('Can you help with my fan?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Top-level chat back button returns to home',
      (WidgetTester tester) async {
    appRouter.go('/chats');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider('Electrician').overrideWith((ref) async => []),
          chatUserIdProvider.overrideWithValue(null),
        ],
        child: const HunarApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Go back'), findsOneWidget);
    await tester.tap(find.byTooltip('Go back'));
    await tester.pumpAndSettle();

    expect(find.text('Services'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Customer and worker can exchange chat messages',
      (WidgetTester tester) async {
    const conversation = ChatConversation(
      id: 'chat-1',
      customerId: 'customer-1',
      workerId: 'worker-1',
      customerName: 'Customer One',
      workerName: 'Worker One',
      participantIds: ['customer-1', 'worker-1'],
      lastMessage: 'Can you help with my fan?',
    );
    final initialMessages = [
      const ChatMessage(
        id: 'message-1',
        senderId: 'worker-1',
        text: 'Yes, I can help.',
      ),
    ];
    final customerRepository = _FakeChatRepository(
      conversation: conversation,
      userId: 'customer-1',
      messages: initialMessages,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatRepositoryProvider.overrideWithValue(customerRepository),
          chatUserIdProvider.overrideWithValue('customer-1'),
        ],
        child: const MaterialApp(home: ChatRoomScreen(chatId: 'chat-1')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chat with Worker One'), findsOneWidget);
    expect(find.text('Yes, I can help.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Thank you');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(customerRepository.sentMessages.single.text, 'Thank you');
    expect(customerRepository.sentMessages.single.senderId, 'customer-1');
    expect(tester.takeException(), isNull);

    final workerRepository = _FakeChatRepository(
      conversation: conversation,
      userId: 'worker-1',
      messages: [
        const ChatMessage(
          id: 'message-2',
          senderId: 'customer-1',
          text: 'My fan is making a noise.',
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatRepositoryProvider.overrideWithValue(workerRepository),
          chatUserIdProvider.overrideWithValue('worker-1'),
        ],
        child: const MaterialApp(home: ChatRoomScreen(chatId: 'chat-1')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chat with Customer One'), findsOneWidget);
    expect(find.text('My fan is making a noise.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'I can visit tomorrow');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(workerRepository.sentMessages.single.senderId, 'worker-1');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Worker workspace opens the customer chat inbox',
      (WidgetTester tester) async {
    final repository = _FakeChatRepository(
      conversation: const ChatConversation(
        id: 'chat-1',
        customerId: 'customer-1',
        workerId: 'worker-1',
        customerName: 'Customer One',
        workerName: 'Worker One',
        participantIds: ['customer-1', 'worker-1'],
        lastMessage: 'Please visit tomorrow.',
      ),
      userId: 'worker-1',
      messages: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatRepositoryProvider.overrideWithValue(repository),
          chatUserIdProvider.overrideWithValue('worker-1'),
        ],
        child: const HunarApp(),
      ),
    );
    appRouter.go('/worker');
    await tester.pumpAndSettle();
    expect(find.text('Worker workspace'), findsOneWidget);

    await tester.tap(find.text('Customer chats'));
    await tester.pumpAndSettle();
    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('Customer One'), findsOneWidget);
    await tester.tap(find.text('Customer One'));
    await tester.pumpAndSettle();
    expect(find.text('Chat with Customer One'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Welcome screen supports prototype negative margins',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scr001Welcome()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Welcome screen exposes the protected admin sign-in entry',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('Admin sign in'), findsOneWidget);
  });

  testWidgets('Admin login screen explains role-based access',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AdminLoginScreen()),
      ),
    );
    expect(find.text('Admin email'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining('regular customer account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin login rejects any other email before authentication',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AdminLoginScreen()),
      ),
    );
    await tester.enterText(
        find.byType(TextFormField).at(0), 'other@example.com');
    await tester.enterText(
        find.byType(TextFormField).at(1), 'test-only-invalid-password');
    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Only the designated admin email can sign in here.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Location picker stays open when Maps key is not configured',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LocationPickerScreen())),
    );
    await tester.pump();
    expect(
      find.textContaining(
          'Google map is unavailable until its Android Maps key is configured.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Location search shows results that can be selected',
      (WidgetTester tester) async {
    final previousPlatform = GeocodingPlatform.instance;
    GeocodingPlatform.instance = _FakeGeocodingPlatform();
    if (previousPlatform != null) {
      addTearDown(() => GeocodingPlatform.instance = previousPlatform);
    }

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LocationPickerScreen())),
    );
    await tester.enterText(find.byType(TextField).first, 'F-7');
    await tester.tap(find.byTooltip('Search places'));
    await tester.pumpAndSettle();

    expect(find.textContaining('F-7 Markaz'), findsOneWidget);
    expect(find.textContaining('Blue Area'), findsOneWidget);

    await tester.tap(find.textContaining('F-7 Markaz'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      contains('F-7 Markaz'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Signup can switch to email verification with optional phone',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SignupScreen(role: 'customer')),
      ),
    );

    await tester.tap(find.text('Email + password'));
    await tester.pumpAndSettle();

    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Mobile Number (optional)'), findsOneWidget);
    expect(find.text('Send verification link'), findsOneWidget);
  });

  testWidgets('Video call prototype renders without an exception',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scr173VideoCall()));
    await tester.pumpAndSettle();

    expect(find.text('Ali Raza'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeGeocodingPlatform extends GeocodingPlatform {
  @override
  Future<List<Location>> locationFromAddress(String address) async => [
        Location(
          latitude: 33.7215,
          longitude: 73.054,
          timestamp: DateTime.utc(2025),
        ),
        Location(
          latitude: 33.7,
          longitude: 73.1,
          timestamp: DateTime.utc(2025),
        ),
      ];

  @override
  Future<List<Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async =>
      [
        Placemark(
          name: latitude > 33.71 ? 'F-7 Markaz' : 'Blue Area',
          street: 'Main Road',
          subLocality: latitude > 33.71 ? 'F-7' : 'G-7',
          locality: 'Islamabad',
        ),
      ];
}

ProfileData _customerProfile() => const ProfileData(
      uid: 'customer-1',
      name: 'Sana Malik',
      phone: '+92 300 1234567',
      email: '',
      photoUrl: '',
      language: 'en',
      isWorker: false,
      mainTrade: '',
      areaLabel: '',
      bio: '',
      experienceYears: 0,
    );

ProfileData _workerProfile() => const ProfileData(
      uid: 'worker-1',
      name: 'Ali Raza',
      phone: '+92 300 7654321',
      email: '',
      photoUrl: '',
      language: 'ur',
      isWorker: true,
      mainTrade: 'Electrician',
      areaLabel: 'Gulberg',
      bio: 'Electrical repair specialist',
      experienceYears: 5,
    );

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this.profile);

  ProfileData profile;

  @override
  Future<ProfileData> loadCurrentProfile() async => profile;

  @override
  Future<ProfileData> saveProfile(ProfileData updated) async {
    profile = updated;
    return profile;
  }

  @override
  Future<String> uploadPhoto(
    ProfileData profile,
    Uint8List imageBytes,
    String contentType,
  ) async {
    final photoUrl = 'https://example.test/profile.jpg';
    this.profile = this.profile.copyWith(photoUrl: photoUrl);
    return photoUrl;
  }
}

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository({
    required this.conversation,
    required this.userId,
    required this.messages,
  });

  final ChatConversation conversation;
  final String userId;
  final List<ChatMessage> messages;
  final sentMessages = <ChatMessage>[];

  @override
  Stream<List<ChatConversation>> watchInbox(String userId) =>
      Stream.value([conversation]);

  @override
  Stream<ChatConversation?> watchConversation(String chatId) =>
      Stream.value(conversation);

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      Stream.value(messages);

  @override
  Future<void> sendText(String chatId, String text) async {
    sentMessages.add(ChatMessage(
      id: 'sent-${sentMessages.length}',
      senderId: userId,
      text: text,
    ));
  }
}
