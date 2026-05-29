import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/messages_provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/conversations_provider.dart';
import '../../../shared/providers/calls_provider.dart';
import '../../../shared/models/message_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/echo_avatar.dart';
import 'dart:async';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String convId;
  const ChatScreen({super.key, required this.convId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  Timer? _typingTimer;

  @override
  void dispose() {
    _typingTimer?.cancel();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final convState = ref.watch(conversationsProvider);
    
    // Use orElse: () => null to avoid crashing if empty, cast to nullable
    final conv = convState.conversations.where((c) => c.id == widget.convId).firstOrNull;
    
    final otherName = conv?.otherUserName ?? conv?.name ?? 'Loading...';
    final otherAvatar = conv?.otherUserAvatar ?? conv?.avatarUrl;
    final isOnline = conv?.isOnline ?? false;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 100,
        leading: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32),
              onPressed: () => context.pop(),
            ),
            EchoAvatar(size: 36, name: otherName, url: otherAvatar, isOnline: isOnline),
          ],
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(otherName, style: AppTypography.titleMedium, overflow: TextOverflow.ellipsis, maxLines: 1),
            Consumer(
              builder: (context, ref, child) {
                final state = ref.watch(messagesProvider(widget.convId));
                if (state.isTyping) {
                  return Text(
                    'typing...',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.accent,
                      fontStyle: FontStyle.italic,
                    ),
                  );
                }
                return Text(
                  isOnline ? 'Online' : 'Offline',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.accent),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            onPressed: () {
              ref.read(callsProvider.notifier).logCall(widget.convId, 'video', 'missed');
              context.push('/chat/${widget.convId}/call?video=true');
            },
          ),
          IconButton(
            icon: const Icon(Icons.call_outlined),
            onPressed: () {
              ref.read(callsProvider.notifier).logCall(widget.convId, 'audio', 'missed');
              context.push('/chat/${widget.convId}/call');
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildMessagesList(),
          ),
          
          // Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.borderDefault,
                ),
              ),
            ),
            child: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.add, color: AppColors.accent),
                    onPressed: () => _showAttachmentMenu(context),
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkBgSecondary : AppColors.bgSecondary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _messageController,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        onChanged: (val) {
                          final notifier = ref.read(messagesProvider(widget.convId).notifier);
                          final receiverId = conv?.otherUserId;
                          if (receiverId != null) {
                            notifier.notifyTyping(receiverId);
                            
                            _typingTimer?.cancel();
                            _typingTimer = Timer(const Duration(seconds: 2), () {
                              notifier.notifyTypingEnd(receiverId);
                            });
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Message',
                          hintStyle: TextStyle(color: isDark ? AppColors.darkTextSecond : AppColors.textMuted),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          fillColor: Colors.transparent,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.accent,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () {
                        final text = _messageController.text.trim();
                        if (text.isNotEmpty) {
                          ref.read(messagesProvider(widget.convId).notifier).sendMessage(text);
                          _messageController.clear();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 32,
            runSpacing: 24,
            children: [
              _buildAttachIcon(Icons.insert_photo, Colors.purple, 'Gallery', () => _pickMedia(ImageSource.gallery)),
              _buildAttachIcon(Icons.camera_alt, Colors.redAccent, 'Camera', () => _pickMedia(ImageSource.camera)),
              _buildAttachIcon(Icons.insert_drive_file, Colors.indigo, 'Document', _pickDocument),
              _buildAttachIcon(Icons.headset, Colors.orange, 'Audio', _pickAudio),
              _buildAttachIcon(Icons.location_on, Colors.green, 'Location', () {}),
              _buildAttachIcon(Icons.person, Colors.blue, 'Contact', () {}),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickMedia(ImageSource source) async {
    Navigator.pop(context); // Close bottom sheet
    final picker = ImagePicker();
    final pickedFile = await picker.pickMedia(); // Allows picking image or video
    if (pickedFile != null) {
      final isVideo = pickedFile.path.endsWith('.mp4') || pickedFile.path.endsWith('.mov');
      final mimeType = isVideo ? 'video/mp4' : 'image/jpeg';
      ref.read(messagesProvider(widget.convId).notifier)
         .sendAttachment(File(pickedFile.path), isVideo ? 'video' : 'image', mimeType);
    }
  }

  Future<void> _pickDocument() async {
    Navigator.pop(context);
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      ref.read(messagesProvider(widget.convId).notifier)
         .sendAttachment(File(result.files.single.path!), 'file', 'application/octet-stream');
    }
  }

  Future<void> _pickAudio() async {
    Navigator.pop(context);
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      ref.read(messagesProvider(widget.convId).notifier)
         .sendAttachment(File(result.files.single.path!), 'audio', 'audio/mpeg');
    }
  }

  Widget _buildAttachIcon(IconData icon, Color color, String label, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color,
          child: IconButton(
            icon: Icon(icon, color: Colors.white, size: 28),
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: AppTypography.bodySmall),
      ],
    );
  }

  Widget _buildMessagesList() {
    final state = ref.watch(messagesProvider(widget.convId));
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(child: Text('Error: ${state.error}'));
    }

    if (state.messages.isEmpty) {
      return const Center(child: Text('No messages yet. Say hi!'));
    }

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];
        final isSent = message.senderId == authState.user?.id || message.senderId == 'me';

        // Format time properly (e.g. 12:00 PM)
        String formattedTime = '';
        if (message.createdAt != null) {
          final localTime = message.createdAt!.toLocal();
          final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;
          final min = localTime.minute.toString().padLeft(2, '0');
          final amPm = localTime.hour >= 12 ? 'PM' : 'AM';
          formattedTime = '$hour:$min $amPm';
        }

        return Align(
          alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSent 
                ? (isDark ? AppColors.darkBubbleSent : AppColors.bubbleSent)
                : (isDark ? AppColors.darkBubbleRecv : AppColors.bubbleReceived),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isSent ? 16 : 4),
                bottomRight: Radius.circular(isSent ? 4 : 16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (message.messageType == 'image' && message.fileUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: message.fileUrl!,
                      width: 200,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const SizedBox(
                        width: 200, height: 200, 
                        child: Center(child: CircularProgressIndicator())
                      ),
                      errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                    ),
                  ),
                  const SizedBox(height: 4),
                ] else if (message.messageType == 'video') ...[
                  Container(
                    width: 200,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(Icons.play_circle_fill, size: 48, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 4),
                ] else if (message.messageType == 'audio') ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_arrow),
                      const SizedBox(width: 8),
                      Container(
                        width: 100,
                        height: 4,
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      const SizedBox(width: 8),
                      Text('Audio', style: AppTypography.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 4),
                ] else if (message.messageType == 'file') ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.insert_drive_file),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          message.fileName ?? 'Document',
                          style: AppTypography.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                if (message.content.isNotEmpty)
                  Text(
                    message.content,
                    style: AppTypography.bodyLarge.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedTime,
                      style: AppTypography.bodySmall.copyWith(
                        color: isDark ? AppColors.darkTextSecond : AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                    if (isSent) ...[
                      const SizedBox(width: 4),
                      Icon(
                        message.status == 'sending' 
                            ? Icons.access_time 
                            : (message.status == 'sent' ? Icons.check : Icons.done_all), 
                        size: 14, 
                        color: message.status == 'read' 
                            ? AppColors.blueTick 
                            : (isDark ? AppColors.darkTextSecond : AppColors.textMuted)
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
