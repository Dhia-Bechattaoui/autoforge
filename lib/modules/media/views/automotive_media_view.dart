import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Full-featured Automotive Media & Soundstage Entertainment Center.
class AutomotiveMediaView extends StatefulWidget {
  const AutomotiveMediaView({super.key});

  @override
  State<AutomotiveMediaView> createState() => _AutomotiveMediaViewState();
}

class _AutomotiveMediaViewState extends State<AutomotiveMediaView> {
  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Watch((_) {
        final currentTrack = controller.playlist[controller.currentTrackIndex.value];

        return Row(
          children: [
            // Left: Album Art & EQ Spectrum Visualizer
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Dynamic Album Artwork with Neon Ambient Glow
                    Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          colors: currentTrack.gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: currentTrack.gradient.first.withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 4,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.music_note_rounded, size: 76, color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 16-Band Audio Frequency Spectrum Visualizer
                    SizedBox(
                      height: 48,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(16, (i) {
                          final barHeight = 44 * controller.eqSpectrumBars.value[i];
                          return Container(
                            width: 6,
                            height: controller.mediaPlaying.value ? barHeight : 4,
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            decoration: BoxDecoration(
                              color: CockpitTheme.cyanGlow,
                              borderRadius: BorderRadius.circular(3),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  CockpitTheme.cyanGlow,
                                  CockpitTheme.electricViolet,
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Audio Preset Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: CockpitTheme.cyanGlow.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        controller.audioPreset.value,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: CockpitTheme.cyanGlow,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Right: Playback Transport, Playlist Browser & Soundstage Fader
            Expanded(
              flex: 5,
              child: ListView(
                children: [
                  // 1. Current Track Metadata & Scrub Timeline
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentTrack.title,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currentTrack.artist} • ${currentTrack.album}',
                          style: const TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                        const SizedBox(height: 16),

                        // Interactive Scrubber Slider
                        Slider(
                          value: (controller.mediaElapsedSeconds.value / currentTrack.durationSeconds)
                              .clamp(0.0, 1.0),
                          activeColor: CockpitTheme.cyanGlow,
                          inactiveColor: Colors.white12,
                          onChanged: (progress) => controller.seekTrack(progress),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatTime(controller.mediaElapsedSeconds.value),
                              style: const TextStyle(fontSize: 11, color: Colors.white54),
                            ),
                            Text(
                              _formatTime(currentTrack.durationSeconds),
                              style: const TextStyle(fontSize: 11, color: Colors.white54),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Transport Controls
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              iconSize: 32,
                              icon: const Icon(Icons.skip_previous_rounded),
                              onPressed: () => controller.prevTrack(),
                            ),
                            const SizedBox(width: 16),
                            InkWell(
                              onTap: () => controller.togglePlay(),
                              borderRadius: BorderRadius.circular(32),
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: CockpitTheme.cyanGlow,
                                ),
                                child: Icon(
                                  controller.mediaPlaying.value
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 32,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              iconSize: 32,
                              icon: const Icon(Icons.skip_next_rounded),
                              onPressed: () => controller.nextTrack(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. Playlist Queue Browser
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Playback Queue',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(controller.playlist.length, (idx) {
                          final item = controller.playlist[idx];
                          final isCurrent = idx == controller.currentTrackIndex.value;

                          return InkWell(
                            onTap: () {
                              controller.currentTrackIndex.value = idx;
                              controller.mediaElapsedSeconds.value = 0;
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isCurrent
                                    ? CockpitTheme.cyanGlow.withValues(alpha: 0.15)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isCurrent ? CockpitTheme.cyanGlow : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isCurrent ? Icons.volume_up_rounded : Icons.music_note_rounded,
                                    size: 18,
                                    color: isCurrent ? CockpitTheme.cyanGlow : Colors.white54,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${item.title} - ${item.artist}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                        color: isCurrent ? CockpitTheme.cyanGlow : Colors.white70,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatTime(item.durationSeconds),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isCurrent ? CockpitTheme.cyanGlow : Colors.white38,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
