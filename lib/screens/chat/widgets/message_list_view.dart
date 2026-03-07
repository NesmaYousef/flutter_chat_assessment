import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../models/chat_message.dart';
import '../../../cubit/chat_cubit.dart';
import '../../../widgets/message_bubble.dart';
import '../../../utils/formatters.dart';
import 'date_header.dart';

class MessageListView extends StatelessWidget {
  final ScrollController scrollController;
  final VoidCallback scrollToBottom;

  const MessageListView({
    super.key,
    required this.scrollController,
    required this.scrollToBottom,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatCubit, ChatState>(
      listener: (context, state) {
        state.maybeMap(
          loaded: (s) {
            if (s.isAtBottom) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (scrollController.hasClients) {
                  scrollToBottom();
                }
              });
            }
          },
          orElse: () {},
        );
      },
      builder: (context, state) {
        return state.when(
          initial: () => const Center(
              child: CircularProgressIndicator(color: Colors.white)),
          loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white)),
          error: (message) => Center(
              child: Text('Error: $message',
                  style: const TextStyle(color: Colors.white))),
          loaded: (messages, participants, isAtBottom, unreadCount) => messages.isEmpty
              ? const Center(
                  child: Text('No messages yet.',
                      style: TextStyle(color: Colors.black)))
              : ListView.builder(
                  controller: scrollController,
                  itemCount: messages.length,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemBuilder: (context, index) =>
                      _buildMessageItem(messages, index),
                ),
        );
      },
    );
  }

  Widget _buildMessageItem(List<ChatMessage> messages, int index) {
    final message = messages[index];
    final nextMessage =
        index + 1 < messages.length ? messages[index + 1] : null;
    final prevMessage = index > 0 ? messages[index - 1] : null;

    final isLastInGroup =
        nextMessage == null || nextMessage.sender.id != message.sender.id;
    final isFirstInGroup =
        prevMessage == null || prevMessage.sender.id != message.sender.id;

    final bool showDateHeader = prevMessage == null ||
        AppFormatters.formatDate(message.timestamp) !=
            AppFormatters.formatDate(prevMessage.timestamp);

    return Column(
      key: ValueKey(message.id),
      children: [
        if (showDateHeader) DateHeader(date: message.timestamp),
        MessageBubble(
          message: message,
          currentUserId: 'user_1',
          showNipple: isLastInGroup,
          showAvatar: isLastInGroup,
          showName: isFirstInGroup,
        ),
      ],
    );
  }
}
