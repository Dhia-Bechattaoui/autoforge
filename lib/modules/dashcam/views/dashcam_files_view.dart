import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/theme/cockpit_theme.dart';

/// Sentry Mode & In-Car Dashcam USB Media Viewer.
///
/// Features 4-angle surround camera playback, event marker timeline,
/// and USB external drive management.
class DashcamFilesView extends StatefulWidget {
  const DashcamFilesView({super.key});

  @override
  State<DashcamFilesView> createState() => _DashcamFilesViewState();
}

class _DashcamFilesViewState extends State<DashcamFilesView> {
  int _selectedCameraIndex = 0; // 0: Front, 1: Rear, 2: Left, 3: Right
  int _selectedClipIndex = 0;
  bool _isPlaying = true;
  double _playbackSeconds = 14.0;
  final double _clipDuration = 60.0;

  final List<String> _cameraAngles = [
    'Front 4K',
    'Rear 1080p',
    'Left Repeater',
    'Right Repeater',
  ];

  final List<Map<String, dynamic>> _clips = [
    {
      'title': 'Sentry: Proximity Alert',
      'timestamp': 'Today 11:20 AM',
      'duration': '01:00',
      'trigger': 'Motion',
      'size': '240 MB',
      'color': Colors.amber,
    },
    {
      'title': 'Dashcam: Horn Triggered',
      'timestamp': 'Today 09:45 AM',
      'duration': '10:00',
      'trigger': 'Saved',
      'size': '1.2 GB',
      'color': CockpitTheme.cyanGlow,
    },
    {
      'title': 'Recent Drive: Highway 101',
      'timestamp': 'Yesterday 17:30 PM',
      'duration': '45:00',
      'trigger': 'Drive',
      'size': '4.8 GB',
      'color': Colors.white70,
    },
    {
      'title': 'Sentry: Vehicle Impact Check',
      'timestamp': '23 Oct 03:12 AM',
      'duration': '01:00',
      'trigger': 'Alarm',
      'size': '240 MB',
      'color': Colors.redAccent,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = App.isDark;
    final activeClip = _clips[_selectedClipIndex];

    return Container(
      color: isDark ? const Color(0xFF000000) : const Color(0xFFF2F4F7),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // 1. LEFT (65%): Multi-Camera Video Viewport & Timeline
          Expanded(
            flex: 65,
            child: Column(
              children: [
                // Top Camera Angle Selector & Sentry Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Camera tabs
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isDark
                            ? CockpitTheme.darkCard
                            : CockpitTheme.lightCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? CockpitTheme.darkBorder
                              : CockpitTheme.lightBorder,
                        ),
                      ),
                      child: Row(
                        children: List.generate(_cameraAngles.length, (idx) {
                          final isSelected = _selectedCameraIndex == idx;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCameraIndex = idx),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? CockpitTheme.cyanGlow
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _cameraAngles[idx],
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.black
                                      : (isDark
                                            ? Colors.white70
                                            : Colors.black87),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    // Active Event Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (activeClip['color'] as Color).withValues(
                          alpha: 0.15,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: (activeClip['color'] as Color).withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.fiber_manual_record_rounded,
                            size: 10,
                            color: activeClip['color'] as Color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'EVENT: ${activeClip['trigger'].toString().toUpperCase()}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: activeClip['color'] as Color,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Main Video Player Surface
                Expanded(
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
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        children: [
                          // Simulated camera view with road horizon
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF1E293B),
                                  Color(0xFF0F172A),
                                  Color(0xFF020617),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.videocam_rounded,
                                    size: 56,
                                    color: CockpitTheme.cyanGlow.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    '${_cameraAngles[_selectedCameraIndex]} Feed • 1080p 60fps',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${activeClip['timestamp']} • HDR Matrix Optical Sensor',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Live Timestamp Overlay
                          Positioned(
                            top: 14,
                            left: 18,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'REC 2026-10-25 11:20:${_playbackSeconds.toInt().toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                  color: CockpitTheme.statusGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          // Bottom Player Scrubber Overlay
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              color: Colors.black87,
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      _isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: CockpitTheme.cyanGlow,
                                      size: 26,
                                    ),
                                    onPressed: () => setState(
                                      () => _isPlaying = !_isPlaying,
                                    ),
                                  ),
                                  Expanded(
                                    child: SliderTheme(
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
                                        value: _playbackSeconds,
                                        min: 0.0,
                                        max: _clipDuration,
                                        onChanged: (v) => setState(
                                          () => _playbackSeconds = v,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '00:${_playbackSeconds.toInt().toString().padLeft(2, '0')} / 01:00',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.white70,
                                    ),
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
              ],
            ),
          ),

          const SizedBox(width: 18),

          // 2. RIGHT (35%): USB Storage Status & Clip Playlist
          Expanded(
            flex: 35,
            child: Column(
              children: [
                // USB Storage Device Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? CockpitTheme.darkCard
                        : CockpitTheme.lightCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? CockpitTheme.darkBorder
                          : CockpitTheme.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.usb_rounded,
                                size: 20,
                                color: CockpitTheme.cyanGlow,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Samsung T7 Shield 1TB',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: CockpitTheme.statusGreen.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'READY',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: CockpitTheme.statusGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Storage bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: 0.658,
                          minHeight: 6,
                          backgroundColor: isDark
                              ? Colors.white12
                              : Colors.black12,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            CockpitTheme.cyanGlow,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '342 GB available of 1,000 GB (exFAT)',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 32),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          side: BorderSide(
                            color: isDark
                                ? CockpitTheme.darkBorder
                                : CockpitTheme.lightBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(
                          Icons.cleaning_services_rounded,
                          size: 14,
                        ),
                        label: const Text(
                          'Format USB Drive',
                          style: TextStyle(fontSize: 11),
                        ),
                        onPressed: () {
                          App.dialog(
                            AlertDialog(
                              title: const Text('Format USB Storage'),
                              content: const Text(
                                'Formatting will erase all dashcam and sentry clips. Continue?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    setState(() {
                                      _clips.clear();
                                      _selectedClipIndex = 0;
                                    });
                                    App.snackbar(
                                      'USB Formatted',
                                      'Dashcam partition formatted with exFAT (1000 GB free)',
                                    );
                                  },
                                  child: const Text('Format'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Recorded Clips Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recorded Incidents (${_clips.length})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      tooltip: 'Delete Selected',
                      onPressed: () {
                        if (_clips.isNotEmpty) {
                          final removed = _clips.removeAt(_selectedClipIndex);
                          if (_selectedClipIndex >= _clips.length) {
                            _selectedClipIndex = _clips.isEmpty
                                ? 0
                                : _clips.length - 1;
                          }
                          setState(() {});
                          App.snackbar(
                            'Incident Deleted',
                            'Removed clip "${removed['title']}" from USB storage',
                          );
                        }
                      },
                    ),
                  ],
                ),

                // Clips List
                Expanded(
                  child: ListView.separated(
                    itemCount: _clips.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final clip = _clips[index];
                      final isSelected = _selectedClipIndex == index;

                      return InkWell(
                        onTap: () => setState(() => _selectedClipIndex = index),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? CockpitTheme.cyanGlow.withValues(alpha: 0.12)
                                : (isDark
                                      ? CockpitTheme.darkCard
                                      : CockpitTheme.lightCard),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? CockpitTheme.cyanGlow
                                  : (isDark
                                        ? CockpitTheme.darkBorder
                                        : CockpitTheme.lightBorder),
                              width: isSelected ? 1.4 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: clip['color'] as Color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      clip['title'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${clip['timestamp']} • ${clip['size']}',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: isDark
                                            ? Colors.white54
                                            : Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                clip['duration'],
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black87,
                                ),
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
          ),
        ],
      ),
    );
  }
}
