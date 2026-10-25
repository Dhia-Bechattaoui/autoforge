import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Perspective 3D Lane Keep Assist (ADAS) visualizer.
class AdasLaneView extends StatelessWidget {
  final double roadOffset;
  final bool isLaneActive;
  final String gear;

  const AdasLaneView({
    super.key,
    required this.roadOffset,
    required this.isLaneActive,
    required this.gear,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: _RoadPerspectivePainter(
                  offset: roadOffset,
                  isActive: isLaneActive,
                  isDark: App.isDark,
                ),
              ),
              // Car Silhouette in perspective center
              Positioned(
                bottom: constraints.maxHeight * 0.16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52.w,
                      height: 84.h,
                      decoration: BoxDecoration(
                        color: CockpitTheme.cyanGlow.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: CockpitTheme.cyanGlow, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: CockpitTheme.cyanGlow.withValues(alpha: 0.35),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.directions_car_filled_rounded,
                          color: Colors.white,
                          size: 36.r,
                        ),
                      ),
                    ),
                    8.gapY,
                    // Gear Selector Indicator
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: ['P', 'R', 'N', 'D', 'S'].map((g) {
                        final isSelected = g == gear;
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? CockpitTheme.cyanGlow
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            g,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                              color: isSelected
                                  ? Colors.black
                                  : (App.isDark ? Colors.white38 : Colors.black38),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoadPerspectivePainter extends CustomPainter {
  final double offset;
  final bool isActive;
  final bool isDark;

  _RoadPerspectivePainter({
    required this.offset,
    required this.isActive,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.15;
    final bottomY = size.height * 0.95;
    final centerX = size.width / 2;

    // Vanishing Point Road Perspective
    final roadColor = isActive
        ? CockpitTheme.statusGreen.withValues(alpha: 0.12)
        : (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03));

    final roadPath = Path()
      ..moveTo(centerX - 40, horizonY)
      ..lineTo(centerX + 40, horizonY)
      ..lineTo(centerX + size.width * 0.42, bottomY)
      ..lineTo(centerX - size.width * 0.42, bottomY)
      ..close();

    canvas.drawPath(roadPath, Paint()..color = roadColor);

    // Left and Right Boundary Guide Rails
    final linePaint = Paint()
      ..color = isActive ? CockpitTheme.statusGreen : Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    // Left boundary
    canvas.drawLine(
      Offset(centerX - 40, horizonY),
      Offset(centerX - size.width * 0.42, bottomY),
      linePaint,
    );

    // Right boundary
    canvas.drawLine(
      Offset(centerX + 40, horizonY),
      Offset(centerX + size.width * 0.42, bottomY),
      linePaint,
    );

    // Center Dashed Lane Markers (Animated with offset)
    final dashPaint = Paint()
      ..color = isActive ? CockpitTheme.cyanGlow : Colors.white38
      ..strokeWidth = 2.5;

    const int count = 6;
    for (int i = 0; i < count; i++) {
      final double progress = ((i * (100 / count) + offset) % 100) / 100.0;
      final double y = horizonY + (bottomY - horizonY) * (progress * progress); // Perspective quadratic curve
      final double dashLength = 12 + progress * 24;

      canvas.drawLine(
        Offset(centerX, y),
        Offset(centerX, y + dashLength),
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RoadPerspectivePainter oldDelegate) {
    return oldDelegate.offset != offset ||
        oldDelegate.isActive != isActive ||
        oldDelegate.isDark != isDark;
  }
}
