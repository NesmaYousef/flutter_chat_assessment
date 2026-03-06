import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import '../models/chat_message.dart';
import '../theme/app_theme.dart';

class MediaPreviewScreen extends StatefulWidget {
  final String url;
  final MediaType type;
  final String? heroTag;

  const MediaPreviewScreen({
    super.key,
    required this.url,
    this.type = MediaType.image,
    this.heroTag,
  });

  static Future<void> show(
      BuildContext context, {
        required String url,
        MediaType type = MediaType.image,
        String? heroTag,
      }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.85),
      transitionDuration: const Duration(milliseconds: 420),
      transitionBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      pageBuilder: (_, __, ___) => MediaPreviewScreen(url: url, type: type, heroTag: heroTag),
    );
  }

  @override
  State<MediaPreviewScreen> createState() => _MediaPreviewScreenState();
}

class _MediaPreviewScreenState extends State<MediaPreviewScreen> {
  VideoPlayerController? _videoController;
  bool _initialized = false;
  double _dragOffset = 0;

  bool get _isVideo => widget.type == MediaType.video;
  bool get _isDragging => _dragOffset != 0;
  double get _dismissOpacity => (1 - (_dragOffset / 400)).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    if (_isVideo) _initVideo();
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    await _videoController!.initialize();
    if (!mounted) return;
    setState(() => _initialized = true);
    _videoController!..play()..setLooping(true);
  }

  void _togglePlayback() {
    setState(() {
      _videoController!.value.isPlaying
          ? _videoController!.pause()
          : _videoController!.play();
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (details.delta.dy > 0) setState(() => _dragOffset += details.delta.dy);
  }

  void _onDragEnd(DragEndDetails details) {
    if (_dragOffset > 140 || (details.primaryVelocity ?? 0) > 500) {
      Navigator.of(context).pop();
    } else {
      setState(() => _dragOffset = 0);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: _dismissOpacity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _buildDismissBackground(),
              _buildSheet(size),
              _buildCloseButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(color: Colors.transparent),
    );
  }

  Widget _buildSheet(Size size) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: AnimatedSlide(
        duration: _isDragging ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        offset: Offset(0, _dragOffset / size.height),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 40,
                spreadRadius: 10,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDragHandle(),
              _buildMediaContainer(),
              _buildBottomSafeArea(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildMediaContainer() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _isVideo ? _buildVideoPlayer() : _buildImageViewer(),
    );
  }

  Widget _buildBottomSafeArea() {
    return SizedBox(height: MediaQuery.of(context).padding.bottom + 8);
  }

  Widget _buildCloseButton() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(top: 12, right: 20),
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (!_initialized) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(color: AppColors.statusIconMe),
      );
    }

    final isPlaying = _videoController!.value.isPlaying;

    return AspectRatio(
      aspectRatio: _videoController!.value.aspectRatio,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          VideoPlayer(_videoController!),
          _buildVideoProgress(),
          _buildVideoPlayPause(isPlaying),
        ],
      ),
    );
  }

  Widget _buildVideoProgress() {
    return VideoProgressIndicator(
      _videoController!,
      allowScrubbing: true,
      colors: const VideoProgressColors(
        playedColor: AppColors.statusIconMe,
        bufferedColor: Colors.white24,
        backgroundColor: Colors.white10,
      ),
    );
  }

  Widget _buildVideoPlayPause(bool isPlaying) {
    return GestureDetector(
      onTap: _togglePlayback,
      child: Center(
        child: AnimatedOpacity(
          opacity: isPlaying ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 250),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageViewer() {
    final image = CachedNetworkImage(
      imageUrl: widget.url,
      fit: BoxFit.fitWidth,
      width: double.infinity,
      placeholder: (_, __) => const Padding(
        padding: EdgeInsets.all(40),
        child: CircularProgressIndicator(color: AppColors.statusIconMe, strokeWidth: 2),
      ),
      errorWidget: (_, __, ___) => const Padding(
        padding: EdgeInsets.all(40),
        child: Icon(Icons.broken_image, color: Colors.white38, size: 48),
      ),
    );

    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 5.0,
      child: widget.heroTag != null
          ? Hero(tag: widget.heroTag!, child: image)
          : image,
    );
  }
}