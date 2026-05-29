import '../../core/network/api_client.dart';
import '../models/user_model.dart';

class UserRepository {
  final ApiClient _api = ApiClient();

  Future<UserModel> getMe() async {
    final response = await _api.get('/users/me');
    return UserModel.fromJson(response['data']);
  }

  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.patch('/users/me', body: data);
    return UserModel.fromJson(response['data']);
  }

  Future<void> updatePresence(String status) async {
    await _api.patch('/users/me/presence', body: {'status': status});
  }

  Future<List<UserModel>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    final response = await _api.get('/users/search?q=$query');
    final List<dynamic> usersJson = response['data'] ?? [];
    return usersJson.map((json) => UserModel.fromJson(json)).toList();
  }

  Future<UserModel> getUserById(String id) async {
    final response = await _api.get('/users/$id');
    return UserModel.fromJson(response['data']);
  }
}
