class ConversationModel {
  final String id;
  final String donorName;
  final String bloodType;
  final bool isOnline;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
  final String? phone;

  const ConversationModel({
    required this.id,
    required this.donorName,
    required this.bloodType,
    required this.isOnline,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
    this.phone,
  });

  ConversationModel copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) {
    return ConversationModel(
      id: id,
      donorName: donorName,
      bloodType: bloodType,
      isOnline: isOnline,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      phone: phone,
    );
  }
}
