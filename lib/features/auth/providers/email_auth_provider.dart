import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

class EmailAuthState {
  final bool isLoading;
  final String? error;
  
  const EmailAuthState({this.isLoading = false, this.error});
  
  EmailAuthState copyWith({bool? isLoading, String? error}) {
    return EmailAuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class EmailAuthNotifier extends StateNotifier<EmailAuthState> {
  final ApiClient _apiClient = ApiClient();

  EmailAuthNotifier() : super(const EmailAuthState());

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _apiClient.post('/auth/email/login', body: {
        'email': email,
        'password': password,
      });
      
      final data = response['data'];
      if (data != null && data['accessToken'] != null) {
        await _apiClient.saveToken(data['accessToken']);
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        throw Exception('Invalid login response');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> register(String email, String password, String displayName) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _apiClient.post('/auth/email/register', body: {
        'email': email,
        'password': password,
        'display_name': displayName,
      });
      state = state.copyWith(isLoading: false);
      return true; // Registration initiates magic link email
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> verifyToken(String token) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _apiClient.post('/auth/email/verify', body: {
        'token': token,
      });
      
      final data = response['data'];
      if (data != null && data['accessToken'] != null) {
        await _apiClient.saveToken(data['accessToken']);
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        throw Exception('Invalid verify response');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final emailAuthProvider = StateNotifierProvider<EmailAuthNotifier, EmailAuthState>((ref) {
  return EmailAuthNotifier();
});
