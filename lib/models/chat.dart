class Chat {
  final int id;
  final String name;
  final bool isGroup;
  final List<int> memberIds;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;

  Chat({
    required this.id,
    required this.name,
    required this.isGroup,
    required this.memberIds,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      name: json['name'],
      isGroup: json['is_group'] == 1 || json['is_group'] == true,
      memberIds: json['member_ids'] != null
          ? List<int>.from(json['member_ids'])
          : [],
      lastMessage: json['last_message'],
      lastMessageTime: json['last_message_time'] != null
          ? DateTime.parse(json['last_message_time'])
          : null,
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}