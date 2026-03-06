import 'package:flutter/material.dart';

class BubblePainter extends CustomPainter {
  final Color color;
  final bool isMe;
  final bool showNipple;

  BubblePainter({
    required this.color,
    required this.isMe,
    required this.showNipple,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    const radius = 12.0;
    const nippleSize = 6.0;

    if (isMe) {
      path.moveTo(radius, 0);
      path.lineTo(size.width - radius, 0);
      path.quadraticBezierTo(size.width, 0, size.width, radius);

      if (showNipple) {
        path.lineTo(size.width, size.height - nippleSize);
        // Nipple
        path.lineTo(size.width + nippleSize, size.height);
        path.lineTo(size.width - radius, size.height);
      } else {
        path.lineTo(size.width, size.height - radius);
        path.quadraticBezierTo(
            size.width, size.height, size.width - radius, size.height);
      }

      path.lineTo(radius, size.height);
      path.quadraticBezierTo(0, size.height, 0, size.height - radius);
      path.lineTo(0, radius);
      path.quadraticBezierTo(0, 0, radius, 0);
    } else {
      path.moveTo(radius, 0);
      path.lineTo(size.width - radius, 0);
      path.quadraticBezierTo(size.width, 0, size.width, radius);
      path.lineTo(size.width, size.height - radius);
      path.quadraticBezierTo(
          size.width, size.height, size.width - radius, size.height);

      if (showNipple) {
        path.lineTo(nippleSize, size.height);
        // Nipple
        path.lineTo(-nippleSize, size.height);
        path.lineTo(0, size.height - nippleSize);
      } else {
        path.lineTo(nippleSize, size.height);
        path.quadraticBezierTo(0, size.height, 0, size.height - radius);
      }

      path.lineTo(0, radius);
      path.quadraticBezierTo(0, 0, radius, 0);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant BubblePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.showNipple != showNipple ||
        oldDelegate.isMe != isMe;
  }
}
