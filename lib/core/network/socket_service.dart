import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  final List<Function(dynamic)> _newMessageListeners = [];
  final List<Function(dynamic)> _messagesReadListeners = [];
  final List<Function(dynamic)> _typingStartListeners = [];
  final List<Function(dynamic)> _typingEndListeners = [];
  final List<Function(dynamic)> _webrtcSignalListeners = [];
  final List<Function(dynamic)> _newConversationListeners = [];

  Future<void> init() async {
    if (_socket != null && _socket!.connected) return;

    const storage = FlutterSecureStorage();
    final token = await storage.read(key: 'access_token');
    if (token == null) return;

    final socketUrl = ApiClient.baseUrl.replaceAll('/api', '');

    _socket = IO.io(socketUrl, IO.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .setAuth({'token': token})
      .build()
    );

    _socket!.onConnect((_) {
      debugPrint('🔌 Socket Connected');
    });

    _socket!.on('new_message', (data) {
      for (var listener in _newMessageListeners) {
        listener(data);
      }
    });

    _socket!.on('messages_read', (data) {
      for (var listener in _messagesReadListeners) {
        listener(data);
      }
    });

    _socket!.on('typing_start', (data) {
      for (var listener in _typingStartListeners) {
        listener(data);
      }
    });

    _socket!.on('typing_end', (data) {
      for (var listener in _typingEndListeners) {
        listener(data);
      }
    });

    _socket!.on('webrtc_signal', (data) {
      for (var listener in _webrtcSignalListeners) {
        listener(data);
      }
    });

    _socket!.on('new_conversation', (data) {
      for (var listener in _newConversationListeners) {
        listener(data);
      }
    });

    _socket!.onDisconnect((_) {
      debugPrint('🔌 Socket Disconnected');
    });

    _socket!.connect();
  }

  void onNewMessage(Function(dynamic) callback) => _newMessageListeners.add(callback);
  void removeNewMessage(Function(dynamic) callback) => _newMessageListeners.remove(callback);

  void onMessagesRead(Function(dynamic) callback) => _messagesReadListeners.add(callback);
  void removeMessagesRead(Function(dynamic) callback) => _messagesReadListeners.remove(callback);

  void onTypingStart(Function(dynamic) callback) => _typingStartListeners.add(callback);
  void removeTypingStart(Function(dynamic) callback) => _typingStartListeners.remove(callback);

  void onTypingEnd(Function(dynamic) callback) => _typingEndListeners.add(callback);
  void removeTypingEnd(Function(dynamic) callback) => _typingEndListeners.remove(callback);

  void onWebrtcSignal(Function(dynamic) callback) => _webrtcSignalListeners.add(callback);
  void removeWebrtcSignal(Function(dynamic) callback) => _webrtcSignalListeners.remove(callback);

  void onNewConversation(Function(dynamic) callback) => _newConversationListeners.add(callback);
  void removeNewConversation(Function(dynamic) callback) => _newConversationListeners.remove(callback);

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
