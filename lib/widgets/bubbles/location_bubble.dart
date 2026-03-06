import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/chat_message.dart';
import '../../screens/location_preview_screen.dart';
import '../../theme/app_theme.dart';

class LocationBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const LocationBubble({super.key, required this.message, this.isMe = false});

  String _staticMapUrl(LocationData loc) =>
      'https://static-maps.yandex.ru/1.x/?ll=${loc.longitude},${loc.latitude}'
          '&size=300,150&z=13&l=map&pt=${loc.longitude},${loc.latitude},pm2rdl';

  Future<void> _openMaps(LocationData loc) async {
    final lat = loc.latitude;
    final lng = loc.longitude;

    final geoUrl = Uri.parse('geo:$lat,$lng?q=$lat,$lng');
    final appleMapsUrl = Uri.parse('http://maps.apple.com/?q=$lat,$lng');
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');

    try {
      if (await canLaunchUrl(geoUrl)) {
        await launchUrl(geoUrl);
      } else if (await canLaunchUrl(appleMapsUrl)) {
        await launchUrl(appleMapsUrl);
      } else {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      await launchUrl(googleMapsUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = message.location!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMapPreview(context, loc),
        if (message.text != null) ...[
          const SizedBox(height: 8),
          _buildCaption(),
        ],
      ],
    );
  }

  Widget _buildMapPreview(BuildContext context, LocationData loc) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LocationPreviewScreen(location: loc)),
      ),
      child: Container(
        width: double.infinity,
        height: 150,
        decoration: BoxDecoration(
          color: isMe ? AppColors.statusIconMe.withValues(alpha: 0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (isMe ? Colors.white : AppColors.statusIconMe).withValues(alpha: 0.1),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildMapImage(loc),
              _buildGradientOverlay(),
              _buildLocationPin(),
              Positioned(top: 12, right: 12, child: _buildDirectionsButton(loc)),
              Positioned(bottom: 12, left: 12, right: 12, child: _buildAddressBar(loc)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMapImage(LocationData loc) {
    final iconColor = isMe ? Colors.white54 : AppColors.statusIconMe;

    return CachedNetworkImage(
      imageUrl: _staticMapUrl(loc),
      fit: BoxFit.cover,
      placeholder: (_, __) => Center(child: Icon(Icons.map_outlined, size: 60, color: iconColor)),
      errorWidget: (_, __, ___) => Center(child: Icon(Icons.map_outlined, size: 60, color: iconColor)),
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.05)],
        ),
      ),
    );
  }

  Widget _buildLocationPin() {
    return const Center(
      child: Icon(Icons.location_on, size: 40, color: Colors.redAccent),
    );
  }

  Widget _buildDirectionsButton(LocationData loc) {
    return GestureDetector(
      onTap: () => _openMaps(loc),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
          ],
        ),
        child: const Icon(Icons.directions, color: AppColors.statusIconMe, size: 20),
      ),
    );
  }

  Widget _buildAddressBar(LocationData loc) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.location_city, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              loc.address ?? 'Current Location',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMe),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaption() {
    return Text(
      message.text!,
      style: const TextStyle(fontSize: 16, color: AppColors.textMe),
    );
  }
}