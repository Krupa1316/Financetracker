import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/app_theme.dart';

class TopologicalBackground extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const TopologicalBackground({
    Key? key,
    required this.child,
    required this.isDark,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      AppTheme.darkPrimaryColor,
                      AppTheme.darkSurfaceColor.withOpacity(0.8),
                      AppTheme.darkPrimaryColor,
                    ]
                  : [
                      AppTheme.lightPrimaryColor,
                      AppTheme.lightSurfaceColor,
                      const Color(0xFFF8F8F8),
                    ],
            ),
          ),
        ),
        // Topological pattern overlay
        CustomPaint(
          painter: TopologicalPatternPainter(isDark: isDark),
          size: Size.infinite,
        ),
        // Content
        child,
      ],
    );
  }
}

class TopologicalPatternPainter extends CustomPainter {
  final bool isDark;

  TopologicalPatternPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = isDark
          ? AppTheme.darkBorderColor.withOpacity(0.6)
          : AppTheme.lightBorderColor.withOpacity(0.8);

    final accentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = AppTheme.accentColor.withOpacity(isDark ? 0.3 : 0.25);

    // Draw topological lines
    _drawTopologicalLines(canvas, size, paint, accentPaint);
    
    // Draw nodes/dots
    _drawNodes(canvas, size, paint, accentPaint);
  }

  void _drawTopologicalLines(Canvas canvas, Size size, Paint paint, Paint accentPaint) {
    final random = math.Random(42); // Fixed seed for consistent pattern
    
    // Create flowing curves across the screen
    for (int i = 0; i < 8; i++) {
      final path = Path();
      final startX = (size.width / 8) * i;
      final startY = size.height * (0.2 + random.nextDouble() * 0.6);
      
      path.moveTo(startX, startY);
      
      // Create smooth curves
      for (int j = 1; j <= 4; j++) {
        final x = startX + (size.width / 4) * j;
        final y = startY + math.sin(j * math.pi / 2) * 100 * (random.nextDouble() - 0.5);
        final controlX = x - size.width / 8;
        final controlY = y + 50 * (random.nextDouble() - 0.5);
        
        if (j == 1) {
          path.quadraticBezierTo(controlX, controlY, x, y);
        } else {
          path.cubicTo(
            controlX - 50, controlY,
            controlX + 50, controlY,
            x, y,
          );
        }
      }
      
      canvas.drawPath(path, i % 3 == 0 ? accentPaint : paint);
    }

    // Draw connecting lines
    for (int i = 0; i < 12; i++) {
      final startX = random.nextDouble() * size.width;
      final startY = random.nextDouble() * size.height;
      final endX = startX + (random.nextDouble() - 0.5) * 200;
      final endY = startY + (random.nextDouble() - 0.5) * 200;
      
      if (endX >= 0 && endX <= size.width && endY >= 0 && endY <= size.height) {
        canvas.drawLine(
          Offset(startX, startY),
          Offset(endX, endY),
          paint,
        );
      }
    }
  }

  void _drawNodes(Canvas canvas, Size size, Paint paint, Paint accentPaint) {
    final random = math.Random(123); // Different seed for nodes
    final nodePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = isDark
          ? AppTheme.darkBorderColor.withOpacity(0.7)
          : AppTheme.lightBorderColor.withOpacity(0.9);

    final accentNodePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppTheme.accentColor.withOpacity(isDark ? 0.4 : 0.35);

    // Draw small nodes
    for (int i = 0; i < 25; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 1.5 + random.nextDouble() * 2;
      
      canvas.drawCircle(
        Offset(x, y),
        radius,
        i % 5 == 0 ? accentNodePaint : nodePaint,
      );
    }

    // Draw larger accent nodes
    for (int i = 0; i < 8; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      
      // Outer ring
      canvas.drawCircle(
        Offset(x, y),
        6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppTheme.accentColor.withOpacity(isDark ? 0.15 : 0.1),
      );
      
      // Inner dot
      canvas.drawCircle(
        Offset(x, y),
        2,
        accentNodePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Animated version for special screens
class AnimatedTopologicalBackground extends StatefulWidget {
  final Widget child;
  final bool isDark;

  const AnimatedTopologicalBackground({
    Key? key,
    required this.child,
    required this.isDark,
  }) : super(key: key);

  @override
  State<AnimatedTopologicalBackground> createState() => _AnimatedTopologicalBackgroundState();
}

class _AnimatedTopologicalBackgroundState extends State<AnimatedTopologicalBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.isDark
                  ? [
                      AppTheme.darkPrimaryColor,
                      AppTheme.darkSurfaceColor,
                      AppTheme.darkPrimaryColor,
                    ]
                  : [
                      AppTheme.lightPrimaryColor,
                      AppTheme.lightSurfaceColor,
                      const Color(0xFFF5F5F5),
                    ],
            ),
          ),
        ),
        // Animated topological pattern
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: AnimatedTopologicalPatternPainter(
                isDark: widget.isDark,
                animation: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Content
        widget.child,
      ],
    );
  }
}

class AnimatedTopologicalPatternPainter extends CustomPainter {
  final bool isDark;
  final double animation;

  AnimatedTopologicalPatternPainter({
    required this.isDark,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = isDark
          ? AppTheme.darkBorderColor.withOpacity(0.2)
          : AppTheme.lightBorderColor.withOpacity(0.3);

    final accentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AppTheme.accentColor.withOpacity(isDark ? 0.15 : 0.1);

    // Draw flowing animated lines
    for (int i = 0; i < 6; i++) {
      final path = Path();
      final offset = animation * 2 * math.pi + i * math.pi / 3;
      final startX = size.width * 0.1 + math.sin(offset) * 50;
      final startY = size.height * (0.2 + i * 0.15);
      
      path.moveTo(startX, startY);
      
      for (int j = 1; j <= 5; j++) {
        final x = (size.width / 5) * j + math.sin(offset + j) * 30;
        final y = startY + math.sin(offset + j * 0.5) * 80;
        
        if (j == 1) {
          path.lineTo(x, y);
        } else {
          final controlX = x - 40 + math.cos(offset + j) * 20;
          final controlY = y + math.sin(offset + j) * 20;
          path.quadraticBezierTo(controlX, controlY, x, y);
        }
      }
      
      canvas.drawPath(path, i % 2 == 0 ? accentPaint : paint);
    }

    // Draw pulsing nodes
    final nodePaint = Paint()
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 12; i++) {
      final angle = (animation * 2 * math.pi) + (i * math.pi / 6);
      final x = size.width * 0.5 + math.cos(angle) * (size.width * 0.3);
      final y = size.height * 0.5 + math.sin(angle) * (size.height * 0.3);
      final radius = 2 + math.sin(animation * 4 * math.pi + i) * 1;
      
      nodePaint.color = AppTheme.accentColor.withOpacity(
        (isDark ? 0.3 : 0.2) * (0.5 + 0.5 * math.sin(animation * 3 * math.pi + i))
      );
      
      canvas.drawCircle(Offset(x, y), radius, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}