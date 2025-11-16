import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Reusable Rotating Circles Loader Widget
/// 
/// Beautiful animated loader with 4 rotating circles
/// Can be customized with different colors and sizes
class RotatingLoader extends StatefulWidget {
  final Color color;
  final double size;
  
  const RotatingLoader({
    super.key,
    this.color = Colors.white,
    this.size = 120.0,
  });

  @override
  State<RotatingLoader> createState() => _RotatingLoaderState();
}

class _RotatingLoaderState extends State<RotatingLoader>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    // Rotation animation for the 4 circles
    _rotationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    // Pulse animation for breathing effect
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _rotationController,
      builder: (context, child) {
        return AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = 1.0 + (_pulseController.value * 0.1);
            return Transform.scale(
              scale: scale,
              child: CustomPaint(
                size: Size(widget.size, widget.size),
                painter: RotatingCirclesPainter(
                  rotationValue: _rotationController.value,
                  color: widget.color,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Custom painter for 4 rotating circles in a circular pattern
class RotatingCirclesPainter extends CustomPainter {
  final double rotationValue;
  final Color color;

  RotatingCirclesPainter({
    required this.rotationValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 4.5; // Distance from center to each circle
    final circleRadius = size.width / 12; // Size of each individual circle

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Draw 4 circles rotating around the center
    for (int i = 0; i < 4; i++) {
      final angle = (rotationValue * 2 * math.pi) + (i * math.pi / 2);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);

      // Add subtle scale variation for each circle
      final scale = 1.0 + (math.sin(rotationValue * 2 * math.pi + i) * 0.15);
      canvas.drawCircle(
        Offset(x, y),
        circleRadius * scale,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RotatingCirclesPainter oldDelegate) {
    return oldDelegate.rotationValue != rotationValue;
  }
}
