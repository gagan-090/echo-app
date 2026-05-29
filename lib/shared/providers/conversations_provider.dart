import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/conversation_model.dart';
import '../repositories/conversation_repository.dart';
import '../../core/network/socket_service.dart';
import '../../core/network/api_client.dart';
import 'package:flutter/foundation.dart';

final conversationRepositoryProvider = Provider((ref) => ConversationRepository());

class ConversationsState {
  final bool isLoading;
  final List<ConversationModel> conversations;
  final String? error;

  ConversationsState({this.isLoading = false, this.conversations = const [], this.error});

  ConversationsState copyWith({bool? isLoading, List<ConversationModel>? conversations, String? error}) {
    return ConversationsState(
      isLoading: isLoading ?? this.isLoading,
      conversations: conversations ?? this.conversations,
      error: error ?? this.error,
    );
  }
}

class ConversationsNotifier extends StateNotifier<ConversationsState> {
  final ConversationRepository _repository;

  ConversationsNotifier(this._repository) : super(ConversationsState(isLoading: true)) {
    loadConversations();
    _initSocket();
  }

  void _onNewMessage(dynamic data) {
    debugPrint('📨 ConversationsNotifier: New message received: $data');
    final convId = data['conversation_id'];
    final text = data['content'] ?? (data['message_type'] == 'image' ? '📷 Photo' : 'Message');
    _updateConversationSnippet(convId, text, DateTime.parse(data['created_at'] ?? DateTime.now().toIso8601String()));
  }

  Future<void> _initSocket() async {
    final socket = SocketService();
    await socket.init();
    socket.onNewMessage(_onNewMessage);
    socket.onNewConversation(_onNewConversation);
  }

  void _onNewConversation(dynamic data) {
    debugPrint('📨 ConversationsNotifier: New conversation received: $data');
    // Reload to fetch the full conversation with participant profiles
    loadConversations();
  }

  Future<void> loadConversations() async {
    try {
      final list = await _repository.listConversations();
      state = state.copyWith(isLoading: false, conversations: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _updateConversationSnippet(String convId, String snippet, DateTime time) {
    final list = [...state.conversations];
    final index = list.indexWhere((c) => c.id == convId);
    if (index != -1) {
      final updated = list[index].copyWith(lastMessageSnippet: snippet, lastMessageAt: time);
      list.removeAt(index);
      list.insert(0, updated);
      state = state.copyWith(conversations: list);
    } else {
      // Reload if it's a new conversation we don't have
      loadConversations();
    }
  }

  @override
  void dispose() {
    SocketService().removeNewMessage(_onNewMessage);
    SocketService().removeNewConversation(_onNewConversation);
    super.dispose();
  }
}

final conversationsProvider = StateNotifierProvider<ConversationsNotifier, ConversationsState>((ref) {
  return ConversationsNotifier(ref.watch(conversationRepositoryProvider));
});
