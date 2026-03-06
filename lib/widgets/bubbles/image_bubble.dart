import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../models/chat_message.dart';
import '../../screens/media_preview_screen.dart';
import '../../theme/app_theme.dart';

class ImageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const ImageBubble({super.key, required this.message, this.isMe = false});

  static const double _imageHeight = 250;

  @override
  Widget build(BuildContext context) {
    final media = message.mediaItems!.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImage(context, media),
        if (message.text != null) ...[
          const SizedBox(height: 8),
          _buildCaption(),
        ],
      ],
    );
  }

  Widget _buildImage(BuildContext context, MediaItem media) {
    return GestureDetector(
      onTap: () => MediaPreviewScreen.show(
        context,
        url: media.url,
        heroTag: media.url,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Hero(
          tag: media.url,
          child: CachedNetworkImage(
            imageUrl: media.url,
            height: _imageHeight,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (_, __) => _buildPlaceholder(),
            errorWidget: (_, __, ___) => _buildError(),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: _imageHeight,
      color: Colors.grey[100],
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      height: _imageHeight,
      color: Colors.grey[100],
      child: const Icon(Icons.broken_image, color: Colors.grey),
    );
  }

  Widget _buildCaption() {
    return Text(
      message.text!,
      style: const TextStyle(fontSize: 16, color: AppColors.textMe),
    );
  }
}