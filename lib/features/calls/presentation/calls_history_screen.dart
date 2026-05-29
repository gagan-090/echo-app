import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/echo_avatar.dart';
import '../../../shared/providers/calls_provider.dart';

class CallsHistoryScreen extends ConsumerStatefulWidget {
  const CallsHistoryScreen({super.key});

  @override
  ConsumerState<CallsHistoryScreen> createState() => _CallsHistoryScreenState();
}

class _CallsHistoryScreenState extends ConsumerState<CallsHistoryScreen> {
  // In a real app, you would fetch calls from the backend here.
  // We're adding a placeholder UI for the calls history.

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final state = ref.watch(callsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calls'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.calls.isEmpty
              ? const Center(child: Text('No call history found.'))
              : ListView.builder(
                  itemCount: state.calls.length,
                  itemBuilder: (context, index) {
                    final call = state.calls[index];
                    final isMissed = call.status == 'missed';
                    final isVideo = call.callType == 'video';
                    
                    String formattedTime = '';
                    if (call.createdAt != null) {
                      final localTime = call.createdAt!.toLocal();
                      final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;
                      final min = localTime.minute.toString().padLeft(2, '0');
                      final amPm = localTime.hour >= 12 ? 'PM' : 'AM';
                      formattedTime = '$hour:$min $amPm';
                    }

                    return ListTile(
                      leading: EchoAvatar(size: 40, name: call.otherUserName ?? 'Unknown User', url: call.otherUserAvatar),
                      title: Text(
                        call.otherUserName ?? 'Unknown User',
                        style: AppTypography.bodyLarge.copyWith(
                          color: isMissed ? Colors.red : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          Icon(
                            isMissed ? Icons.call_missed : Icons.call_made,
                            size: 16,
                            color: isMissed ? Colors.red : AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(formattedTime, style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                        ],
                      ),
                      trailing: Icon(
                        isVideo ? Icons.videocam : Icons.call,
                        color: AppColors.accent,
                      ),
                    );
                  },
                ),
      // If empty state:
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Open contacts or dialer to start a new call
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Select a contact to call from the Chats tab.')),
          );
        },
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.add_call, color: Colors.white),
      ),
    );
  }
}
