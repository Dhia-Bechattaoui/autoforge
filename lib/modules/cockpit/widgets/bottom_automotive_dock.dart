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
            color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
            width: 1.2,
          ),
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 12, offset: Offset(0, -4)),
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

            // 2. Center Application Switcher
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              decoration: BoxDecoration(
                color: App.isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: App.isDark ? Colors.white12 : Colors.black12,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DockAppIcon(
                    icon: Icons.speed_rounded,
                    label: 'Cluster',
                    isSelected: controller.activeTabIndex.value == 0,
                    onTap: () => controller.activeTabIndex.value = 0,
                  ),
                  _DockAppIcon(
                    icon: Icons.directions_car_filled_rounded,
                    label: 'Car',
                    isSelected: controller.activeTabIndex.value == 1,
                    onTap: () => controller.activeTabIndex.value = 1,
                  ),
                  _DockAppIcon(
                    icon: Icons.map_rounded,
                    label: 'Map',
                    isSelected: controller.activeTabIndex.value == 2,
                    onTap: () => controller.activeTabIndex.value = 2,
                  ),
                  _DockAppIcon(
                    icon: Icons.air_rounded,
                    label: 'Climate',
                    isSelected: controller.activeTabIndex.value == 3,
                    onTap: () => controller.activeTabIndex.value = 3,
                  ),
                  _DockAppIcon(
                    icon: Icons.music_note_rounded,
                    label: 'Media',
                    isSelected: controller.activeTabIndex.value == 4,
                    onTap: () => controller.activeTabIndex.value = 4,
                  ),
                  _DockAppIcon(
                    icon: Icons.electric_bolt_rounded,
                    label: 'OBD-II',
                    isSelected: controller.activeTabIndex.value == 5,
                    onTap: () => controller.activeTabIndex.value = 5,
                  ),
                ],
              ),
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

class _DockAppIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DockAppIcon({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? CockpitTheme.cyanGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? Colors.black : (App.isDark ? Colors.white70 : Colors.black87),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.black : (App.isDark ? Colors.white60 : Colors.black54),
              ),
            ),
          ],
        ),
      ),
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
          color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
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
            color: isActive ? CockpitTheme.sportOrange : (App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.airline_seat_recline_extra_rounded,
              size: 20,
              color: isActive ? CockpitTheme.sportOrange : (App.isDark ? Colors.white54 : Colors.black54),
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
            color: isActive ? CockpitTheme.cyanGlow : (App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder),
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isActive ? CockpitTheme.cyanGlow : (App.isDark ? Colors.white54 : Colors.black54),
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
          color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            iconSize: 20,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              controller.mediaPlaying.value ? Icons.pause_rounded : Icons.play_arrow_rounded,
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
                  controller.playlist[controller.currentTrackIndex.value].artist,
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
