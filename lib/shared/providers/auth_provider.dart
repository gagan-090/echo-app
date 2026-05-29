import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import '../../core/network/api_client.dart';
import '../../core/network/notification_service.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_router.dart';
final userRepositoryProvider = Provider((ref) => UserRepository());

class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? error;

  AuthState({this.isLoading = false, this.user, this.error});

  AuthState copyWith({bool? isLoading, UserModel? user, String? error, bool clearError = false}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final UserRepository _repository;
  final ApiClient _apiClient = ApiClient();

  AuthNotifier(this._repository) : super(AuthState(isLoading: true)) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      // Check if we have a token
      // We assume ApiClient has the token from secure storage.
      // We just try to fetch /me.
      final user = await _repository.getMe();
      state = state.copyWith(isLoading: false, user: user);
      
      // Initialize Push Notifications
      NotificationService().init(
        onNotificationTap: (convId) {
          final context = rootNavigatorKey.currentContext;
          if (context != null) {
            context.push('/chat/$convId');
          }
        }
      );
    } catch (e) {
      // Not authenticated or error
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void logout() async {
    await _apiClient.clearToken();
    state = AuthState(isLoading: false, user: null);
  }

  void setAuthData(UserModel user) {
    state = state.copyWith(user: user);
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      final updatedUser = await _repository.updateProfile(data);
      state = state.copyWith(user: updatedUser);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(userRepositoryProvider));
});
