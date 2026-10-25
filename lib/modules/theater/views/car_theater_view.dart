import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/theme/cockpit_theme.dart';

/// In-Car Theater & Video Streaming Hub.
///
/// Features vehicle park safety interlock, streaming app catalog,
/// and high-definition video playback controls with Spatial Audio.
class CarTheaterView extends StatefulWidget {
  const CarTheaterView({super.key});

  @override
  State<CarTheaterView> createState() => _CarTheaterViewState();
}

class _CarTheaterViewState extends State<CarTheaterView> {
  bool _isPlaying = false;
  double _playbackPosition = 42.0; // seconds
  final double _totalDuration = 180.0;
  String _selectedService = 'AutoForge Cinema';
  String _activeTitle =
      'Cyberpunk 2077: Phantom Liberty — Official Cinematic 4K';

  final List<Map<String, dynamic>> _streamingServices = [
    {
      'name': 'AutoForge Cinema',
      'icon': Icons.movie_filter_rounded,
      'color': const Color(0xFFE50914),
    },
    {
      'name': 'YouTube',
      'icon': Icons.smart_display_rounded,
      'color': const Color(0xFFFF0000),
    },
    {
      'name': 'Netflix',
      'icon': Icons.local_movies_rounded,
      'color': const Color(0xFFB81D24),
    },
    {
      'name': 'Disney+',
      'icon': Icons.auto_awesome_rounded,
      'color': const Color(0xFF113CCF),
    },
    {
      'name': 'Twitch',
      'icon': Icons.videogame_asset_rounded,
      'color': const Color(0xFF9146FF),
    },
    {
      'name': 'Car Arcade',
      'icon': Icons.sports_esports_rounded,
      'color': const Color(0xFF00C6FF),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = App.isDark;

    return Container(
      color: isDark ? const Color(0xFF000000) : const Color(0xFFF2F4F7),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // 1. Safety Status Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Parked Safety Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CockpitTheme.statusGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: CockpitTheme.statusGreen.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: CockpitTheme.statusGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'VEHICLE IN PARK (P) • VIDEO ENABLED',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: CockpitTheme.statusGreen,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),

              // Audio Mode & Fullscreen
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? CockpitTheme.darkCard
                          : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark
                            ? CockpitTheme.darkBorder
                            : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.surround_sound_rounded,
                          size: 16,
                          color: CockpitTheme.cyanGlow,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '14-SPEAKER IMMERSIVE 3D',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.fullscreen_rounded, size: 24),
                    color: CockpitTheme.cyanGlow,
                    tooltip: 'Fullscreen Theater',
                    onPressed: () {
                      App.snackbar(
                        'Theater Mode',
                        'Entering immersive 4K display mode',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2. Video Player Preview Screen
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF07090E),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: [
                    // Simulated Cinematic Backdrop Gradient
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF0F172A),
                            Color(0xFF1E1B4B),
                            Color(0xFF030712),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isPlaying
                                  ? Icons.play_arrow_rounded
                                  : Icons.videocam_rounded,
                              size: 72,
                              color: Colors.white24,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _activeTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              '4K UHD • HDR10+ • Dolby Atmos',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white54,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Top Bar Info
                    Positioned(
                      top: 14,
                      left: 18,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _selectedService.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: CockpitTheme.cyanGlow,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),

                    // Bottom Player Controls Overlay
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.transparent, Colors.black87],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Progress bar
                            SliderTheme(
                              data: SliderThemeData(
                                trackHeight: 4,
                                activeTrackColor: CockpitTheme.cyanGlow,
                                inactiveTrackColor: Colors.white24,
                                thumbColor: CockpitTheme.cyanGlow,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                              ),
                              child: Slider(
                                value: _playbackPosition,
                                min: 0.0,
                                max: _totalDuration,
                                onChanged: (v) =>
                                    setState(() => _playbackPosition = v),
                              ),
                            ),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Time indicators
                                Text(
                                  '${(_playbackPosition ~/ 60).toString().padLeft(2, '0')}:${(_playbackPosition % 60).toInt().toString().padLeft(2, '0')} / 03:00',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),

                                // Playback controls
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.replay_10_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _playbackPosition =
                                              (_playbackPosition - 10).clamp(
                                                0.0,
                                                _totalDuration,
                                              );
                                        });
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      iconSize: 36,
                                      icon: Icon(
                                        _isPlaying
                                            ? Icons.pause_circle_filled_rounded
                                            : Icons.play_circle_filled_rounded,
                                        color: CockpitTheme.cyanGlow,
                                      ),
                                      onPressed: () => setState(
                                        () => _isPlaying = !_isPlaying,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.forward_10_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _playbackPosition =
                                              (_playbackPosition + 10).clamp(
                                                0.0,
                                                _totalDuration,
                                              );
                                        });
                                      },
                                    ),
                                  ],
                                ),

                                // Quality badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white12,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '4K 60FPS',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // 3. Streaming Services Grid
          Expanded(
            flex: 2,
            child: GridView.builder(
              itemCount: _streamingServices.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 14,
                mainAxisSpacing: 12,
                childAspectRatio: 3.2,
              ),
              itemBuilder: (context, index) {
                final s = _streamingServices[index];
                final isSelected = _selectedService == s['name'];

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedService = s['name'];
                      _activeTitle =
                          '${s['name']} — Featured Automotive Stream';
                      _isPlaying = true;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (s['color'] as Color).withValues(alpha: 0.2)
                          : (isDark
                                ? CockpitTheme.darkCard
                                : CockpitTheme.lightCard),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? (s['color'] as Color)
                            : (isDark
                                  ? CockpitTheme.darkBorder
                                  : CockpitTheme.lightBorder),
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: s['color'] as Color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            s['icon'] as IconData,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s['name'],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: CockpitTheme.cyanGlow,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
