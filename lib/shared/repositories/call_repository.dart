import '../../core/network/api_client.dart';
import '../models/call_model.dart';

class CallRepository {
  final ApiClient _api = ApiClient();

  Future<List<CallModel>> listCalls() async {
    final response = await _api.get('/calls');
    final List<dynamic> callsJson = response['data'] ?? [];
    return callsJson.map((json) => CallModel.fromJson(json)).toList();
  }

  Future<CallModel> createCall(String conversationId, String callType, String status, {int? durationSeconds}) async {
    final response = await _api.post('/calls', body: {
      'conversationId': conversationId,
      'callType': callType,
      'status': status,
      'durationSeconds': durationSeconds,
    });
    return CallModel.fromJson(response['data']);
  }
}
