import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/call_model.dart';
import '../repositories/call_repository.dart';

final callRepositoryProvider = Provider((ref) => CallRepository());

class CallsState {
  final bool isLoading;
  final List<CallModel> calls;
  final String? error;

  CallsState({
    this.isLoading = false,
    this.calls = const [],
    this.error,
  });

  CallsState copyWith({
    bool? isLoading,
    List<CallModel>? calls,
    String? error,
  }) {
    return CallsState(
      isLoading: isLoading ?? this.isLoading,
      calls: calls ?? this.calls,
      error: error ?? this.error,
    );
  }
}

class CallsNotifier extends StateNotifier<CallsState> {
  final CallRepository _repository;

  CallsNotifier(this._repository) : super(CallsState(isLoading: true)) {
    loadCalls();
  }

  Future<void> loadCalls() async {
    try {
      final list = await _repository.listCalls();
      state = state.copyWith(isLoading: false, calls: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logCall(String conversationId, String callType, String status, {int? durationSeconds}) async {
    try {
      final newCall = await _repository.createCall(conversationId, callType, status, durationSeconds: durationSeconds);
      state = state.copyWith(calls: [newCall, ...state.calls]);
    } catch (e) {
      // Ignore error for logging
    }
  }
}

final callsProvider = StateNotifierProvider<CallsNotifier, CallsState>((ref) {
  return CallsNotifier(ref.watch(callRepositoryProvider));
});
