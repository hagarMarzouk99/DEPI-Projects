import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/conversation_model.dart';
import '../models/message_model.dart';
import 'chat_repository.dart';

class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository._();
  static final FirestoreChatRepository instance = FirestoreChatRepository._();

  final _db = FirebaseFirestore.instance;

  @override
  String get currentUserId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _convs =>
      _db.collection('conversations');

  String _idFor(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  ConversationModel _toConversation(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    final unread = Map<String, dynamic>.from(d['unread'] ?? {});
    final ts = d['lastMessageAt'] as Timestamp?;

    final participants = List<String>.from(d['participants'] ?? []);
    final otherId = participants.firstWhere(
      (p) => p != currentUserId,
      orElse: () => '',
    );
    final profiles = Map<String, dynamic>.from(d['profiles'] ?? {});
    final other = Map<String, dynamic>.from(profiles[otherId] ?? {});

    return ConversationModel(
      id: doc.id,
      donorName: other['name'] ?? '',
      bloodType: other['bloodType'] ?? '',
      isOnline: other['isOnline'] ?? false,
      lastMessage: d['lastMessage'] ?? '',
      lastMessageAt: ts?.toDate() ?? DateTime.now(),
      unreadCount: (unread[currentUserId] ?? 0) as int,
      phone: other['phone'],
    );
  }

  @override
  Stream<List<ConversationModel>> watchConversations() {
    return _convs
        .where('participants', arrayContains: currentUserId)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(_toConversation).toList()
            ..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
          return list;
        });
  }

  @override
  Stream<List<MessageModel>> watchMessages(String conversationId) {
    return _convs
        .doc(conversationId)
        .collection('messages')
        .orderBy('sentAt')
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) {
            final d = doc.data();
            final ts = d['sentAt'] as Timestamp?;
            return MessageModel(
              id: doc.id,
              senderId: d['senderId'] ?? '',
              text: d['text'] ?? '',
              sentAt: ts?.toDate() ?? DateTime.now(),
            );
          }).toList(),
        );
  }

  @override
  Future<String> openConversationWith({
    required String donorId,
    required String name,
    required String bloodType,
    String? phone,
    bool isOnline = false,
    String? myName,
    String? myBloodType,
    String? myPhone,
  }) async {
    final id = _idFor(currentUserId, donorId);
    final ref = _convs.doc(id);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'participants': [currentUserId, donorId],
        'profiles': {
          donorId: {
            'name': name,
            'bloodType': bloodType,
            'phone': phone,
            'isOnline': isOnline,
          },
          currentUserId: {
            'name': myName ?? 'User',
            'bloodType': myBloodType ?? '',
            'phone': myPhone,
            'isOnline': false,
          },
        },
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'unread': {currentUserId: 0, donorId: 0},
      });
    }
    return id;
  }

  @override
  Future<void> sendMessage(String conversationId, String text) async {
    final ref = _convs.doc(conversationId);
    final conv = await ref.get();
    final participants = List<String>.from(conv.data()?['participants'] ?? []);
    final other = participants.firstWhere(
      (p) => p != currentUserId,
      orElse: () => '',
    );

    final batch = _db.batch();
    batch.set(ref.collection('messages').doc(), {
      'senderId': currentUserId,
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
    });
    batch.update(ref, {
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
      if (other.isNotEmpty) 'unread.$other': FieldValue.increment(1),
    });
    await batch.commit();
  }

  @override
  Future<void> markAsRead(String conversationId) async {
    await _convs.doc(conversationId).update({'unread.$currentUserId': 0});
  }
}
