import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';

// Phone Auth State
class PhoneAuthState {
  final bool isLoading;
  final String? error;
  
  const PhoneAuthState({this.isLoading = false, this.error});
  
  PhoneAuthState copyWith({bool? isLoading, String? error}) {
    return PhoneAuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PhoneAuthNotifier extends StateNotifier<PhoneAuthState> {
  final ApiClient _apiClient = ApiClient();
  
  PhoneAuthNotifier() : super(const PhoneAuthState());

  Future<bool> sendOtp(String phoneNumber, String purpose) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _apiClient.post('/auth/phone/send-otp', body: {
        'phoneNumber': phoneNumber,
        'purpose': purpose,
      });
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> verifyOtp(String phoneNumber, String code, String purpose) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _apiClient.post('/auth/phone/verify-otp', body: {
        'phoneNumber': phoneNumber,
        'code': code,
        'purpose': purpose,
      });
      
      final data = response['data'];
      if (data != null && data['accessToken'] != null) {
        await _apiClient.saveToken(data['accessToken']);
        state = state.copyWith(isLoading: false);
        return true; 
      } else {
        throw Exception('Invalid verification response');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final phoneAuthProvider = StateNotifierProvider<PhoneAuthNotifier, PhoneAuthState>((ref) {
  return PhoneAuthNotifier();
});
