import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Navigation and Route Guidance view with AppShimmer route recalculation.
class NavigationView extends StatefulWidget {
  const NavigationView({super.key});

  @override
  State<NavigationView> createState() => _NavigationViewState();
}

class _NavigationViewState extends State<NavigationView> {
  bool _isRecalculating = false;

  void _triggerRecalculate() {
    setState(() => _isRecalculating = true);
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _isRecalculating = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Row(
        children: [
          // Left Side: Turn-by-Turn Card and Destination Summary
          Expanded(
            flex: 4,
            child: AppShimmer(
              enabled: _isRecalculating,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Next Maneuver Banner
                  Container(
                    padding: EdgeInsets.all(18.r),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          CockpitTheme.cyanGlow.withValues(alpha: 0.2),
                          CockpitTheme.electricViolet.withValues(alpha: 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: CockpitTheme.cyanGlow, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: CockpitTheme.cyanGlow,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(Icons.turn_right_rounded, color: Colors.black, size: 32.r),
                        ),
                        16.gapX,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'nav_next_turn'.tr,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: App.isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              4.gapY,
                              Text(
                                'nav_destination'.tr,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: App.isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  16.gapY,

                  // Trip Telemetry Card (ETA, Distance, Battery at Arrival)
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      children: [
                        _RouteMetricRow(
                          icon: Icons.timer_outlined,
                          title: 'nav_eta'.tr,
                          value: 'nav_eta_min'.tr,
                          accent: CockpitTheme.cyanGlow,
                        ),
                        const Divider(height: 20),
                        _RouteMetricRow(
                          icon: Icons.alt_route_rounded,
                          title: 'nav_distance_left'.tr,
                          value: 'Speed limit: 120 km/h',
                          accent: CockpitTheme.statusGreen,
                        ),
                        const Divider(height: 20),
                        _RouteMetricRow(
                          icon: Icons.ev_station_rounded,
                          title: 'EV Fast Charger on Route',
                          value: '350 kW CCS2 (4 stalls free)',
                          accent: CockpitTheme.sportOrange,
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Recalculate / Reroute button demonstrating AppShimmer
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      side: const BorderSide(color: CockpitTheme.cyanGlow),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: _triggerRecalculate,
                    icon: const Icon(Icons.refresh_rounded, color: CockpitTheme.cyanGlow),
                    label: Text(
                      _isRecalculating ? 'nav_calculating'.tr : 'Recalculate Route (AppShimmer)',
                      style: TextStyle(fontSize: 14.sp, color: CockpitTheme.cyanGlow),
                    ),
                  ),
                ],
              ),
            ),
          ),

          16.gapX,

          // Right Side: Map Canvas Simulation
          Expanded(
            flex: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18.r),
              child: Container(
                decoration: BoxDecoration(
                  color: App.isDark ? const Color(0xFF0F1522) : const Color(0xFFE2E7F0),
                  border: Border.all(
                    color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                  ),
                ),
                child: Stack(
                  children: [
                    // Simulated Map Graphic Grid & Path
                    CustomPaint(
                      size: Size.infinite,
                      painter: _MapSimulationPainter(isDark: App.isDark),
                    ),
                    // Navigation Search Bar Overlay
                    Positioned(
                      top: 16.h,
                      left: 16.w,
                      right: 16.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: App.isDark ? Colors.black.withValues(alpha: 0.75) : Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search_rounded, color: CockpitTheme.cyanGlow),
                            12.gapX,
                            Expanded(
                              child: Text(
                                'nav_search_placeholder'.tr,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  color: App.isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ),
                            const Icon(Icons.mic_rounded, color: CockpitTheme.cyanGlow),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteMetricRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;

  const _RouteMetricRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: accent, size: 22.r),
        12.gapX,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: App.isDark ? Colors.white : Colors.black87,
                ),
              ),
              2.gapY,
              Text(
                value,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: App.isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapSimulationPainter extends CustomPainter {
  final bool isDark;

  _MapSimulationPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    // Draw Map Grid Lines
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw Curving Neon Route Path
    final routePaint = Paint()
      ..color = CockpitTheme.cyanGlow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final routeGlow = Paint()
      ..color = CockpitTheme.cyanGlow.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final path = Path()
      ..moveTo(size.width * 0.2, size.height * 0.85)
      ..cubicTo(
        size.width * 0.35, size.height * 0.65,
        size.width * 0.6, size.height * 0.7,
        size.width * 0.55, size.height * 0.35,
      )
      ..lineTo(size.width * 0.75, size.height * 0.2);

    canvas.drawPath(path, routeGlow);
    canvas.drawPath(path, routePaint);

    // Current Vehicle Puck Location
    final puckPos = Offset(size.width * 0.2, size.height * 0.85);
    canvas.drawCircle(puckPos, 16, Paint()..color = CockpitTheme.cyanGlow.withValues(alpha: 0.3));
    canvas.drawCircle(puckPos, 8, Paint()..color = CockpitTheme.cyanGlow);
    canvas.drawCircle(puckPos, 4, Paint()..color = Colors.white);

    // Destination Pin
    final destPos = Offset(size.width * 0.75, size.height * 0.2);
    canvas.drawCircle(destPos, 10, Paint()..color = CockpitTheme.sportOrange);
    canvas.drawCircle(destPos, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_MapSimulationPainter oldDelegate) => oldDelegate.isDark != isDark;
}
