import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/chat_message.dart';
import '../../screens/media_preview_screen.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

class VideoBubble extends StatefulWidget {
  final ChatMessage message;
  final bool isMe;

  const VideoBubble({super.key, required this.message, this.isMe = false});

  @override
  State<VideoBubble> createState() => _VideoBubbleState();
}

class _VideoBubbleState extends State<VideoBubble> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final media = widget.message.mediaItems!.first;
    _controller = VideoPlayerController.networkUrl(Uri.parse(media.url))
      ..initialize().then((_) {
        if (mounted) setState(() => _initialized = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _playPause() {
    setState(() {
      _controller.value.isPlaying ? _controller.pause() : _controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.message.mediaItems!.first;
    final durationStr = AppFormatters.formatDuration(
      Duration(milliseconds: media.durationMs ?? 0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildVideoPlayer(context, media, durationStr),
        if (widget.message.text != null) ...[
          const SizedBox(height: 8),
          _buildCaption(),
        ],
      ],
    );
  }

  Widget _buildVideoPlayer(BuildContext context, MediaItem media, String durationStr) {
    return GestureDetector(
      onTap: () => MediaPreviewScreen.show(
        context,
        url: media.url,
        type: MediaType.video,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _buildVideoOrThumbnail(media),
              _buildPlayPauseButton(),
              Positioned(bottom: 8, right: 10, child: _buildDurationBadge(durationStr)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoOrThumbnail(MediaItem media) {
    if (_initialized) return VideoPlayer(_controller);

    return CachedNetworkImage(
      imageUrl: media.thumbnailUrl ?? '',
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(color: Colors.grey[800]),
      errorWidget: (_, __, ___) => Container(color: Colors.grey[800]),
    );
  }

  Widget _buildPlayPauseButton() {
    return GestureDetector(
      onTap: _playPause,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: widget.isMe ? Colors.white : AppColors.appBarBackground,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          color: widget.isMe ? AppColors.statusIconMe : Colors.white,
          size: 32,
        ),
      ),
    );
  }

  Widget _buildDurationBadge(String durationStr) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        durationStr,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCaption() {
    return Text(
      widget.message.text!,
      style: const TextStyle(fontSize: 16, color: AppColors.textMe),
    );
  }
}