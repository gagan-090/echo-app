import '../../core/network/api_client.dart';
import '../models/conversation_model.dart';

class ConversationRepository {
  final ApiClient _api = ApiClient();

  Future<List<ConversationModel>> listConversations() async {
    final response = await _api.get('/conversations');
    final List<dynamic> conversationsJson = response['data'] ?? [];
    return conversationsJson.map((json) => ConversationModel.fromJson(json)).toList();
  }

  Future<ConversationModel> getConversation(String id) async {
    final response = await _api.get('/conversations/$id');
    return ConversationModel.fromJson(response['data']);
  }

  Future<ConversationModel> createDirectConversation(String otherUserId) async {
    final response = await _api.post('/conversations', body: { 'userId': otherUserId });
    return ConversationModel.fromJson(response['data']);
  }
}
