import 'dart:math';
import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Power Output and Regenerative Braking dial with live battery SoC readout.
class PowerMeterGauge extends StatelessWidget {
  final double powerKw;
  final int batteryPercent;
  final int rangeKm;

  const PowerMeterGauge({
    super.key,
    required this.powerKw,
    required this.batteryPercent,
    required this.rangeKm,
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
                painter: _PowerMeterPainter(
                  powerKw: powerKw,
                  batteryPercent: batteryPercent,
                  isDark: App.isDark,
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.battery_charging_full_rounded,
                        color: batteryPercent > 20
                            ? CockpitTheme.statusGreen
                            : CockpitTheme.alertRed,
                        size: (diameter * 0.12).r,
                      ),
                      6.gapX,
                      Text(
                        '$batteryPercent%',
                        style: TextStyle(
                          fontSize: (diameter * 0.16).sp,
                          fontWeight: FontWeight.bold,
                          color: App.isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  4.gapY,
                  Text(
                    '${powerKw >= 0 ? "+" : ""}${powerKw.toStringAsFixed(1)} kW',
                    style: TextStyle(
                      fontSize: (diameter * 0.08).sp,
                      fontWeight: FontWeight.w600,
                      color: powerKw < 0
                          ? CockpitTheme.statusGreen
                          : CockpitTheme.sportOrange,
                    ),
                  ),
                  4.gapY,
                  Text(
                    '$rangeKm ${'range_km'.tr}',
                    style: TextStyle(
                      fontSize: (diameter * 0.065).sp,
                      color: App.isDark ? Colors.white54 : Colors.black54,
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

class _PowerMeterPainter extends CustomPainter {
  final double powerKw;
  final int batteryPercent;
  final bool isDark;

  _PowerMeterPainter({
    required this.powerKw,
    required this.batteryPercent,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;

    const startAngle = 135 * (pi / 180);
    const sweepAngle = 270 * (pi / 180);

    // Background Track
    final trackPaint = Paint()
      ..color = isDark ? const Color(0xFF1B2232) : const Color(0xFFD8DEE9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Battery Ring (Outer slim ring)
    final batteryAngle = sweepAngle * (batteryPercent / 100.0).clamp(0.0, 1.0);
    final batteryPaint = Paint()
      ..color = batteryPercent > 20 ? CockpitTheme.statusGreen : CockpitTheme.alertRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 8),
      startAngle,
      batteryAngle,
      false,
      batteryPaint,
    );

    // Center Neutral Angle (25% corresponds to 0 kW, left is regen, right is power)
    final zeroPoint = startAngle + (sweepAngle * 0.25);

    if (powerKw < 0) {
      // Regenerative Braking (Green sweep to the left)
      final regenPercent = (powerKw.abs() / 50.0).clamp(0.0, 1.0);
      final regenSweep = (sweepAngle * 0.25) * regenPercent;

      final regenPaint = Paint()
        ..color = CockpitTheme.statusGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        zeroPoint - regenSweep,
        regenSweep,
        false,
        regenPaint,
      );
    } else {
      // Power Output (Orange/Violet sweep to the right)
      final powerPercent = (powerKw / 180.0).clamp(0.0, 1.0);
      final powerSweep = (sweepAngle * 0.75) * powerPercent;

      if (powerSweep > 0) {
        final powerPaint = Paint()
          ..shader = LinearGradient(
            colors: const [CockpitTheme.electricViolet, CockpitTheme.sportOrange],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round;

        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          zeroPoint,
          powerSweep,
          false,
          powerPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PowerMeterPainter oldDelegate) {
    return oldDelegate.powerKw != powerKw ||
        oldDelegate.batteryPercent != batteryPercent ||
        oldDelegate.isDark != isDark;
  }
}
