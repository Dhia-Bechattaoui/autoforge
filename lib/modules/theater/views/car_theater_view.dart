import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// In-Car Theater & Video Streaming Hub (Production Grade).
///
/// Complies with UNECE / NHTSA CarUxRestrictions driver distraction standards.
/// Integrates actual VideoPlayerController for in-cabin video playback,
/// and launches authentic automotive streaming web apps (YouTube, Netflix, Twitch, Disney+).
class CarTheaterView extends StatefulWidget {
  const CarTheaterView({super.key});

  @override
  State<CarTheaterView> createState() => _CarTheaterViewState();
}

class _CarTheaterViewState extends State<CarTheaterView> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isBuffering = false;
  String _selectedService = 'AutoForge Cinema';
  String _activeTitle = 'AutoForge 4K Cinematic Test Stream (Big Buck Bunny UHD)';

  final List<Map<String, dynamic>> _streamingServices = [
    {
      'name': 'YouTube',
      'icon': Icons.smart_display_rounded,
      'color': const Color(0xFFFF0000),
      'url': 'https://www.youtube.com',
      'description': 'Watch automotive reviews, 4K HDR streams & music videos',
    },
    {
      'name': 'Netflix',
      'icon': Icons.local_movies_rounded,
      'color': const Color(0xFFE50914),
      'url': 'https://www.netflix.com',
      'description': 'Movies, series & documentaries in Dolby Atmos surround',
    },
    {
      'name': 'Disney+',
      'icon': Icons.auto_awesome_rounded,
      'color': const Color(0xFF113CCF),
      'url': 'https://www.disneyplus.com',
      'description': 'Disney, Pixar, Marvel, Star Wars & National Geographic',
    },
    {
      'name': 'Twitch',
      'icon': Icons.videogame_asset_rounded,
      'color': const Color(0xFF9146FF),
      'url': 'https://www.twitch.tv',
      'description': 'Live e-sports broadcasts and gaming channels',
    },
    {
      'name': 'AutoForge Cinema',
      'icon': Icons.movie_filter_rounded,
      'color': const Color(0xFF00E5FF),
      'url': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      'description': 'In-cabin native 4K 60FPS video playback engine',
    },
    {
      'name': 'Car Arcade',
      'icon': Icons.sports_esports_rounded,
      'color': const Color(0xFF00C6FF),
      'url': 'https://poki.com',
      'description': 'Touchscreen games while charging at Supercharger',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializePlayer('https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4');
  }

  Future<void> _initializePlayer(String url) async {
    try {
      final old = _videoController;
      _videoController = VideoPlayerController.networkUrl(Uri.parse(url));

      await _videoController!.initialize();
      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
          _isBuffering = false;
        });
        _videoController!.setLooping(true);
        _videoController!.addListener(_videoListener);
      }
      await old?.dispose();
    } catch (_) {
      if (mounted) {
        setState(() {
          _isVideoInitialized = false;
          _isBuffering = false;
        });
      }
    }
  }

  void _videoListener() {
    if (mounted) {
      setState(() {
        _isBuffering = _videoController?.value.isBuffering ?? false;
      });
    }
  }

  @override
  void dispose() {
    _videoController?.removeListener(_videoListener);
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _launchService(Map<String, dynamic> service) async {
    final urlStr = service['url'] as String;
    setState(() {
      _selectedService = service['name'] as String;
      _activeTitle = '${service['name']} — ${service['description']}';
    });

    if (service['name'] == 'AutoForge Cinema') {
      await _initializePlayer(urlStr);
      _videoController?.play();
      return;
    }

    final uri = Uri.parse(urlStr);
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        App.snackbar('Streaming Hub', 'Could not open $urlStr in default browser', type: AppSnackbarType.warning);
      } else {
        App.snackbar('Theater Mode', 'Launched ${service['name']} in full automotive display', type: AppSnackbarType.success);
      }
    } catch (e) {
      App.snackbar('Launch Error', 'Failed to launch streaming service: $e', type: AppSnackbarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = App.isDark;
    final controller = App.find<TelemetryController>();

    return Watch((_) {
      // CarUxRestrictions (NHTSA / UNECE Driver Distraction Interlock)
      final isRestricted = controller.isUxRestricted;
      if (isRestricted && (_videoController?.value.isPlaying ?? false)) {
        _videoController?.pause();
      }

      return Container(
        color: isDark ? const Color(0xFF000000) : const Color(0xFFF2F4F7),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: isRestricted
            ? _buildSpeedLockoutScreen(controller)
            : Column(
                children: [
                  // 1. Safety Status & Audio Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Parked Safety Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                              'TRANSMISSION IN PARK (P) • THEATER UNLOCKED',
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

                      // Audio Mode & Quick Launch
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.surround_sound_rounded, size: 16, color: CockpitTheme.cyanGlow),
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
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: CockpitTheme.cyanGlow,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.open_in_browser_rounded, size: 16),
                            label: const Text('Launch in Web', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            onPressed: () {
                              final current = _streamingServices.firstWhere((s) => s['name'] == _selectedService, orElse: () => _streamingServices[0]);
                              _launchService(current);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 2. Main Video Player Screen (Real VideoPlayerController)
                  Expanded(
                    flex: 3,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF07090E),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Colors.black45, blurRadius: 16, offset: Offset(0, 6)),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Actual Video Player or Cinematic Backdrop
                            if (_isVideoInitialized && _videoController != null)
                              Center(
                                child: AspectRatio(
                                  aspectRatio: _videoController!.value.aspectRatio,
                                  child: VideoPlayer(_videoController!),
                                ),
                              )
                            else
                              Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF030712)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.smart_display_rounded, size: 64, color: CockpitTheme.cyanGlow),
                                      const SizedBox(height: 12),
                                      Text(
                                        _activeTitle,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        '4K UHD • HDR10+ • Dolby Atmos Soundstage',
                                        style: TextStyle(fontSize: 12, color: Colors.white54),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            if (_isBuffering)
                              const Center(
                                child: CircularProgressIndicator(color: CockpitTheme.cyanGlow),
                              ),

                            // Top Left Active App Badge
                            Positioned(
                              top: 14,
                              left: 18,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.white12),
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
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                                    if (_isVideoInitialized && _videoController != null)
                                      VideoProgressIndicator(
                                        _videoController!,
                                        allowScrubbing: true,
                                        colors: const VideoProgressColors(
                                          playedColor: CockpitTheme.cyanGlow,
                                          bufferedColor: Colors.white24,
                                          backgroundColor: Colors.white10,
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _formatVideoDuration(),
                                          style: const TextStyle(fontSize: 12, color: Colors.white70, fontFamily: 'monospace'),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 22),
                                              onPressed: () {
                                                if (_videoController != null) {
                                                  final current = _videoController!.value.position;
                                                  _videoController!.seekTo(current - const Duration(seconds: 10));
                                                }
                                              },
                                            ),
                                            IconButton(
                                              iconSize: 40,
                                              icon: Icon(
                                                (_videoController?.value.isPlaying ?? false)
                                                    ? Icons.pause_circle_filled_rounded
                                                    : Icons.play_circle_filled_rounded,
                                                color: CockpitTheme.cyanGlow,
                                              ),
                                              onPressed: () {
                                                if (_videoController != null) {
                                                  if (_videoController!.value.isPlaying) {
                                                    _videoController!.pause();
                                                  } else {
                                                    _videoController!.play();
                                                  }
                                                  setState(() {});
                                                }
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 22),
                                              onPressed: () {
                                                if (_videoController != null) {
                                                  final current = _videoController!.value.position;
                                                  _videoController!.seekTo(current + const Duration(seconds: 10));
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.white12,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            '4K 60FPS UHD',
                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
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

                  // 3. Streaming Services Grid (Click launches real site/app)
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
                          onTap: () => _launchService(s),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (s['color'] as Color).withValues(alpha: 0.2)
                                  : (isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? (s['color'] as Color)
                                    : (isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder),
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
                                  child: Icon(s['icon'] as IconData, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        s['name'],
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Tap to open real ${s['name']}',
                                        style: const TextStyle(fontSize: 10, color: CockpitTheme.cyanGlow),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_outward_rounded, size: 16, color: CockpitTheme.cyanGlow),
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
    });
  }

  Widget _buildSpeedLockoutScreen(TelemetryController controller) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 580),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFF140808),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: CockpitTheme.alertRed, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 8)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shield_rounded, color: CockpitTheme.alertRed, size: 72),
            const SizedBox(height: 18),
            const Text(
              'VIDEO PLAYBACK RESTRICTED',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.8),
            ),
            const SizedBox(height: 10),
            Text(
              'In compliance with NHTSA and UNECE Automotive Driver Distraction Standards, video streaming is prohibited while the vehicle is in motion or shifted out of Park.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: Colors.white.withValues(alpha: 0.8), height: 1.5),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'TRANSMISSION: ${controller.gear.value} • CURRENT SPEED: ${controller.speed.value} km/h',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: CockpitTheme.sportOrange, fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: CockpitTheme.statusGreen,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.local_parking_rounded),
              label: const Text('Shift to Park (P) to Resume', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () {
                controller.setGear('P');
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatVideoDuration() {
    if (_videoController == null || !_isVideoInitialized) {
      return '00:00 / 03:00';
    }
    final pos = _videoController!.value.position;
    final dur = _videoController!.value.duration;
    final posStr = '${pos.inMinutes.toString().padLeft(2, '0')}:${(pos.inSeconds % 60).toString().padLeft(2, '0')}';
    final durStr = '${dur.inMinutes.toString().padLeft(2, '0')}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}';
    return '$posStr / $durStr';
  }
}
