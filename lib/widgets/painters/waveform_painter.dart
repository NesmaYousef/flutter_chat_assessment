import 'package:flutter/material.dart';

class WaveformPainter extends CustomPainter {
  final List<double> waveform;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  WaveformPainter({
    required this.waveform,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (waveform.isEmpty) return;

    const barCount = 40;
    final step = (waveform.length / barCount).floor();
    final barWidth = size.width / barCount;
    final paint = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < barCount; i++) {
      final value = waveform[(i * step) % waveform.length].clamp(0.1, 1.0);
      final barHeight = value * size.height;
      final x = i * barWidth + barWidth / 2;

      paint.color = (i / barCount) <= progress ? activeColor : inactiveColor;

      canvas.drawLine(
        Offset(x, (size.height - barHeight) / 2),
        Offset(x, size.height - (size.height - barHeight) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) =>
      oldDelegate.progress != progress;
}