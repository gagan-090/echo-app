import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/conversations_provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';
import 'widgets/conversation_tile.dart';

class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Echo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Show search overlay
            },
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'group',
                enabled: false,
                child: Text('New Group (Coming soon)'),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Text('Settings'),
              ),
            ],
            onSelected: (value) {
              if (value == 'settings') {
                context.push('/settings');
              }
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final state = ref.watch(conversationsProvider);
    final authState = ref.watch(authProvider);
    
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (state.error != null) {
      if (state.error!.contains('401') || state.error!.contains('UNAUTHORIZED')) {
        // Token expired or invalid. Logout asynchronously and redirect.
        Future.microtask(() {
          ref.read(authProvider.notifier).logout();
          if (mounted) context.go('/auth');
        });
        return const Center(child: CircularProgressIndicator());
      }
      return Center(child: Text('Error: ${state.error}'));
    }
    
    if (state.conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.accent.withAlpha(100)),
            const SizedBox(height: 16),
            const Text('No conversations yet', style: AppTypography.titleMedium),
            const SizedBox(height: 8),
            Text('Tap the + button to add your contacts', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: state.conversations.length,
      itemBuilder: (context, index) {
        final conv = state.conversations[index];
        // Determine the other user's info based on participant_a vs participant_b
        // For now, if the backend sends participant names, we use them.
        final otherName = conv.otherUserName ?? conv.name ?? 'Unknown User';
        final otherAvatar = conv.otherUserAvatar ?? conv.avatarUrl;
        
        // Format time properly (e.g. 12:00 PM)
        String formattedTime = '';
        if (conv.lastMessageAt != null) {
          final localTime = conv.lastMessageAt!.toLocal();
          final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;
          final min = localTime.minute.toString().padLeft(2, '0');
          final amPm = localTime.hour >= 12 ? 'PM' : 'AM';
          formattedTime = '$hour:$min $amPm';
        }

        return ConversationTile(
          id: conv.id,
          name: otherName,
          avatarUrl: otherAvatar,
          lastMessage: conv.lastMessageSnippet ?? 'Started a conversation',
          time: formattedTime,
          unreadCount: conv.unreadCount,
          isOnline: conv.isOnline,
          onTap: () => context.push('/chat/${conv.id}'),
        );
      },
    );
  }
}
