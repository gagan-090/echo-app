class CallModel {
  final String id;
  final String conversationId;
  final String callerId;
  final String callType;
  final String status;
  final int? durationSeconds;
  final DateTime? createdAt;
  final String? otherUserName;
  final String? otherUserAvatar;

  const CallModel({
    required this.id,
    required this.conversationId,
    required this.callerId,
    required this.callType,
    required this.status,
    this.durationSeconds,
    this.createdAt,
    this.otherUserName,
    this.otherUserAvatar,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      callerId: json['caller_id'] as String,
      callType: json['call_type'] as String,
      status: json['status'] as String,
      durationSeconds: json['duration_seconds'] as int?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      otherUserName: json['other_user_name'] as String?,
      otherUserAvatar: json['other_user_avatar'] as String?,
    );
  }
}
