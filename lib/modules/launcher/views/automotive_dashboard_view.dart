import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';
import '../../map/views/live_map_view.dart';

/// Modern Automotive Multi-App Split Dashboard (CarPlay / AAOS Coolwalk standard).
///
/// Features a dominant live map on the left, and stacked widgets on the right:
/// Top: Now Playing media card with playback scrubber.
/// Bottom: Vehicle quick telemetry & hardware toggles.
class AutomotiveDashboardView extends StatelessWidget {
  final TelemetryController controller;
  final ValueChanged<String> onOpenApp;

  const AutomotiveDashboardView({
    super.key,
    required this.controller,
    required this.onOpenApp,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // ==========================================
          // 1. LEFT: Dominant Live OpenStreetMap Card
          // ==========================================
          Expanded(
            flex: 62,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                    width: 1.5,
                  ),
                ),
                child: const LiveMapView(),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // ==========================================
          // 2. RIGHT: Stacked Automotive Widgets
          // ==========================================
          Expanded(
            flex: 38,
            child: Column(
              children: [
                // Top Right: Now Playing Media Card
                Expanded(
                  flex: 5,
                  child: _MediaDashboardCard(
                    controller: controller,
                    onTapCard: () => onOpenApp('APP_MEDIA'),
                  ),
                ),

                const SizedBox(height: 12),

                // Bottom Right: Vehicle Quick Glance & Telemetry Card
                Expanded(
                  flex: 5,
                  child: _VehicleTelemetryCard(
                    controller: controller,
                    onTapCard: () => onOpenApp('APP_CLUSTER'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaDashboardCard extends StatelessWidget {
  final TelemetryController controller;
  final VoidCallback onTapCard;

  const _MediaDashboardCard({
    required this.controller,
    required this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapCard,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Watch((_) {
          final track = controller.playlist[controller.currentTrackIndex.value];

          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Header: Album Art & Track Titles
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: track.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: track.gradient.first.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.music_note_rounded, color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: App.isDark ? Colors.white : Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          track.artist,
                          style: TextStyle(
                            fontSize: 13,
                            color: App.isDark ? Colors.white60 : Colors.black54,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.bluetooth_audio_rounded,
                                size: 13, color: CockpitTheme.cyanGlow),
                            const SizedBox(width: 4),
                            Text(
                              'Hi-Fi Audio',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: CockpitTheme.cyanGlow,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Mini EQ Spectrum Bars
              SizedBox(
                height: 18,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(12, (i) {
                    final h = 16 * controller.eqSpectrumBars.value[i];
                    return Container(
                      width: 4,
                      height: controller.mediaPlaying.value ? h : 3,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: CockpitTheme.cyanGlow,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
              ),

              // Transport Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    iconSize: 26,
                    icon: const Icon(Icons.skip_previous_rounded),
                    onPressed: () => controller.prevTrack(),
                  ),
                  InkWell(
                    onTap: () => controller.togglePlay(),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: CockpitTheme.cyanGlow,
                      ),
                      child: Icon(
                        controller.mediaPlaying.value
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 26,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    iconSize: 26,
                    icon: const Icon(Icons.skip_next_rounded),
                    onPressed: () => controller.nextTrack(),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _VehicleTelemetryCard extends StatelessWidget {
  final TelemetryController controller;
  final VoidCallback onTapCard;

  const _VehicleTelemetryCard({
    required this.controller,
    required this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapCard,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Watch((_) {
          final isSim = controller.isSimulating.value;

          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Row: Speed & Power Output
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textDirection: TextDirection.ltr,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${controller.displayedSpeed}',
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              color: App.isDark ? Colors.white : Colors.black87,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            controller.speedUnit,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: CockpitTheme.cyanGlow,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Gear: ${controller.gear.value} • ${controller.driveMode.value}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: App.isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),

                  // Power Output / Regen Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: controller.powerKw.value < 0
                          ? CockpitTheme.statusGreen.withValues(alpha: 0.2)
                          : CockpitTheme.sportOrange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: controller.powerKw.value < 0
                            ? CockpitTheme.statusGreen
                            : CockpitTheme.sportOrange,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          controller.powerKw.value < 0 ? 'REGEN' : 'POWER',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            color: controller.powerKw.value < 0
                                ? CockpitTheme.statusGreen
                                : CockpitTheme.sportOrange,
                          ),
                        ),
                        Text(
                          '${controller.powerKw.value.abs().toStringAsFixed(1)} kW',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: controller.powerKw.value < 0
                                ? CockpitTheme.statusGreen
                                : CockpitTheme.sportOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Bottom Row: Quick Simulation Drive Toggle & Lock state
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSim ? CockpitTheme.sportOrange : CockpitTheme.cyanGlow,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => controller.toggleDriveSimulation(),
                    icon: Icon(isSim ? Icons.stop_circle_rounded : Icons.play_arrow_rounded, size: 18),
                    label: Text(
                      isSim ? 'Stop' : 'Simulate Drive',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),

                  // Odometer & Trip
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'ODO: ${controller.lifetimeOdometer.value.toStringAsFixed(1)} km',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: App.isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      Text(
                        'Trip: ${controller.tripDistanceKm.value.toStringAsFixed(1)} km',
                        style: TextStyle(
                          fontSize: 10,
                          color: App.isDark ? Colors.white38 : Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
