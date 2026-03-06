import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/chat_cubit.dart';
import '../data/chat_repository.dart';
import '../simulator/message_producer.dart';
import '../theme/app_theme.dart';
import 'chat/widgets/chat_app_bar.dart';
import 'chat/widgets/message_list_view.dart';
import 'chat/widgets/scroll_to_bottom_fab.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        repository: context.read<ChatRepository>(),
        producer: MessageProducer(),
      )..initChat(),
      child: Theme(
        data: AppTheme.theme,
        child: const ChatView(),
      ),
    );
  }
}

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final isAtBottom = _scrollController.hasClients &&
        _scrollController.offset >=
            _scrollController.position.maxScrollExtent - 100;

    final shouldShow = _scrollController.hasClients &&
        _scrollController.offset <
            _scrollController.position.maxScrollExtent - 300;

    if (shouldShow != _showScrollToBottom) {
      setState(() => _showScrollToBottom = shouldShow);
    }

    context.read<ChatCubit>().updateScrollPosition(isAtBottom);
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ChatAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          color: AppColors.chatBackground,
        ),
        child: Column(
          children: [
            Expanded(
              child: MessageListView(
                scrollController: _scrollController,
                scrollToBottom: _scrollToBottom,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: buildFAB(),
    );
  }

  Widget buildFAB() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: _showScrollToBottom
          ? ScrollToBottomFab(
              key: const ValueKey('scroll_to_bottom_fab'),
              onPressed: _scrollToBottom,
            )
          : const SizedBox.shrink(key: ValueKey('empty')),
    );
  }
}
