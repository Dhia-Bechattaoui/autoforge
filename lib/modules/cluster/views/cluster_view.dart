import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';
import '../widgets/speedometer_gauge.dart';
import '../widgets/power_meter_gauge.dart';
import '../widgets/adas_lane_view.dart';

/// The Digital Instrument Cluster view.
class ClusterView extends StatelessWidget {
  const ClusterView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        children: [
          // Upper Section: 3-Cluster Layout (Speedometer | ADAS Road | Power Dial)
          Expanded(
            child: Row(
              children: [
                // Left: Speedometer Gauge
                Expanded(
                  flex: 3,
                  child: Watch((_) {
                    return SpeedometerGauge(
                      speed: controller.speed.value,
                      unit: 'speed_unit'.tr,
                    );
                  }),
                ),

                // Center: 3D ADAS Lane Keep View
                Expanded(
                  flex: 4,
                  child: Watch((_) {
                    return AdasLaneView(
                      roadOffset: controller.laneRoadOffset.value,
                      isLaneActive: controller.isLaneAssistActive.value,
                      gear: controller.gear.value,
                    );
                  }),
                ),

                // Right: Power & Battery Gauge
                Expanded(
                  flex: 3,
                  child: Watch((_) {
                    return PowerMeterGauge(
                      powerKw: controller.powerKw.value,
                      batteryPercent: controller.batteryLevel.value,
                      rangeKm: controller.estimatedRangeKm.value,
                    );
                  }),
                ),
              ],
            ),
          ),

          12.gapY,

          // Lower Section: Interactive Test & Hardware Controls
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
              ),
            ),
            child: Watch((_) {
              final isSim = controller.isSimulating.value;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Simulation Toggle Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSim
                          ? CockpitTheme.sportOrange
                          : CockpitTheme.cyanGlow,
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: isSim ? 8 : 2,
                    ),
                    onPressed: () => controller.toggleDriveSimulation(),
                    icon: Icon(
                      isSim ? Icons.stop_circle_rounded : Icons.play_arrow_rounded,
                      size: 22.r,
                    ),
                    label: Text(
                      isSim ? 'sim_stop'.tr : 'sim_drive'.tr,
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                    ),
                  ),

                  // Drive Mode Selector
                  Row(
                    children: [
                      _DriveModeChip(
                        label: 'mode_comfort'.tr,
                        isSelected: controller.driveMode.value == 'Comfort',
                        onTap: () => controller.driveMode.value = 'Comfort',
                      ),
                      8.gapX,
                      _DriveModeChip(
                        label: 'mode_sport'.tr,
                        isSelected: controller.driveMode.value == 'Sport',
                        onTap: () => controller.driveMode.value = 'Sport',
                      ),
                      8.gapX,
                      _DriveModeChip(
                        label: 'mode_eco'.tr,
                        isSelected: controller.driveMode.value == 'Eco',
                        onTap: () => controller.driveMode.value = 'Eco',
                      ),
                    ],
                  ),

                  // Headlight & Hazard Quick Toggles
                  Row(
                    children: [
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: controller.exteriorLightMode.value != 'OFF'
                              ? CockpitTheme.cyanGlow.withValues(alpha: 0.2)
                              : Colors.transparent,
                        ),
                        icon: Icon(
                          Icons.highlight_rounded,
                          color: controller.exteriorLightMode.value != 'OFF'
                              ? CockpitTheme.cyanGlow
                              : (App.isDark ? Colors.white54 : Colors.black54),
                        ),
                        onPressed: () => controller.cycleExteriorLights(),
                        tooltip: 'lights'.tr,
                      ),
                      8.gapX,
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: controller.hazardsOn.value
                              ? CockpitTheme.alertRed.withValues(alpha: 0.2)
                              : Colors.transparent,
                        ),
                        icon: Icon(
                          Icons.warning_amber_rounded,
                          color: controller.hazardsOn.value
                              ? CockpitTheme.alertRed
                              : (App.isDark ? Colors.white54 : Colors.black54),
                        ),
                        onPressed: () => controller.toggleHazards(),
                        tooltip: 'hazards'.tr,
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

class _DriveModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DriveModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? CockpitTheme.electricViolet
              : (App.isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05)),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isSelected ? CockpitTheme.electricViolet : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : (App.isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}
