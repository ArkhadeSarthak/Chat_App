import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../models/message.dart';
import '../utils/date_utils.dart';

/// Chat Bubble Widget
/// 
/// Displays a message bubble with different styles for sent and received messages
/// Supports text, image, file, and voice message types.

class ChatBubble extends StatelessWidget {
  final Message message;
  final bool isSentByMe;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isSentByMe,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Align(
        alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          margin: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
            vertical: AppConstants.smallPadding / 2,
          ),
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            color: isSentByMe
                ? (isDark ? AppColors.sentMessageBackgroundDark : AppColors.sentMessageBackground)
                : (isDark ? AppColors.receivedMessageBackgroundDark : AppColors.receivedMessageBackground),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppConstants.messageBorderRadius),
              topRight: const Radius.circular(AppConstants.messageBorderRadius),
              bottomLeft: Radius.circular(isSentByMe ? AppConstants.messageBorderRadius : AppConstants.smallBorderRadius),
              bottomRight: Radius.circular(isSentByMe ? AppConstants.smallBorderRadius : AppConstants.messageBorderRadius),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMessageContent(context),
              const SizedBox(height: AppConstants.smallPadding / 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppDateUtils.formatMessageTime(message.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: isSentByMe
                          ? AppColors.sentMessageText.withOpacity(0.7)
                          : AppColors.receivedMessageText.withOpacity(0.7),
                    ),
                  ),
                  if (isSentByMe) ...[
                    const SizedBox(width: 4),
                    _buildStatusIcon(),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context) {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.content,
          style: TextStyle(
            color: isSentByMe ? AppColors.sentMessageText : AppColors.receivedMessageText,
            fontSize: 16,
          ),
        );
      case MessageType.image:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.mediaUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
                child: CachedNetworkImage(
                  imageUrl: message.mediaUrl!,
                  width: double.maxFinite,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 150,
                    color: AppColors.surfaceVariant,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 150,
                    color: AppColors.surfaceVariant,
                    child: const Icon(Icons.error),
                  ),
                ),
              ),
            if (message.content.isNotEmpty) ...[
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                message.content,
                style: TextStyle(
                  color: isSentByMe ? AppColors.sentMessageText : AppColors.receivedMessageText,
                ),
              ),
            ],
          ],
        );
      case MessageType.file:
        return Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
              ),
              child: const Icon(Icons.insert_drive_file, size: 32),
            ),
            const SizedBox(width: AppConstants.defaultPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.fileName ?? 'File',
                    style: TextStyle(
                      color: isSentByMe ? AppColors.sentMessageText : AppColors.receivedMessageText,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (message.fileSize != null)
                    Text(
                      _formatFileSize(message.fileSize!),
                      style: TextStyle(
                        color: isSentByMe 
                            ? AppColors.sentMessageText.withOpacity(0.7)
                            : AppColors.receivedMessageText.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      case MessageType.voice:
        return Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.smallPadding),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic, size: 20),
            ),
            const SizedBox(width: AppConstants.defaultPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Voice message',
                    style: TextStyle(
                      color: isSentByMe ? AppColors.sentMessageText : AppColors.receivedMessageText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (message.duration != null)
                    Text(
                      '${message.duration}s',
                      style: TextStyle(
                        color: isSentByMe 
                            ? AppColors.sentMessageText.withOpacity(0.7)
                            : AppColors.receivedMessageText.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      case MessageType.video:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.mediaUrl != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
                    child: CachedNetworkImage(
                      imageUrl: message.mediaUrl!,
                      width: double.maxFinite,
                      height: 150,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 150,
                        color: AppColors.surfaceVariant,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 150,
                        color: AppColors.surfaceVariant,
                        child: const Icon(Icons.error),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(AppConstants.defaultPadding),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow, color: Colors.white, size: 32),
                      ),
                    ),
                  ),
                ],
              ),
            if (message.content.isNotEmpty) ...[
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                message.content,
                style: TextStyle(
                  color: isSentByMe ? AppColors.sentMessageText : AppColors.receivedMessageText,
                ),
              ),
            ],
          ],
        );
    }
  }

  Widget _buildStatusIcon() {
    IconData iconData;
    Color iconColor;

    switch (message.status) {
      case MessageStatus.sending:
        iconData = Icons.schedule;
        iconColor = AppColors.onSurfaceVariant;
        break;
      case MessageStatus.sent:
        iconData = Icons.done;
        iconColor = AppColors.onSurfaceVariant;
        break;
      case MessageStatus.delivered:
        iconData = Icons.done_all;
        iconColor = AppColors.onSurfaceVariant;
        break;
      case MessageStatus.read:
        iconData = Icons.done_all;
        iconColor = AppColors.primary;
        break;
      case MessageStatus.failed:
        iconData = Icons.error;
        iconColor = AppColors.error;
        break;
    }

    return Icon(iconData, size: 16, color: iconColor);
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
