import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';
import '../widgets/speedometer_gauge.dart';
import '../widgets/power_meter_gauge.dart';
import '../widgets/adas_lane_view.dart';

/// The Digital Instrument Cluster view (Production Grade).
///
/// Features authentic PRND electronic gear selector, interactive throttle/brake
/// pedals, dual-unit conversion, and 60FPS ADAS 3D road lane visualization.
class ClusterView extends StatelessWidget {
  const ClusterView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        children: [
          // 1. UPPER SECTION: 3-Cluster Layout (Speedometer | ADAS 3D Road | Power Dial)
          Expanded(
            child: Row(
              children: [
                // Left: Speedometer Gauge (Respects metric/imperial units)
                Expanded(
                  flex: 3,
                  child: Watch((_) {
                    return SpeedometerGauge(
                      speed: controller.displayedSpeed,
                      unit: controller.speedUnit,
                    );
                  }),
                ),

                // Center: 3D ADAS Lane Keep View with PRND Transmission
                // Center: 3D ADAS Highway Simulation with Real Car Model
                Expanded(
                  flex: 4,
                  child: Watch((_) {
                    return AdasLaneView(
                      roadOffset: controller.laneRoadOffset.value,
                      isLaneActive: controller.isLaneAssistActive.value,
                      gear: controller.gear.value,
                      speed: controller.speed.value,
                      isBraking: controller.powerKw.value < -2.0,
                      hazardsOn: controller.hazardsOn.value,
                      driveMode: controller.driveMode.value,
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
                      rangeKm: controller.unitSystem.value == 'imperial'
                          ? (controller.estimatedRangeKm.value * 0.621371)
                                .round()
                          : controller.estimatedRangeKm.value,
                    );
                  }),
                ),
              ],
            ),
          ),

          12.gapY,

          // 2. LOWER SECTION: Authentic PRND Shifter, Manual Throttle & Telemetry Controls
          Container(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: App.isDark
                  ? CockpitTheme.darkCard
                  : CockpitTheme.lightCard,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: App.isDark
                    ? CockpitTheme.darkBorder
                    : CockpitTheme.lightBorder,
              ),
            ),
            child: Watch((_) {
              final isSim = controller.isSimulating.value;
              final currentGear = controller.gear.value;
              final currentSpeed = controller.speed.value;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Row A: Electronic PRND Shifter + Manual Accelerator / Brake Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // PRND Transmission Shifter
                      Row(
                        children: ['P', 'R', 'N', 'D'].map((g) {
                          final isSelected = currentGear == g;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () => controller.setGear(g),
                              borderRadius: BorderRadius.circular(10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: 44,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (g == 'P'
                                            ? CockpitTheme.alertRed
                                            : CockpitTheme.cyanGlow)
                                      : Colors.white10,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? (g == 'P'
                                              ? CockpitTheme.alertRed
                                              : CockpitTheme.cyanGlow)
                                        : Colors.white12,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    g,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: isSelected
                                          ? Colors.black
                                          : Colors.white70,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      // Manual Accelerator Slider & Brake Pedal
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              const Text(
                                'Throttle:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderThemeData(
                                    trackHeight: 6,
                                    activeTrackColor: CockpitTheme.cyanGlow,
                                    inactiveTrackColor: Colors.white12,
                                    thumbColor: CockpitTheme.cyanGlow,
                                  ),
                                  child: Slider(
                                    value: currentSpeed.toDouble(),
                                    min: 0.0,
                                    max: 240.0,
                                    onChanged: (val) {
                                      controller.accelerate(val);
                                    },
                                  ),
                                ),
                              ),
                              Text(
                                '${controller.displayedSpeed} ${controller.speedUnit}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Regenerative Brake Pedal
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CockpitTheme.alertRed.withValues(
                            alpha: 0.85,
                          ),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(
                          Icons.do_not_disturb_on_total_silence_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'Brake / Regen',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () => controller.brake(1.0),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Row B: Autonomous Simulation Toggle + Drive Mode + Lighting
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Cruise Simulation Toggle
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSim
                              ? CockpitTheme.sportOrange
                              : Colors.white12,
                          foregroundColor: isSim ? Colors.black : Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 10.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        onPressed: () => controller.toggleDriveSimulation(),
                        icon: Icon(
                          isSim ? Icons.stop_rounded : Icons.auto_mode_rounded,
                          size: 18,
                        ),
                        label: Text(
                          isSim ? 'Stop Autonomous Sim' : 'Auto Cruise Loop',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // Drive Mode Selector
                      Row(
                        children: [
                          _DriveModeChip(
                            label: 'Comfort',
                            isSelected: controller.driveMode.value == 'Comfort',
                            onTap: () => controller.driveMode.value = 'Comfort',
                          ),
                          8.gapX,
                          _DriveModeChip(
                            label: 'Sport',
                            isSelected: controller.driveMode.value == 'Sport',
                            onTap: () => controller.driveMode.value = 'Sport',
                          ),
                          8.gapX,
                          _DriveModeChip(
                            label: 'Eco',
                            isSelected: controller.driveMode.value == 'Eco',
                            onTap: () => controller.driveMode.value = 'Eco',
                          ),
                        ],
                      ),

                      // Lighting Controls
                      Row(
                        children: [
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  controller.exteriorLightMode.value != 'OFF'
                                  ? CockpitTheme.cyanGlow.withValues(alpha: 0.2)
                                  : Colors.transparent,
                            ),
                            icon: Icon(
                              Icons.highlight_rounded,
                              size: 20,
                              color: controller.exteriorLightMode.value != 'OFF'
                                  ? CockpitTheme.cyanGlow
                                  : Colors.white54,
                            ),
                            onPressed: () => controller.cycleExteriorLights(),
                            tooltip: 'Exterior Lights',
                          ),
                          IconButton(
                            style: IconButton.styleFrom(
                              backgroundColor: controller.hazardsOn.value
                                  ? CockpitTheme.alertRed.withValues(alpha: 0.2)
                                  : Colors.transparent,
                            ),
                            icon: Icon(
                              Icons.warning_amber_rounded,
                              size: 20,
                              color: controller.hazardsOn.value
                                  ? CockpitTheme.alertRed
                                  : Colors.white54,
                            ),
                            onPressed: () => controller.toggleHazards(),
                            tooltip: 'Hazard Flashers',
                          ),
                        ],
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
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? CockpitTheme.cyanGlow
              : (App.isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.05)),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isSelected ? CockpitTheme.cyanGlow : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? Colors.black
                : (App.isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}
