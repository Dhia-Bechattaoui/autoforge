import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Media & Audio Playback view for in-car entertainment.
class MediaView extends StatelessWidget {
  const MediaView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        children: [
          // Left: Album Artwork with Neon Ambient Glow
          Expanded(
            flex: 4,
            child: Center(
              child: Container(
                width: 240.r,
                height: 240.r,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24.r),
                  gradient: const LinearGradient(
                    colors: [CockpitTheme.cyanGlow, CockpitTheme.electricViolet],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CockpitTheme.cyanGlow.withValues(alpha: 0.35),
                      blurRadius: 32,
                      spreadRadius: 4,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.music_note_rounded,
                    size: 84.r,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          24.gapX,

          // Right: Track Metadata, Playback Controls, and Volume
          Expanded(
            flex: 6,
            child: Watch((_) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Audio Source & Preset Badge
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: CockpitTheme.cyanGlow.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bluetooth_audio_rounded, color: CockpitTheme.cyanGlow, size: 16.r),
                            6.gapX,
                            Text(
                              'source_bluetooth'.tr,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: CockpitTheme.cyanGlow,
                              ),
                            ),
                          ],
                        ),
                      ),
                      12.gapX,
                      Text(
                        'audio_preset'.tr,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: App.isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),

                  16.gapY,

                  // Track & Artist Title
                  Text(
                    controller.currentTrack.value,
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: App.isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  4.gapY,
                  Text(
                    '${controller.currentArtist.value} • ${'album'.tr}',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: App.isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),

                  20.gapY,

                  // Playback Scrub Progress Bar
                  Column(
                    children: [
                      LinearProgressIndicator(
                        value: controller.mediaProgress.value,
                        backgroundColor: App.isDark ? Colors.white12 : Colors.black12,
                        valueColor: const AlwaysStoppedAnimation<Color>(CockpitTheme.cyanGlow),
                        minHeight: 6.h,
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                      6.gapY,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '01:24',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: App.isDark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                          Text(
                            '04:04',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: App.isDark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  20.gapY,

                  // Large Transport Buttons (Driver Friendly > 76dp)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            iconSize: 32.r,
                            icon: const Icon(Icons.skip_previous_rounded),
                            color: App.isDark ? Colors.white70 : Colors.black54,
                            onPressed: () {},
                          ),
                          16.gapX,
                          InkWell(
                            onTap: () => controller.toggleMediaPlay(),
                            borderRadius: BorderRadius.circular(36.r),
                            child: Container(
                              width: 64.r,
                              height: 64.r,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: CockpitTheme.cyanGlow,
                              ),
                              child: Icon(
                                controller.mediaPlaying.value
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 36.r,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          16.gapX,
                          IconButton(
                            iconSize: 32.r,
                            icon: const Icon(Icons.skip_next_rounded),
                            color: App.isDark ? Colors.white70 : Colors.black54,
                            onPressed: () {},
                          ),
                        ],
                      ),

                      // Volume Slider Row
                      Row(
                        children: [
                          Icon(
                            Icons.volume_up_rounded,
                            color: CockpitTheme.cyanGlow,
                            size: 24.r,
                          ),
                          8.gapX,
                          SizedBox(
                            width: 140.w,
                            child: Slider(
                              value: controller.mediaVolume.value.toDouble(),
                              min: 0,
                              max: 100,
                              activeColor: CockpitTheme.cyanGlow,
                              inactiveColor: App.isDark ? Colors.white12 : Colors.black12,
                              onChanged: (val) => controller.setVolume(val),
                            ),
                          ),
                          Text(
                            '${controller.mediaVolume.value}%',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: App.isDark ? Colors.white70 : Colors.black87,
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
        ],
      ),
    );
  }
}
