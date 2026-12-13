import 'dart:async';

import '../models/conversation_model.dart';
import '../models/message_model.dart';
import 'chat_repository.dart';

class InMemoryChatRepository implements ChatRepository {
  InMemoryChatRepository._() {
    _seed();
  }
  static final InMemoryChatRepository instance = InMemoryChatRepository._();

  @override
  final String currentUserId = 'me';

  final Map<String, ConversationModel> _conversations = {};
  final Map<String, List<MessageModel>> _messages = {};

  final _convCtrl = StreamController<List<ConversationModel>>.broadcast();
  final Map<String, StreamController<List<MessageModel>>> _msgCtrls = {};

  void _seed() {
    final now = DateTime.now();
    DateTime at(int h, int m) => DateTime(now.year, now.month, now.day, h, m);


    _messages['d1'] = [
      MessageModel(
        id: '1',
        senderId: 'me',
        text: 'Hi Elena, thank you for responding to our O- request at '
            'Mercy General. Are you able to come this afternoon?',
        sentAt: at(10, 4),
      ),
      MessageModel(
        id: '2',
        senderId: 'd1',
        text: 'Yes, of course! I am heading out now and should be at '
            'Surgical Wing B in about 10 minutes.',
        sentAt: at(10, 6),
      ),
      MessageModel(
        id: '3',
        senderId: 'd1',
        text: 'I am 5 mins away from Mercy General.',
        sentAt: at(10, 8),
      ),
    ];
    _messages['d2'] = [
      MessageModel(
        id: '1',
        senderId: 'd2',
        text: 'Can come by after 3:00 PM if that works.',
        sentAt: at(9, 42),
      ),
    ];
    _messages['d3'] = [
      MessageModel(
        id: '1',
        senderId: 'd3',
        text: 'Thank you! Happy to help anytime.',
        sentAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    ConversationModel conv(String id, String name, String bt, bool online,
        String phone, {int unread = 0}) {
      final last = _messages[id]!.last;
      return ConversationModel(
        id: id,
        donorName: name,
        bloodType: bt,
        isOnline: online,
        lastMessage: last.text,
        lastMessageAt: last.sentAt,
        unreadCount: unread,
        phone: phone,
      );
    }

    _conversations['d1'] =
        conv('d1', 'Elena Rostova', 'O-', true, '+201001110001', unread: 1);
    _conversations['d2'] =
        conv('d2', 'Marcus Chen', 'O+', false, '+201001110002');
    _conversations['d3'] =
        conv('d3', 'Priya Patel', 'O-', false, '+201001110003');
  }

  List<ConversationModel> _sortedConversations() {
    final list = _conversations.values.toList()
      ..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return list;
  }

  @override
  Stream<List<ConversationModel>> watchConversations() async* {
    yield _sortedConversations();
    yield* _convCtrl.stream;
  }

  @override
  Stream<List<MessageModel>> watchMessages(String conversationId) async* {
    yield List.unmodifiable(_messages[conversationId] ?? []);
    final ctrl = _msgCtrls.putIfAbsent(
      conversationId,
      () => StreamController<List<MessageModel>>.broadcast(),
    );
    yield* ctrl.stream;
  }

  @override
  Future<String> openConversationWith({
    required String donorId,
    required String name,
    required String bloodType,
    String? phone,
    bool isOnline = false,
  }) async {
    if (!_conversations.containsKey(donorId)) {
      _messages[donorId] = [];
      _conversations[donorId] = ConversationModel(
        id: donorId,
        donorName: name,
        bloodType: bloodType,
        isOnline: isOnline,
        lastMessage: '',
        lastMessageAt: DateTime.now(),
        phone: phone,
      );
      _convCtrl.add(_sortedConversations());
    }
    return donorId;
  }

  @override
  Future<void> sendMessage(String conversationId, String text) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final msg = MessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      senderId: currentUserId,
      text: text,
      sentAt: DateTime.now(),
    );
    _messages.putIfAbsent(conversationId, () => []).add(msg);
    _emit(conversationId);

   
    Future.delayed(const Duration(seconds: 2), () {
      final reply = MessageModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        senderId: conversationId,
        text: 'Got it, thank you!',
        sentAt: DateTime.now(),
      );
      _messages[conversationId]!.add(reply);
      _emit(conversationId);
    });
  }

  @override
  Future<void> markAsRead(String conversationId) async {
    final c = _conversations[conversationId];
    if (c == null || c.unreadCount == 0) return;
    _conversations[conversationId] = c.copyWith(unreadCount: 0);
    _convCtrl.add(_sortedConversations());
  }

  void _emit(String conversationId) {
    final msgs = _messages[conversationId]!;
    final last = msgs.last;
    final c = _conversations[conversationId]!;

    _conversations[conversationId] = c.copyWith(
      lastMessage: last.text,
      lastMessageAt: last.sentAt,
      unreadCount: 0,
    );

    _msgCtrls[conversationId]?.add(List.unmodifiable(msgs));
    _convCtrl.add(_sortedConversations());
  }
}
