import 'package:flutter/material.dart';

class AuraProgressBarPainter extends CustomPainter {
  final double progress;
  final Color baseColor;
  final Color progressColor;
  final double height;
  final double radius;

  AuraProgressBarPainter({
    required this.progress,
    this.baseColor = Colors.white12,
    this.progressColor = Colors.purpleAccent,
    this.height = 8.0,
    this.radius = 4.0, 
  });

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.fill;

    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, height),
      Radius.circular(radius),
    );
    canvas.drawRRect(baseRect, basePaint);
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.fill;

    final progressWidth = size.width * progress.clamp(0.0, 1.0);

    final progressRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, progressWidth, height),
      Radius.circular(radius),
    );
    canvas.drawRRect(progressRect, progressPaint);

    final glowPaint = Paint()
      ..color = progressColor.withOpacity(0.5)
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, 8.0);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, progressWidth, height),
        Radius.circular(radius),
      ),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant AuraProgressBarPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class AuraProgressBar extends StatelessWidget {
  final double progress; 
  const AuraProgressBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8.0,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4.0),
        color: Colors.transparent, 
      ),
      child: CustomPaint(
        painter: AuraProgressBarPainter(
          progress: progress,
        ),
      ),
    );
  }
}