import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/chat_message.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'bubbles/image_bubble.dart';
import 'bubbles/location_bubble.dart';
import 'bubbles/multi_image_bubble.dart';
import 'bubbles/poll_bubble.dart';
import 'bubbles/text_bubble.dart';
import 'bubbles/video_bubble.dart';
import 'bubbles/voice_note_bubble.dart';
import 'painters/bubble_painter.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final String? currentUserId;
  final bool showNipple;
  final bool showAvatar;
  final bool showName;

  const MessageBubble({
    super.key,
    required this.message,
    this.currentUserId,
    this.showNipple = true,
    this.showAvatar = true,
    this.showName = true,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = currentUserId != null && message.sender.id == currentUserId;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 600;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            _buildAvatar(),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe && showName) _buildSenderName(),
                _buildBubble(context, isMe, screenWidth, isDesktop),
                if (message.reactions.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _buildReactions(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    if (showAvatar) {
      return CircleAvatar(
        radius: 16,
        backgroundImage: CachedNetworkImageProvider(message.sender.avatarUrl),
        backgroundColor: Colors.white24,
      );
    }
    return const SizedBox(width: 32);
  }

  Widget _buildSenderName() {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 2),
      child: Text(
        message.sender.name,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: AppColors.textOther,
        ),
      ),
    );
  }

  Widget _buildBubble(BuildContext context, bool isMe, double screenWidth, bool isDesktop) {
    return CustomPaint(
      painter: BubblePainter(
        color: isMe ? AppColors.bubbleMe : AppColors.bubbleOther,
        isMe: isMe,
        showNipple: showNipple,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 450 : screenWidth * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16, right: 40),
              child: _buildContent(context, isMe),
            ),
            Positioned(
              bottom: -4,
              right: 0,
              child: _buildTimestamp(isMe),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimestamp(bool isMe) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppFormatters.formatTime(message.timestamp),
          style: TextStyle(
            fontSize: 11,
            color: isMe ? AppColors.timeMe : AppColors.timeOther,
          ),
        ),
        if (isMe) ...[
          const SizedBox(width: 4),
          const Icon(Icons.done_all, size: 14, color: AppColors.statusIconMe),
        ],
      ],
    );
  }

  Widget _buildContent(BuildContext context, bool isMe) {
    switch (message.type) {
      case MessageType.text:
        return TextBubble(message: message, isSentByUser: isMe);
      case MessageType.image:
        return ImageBubble(message: message, isMe: isMe);
      case MessageType.video:
        return VideoBubble(message: message, isMe: isMe);
      case MessageType.multiImage:
      case MessageType.mixedMedia:
        return MultiImageBubble(message: message, isMe: isMe);
      case MessageType.voiceNote:
        return VoiceNoteBubble(message: message, isMe: isMe);
      case MessageType.location:
        return LocationBubble(message: message, isMe: isMe);
      case MessageType.poll:
        return PollBubble(message: message, isMe: isMe);
    }
  }

  Widget _buildReactions() {
    final grouped = <String, int>{};
    for (final r in message.reactions) {
      grouped[r.emoji] = (grouped[r.emoji] ?? 0) + 1;
    }
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: grouped.entries.map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 2),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e.key, style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 2),
              Text('${e.value}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      }).toList(),
    );
  }
}