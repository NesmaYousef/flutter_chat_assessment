import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../theme/app_theme.dart';
import '../../../cubit/chat_cubit.dart';

class ScrollToBottomFab extends StatelessWidget {
  final VoidCallback onPressed;

  const ScrollToBottomFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final unreadCount = state.maybeWhen(
          loaded: (_, __, ___, count) => count,
          orElse: () => 0,
        );

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              _buildFab(),
              AnimatedScale(
                scale: unreadCount > 0 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.statusIconMe,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFab() {
    return FloatingActionButton.small(
      heroTag: 'scroll-to-bottom',
      backgroundColor: Colors.white,
      foregroundColor: AppColors.appBarBackground,
      elevation: 4,
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      child: const Icon(Icons.keyboard_arrow_down),
    );
  }
}
