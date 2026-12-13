import 'chat_repository.dart';
import 'firestore_chat_repository.dart';

ChatRepository get chatRepository => FirestoreChatRepository.instance;
