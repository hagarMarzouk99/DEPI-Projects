class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  Map<String, dynamic> toMap() => {
        'senderId': senderId,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
      };
}
