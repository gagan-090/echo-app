class ConversationModel {
  final String id;
  final String type; // 'direct' or 'group'
  final String? name;
  final String? avatarUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastMessageAt;
  final String? lastMessageSnippet;
  final Map<String, dynamic>? metadata;
  
  // Computed fields added locally for UI convenience
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserAvatar;
  final bool isOnline;
  final int unreadCount;

  ConversationModel({
    required this.id,
    required this.type,
    this.name,
    this.avatarUrl,
    this.createdAt,
    this.updatedAt,
    this.lastMessageAt,
    this.lastMessageSnippet,
    this.metadata,
    this.otherUserId,
    this.otherUserName,
    this.otherUserAvatar,
    this.isOnline = false,
    this.unreadCount = 0,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'].toString(),
      type: json['type'] ?? 'direct',
      name: json['name'],
      avatarUrl: json['avatar_url'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      lastMessageAt: json['last_message_at'] != null ? DateTime.parse(json['last_message_at']) : null,
      lastMessageSnippet: json['last_message_snippet'],
      metadata: json['metadata'],
      // We might populate these later based on the participants array
      otherUserId: json['other_user']?['id']?.toString() ?? json['other_user_id']?.toString(),
      otherUserName: json['other_user']?['display_name'] ?? json['other_user_name'],
      otherUserAvatar: json['other_user']?['avatar_url'] ?? json['other_user_avatar'],
      isOnline: json['is_online'] ?? false,
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'avatar_url': avatarUrl,
      'last_message_snippet': lastMessageSnippet,
    };
  }

  ConversationModel copyWith({
    String? lastMessageSnippet,
    DateTime? lastMessageAt,
    bool? isOnline,
    int? unreadCount,
    String? otherUserName,
    String? otherUserAvatar,
  }) {
    return ConversationModel(
      id: id,
      type: type,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessageSnippet: lastMessageSnippet ?? this.lastMessageSnippet,
      metadata: metadata,
      otherUserId: otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserAvatar: otherUserAvatar ?? this.otherUserAvatar,
      isOnline: isOnline ?? this.isOnline,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
