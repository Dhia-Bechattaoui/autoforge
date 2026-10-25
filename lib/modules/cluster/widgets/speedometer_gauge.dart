import 'dart:math';
import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Radial Speedometer Dial built with CustomPainter for 60+ FPS zero-jank rendering.
class SpeedometerGauge extends StatelessWidget {
  final int speed;
  final int maxSpeed;
  final String unit;

  const SpeedometerGauge({
    super.key,
    required this.speed,
    this.maxSpeed = 220,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = min(constraints.maxWidth, constraints.maxHeight);
        return SizedBox(
          width: diameter,
          height: diameter,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(diameter, diameter),
                painter: _SpeedometerPainter(
                  speed: speed,
                  maxSpeed: maxSpeed,
                  isDark: App.isDark,
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$speed',
                    style: TextStyle(
                      fontSize: (diameter * 0.28).sp,
                      fontWeight: FontWeight.w900,
                      color: App.isDark ? Colors.white : Colors.black87,
                      letterSpacing: -2,
                      height: 1.0,
                    ),
                  ),
                  4.gapY,
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: (diameter * 0.075).sp,
                      fontWeight: FontWeight.w600,
                      color: CockpitTheme.cyanGlow,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SpeedometerPainter extends CustomPainter {
  final int speed;
  final int maxSpeed;
  final bool isDark;

  _SpeedometerPainter({
    required this.speed,
    required this.maxSpeed,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;

    // Sweep arc angles (from 135 deg to 405 deg = 270 deg total)
    const startAngle = 135 * (pi / 180);
    const sweepAngle = 270 * (pi / 180);

    // 1. Background Arc Track
    final trackPaint = Paint()
      ..color = isDark ? const Color(0xFF1B2232) : const Color(0xFFD8DEE9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // 2. Active Speed Gradient Arc
    final progress = (speed / maxSpeed).clamp(0.0, 1.0);
    final activeAngle = sweepAngle * progress;

    if (activeAngle > 0) {
      final gradient = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: const [
          CockpitTheme.cyanGlow,
          CockpitTheme.electricViolet,
          CockpitTheme.sportOrange,
        ],
        stops: const [0.0, 0.7, 1.0],
      );

      final activePaint = Paint()
        ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeAngle,
        false,
        activePaint,
      );
    }

    // 3. Ticks and Labels
    final tickPaint = Paint()
      ..color = isDark ? Colors.white30 : Colors.black26
      ..strokeWidth = 2;

    const totalTicks = 22; // Every 10 km/h
    for (int i = 0; i <= totalTicks; i++) {
      final tickAngle = startAngle + (i / totalTicks) * sweepAngle;
      final isMajor = i % 2 == 0;
      final innerRadius = isMajor ? radius - 18 : radius - 10;
      final outerRadius = radius - 4;

      final p1 = Offset(
        center.dx + innerRadius * cos(tickAngle),
        center.dy + innerRadius * sin(tickAngle),
      );
      final p2 = Offset(
        center.dx + outerRadius * cos(tickAngle),
        center.dy + outerRadius * sin(tickAngle),
      );

      tickPaint.strokeWidth = isMajor ? 2.5 : 1.2;
      tickPaint.color = isMajor
          ? (isDark ? Colors.white70 : Colors.black54)
          : (isDark ? Colors.white24 : Colors.black26);

      canvas.drawOptionallyGlowingLine(p1, p2, tickPaint);
    }

    // 4. Glowing Needle Point
    final needleAngle = startAngle + activeAngle;
    final needlePoint = Offset(
      center.dx + radius * cos(needleAngle),
      center.dy + radius * sin(needleAngle),
    );

    final glowPaint = Paint()
      ..color = CockpitTheme.cyanGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawCircle(needlePoint, 8, glowPaint);
    canvas.drawCircle(needlePoint, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_SpeedometerPainter oldDelegate) {
    return oldDelegate.speed != speed ||
        oldDelegate.maxSpeed != maxSpeed ||
        oldDelegate.isDark != isDark;
  }
}

extension on Canvas {
  void drawOptionallyGlowingLine(Offset p1, Offset p2, Paint paint) {
    drawLine(p1, p2, paint);
  }
}
