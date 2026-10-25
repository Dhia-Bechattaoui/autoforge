import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Dual-Zone Climate HVAC view designed for fast, safe in-car touch interaction.
class ClimateView extends StatelessWidget {
  const ClimateView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Column(
        children: [
          // Upper Row: Dual-Zone Temperature Control Pods
          Expanded(
            flex: 5,
            child: Row(
              children: [
                // Driver Zone Pod
                Expanded(
                  child: Watch((_) {
                    return _TemperaturePod(
                      title: 'driver_temp'.tr,
                      temp: controller.driverTemp.value,
                      seatLevel: controller.seatWarmerLeft.value,
                      onIncrease: () => controller.adjustDriverTemp(0.5),
                      onDecrease: () => controller.adjustDriverTemp(-0.5),
                      onSeatTap: () => controller.cycleSeatWarmer(true),
                    );
                  }),
                ),

                24.gapX,

                // Center: Airflow Direction & Quick Toggles
                Expanded(
                  child: Watch((_) {
                    return _CenterClimateControls(controller: controller);
                  }),
                ),

                24.gapX,

                // Passenger Zone Pod
                Expanded(
                  child: Watch((_) {
                    return _TemperaturePod(
                      title: 'passenger_temp'.tr,
                      temp: controller.passengerTemp.value,
                      seatLevel: controller.seatWarmerRight.value,
                      onIncrease: () => controller.adjustPassengerTemp(0.5),
                      onDecrease: () => controller.adjustPassengerTemp(-0.5),
                      onSeatTap: () => controller.cycleSeatWarmer(false),
                    );
                  }),
                ),
              ],
            ),
          ),

          16.gapY,

          // Lower Row: Fan Speed Slider & Defrost Actions
          Expanded(
            flex: 3,
            child: Watch((_) {
              return Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    // Fan Icon & Title
                    Row(
                      children: [
                        Icon(Icons.air_rounded, color: CockpitTheme.cyanGlow, size: 28.r),
                        12.gapX,
                        Text(
                          'fan_speed'.tr,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: App.isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),

                    24.gapX,

                    // Fan Speed Step Selectors (1 - 5)
                    Expanded(
                      child: Row(
                        children: List.generate(5, (index) {
                          final step = index + 1;
                          final isSelected = controller.fanSpeed.value >= step;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              child: InkWell(
                                onTap: () => controller.setFanSpeed(step),
                                borderRadius: BorderRadius.circular(8.r),
                                child: Container(
                                  height: 48.h,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? CockpitTheme.cyanGlow
                                        : (App.isDark ? Colors.white12 : Colors.black12),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$step',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.black
                                            : (App.isDark ? Colors.white70 : Colors.black54),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    24.gapX,

                    // Defrost Buttons
                    _ActionSquareButton(
                      icon: Icons.waves_rounded,
                      label: 'defrost_front'.tr,
                      isActive: controller.isFrontDefrost.value,
                      onTap: () => controller.isFrontDefrost.value = !controller.isFrontDefrost.value,
                    ),
                    12.gapX,
                    _ActionSquareButton(
                      icon: Icons.heat_pump_rounded,
                      label: 'defrost_rear'.tr,
                      isActive: controller.isRearDefrost.value,
                      onTap: () => controller.isRearDefrost.value = !controller.isRearDefrost.value,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TemperaturePod extends StatelessWidget {
  final String title;
  final double temp;
  final int seatLevel;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onSeatTap;

  const _TemperaturePod({
    required this.title,
    required this.temp,
    required this.seatLevel,
    required this.onIncrease,
    required this.onDecrease,
    required this.onSeatTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: App.isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TouchCircleButton(icon: Icons.remove_rounded, onTap: onDecrease),
              20.gapX,
              Text(
                '${temp.toStringAsFixed(1)}°',
                style: TextStyle(
                  fontSize: 44.sp,
                  fontWeight: FontWeight.w900,
                  color: App.isDark ? Colors.white : Colors.black87,
                ),
              ),
              20.gapX,
              _TouchCircleButton(icon: Icons.add_rounded, onTap: onIncrease),
            ],
          ),
          // Seat Warmer Status Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: seatLevel > 0 ? CockpitTheme.sportOrange : Colors.grey.withValues(alpha: 0.4),
              ),
              backgroundColor: seatLevel > 0
                  ? CockpitTheme.sportOrange.withValues(alpha: 0.15)
                  : Colors.transparent,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
            onPressed: onSeatTap,
            icon: Icon(
              Icons.airline_seat_recline_extra_rounded,
              color: seatLevel > 0 ? CockpitTheme.sportOrange : Colors.grey,
              size: 18.r,
            ),
            label: Text(
              '${'seat_warmer'.tr} ($seatLevel)',
              style: TextStyle(
                fontSize: 12.sp,
                color: seatLevel > 0 ? CockpitTheme.sportOrange : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterClimateControls extends StatelessWidget {
  final TelemetryController controller;

  const _CenterClimateControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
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
          // AUTO AC Switch
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: controller.isAcAuto.value
                  ? CockpitTheme.cyanGlow
                  : (App.isDark ? Colors.white12 : Colors.black12),
              foregroundColor: controller.isAcAuto.value ? Colors.black : Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            onPressed: () => controller.toggleAcAuto(),
            child: Text(
              'ac_auto'.tr,
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
            ),
          ),
          // Air Recirculation Toggle
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: controller.isAirRecirc.value ? CockpitTheme.cyanGlow : Colors.grey,
              ),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
            onPressed: () => controller.isAirRecirc.value = !controller.isAirRecirc.value,
            icon: Icon(
              Icons.sync_rounded,
              color: controller.isAirRecirc.value ? CockpitTheme.cyanGlow : Colors.grey,
            ),
            label: Text(
              'air_recirc'.tr,
              style: TextStyle(
                fontSize: 13.sp,
                color: controller.isAirRecirc.value ? CockpitTheme.cyanGlow : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TouchCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TouchCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28.r),
      child: Container(
        width: 52.r,
        height: 52.r,
        decoration: BoxDecoration(
          color: App.isDark ? const Color(0xFF222B3D) : const Color(0xFFD8DEE9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: CockpitTheme.cyanGlow, size: 28.r),
      ),
    );
  }
}

class _ActionSquareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ActionSquareButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isActive
              ? CockpitTheme.cyanGlow.withValues(alpha: 0.18)
              : (App.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04)),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isActive ? CockpitTheme.cyanGlow : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? CockpitTheme.cyanGlow : Colors.grey, size: 22.r),
            4.gapY,
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: isActive ? CockpitTheme.cyanGlow : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
