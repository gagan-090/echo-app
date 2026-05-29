import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/message_model.dart';
import '../repositories/message_repository.dart';
import '../repositories/upload_repository.dart';
import '../../core/network/socket_service.dart';

final messageRepositoryProvider = Provider((ref) => MessageRepository());
final uploadRepositoryProvider = Provider((ref) => UploadRepository());

class MessagesState {
  final bool isLoading;
  final List<MessageModel> messages;
  final String? error;
  final bool isTyping;

  MessagesState({
    this.isLoading = false,
    this.messages = const [],
    this.error,
    this.isTyping = false,
  });

  MessagesState copyWith({
    bool? isLoading,
    List<MessageModel>? messages,
    String? error,
    bool? isTyping,
  }) {
    return MessagesState(
      isLoading: isLoading ?? this.isLoading,
      messages: messages ?? this.messages,
      error: error ?? this.error,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

class MessagesNotifier extends StateNotifier<MessagesState> {
  final MessageRepository _repository;
  final UploadRepository _uploadRepository;
  final String conversationId;

  MessagesNotifier(this._repository, this._uploadRepository, this.conversationId) : super(MessagesState(isLoading: true)) {
    loadMessages();
    SocketService().onNewMessage(_onNewMessage);
    SocketService().onTypingStart(_onTypingStart);
    SocketService().onTypingEnd(_onTypingEnd);
  }

  void _onNewMessage(dynamic data) {
    if (data['conversation_id'] != conversationId) return;
    
    final message = MessageModel.fromJson(data);
    state = state.copyWith(messages: [message, ...state.messages]);
  }

  void _onTypingStart(dynamic data) {
    if (data['conversationId'] == conversationId) {
      state = state.copyWith(isTyping: true);
    }
  }

  void _onTypingEnd(dynamic data) {
    if (data['conversationId'] == conversationId) {
      state = state.copyWith(isTyping: false);
    }
  }

  Future<void> loadMessages() async {
    try {
      final list = await _repository.listMessages(conversationId);
      state = state.copyWith(isLoading: false, messages: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendMessage(String content, {String messageType = 'text'}) async {
    try {
      // Optimistic update
      final optimisticMsg = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        conversationId: conversationId,
        senderId: 'me', // Will be replaced by actual on reload or from auth provider
        content: content,
        messageType: messageType,
        status: 'sending',
        createdAt: DateTime.now(),
      );
      
      state = state.copyWith(messages: [optimisticMsg, ...state.messages]);
      
      final actualMsg = await _repository.sendMessage(conversationId, content, messageType: messageType);
      
      // Replace optimistic with actual
      final index = state.messages.indexWhere((m) => m.id == optimisticMsg.id);
      if (index != -1) {
        final list = [...state.messages];
        list[index] = actualMsg;
        state = state.copyWith(messages: list);
      } else {
        state = state.copyWith(messages: [actualMsg, ...state.messages]);
      }
    } catch (e) {
      debugPrint('Failed to send message: $e');
    }
  }

  Future<void> sendAttachment(File file, String messageType, String mimeType) async {
    try {
      // Optimistic update for attachment
      final optimisticMsg = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        conversationId: conversationId,
        senderId: 'me',
        content: 'Uploading attachment...',
        messageType: messageType,
        status: 'sending',
        createdAt: DateTime.now(),
      );
      
      state = state.copyWith(messages: [optimisticMsg, ...state.messages]);
      
      // Upload file
      final fileData = await _uploadRepository.uploadFile(file, mimeType);
      
      // Send actual message
      final actualMsg = await _repository.sendMessage(
        conversationId, 
        '', 
        messageType: messageType, 
        fileData: {
          'url': fileData['url'],
          'fileName': file.path.split('/').last,
          'fileSize': fileData['size'],
          'mimeType': mimeType,
        },
      );
      
      // Replace optimistic
      final index = state.messages.indexWhere((m) => m.id == optimisticMsg.id);
      if (index != -1) {
        final list = [...state.messages];
        list[index] = actualMsg;
        state = state.copyWith(messages: list);
      } else {
        state = state.copyWith(messages: [actualMsg, ...state.messages]);
      }
    } catch (e) {
      debugPrint('Failed to send attachment: $e');
      // Remove optimistic if failed
      state = state.copyWith(messages: state.messages.where((m) => m.content != 'Uploading attachment...').toList());
    }
  }

  void notifyTyping(String receiverId) {
    SocketService().emit('typing_start', {
      'conversationId': conversationId,
      'receiverId': receiverId,
    });
  }

  void notifyTypingEnd(String receiverId) {
    SocketService().emit('typing_end', {
      'conversationId': conversationId,
      'receiverId': receiverId,
    });
  }

  @override
  void dispose() {
    SocketService().removeNewMessage(_onNewMessage);
    SocketService().removeTypingStart(_onTypingStart);
    SocketService().removeTypingEnd(_onTypingEnd);
    super.dispose();
  }
}

final messagesProvider = StateNotifierProvider.family<MessagesNotifier, MessagesState, String>((ref, conversationId) {
  return MessagesNotifier(
    ref.watch(messageRepositoryProvider), 
    ref.watch(uploadRepositoryProvider),
    conversationId,
  );
});
