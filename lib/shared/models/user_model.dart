class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final DateTime? lastSeenAt;
  final bool isActive;
  final String? echoId;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.bio,
    this.lastSeenAt,
    required this.isActive,
    this.echoId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      email: json['email'] ?? '',
      displayName: json['display_name'] ?? 'Unknown User',
      avatarUrl: json['avatar_url'],
      bio: json['bio'],
      lastSeenAt: json['last_seen_at'] != null ? DateTime.parse(json['last_seen_at']) : null,
      isActive: json['is_active'] ?? false,
      echoId: json['echo_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'bio': bio,
      'last_seen_at': lastSeenAt?.toIso8601String(),
      'is_active': isActive,
      'echo_id': echoId,
    };
  }
}
