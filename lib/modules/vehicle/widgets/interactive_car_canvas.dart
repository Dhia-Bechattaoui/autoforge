import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Interactive high-detail top-down vehicle visualization.
///
/// Allows the driver to tap doors, frunk, trunk, and charge port to open/close them,
/// visualize headlight beams, and view live tire pressure (TPMS) metrics.
class InteractiveCarCanvas extends StatelessWidget {
  final TelemetryController controller;

  const InteractiveCarCanvas({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Watch((_) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // 1. Headlight Light Beam Glow (when headlights are ON/AUTO)
              if (controller.exteriorLightMode.value != 'OFF')
                Positioned(
                  top: h * 0.05,
                  child: CustomPaint(
                    size: Size(w * 0.8, h * 0.35),
                    painter: _HeadlightBeamPainter(
                      isHighBeam: controller.highBeamsOn.value,
                    ),
                  ),
                ),

              // 2. Main Car Body Chassis Graphic
              CustomPaint(
                size: Size(w, h),
                painter: _CarChassisPainter(
                  isLocked: controller.isVehicleLocked.value,
                  doorFL: controller.doorFL.value,
                  doorFR: controller.doorFR.value,
                  doorRL: controller.doorRL.value,
                  doorRR: controller.doorRR.value,
                  frunkOpen: controller.frunkOpen.value,
                  trunkOpen: controller.trunkOpen.value,
                  chargePortOpen: controller.chargePortOpen.value,
                  headlightsOn: controller.exteriorLightMode.value != 'OFF',
                  ambientColor: _resolveAmbientColor(controller.ambientColorIndex.value),
                ),
              ),

              // 3. Interactive Touch Hotspots for Doors, Frunk, Trunk & Charge Port

              // Frunk (Front Hood) Button
              Positioned(
                top: h * 0.22,
                child: _CarHotspotButton(
                  label: controller.frunkOpen.value ? 'CLOSE FRUNK' : 'FRUNK',
                  isOpen: controller.frunkOpen.value,
                  icon: Icons.luggage_rounded,
                  onTap: () => controller.toggleDoor('FRUNK'),
                ),
              ),

              // Trunk (Rear Liftgate) Button
              Positioned(
                bottom: h * 0.15,
                child: _CarHotspotButton(
                  label: controller.trunkOpen.value ? 'CLOSE TRUNK' : 'TRUNK',
                  isOpen: controller.trunkOpen.value,
                  icon: Icons.inventory_2_rounded,
                  onTap: () => controller.toggleDoor('TRUNK'),
                ),
              ),

              // Front-Left Door Hotspot
              Positioned(
                top: h * 0.38,
                left: w * 0.06,
                child: _CarDoorHotspot(
                  label: 'FL',
                  isOpen: controller.doorFL.value,
                  onTap: () => controller.toggleDoor('FL'),
                ),
              ),

              // Front-Right Door Hotspot
              Positioned(
                top: h * 0.38,
                right: w * 0.06,
                child: _CarDoorHotspot(
                  label: 'FR',
                  isOpen: controller.doorFR.value,
                  onTap: () => controller.toggleDoor('FR'),
                ),
              ),

              // Rear-Left Door Hotspot
              Positioned(
                bottom: h * 0.32,
                left: w * 0.06,
                child: _CarDoorHotspot(
                  label: 'RL',
                  isOpen: controller.doorRL.value,
                  onTap: () => controller.toggleDoor('RL'),
                ),
              ),

              // Rear-Right Door Hotspot
              Positioned(
                bottom: h * 0.32,
                right: w * 0.06,
                child: _CarDoorHotspot(
                  label: 'RR',
                  isOpen: controller.doorRR.value,
                  onTap: () => controller.toggleDoor('RR'),
                ),
              ),

              // Charge Port Hotspot
              Positioned(
                bottom: h * 0.22,
                left: w * 0.04,
                child: InkWell(
                  onTap: () => controller.toggleDoor('CHARGE'),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: controller.chargePortOpen.value
                          ? CockpitTheme.statusGreen.withValues(alpha: 0.25)
                          : Colors.black45,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: controller.chargePortOpen.value
                            ? CockpitTheme.statusGreen
                            : Colors.white24,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.electrical_services_rounded,
                          size: 14,
                          color: controller.chargePortOpen.value
                              ? CockpitTheme.statusGreen
                              : Colors.white70,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          controller.chargePortOpen.value ? 'CHARGING' : 'PORT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: controller.chargePortOpen.value
                                ? CockpitTheme.statusGreen
                                : Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 4. TPMS Pressure Readouts on Wheels
              // Front Left Wheel
              Positioned(
                top: h * 0.28,
                left: w * 0.18,
                child: _TirePsiBadge(psi: controller.tpmsFL.value),
              ),
              // Front Right Wheel
              Positioned(
                top: h * 0.28,
                right: w * 0.18,
                child: _TirePsiBadge(psi: controller.tpmsFR.value),
              ),
              // Rear Left Wheel
              Positioned(
                bottom: h * 0.22,
                left: w * 0.18,
                child: _TirePsiBadge(psi: controller.tpmsRL.value),
              ),
              // Rear Right Wheel
              Positioned(
                bottom: h * 0.22,
                right: w * 0.18,
                child: _TirePsiBadge(psi: controller.tpmsRR.value),
              ),

              // Lock / Sentry Status Badge
              Positioned(
                top: 12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => controller.toggleLock(),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: controller.isVehicleLocked.value
                              ? CockpitTheme.alertRed.withValues(alpha: 0.2)
                              : CockpitTheme.statusGreen.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: controller.isVehicleLocked.value
                                ? CockpitTheme.alertRed
                                : CockpitTheme.statusGreen,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              controller.isVehicleLocked.value
                                  ? Icons.lock_rounded
                                  : Icons.lock_open_rounded,
                              size: 14,
                              color: controller.isVehicleLocked.value
                                  ? CockpitTheme.alertRed
                                  : CockpitTheme.statusGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              controller.isVehicleLocked.value ? 'LOCKED' : 'UNLOCKED',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: controller.isVehicleLocked.value
                                    ? CockpitTheme.alertRed
                                    : CockpitTheme.statusGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => controller.toggleSentryMode(),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: controller.sentryModeActive.value
                              ? CockpitTheme.alertRed.withValues(alpha: 0.25)
                              : Colors.white10,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: controller.sentryModeActive.value
                                ? CockpitTheme.alertRed
                                : Colors.white24,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.remove_red_eye_rounded,
                              size: 14,
                              color: controller.sentryModeActive.value
                                  ? CockpitTheme.alertRed
                                  : Colors.white54,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'SENTRY',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: controller.sentryModeActive.value
                                    ? CockpitTheme.alertRed
                                    : Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        });
      },
    );
  }

  Color _resolveAmbientColor(int index) {
    switch (index) {
      case 1:
        return CockpitTheme.electricViolet;
      case 2:
        return CockpitTheme.sportOrange;
      case 3:
        return CockpitTheme.alertRed;
      case 4:
        return CockpitTheme.statusGreen;
      default:
        return CockpitTheme.cyanGlow;
    }
  }
}

class _CarHotspotButton extends StatelessWidget {
  final String label;
  final bool isOpen;
  final IconData icon;
  final VoidCallback onTap;

  const _CarHotspotButton({
    required this.label,
    required this.isOpen,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isOpen ? CockpitTheme.alertRed.withValues(alpha: 0.3) : Colors.black54,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isOpen ? CockpitTheme.alertRed : Colors.white24,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: isOpen ? CockpitTheme.alertRed : Colors.white70),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: isOpen ? CockpitTheme.alertRed : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarDoorHotspot extends StatelessWidget {
  final String label;
  final bool isOpen;
  final VoidCallback onTap;

  const _CarDoorHotspot({
    required this.label,
    required this.isOpen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isOpen ? CockpitTheme.alertRed.withValues(alpha: 0.35) : Colors.black45,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isOpen ? CockpitTheme.alertRed : Colors.white24,
          ),
        ),
        child: Text(
          isOpen ? '$label OPEN' : label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isOpen ? CockpitTheme.alertRed : Colors.white70,
          ),
        ),
      ),
    );
  }
}

class _TirePsiBadge extends StatelessWidget {
  final int psi;

  const _TirePsiBadge({required this.psi});

  @override
  Widget build(BuildContext context) {
    final isLow = psi < 28;
    final color = isLow ? CockpitTheme.alertRed : CockpitTheme.statusGreen;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        '$psi PSI',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _HeadlightBeamPainter extends CustomPainter {
  final bool isHighBeam;

  _HeadlightBeamPainter({required this.isHighBeam});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    // Left and Right Headlight Glowing Cones
    final beamPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: isHighBeam ? 0.45 : 0.25),
          CockpitTheme.cyanGlow.withValues(alpha: isHighBeam ? 0.3 : 0.15),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(centerX - 35, size.height * 0.95)
      ..lineTo(centerX - size.width * 0.45, 0)
      ..lineTo(centerX + size.width * 0.45, 0)
      ..lineTo(centerX + 35, size.height * 0.95)
      ..close();

    canvas.drawPath(path, beamPaint);
  }

  @override
  bool shouldRepaint(_HeadlightBeamPainter oldDelegate) =>
      oldDelegate.isHighBeam != isHighBeam;
}

class _CarChassisPainter extends CustomPainter {
  final bool isLocked;
  final bool doorFL;
  final bool doorFR;
  final bool doorRL;
  final bool doorRR;
  final bool frunkOpen;
  final bool trunkOpen;
  final bool chargePortOpen;
  final bool headlightsOn;
  final Color ambientColor;

  _CarChassisPainter({
    required this.isLocked,
    required this.doorFL,
    required this.doorFR,
    required this.doorRL,
    required this.doorRR,
    required this.frunkOpen,
    required this.trunkOpen,
    required this.chargePortOpen,
    required this.headlightsOn,
    required this.ambientColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final carWidth = size.width * 0.42;
    final carHeight = size.height * 0.76;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX, centerY), width: carWidth, height: carHeight),
      const Radius.circular(48),
    );

    // 1. Car Shadow
    canvas.drawRRect(
      bodyRect.shift(const Offset(0, 10)),
      Paint()
        ..color = Colors.black87
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );

    // 2. Car Main Body Outer Shell
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF222B3D), Color(0xFF131924), Color(0xFF0F131C)],
      ).createShader(bodyRect.outerRect);

    canvas.drawRRect(bodyRect, bodyPaint);

    // Outline Border with Ambient Light Tint
    final borderPaint = Paint()
      ..color = ambientColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRRect(bodyRect, borderPaint);

    // 3. Cabin Panoramic Glass Roof
    final glassRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX, centerY), width: carWidth * 0.72, height: carHeight * 0.52),
      const Radius.circular(24),
    );

    final glassPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          ambientColor.withValues(alpha: 0.2),
          const Color(0xFF0A0D14),
          ambientColor.withValues(alpha: 0.15),
        ],
      ).createShader(glassRect.outerRect);

    canvas.drawRRect(glassRect, glassPaint);
    canvas.drawRRect(glassRect, Paint()..color = Colors.white12..style = PaintingStyle.stroke..strokeWidth = 1.2);

    // 4. Wheels (Front Left, Front Right, Rear Left, Rear Right)
    final wheelPaint = Paint()..color = const Color(0xFF0A0A0A);
    final wheelBorder = Paint()..color = Colors.white24..style = PaintingStyle.stroke..strokeWidth = 1.5;

    final wheelW = carWidth * 0.16;
    final wheelH = carHeight * 0.16;

    // FL Wheel
    final flWheel = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX - carWidth / 2 - 2, centerY - carHeight * 0.28), width: wheelW, height: wheelH),
      const Radius.circular(6),
    );
    canvas.drawRRect(flWheel, wheelPaint);
    canvas.drawRRect(flWheel, wheelBorder);

    // FR Wheel
    final frWheel = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX + carWidth / 2 + 2, centerY - carHeight * 0.28), width: wheelW, height: wheelH),
      const Radius.circular(6),
    );
    canvas.drawRRect(frWheel, wheelPaint);
    canvas.drawRRect(frWheel, wheelBorder);

    // RL Wheel
    final rlWheel = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX - carWidth / 2 - 2, centerY + carHeight * 0.28), width: wheelW, height: wheelH),
      const Radius.circular(6),
    );
    canvas.drawRRect(rlWheel, wheelPaint);
    canvas.drawRRect(rlWheel, wheelBorder);

    // RR Wheel
    final rrWheel = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(centerX + carWidth / 2 + 2, centerY + carHeight * 0.28), width: wheelW, height: wheelH),
      const Radius.circular(6),
    );
    canvas.drawRRect(rrWheel, wheelPaint);
    canvas.drawRRect(rrWheel, wheelBorder);

    // 5. Headlight Bars (Front)
    final lightColor = headlightsOn ? Colors.white : Colors.white24;
    final lightPaint = Paint()
      ..color = lightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(centerX - carWidth * 0.36, centerY - carHeight * 0.46),
      Offset(centerX + carWidth * 0.36, centerY - carHeight * 0.46),
      lightPaint,
    );

    if (headlightsOn) {
      canvas.drawCircle(Offset(centerX - carWidth * 0.32, centerY - carHeight * 0.46), 4, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(centerX + carWidth * 0.32, centerY - carHeight * 0.46), 4, Paint()..color = Colors.white);
    }

    // 6. Rear Tail Light Lightbar
    final tailPaint = Paint()
      ..color = const Color(0xFFFF1744)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(centerX - carWidth * 0.36, centerY + carHeight * 0.46),
      Offset(centerX + carWidth * 0.36, centerY + carHeight * 0.46),
      tailPaint,
    );
  }

  @override
  bool shouldRepaint(_CarChassisPainter oldDelegate) => true;
}
