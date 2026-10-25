import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Persistent Bottom Automotive Control Bar (Standard in Tesla, Polestar & MBUX).
///
/// Houses persistent driver/passenger dual-zone temperature pills,
/// seat heaters, defrost controls, quick app switcher, and mini media controls.
class BottomAutomotiveDock extends StatelessWidget {
  final TelemetryController controller;

  const BottomAutomotiveDock({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: App.isDark ? const Color(0xFF090D14) : const Color(0xFFF0F4F8),
        border: Border(
          top: BorderSide(
            color: App.isDark
                ? CockpitTheme.darkBorder
                : CockpitTheme.lightBorder,
            width: 1.2,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Watch((_) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 1. Driver Climate Controls (Seat Heater + Temp Stepper + Defrost)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SeatHeaterButton(
                  level: controller.seatWarmerLeft.value,
                  onTap: () => controller.cycleSeatWarmer(true),
                ),
                const SizedBox(width: 6),
                _TemperatureStepper(
                  temp: controller.driverTemp.value,
                  onMinus: () => controller.adjustDriverTemp(-0.5),
                  onPlus: () => controller.adjustDriverTemp(0.5),
                ),
                const SizedBox(width: 6),
                _DefrostIconButton(
                  icon: Icons.waves_rounded,
                  isActive: controller.isFrontDefrost.value,
                  onTap: () => controller.toggleFrontDefrost(),
                  tooltip: 'Front Defrost',
                ),
              ],
            ),

            // 2. Center: Audio Volume Slider & Master Lock
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  iconSize: 20,
                  icon: Icon(
                    controller.mediaVolume.value == 0
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    color: CockpitTheme.cyanGlow,
                  ),
                  onPressed: () {
                    if (controller.mediaVolume.value > 0) {
                      controller.setVolume(0);
                    } else {
                      controller.setVolume(65);
                    }
                  },
                ),
                SizedBox(
                  width: 110,
                  child: Slider(
                    value: controller.mediaVolume.value.toDouble(),
                    min: 0,
                    max: 100,
                    activeColor: CockpitTheme.cyanGlow,
                    inactiveColor: Colors.white12,
                    onChanged: (val) => controller.setVolume(val),
                  ),
                ),
                Text(
                  '${controller.mediaVolume.value}%',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: App.isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(width: 14),
                // Lock Button
                InkWell(
                  onTap: () => controller.toggleLock(),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: controller.isVehicleLocked.value
                          ? CockpitTheme.alertRed.withValues(alpha: 0.2)
                          : Colors.white10,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: controller.isVehicleLocked.value
                            ? CockpitTheme.alertRed
                            : Colors.white24,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          controller.isVehicleLocked.value
                              ? Icons.lock_rounded
                              : Icons.lock_open_rounded,
                          size: 14,
                          color: controller.isVehicleLocked.value
                              ? CockpitTheme.alertRed
                              : Colors.white70,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          controller.isVehicleLocked.value
                              ? 'LOCKED'
                              : 'UNLOCKED',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: controller.isVehicleLocked.value
                                ? CockpitTheme.alertRed
                                : Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // 3. Passenger Climate Controls & Mini Media Control
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniMediaBar(controller: controller),
                const SizedBox(width: 8),

                _DefrostIconButton(
                  icon: Icons.heat_pump_rounded,
                  isActive: controller.isRearDefrost.value,
                  onTap: () => controller.toggleRearDefrost(),
                  tooltip: 'Rear Defrost',
                ),
                const SizedBox(width: 6),
                _TemperatureStepper(
                  temp: controller.passengerTemp.value,
                  onMinus: () => controller.adjustPassengerTemp(-0.5),
                  onPlus: () => controller.adjustPassengerTemp(0.5),
                ),
                const SizedBox(width: 6),
                _SeatHeaterButton(
                  level: controller.seatWarmerRight.value,
                  onTap: () => controller.cycleSeatWarmer(false),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}


class _TemperatureStepper extends StatelessWidget {
  final double temp;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _TemperatureStepper({
    required this.temp,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: App.isDark ? const Color(0xFF131924) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: App.isDark
              ? CockpitTheme.darkBorder
              : CockpitTheme.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            color: CockpitTheme.cyanGlow,
            onPressed: onMinus,
          ),
          Text(
            '${temp.toStringAsFixed(1)}°',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: App.isDark ? Colors.white : Colors.black87,
            ),
          ),
          IconButton(
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.keyboard_arrow_up_rounded),
            color: CockpitTheme.alertRed,
            onPressed: onPlus,
          ),
        ],
      ),
    );
  }
}

class _SeatHeaterButton extends StatelessWidget {
  final int level;
  final VoidCallback onTap;

  const _SeatHeaterButton({required this.level, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = level > 0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive
              ? CockpitTheme.sportOrange.withValues(alpha: 0.2)
              : (App.isDark ? const Color(0xFF131924) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? CockpitTheme.sportOrange
                : (App.isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.airline_seat_recline_extra_rounded,
              size: 20,
              color: isActive
                  ? CockpitTheme.sportOrange
                  : (App.isDark ? Colors.white54 : Colors.black54),
            ),
            if (isActive)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  level,
                  (_) => Container(
                    width: 3,
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: const BoxDecoration(
                      color: CockpitTheme.sportOrange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DefrostIconButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final String tooltip;

  const _DefrostIconButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive
              ? CockpitTheme.cyanGlow.withValues(alpha: 0.2)
              : (App.isDark ? const Color(0xFF131924) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? CockpitTheme.cyanGlow
                : (App.isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder),
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isActive
              ? CockpitTheme.cyanGlow
              : (App.isDark ? Colors.white54 : Colors.black54),
        ),
      ),
    );
  }
}

class _MiniMediaBar extends StatelessWidget {
  final TelemetryController controller;

  const _MiniMediaBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: App.isDark ? const Color(0xFF131924) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: App.isDark
              ? CockpitTheme.darkBorder
              : CockpitTheme.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            iconSize: 20,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              controller.mediaPlaying.value
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              color: CockpitTheme.cyanGlow,
            ),
            onPressed: () => controller.togglePlay(),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 100),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.playlist[controller.currentTrackIndex.value].title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: App.isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  controller
                      .playlist[controller.currentTrackIndex.value]
                      .artist,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: App.isDark ? Colors.white60 : Colors.black54,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            iconSize: 20,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.skip_next_rounded),
            color: App.isDark ? Colors.white70 : Colors.black87,
            onPressed: () => controller.nextTrack(),
          ),
        ],
      ),
    );
  }
}
