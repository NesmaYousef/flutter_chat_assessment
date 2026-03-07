import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../cubit/chat_cubit.dart';
import '../../../models/chat_message.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: 0,
      leadingWidth: 70,
      leading: _buildLeading(),
      title: _buildTitle(),
      actions: [_buildActions()],
    );
  }

  Widget _buildLeading() {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8, top: 8, bottom: 8),
      child: Hero(
        tag: 'group-avatar',
        child: CircleAvatar(
          backgroundColor: Colors.white.withValues(alpha: 0.3),
          child: const Icon(Icons.groups_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Group Chat',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        BlocBuilder<ChatCubit, ChatState>(
          builder: (context, state) => state.maybeWhen(
            loaded: (messages, _, __, ___) => _buildLiveStatus(messages.length),
            orElse: _buildConnecting,
          ),
        ),
      ],
    );
  }

  Widget _buildLiveStatus(int count) {
    return Row(
      children: [
        _buildOnlineDot(),
        const SizedBox(width: 6),
        Text(
          '$count messages · Live',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildOnlineDot() {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.greenAccent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withValues(alpha: 0.5),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildConnecting() {
    return const Text(
      'Connecting...',
      style: TextStyle(fontSize: 12, color: Colors.white70),
    );
  }

  Widget _buildActions() {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) => state.maybeWhen(
        loaded: (_, participants, __, ___) =>
            _ParticipantAvatars(participants: participants),
        orElse: () => const SizedBox.shrink(),
      ),
    );
  }
}

class _ParticipantAvatars extends StatelessWidget {
  const _ParticipantAvatars({required this.participants});

  final List<Sender> participants;

  static const int _maxVisible = 4;
  static const double _avatarRadius = 14.0;
  static const double _overlap = 10.0;

  Color _colorFromId(String id) {
    const colors = [
      Color(0xFF5C6BC0),
      Color(0xFF26A69A),
      Color(0xFFEF5350),
      Color(0xFFAB47BC),
      Color(0xFF29B6F6),
      Color(0xFFFF7043),
      Color(0xFF66BB6A),
      Color(0xFFFFA726),
    ];
    final hash = id.codeUnits.fold(0, (prev, e) => prev + e);
    return colors[hash % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) return const SizedBox.shrink();

    final visible = participants.take(_maxVisible).toList();
    final extraCount = participants.length - _maxVisible;
    final showExtra = extraCount > 0;

    final step = _avatarRadius * 2 - _overlap;
    final slotCount = visible.length + (showExtra ? 1 : 0);
    final totalWidth = _avatarRadius * 2 + (slotCount - 1) * step + 16;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: totalWidth,
        child: Stack(
          alignment: Alignment.centerRight,
          clipBehavior: Clip.none,
          children: [
            ..._buildAvatars(visible, step, showExtra),
            if (showExtra)
              Positioned(
                right: 0,
                child: _OverflowBadge(count: extraCount, radius: _avatarRadius),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAvatars(List<Sender> visible, double step, bool showExtra) {
    return [
      for (int i = 0; i < visible.length; i++)
        Positioned(
          right: (visible.length - 1 - i) * step + (showExtra ? step : 0),
          child: _MiniAvatar(
            sender: visible[i],
            radius: _avatarRadius,
            color: _colorFromId(visible[i].id),
          ),
        ),
    ];
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({
    required this.sender,
    required this.radius,
    required this.color,
  });

  final Sender sender;
  final double radius;
  final Color color;

  static const double _borderWidth = 1.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: _borderWidth),
      ),
      child: ClipOval(
        child: CircleAvatar(
          radius: radius - _borderWidth,
          backgroundColor: color,
          backgroundImage: sender.avatarUrl.isNotEmpty
              ? CachedNetworkImageProvider(sender.avatarUrl)
              : null,
          child: sender.avatarUrl.isEmpty ? _buildInitial() : null,
        ),
      ),
    );
  }

  Widget _buildInitial() {
    return Text(
      sender.name.isNotEmpty ? sender.name[0].toUpperCase() : '?',
      style: TextStyle(
        fontSize: (radius - _borderWidth) * 0.8,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _OverflowBadge extends StatelessWidget {
  const _OverflowBadge({required this.count, required this.radius});

  final int count;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2C2C3A), Color(0xFF13131F)],
        ),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 6,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '+$count',
        style: TextStyle(
          fontSize: radius * 0.65,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}