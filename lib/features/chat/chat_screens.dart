import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';

final chatRepositoryProvider =
    Provider<ChatRepository>((ref) => ChatRepository());
final chatUserIdProvider =
    Provider<String?>((ref) => FirebaseAuth.instance.currentUser?.uid);

class ChatException implements Exception {
  const ChatException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.customerId,
    required this.workerId,
    required this.customerName,
    required this.workerName,
    required this.participantIds,
    required this.lastMessage,
    this.lastMessageAt,
  });

  final String id;
  final String customerId;
  final String workerId;
  final String customerName;
  final String workerName;
  final List<String> participantIds;
  final String lastMessage;
  final DateTime? lastMessageAt;

  String otherName(String userId) =>
      userId == customerId ? workerName : customerName;

  factory ChatConversation.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;
    final timestamp = data['lastMessageAt'];
    return ChatConversation(
      id: snapshot.id,
      customerId: data['customerId'] as String,
      workerId: data['workerId'] as String,
      customerName: data['customerName'] as String,
      workerName: data['workerName'] as String,
      participantIds: List<String>.from(data['participantIds'] as List),
      lastMessage: data['lastMessage'] as String? ?? '',
      lastMessageAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime? createdAt;

  factory ChatMessage.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;
    final timestamp = data['createdAt'];
    return ChatMessage(
      id: snapshot.id,
      senderId: data['senderId'] as String,
      text: data['text'] as String,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }
}

class ChatRepository {
  ChatRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;
  FirebaseFirestore get _database => _firestore ?? FirebaseFirestore.instance;

  Future<String> openForWorker(String workerId) async {
    final customer = _firebaseAuth.currentUser;
    if (customer == null) {
      throw const ChatException('Sign in as a customer to message a worker.');
    }

    final userSnapshot =
        await _database.collection('users').doc(customer.uid).get();
    final userData = userSnapshot.data();
    final roles = userData?['roles'];
    if (userData?['status'] != 'active' ||
        roles is! List ||
        !roles.contains('customer')) {
      throw const ChatException(
          'Only active customer accounts can start a worker chat.');
    }

    final workerSnapshot =
        await _database.collection('workers').doc(workerId).get();
    final workerData = workerSnapshot.data();
    if (workerData == null ||
        workerData['status'] != 'approved' ||
        workerData['available'] != true ||
        workerData['base'] is! GeoPoint) {
      throw const ChatException(
          'This worker is not currently available for chat.');
    }

    final customerName = userData?['name'] as String? ?? '';
    final workerName = workerData['displayName'] as String? ?? '';
    final chatId = base64Url
        .encode(utf8.encode(jsonEncode([customer.uid, workerId])))
        .replaceAll('=', '');
    final chatRef = _database.collection('chats').doc(chatId);

    await _database.runTransaction((transaction) async {
      final existing = await transaction.get(chatRef);
      if (existing.exists) {
        final data = existing.data();
        if (data?['customerId'] != customer.uid ||
            data?['workerId'] != workerId) {
          throw const ChatException('This chat could not be opened safely.');
        }
        return;
      }

      transaction.set(chatRef, {
        'customerId': customer.uid,
        'workerId': workerId,
        'customerName': customerName,
        'workerName': workerName,
        'participantIds': [customer.uid, workerId],
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastSenderId': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    return chatId;
  }

  Stream<List<ChatConversation>> watchInbox(String userId) => _database
          .collection('chats')
          .where('participantIds', arrayContains: userId)
          .snapshots()
          .map((snapshot) {
        final conversations = snapshot.docs
            .map(ChatConversation.fromSnapshot)
            .toList()
          ..sort((a, b) => (b.lastMessageAt ?? DateTime(0))
              .compareTo(a.lastMessageAt ?? DateTime(0)));
        return conversations;
      });

  Stream<ChatConversation?> watchConversation(String chatId) =>
      _database.collection('chats').doc(chatId).snapshots().map(
            (snapshot) => snapshot.exists
                ? ChatConversation.fromSnapshot(snapshot)
                : null,
          );

  Stream<List<ChatMessage>> watchMessages(String chatId) => _database
      .collection('chats')
      .doc(chatId)
      .collection('messages')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(ChatMessage.fromSnapshot).toList());

  Future<void> sendText(String chatId, String text) async {
    final senderId = _firebaseAuth.currentUser?.uid;
    final cleanText = text.trim();
    if (senderId == null) {
      throw const ChatException('Sign in again to send a message.');
    }
    if (cleanText.isEmpty || cleanText.length > 4000) {
      throw const ChatException(
          'Messages must contain between 1 and 4,000 characters.');
    }

    final chatRef = _database.collection('chats').doc(chatId);
    final messageRef = chatRef.collection('messages').doc();
    final batch = _database.batch();
    batch.set(messageRef, {
      'senderId': senderId,
      'text': cleanText,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(chatRef, {
      'lastMessage': cleanText.length > 120
          ? '${cleanText.substring(0, 117)}...'
          : cleanText,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastSenderId': senderId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }
}

Future<void> openWorkerChat(
  BuildContext context,
  WidgetRef ref,
  Worker worker,
) async {
  if (FirebaseAuth.instance.currentUser == null) {
    context.push('/login');
    return;
  }

  try {
    final chatId =
        await ref.read(chatRepositoryProvider).openForWorker(worker.id);
    if (context.mounted) context.push('/chats/$chatId');
  } on ChatException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  } on FirebaseException catch (error) {
    debugPrint('Could not open worker chat: ${error.code} ${error.message}');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not open this chat. Check your connection.')));
    }
  }
}

class ChatInboxScreen extends ConsumerWidget {
  const ChatInboxScreen({super.key, this.workerMode = false});

  final bool workerMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(chatUserIdProvider);
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          leading: RouteBackButton(
              fallbackLocation: workerMode ? '/worker' : '/home'),
          title: const Text('Chats'),
        ),
        body: _EmptyChatState(
          message: 'Sign in to chat with customers and workers.',
          actionLabel: 'Sign in',
          onPressed: () => context.go('/login'),
        ),
      );
    }

    final repository = ref.watch(chatRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        leading:
            RouteBackButton(fallbackLocation: workerMode ? '/worker' : '/home'),
        title: const Text('Chats'),
      ),
      body: StreamBuilder<List<ChatConversation>>(
        stream: repository.watchInbox(userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _ChatErrorState(
                message: 'Could not load chats. Check your connection.');
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final conversations = snapshot.data!;
          if (conversations.isEmpty) {
            return _EmptyChatState(
              message: workerMode
                  ? 'Customer conversations will appear here when someone messages you.'
                  : 'Your customer and worker conversations will appear here.',
              actionLabel: workerMode ? null : 'Find a worker',
              onPressed: workerMode ? null : () => context.go('/search'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final name = conversation.otherName(userId);
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.tint,
                    child: Text(
                      name.isEmpty ? '?' : name[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    conversation.lastMessage.isEmpty
                        ? 'Start the conversation'
                        : conversation.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/chats/${conversation.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({super.key, required this.chatId});

  final String chatId;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _messageController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send(ChatRepository repository) async {
    if (_sending) return;
    final text = _messageController.text;
    if (text.trim().isEmpty) return;
    setState(() => _sending = true);
    try {
      await repository.sendText(widget.chatId, text);
      _messageController.clear();
    } on ChatException catch (error) {
      _showSendError(error.message);
    } on FirebaseException catch (error) {
      debugPrint('Could not send chat message: ${error.code} ${error.message}');
      _showSendError('Message could not be sent. Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showSendError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(chatUserIdProvider);
    final repository = ref.watch(chatRepositoryProvider);
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          leading: const RouteBackButton(fallbackLocation: '/chats'),
          title: const Text('Chat'),
        ),
        body: const _ChatErrorState(message: 'Sign in to view this chat.'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: const RouteBackButton(fallbackLocation: '/chats'),
        title: const Text('Chat'),
      ),
      body: StreamBuilder<ChatConversation?>(
        stream: repository.watchConversation(widget.chatId),
        builder: (context, conversationSnapshot) {
          if (conversationSnapshot.hasError) {
            return const _ChatErrorState(
                message: 'This chat is unavailable or you do not have access.');
          }
          if (!conversationSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final conversation = conversationSnapshot.data;
          if (conversation == null ||
              !conversation.participantIds.contains(userId)) {
            return const _ChatErrorState(
                message: 'This conversation could not be found.');
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: AppColors.tint,
                child: Text(
                  'Chat with ${conversation.otherName(userId)}',
                  style: const TextStyle(
                      color: AppColors.primaryPressed,
                      fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<ChatMessage>>(
                  stream: repository.watchMessages(widget.chatId),
                  builder: (context, messageSnapshot) {
                    if (messageSnapshot.hasError) {
                      return const _ChatErrorState(
                          message: 'Could not load messages.');
                    }
                    if (!messageSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final messages = messageSnapshot.data!;
                    if (messages.isEmpty) {
                      return const Center(
                          child: Text('Send a message to start the chat.'));
                    }
                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isMine = message.senderId == userId;
                        return _MessageBubble(message: message, isMine: isMine);
                      },
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: 4000,
                          textCapitalization: TextCapitalization.sentences,
                          onSubmitted: (_) => _send(repository),
                          decoration: InputDecoration(
                            hintText: 'Message...',
                            counterText: '',
                            filled: true,
                            fillColor: const Color(0xFFF3F5F4),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Send message',
                        onPressed: _sending ? null : () => _send(repository),
                        icon: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.isMine});

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final time = message.createdAt;
    final timeLabel = time == null
        ? ''
        : '${time.toLocal().hour.toString().padLeft(2, '0')}:${time.toLocal().minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMine ? AppColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isMine ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message.text),
            if (timeLabel.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                timeLabel,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class WorkerChatHomeScreen extends StatelessWidget {
  const WorkerChatHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: const RouteBackButton(fallbackLocation: '/'),
          title: const Text('Worker workspace'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.handyman_outlined, color: Colors.white, size: 32),
                  SizedBox(height: 14),
                  Text(
                    'Stay connected with your customers',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Reply to customer messages and discuss their service needs here.',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.tint,
                  child:
                      Icon(Icons.chat_bubble_outline, color: AppColors.primary),
                ),
                title: const Text('Customer chats',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Open your conversations'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/chats?mode=worker'),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.tint,
                  child: Icon(Icons.person_outline, color: AppColors.primary),
                ),
                title: const Text('My profile',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle:
                    const Text('Set your service location and availability'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/screen/37'),
              ),
            ),
          ],
        ),
      );
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState({
    required this.message,
    this.actionLabel,
    this.onPressed,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.chat_bubble_outline,
                  size: 52, color: AppColors.primary),
              const SizedBox(height: 14),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary)),
              if (actionLabel != null) ...[
                const SizedBox(height: 18),
                OutlinedButton(onPressed: onPressed, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      );
}

class _ChatErrorState extends StatelessWidget {
  const _ChatErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary)),
        ),
      );
}
