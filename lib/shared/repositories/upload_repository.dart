import 'dart:io';
import '../../core/network/api_client.dart';

class UploadRepository {
  final ApiClient _api = ApiClient();

  Future<Map<String, dynamic>> uploadFile(File file, String mimeType) async {
    final response = await _api.uploadFile('/upload', 'file', file.path);
    return response['data']; // Returns { url, path, size }
  }
}
