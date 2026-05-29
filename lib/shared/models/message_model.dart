class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String content; // decrypted content
  final String messageType; // text, image, file
  final String status; // sent, delivered, read
  final String? fileUrl;
  final String? fileName;
  final int? fileSizeBytes;
  final String? fileMimeType;
  final DateTime? createdAt;
  final Map<String, dynamic>? metadata;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.messageType,
    required this.status,
    this.fileUrl,
    this.fileName,
    this.fileSizeBytes,
    this.fileMimeType,
    this.createdAt,
    this.metadata,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'].toString(),
      conversationId: json['conversation_id'].toString(),
      senderId: json['sender_id'].toString(),
      content: json['content'] ?? json['encrypted_content'] ?? '',
      messageType: json['message_type'] ?? 'text',
      status: json['status'] ?? 'sent',
      fileUrl: json['file_url'],
      fileName: json['file_name'],
      fileSizeBytes: json['file_size_bytes'],
      fileMimeType: json['file_mime_type'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : (json['sent_at'] != null ? DateTime.parse(json['sent_at']) : null),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content': content,
      'message_type': messageType,
      'status': status,
      'file_url': fileUrl,
      'file_name': fileName,
      'file_size_bytes': fileSizeBytes,
      'file_mime_type': fileMimeType,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  MessageModel copyWith({
    String? status,
  }) {
    return MessageModel(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      content: content,
      messageType: messageType,
      status: status ?? this.status,
      fileUrl: fileUrl,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      fileMimeType: fileMimeType,
      createdAt: createdAt,
      metadata: metadata,
    );
  }
}
