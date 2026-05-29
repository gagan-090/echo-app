import '../../core/network/api_client.dart';
import '../models/message_model.dart';

class MessageRepository {
  final ApiClient _api = ApiClient();

  Future<List<MessageModel>> listMessages(String conversationId, {int page = 1, int limit = 50}) async {
    final response = await _api.get('/conversations/$conversationId/messages?page=$page&limit=$limit');
    final List<dynamic> messagesJson = response['data'] ?? [];
    return messagesJson.map((json) => MessageModel.fromJson(json)).toList();
  }

  Future<MessageModel> sendMessage(String conversationId, String content, {String messageType = 'text', Map<String, dynamic>? fileData}) async {
    final Map<String, dynamic> body = {
      'content': content,
      'type': messageType,
    };
    if (fileData != null) {
      body['fileData'] = fileData;
    }
    final response = await _api.post('/conversations/$conversationId/messages', body: body);
    return MessageModel.fromJson(response['data']);
  }
}
