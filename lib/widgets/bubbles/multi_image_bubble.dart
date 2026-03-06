import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/chat_message.dart';
import '../../screens/media_preview_screen.dart';
import '../../theme/app_theme.dart';

class MultiImageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const MultiImageBubble({super.key, required this.message, this.isMe = false});

  static const int _maxVisible = 9;

  int _crossAxisCount(int count) {
    if (count == 2) return 2;
    if (count == 4) return 2;
    if (count == 3) return 3;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    final items = message.mediaItems!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.text != null) ...[
          _buildCaption(),
          const SizedBox(height: 8),
        ],
        _buildGrid(context, items),
      ],
    );
  }

  Widget _buildCaption() {
    return Text(
      message.text!,
      style: const TextStyle(fontSize: 16, color: AppColors.textMe),
    );
  }

  Widget _buildGrid(BuildContext context, List<MediaItem> items) {
    final count = items.length;
    final visibleCount = count.clamp(0, _maxVisible);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _crossAxisCount(count),
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
          childAspectRatio: 1.0,
        ),
        itemCount: visibleCount,
        itemBuilder: (context, i) => _buildGridItem(context, items, i, count),
      ),
    );
  }

  Widget _buildGridItem(BuildContext context, List<MediaItem> items, int i, int count) {
    final isLastWithOverflow = i == _maxVisible - 1 && count > _maxVisible;

    return Stack(
      fit: StackFit.expand,
      children: [
        _buildImage(context, items[i]),
        if (isLastWithOverflow) _buildOverflowOverlay(count),
      ],
    );
  }

  Widget _buildOverflowOverlay(int count) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Text(
          '+${count - _maxVisible}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context, MediaItem item) {
    final imageUrl = item.type == MediaType.video ? (item.thumbnailUrl ?? '') : item.url;

    return GestureDetector(
      onTap: () => MediaPreviewScreen.show(
        context,
        url: item.url,
        type: item.type,
      ),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (_, __) => _buildPlaceholder(),
        errorWidget: (_, __, ___) => _buildError(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[100],
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }

  Widget _buildError() {
    return Container(
      color: Colors.grey[100],
      child: const Icon(Icons.broken_image, color: Colors.grey),
    );
  }
}