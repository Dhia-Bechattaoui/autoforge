import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Vehicle Diagnostics, TPMS monitoring, and AppStorage profile management.
class DiagnosticsView extends StatelessWidget {
  const DiagnosticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        children: [
          // Left: TPMS Car Visualization with 4 Tire Pressure Badges
          Expanded(
            flex: 5,
            child: Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                ),
              ),
              child: Watch((_) {
                return Column(
                  children: [
                    Text(
                      'tpms_title'.tr,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: App.isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    16.gapY,
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Car Chassis Silhouette Graphic
                          Container(
                            width: 140.w,
                            height: 240.h,
                            decoration: BoxDecoration(
                              color: App.isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(32.r),
                              border: Border.all(
                                color: CockpitTheme.cyanGlow.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.directions_car_rounded,
                                size: 64.r,
                                color: CockpitTheme.cyanGlow.withValues(alpha: 0.4),
                              ),
                            ),
                          ),

                          // Front Left Tire
                          Positioned(
                            top: 20.h,
                            left: 10.w,
                            child: _TpmsTireBadge(
                              label: 'tpms_front_left'.tr,
                              psi: controller.tpmsFL.value,
                            ),
                          ),

                          // Front Right Tire
                          Positioned(
                            top: 20.h,
                            right: 10.w,
                            child: _TpmsTireBadge(
                              label: 'tpms_front_right'.tr,
                              psi: controller.tpmsFR.value,
                            ),
                          ),

                          // Rear Left Tire
                          Positioned(
                            bottom: 20.h,
                            left: 10.w,
                            child: _TpmsTireBadge(
                              label: 'tpms_rear_left'.tr,
                              psi: controller.tpmsRL.value,
                            ),
                          ),

                          // Rear Right Tire
                          Positioned(
                            bottom: 20.h,
                            right: 10.w,
                            child: _TpmsTireBadge(
                              label: 'tpms_rear_right'.tr,
                              psi: controller.tpmsRR.value,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),

          24.gapX,

          // Right: Powertrain Health, Odometer & AppStorage Actions
          Expanded(
            flex: 5,
            child: Watch((_) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Health Metric Cards
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(20.r),
                      decoration: BoxDecoration(
                        color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _HealthRow(
                            label: 'battery_health'.tr,
                            value: '98% SOH (382V nominal)',
                            icon: Icons.electric_bolt_rounded,
                            accent: CockpitTheme.statusGreen,
                          ),
                          _HealthRow(
                            label: 'motor_temp'.tr,
                            value: '64°C (Normal)',
                            icon: Icons.thermostat_rounded,
                            accent: CockpitTheme.cyanGlow,
                          ),
                          _HealthRow(
                            label: 'inverter_temp'.tr,
                            value: '52°C (Optimal)',
                            icon: Icons.memory_rounded,
                            accent: CockpitTheme.electricViolet,
                          ),
                          _HealthRow(
                            label: 'lifetime_odometer'.tr,
                            value: '${controller.lifetimeOdometer.value.toStringAsFixed(1)} km',
                            icon: Icons.speed_rounded,
                            accent: CockpitTheme.sportOrange,
                          ),
                        ],
                      ),
                    ),
                  ),

                  16.gapY,

                  // AppStorage & Context-Free Overlay Action Buttons
                  Row(
                    children: [
                      // Save Profile to AppStorage
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CockpitTheme.cyanGlow,
                            foregroundColor: Colors.black,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          ),
                          onPressed: () => controller.saveProfileToDisk(),
                          icon: const Icon(Icons.save_rounded),
                          label: Text(
                            'save_profile'.tr,
                            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),

                      16.gapX,

                      // Trigger Context-free Alert Modal
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: CockpitTheme.alertRed, width: 1.5),
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          ),
                          onPressed: () => controller.triggerTpmsWarning(),
                          icon: const Icon(Icons.warning_amber_rounded, color: CockpitTheme.alertRed),
                          label: Text(
                            'test_tpms_alert'.tr,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              color: CockpitTheme.alertRed,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TpmsTireBadge extends StatelessWidget {
  final String label;
  final int psi;

  const _TpmsTireBadge({required this.label, required this.psi});

  @override
  Widget build(BuildContext context) {
    final isLow = psi < 28;
    final color = isLow ? CockpitTheme.alertRed : CockpitTheme.statusGreen;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: App.isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          4.gapY,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$psi',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              4.gapX,
              Text(
                'PSI',
                style: TextStyle(fontSize: 11.sp, color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _HealthRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, color: accent, size: 22.r),
        ),
        16.gapX,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: App.isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              2.gapY,
              Text(
                value,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: App.isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
