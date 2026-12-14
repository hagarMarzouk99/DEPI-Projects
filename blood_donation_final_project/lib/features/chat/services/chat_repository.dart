import '../models/conversation_model.dart';
import '../models/message_model.dart';

abstract class ChatRepository {
  String get currentUserId;

  Stream<List<ConversationModel>> watchConversations();
  Stream<List<MessageModel>> watchMessages(String conversationId);
  Future<void> sendMessage(String conversationId, String text);
  Future<void> markAsRead(String conversationId);

 
  Future<String> openConversationWith({
    required String donorId,
    required String name,
    required String bloodType,
    String? phone,
    bool isOnline = false,
    String? myName,
  String? myBloodType,
  String? myPhone,
  });
}
