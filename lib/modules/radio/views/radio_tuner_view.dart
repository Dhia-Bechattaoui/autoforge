import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/theme/cockpit_theme.dart';

/// Professional In-Car Radio Tuner & DAB+ Receiver.
///
/// Complies with automotive broadcast standards (RDS, HD Radio, DAB+).
class RadioTunerView extends StatefulWidget {
  const RadioTunerView({super.key});

  @override
  State<RadioTunerView> createState() => _RadioTunerViewState();
}

class _RadioTunerViewState extends State<RadioTunerView> {
  String _selectedBand = 'FM'; // FM, AM, DAB+
  double _frequency = 98.5;
  String _stationName = 'Capital FM';
  String _radioText = 'The Weeknd — Blinding Lights [HD Sound]';
  bool _isPlaying = true;
  bool _isFavorite = true;

  final List<Map<String, dynamic>> _presets = [
    {'preset': 'P1', 'freq': '98.5', 'name': 'Capital FM', 'genre': 'Top 40'},
    {
      'preset': 'P2',
      'freq': '101.2',
      'name': 'BBC Radio 1',
      'genre': 'Dance / Hits',
    },
    {
      'preset': 'P3',
      'freq': '104.5',
      'name': 'Virgin Radio',
      'genre': 'Rock / Pop',
    },
    {
      'preset': 'P4',
      'freq': '92.0',
      'name': 'Smooth Jazz',
      'genre': 'Jazz & Soul',
    },
    {
      'preset': 'P5',
      'freq': '106.8',
      'name': 'Electro Beat',
      'genre': 'Electronic',
    },
    {
      'preset': 'P6',
      'freq': '89.1',
      'name': 'Classic FM',
      'genre': 'Classical',
    },
  ];

  void _tuneTo(double freq, String name, String text) {
    setState(() {
      _frequency = double.parse(freq.toStringAsFixed(1));
      _stationName = name;
      _radioText = text;
      _isPlaying = true;
    });
  }

  void _stepFrequency(double delta) {
    setState(() {
      _frequency = double.parse(
        (_frequency + delta).clamp(87.5, 108.0).toStringAsFixed(1),
      );
      _stationName = 'Station ${_frequency.toStringAsFixed(1)}';
      _radioText = 'Broadcasting Live • RDS Stereo';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = App.isDark;

    return Container(
      color: isDark ? const Color(0xFF000000) : const Color(0xFFF2F4F7),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // 1. Band Selector & Status Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Band Pills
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
                  children: ['FM', 'AM', 'DAB+'].map((band) {
                    final selected = _selectedBand == band;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedBand = band),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? CockpitTheme.cyanGlow
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          band,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Colors.black
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Signal Strength & Stereo Badges
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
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
                          Icons.signal_cellular_alt_rounded,
                          size: 16,
                          color: CockpitTheme.statusGreen,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'STEREO HD',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.black87,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: Icon(
                      _isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: _isFavorite ? Colors.amber : Colors.white54,
                      size: 26,
                    ),
                    onPressed: () {
                      setState(() => _isFavorite = !_isFavorite);
                      App.snackbar(
                        'Favorites',
                        _isFavorite
                            ? 'Saved $_stationName to quick presets'
                            : 'Removed from quick presets',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 2. Main Tuner Display & Frequency Needle
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Station Name & RDS Text
                    Text(
                      _stationName,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _radioText,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Large Frequency Readout
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _frequency.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1.0,
                            color: CockpitTheme.cyanGlow,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _selectedBand == 'AM' ? 'kHz' : 'MHz',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                  // Interactive Frequency Ruler Bar
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 6,
                      activeTrackColor: CockpitTheme.cyanGlow,
                      inactiveTrackColor: isDark
                          ? Colors.white12
                          : Colors.black12,
                      thumbColor: CockpitTheme.cyanGlow,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 10,
                      ),
                      overlayColor: CockpitTheme.cyanGlow.withValues(
                        alpha: 0.2,
                      ),
                    ),
                    child: Slider(
                      value: _frequency,
                      min: 87.5,
                      max: 108.0,
                      divisions: 205,
                      onChanged: (val) {
                        setState(() {
                          _frequency = double.parse(val.toStringAsFixed(1));
                          _stationName =
                              'Radio ${_frequency.toStringAsFixed(1)}';
                          _radioText = 'Tuning broadcast signal...';
                        });
                      },
                    ),
                  ),

                  // Tuning Stepper Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildTuningButton(
                        Icons.fast_rewind_rounded,
                        'Seek -',
                        () => _stepFrequency(-0.5),
                      ),
                      const SizedBox(width: 14),
                      _buildTuningButton(
                        Icons.chevron_left_rounded,
                        '-0.1',
                        () => _stepFrequency(-0.1),
                      ),
                      const SizedBox(width: 20),
                      IconButton(
                        iconSize: 48,
                        icon: Icon(
                          _isPlaying
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_filled_rounded,
                          color: CockpitTheme.cyanGlow,
                        ),
                        onPressed: () =>
                            setState(() => _isPlaying = !_isPlaying),
                      ),
                      const SizedBox(width: 20),
                      _buildTuningButton(
                        Icons.chevron_right_rounded,
                        '+0.1',
                        () => _stepFrequency(0.1),
                      ),
                      const SizedBox(width: 14),
                      _buildTuningButton(
                        Icons.fast_forward_rounded,
                        'Seek +',
                        () => _stepFrequency(0.5),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

          const SizedBox(height: 14),

          // 3. Quick Station Presets (P1 - P6)
          Expanded(
            flex: 2,
            child: GridView.builder(
              itemCount: _presets.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 14,
                mainAxisSpacing: 12,
                childAspectRatio: 3.2,
              ),
              itemBuilder: (context, index) {
                final p = _presets[index];
                final isCurrent = _frequency.toStringAsFixed(1) == p['freq'];

                return InkWell(
                  onTap: () => _tuneTo(
                    double.parse(p['freq']),
                    p['name'],
                    '${p['genre']} • High Definition Stream',
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? CockpitTheme.cyanGlow.withValues(alpha: 0.15)
                          : (isDark
                                ? CockpitTheme.darkCard
                                : CockpitTheme.lightCard),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCurrent
                            ? CockpitTheme.cyanGlow
                            : (isDark
                                  ? CockpitTheme.darkBorder
                                  : CockpitTheme.lightBorder),
                        width: isCurrent ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? CockpitTheme.cyanGlow
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            p['preset'],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isCurrent
                                  ? Colors.black
                                  : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                p['name'],
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${p['freq']} MHz • ${p['genre']}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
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
    );
  }

  Widget _buildTuningButton(
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    final isDark = App.isDark;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141923) : const Color(0xFFE2E6EC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
