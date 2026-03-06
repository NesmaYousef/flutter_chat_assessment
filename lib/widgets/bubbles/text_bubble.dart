import 'package:flutter/material.dart';
import '../../models/chat_message.dart';
import '../../theme/app_theme.dart';

class TextBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isSentByUser;

  const TextBubble({
    super.key,
    required this.message,
    this.isSentByUser = false,
  });

  @override
  Widget build(BuildContext context) {
    return SelectableText(
      message.text ?? '',
      style: TextStyle(
        fontSize: 16,
        color: isSentByUser ? AppColors.textMe : AppColors.textOther,
        height: 1.3,
      ),
    );
  }
}
