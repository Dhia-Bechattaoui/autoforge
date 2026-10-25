import 'dart:async';

import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Automotive Left Side Rail (Standard in Apple CarPlay, Android Auto Coolwalk & AAOS).
///
/// Top: Time, Date, 5G Cellular Signal, Battery SoC Level.
/// Middle: Pinned & Recently Opened App Icons (Taskbar style).
/// Bottom: Multi-App Dashboard vs. Legacy App Grid layout toggle.
class AutomotiveLeftRail extends StatefulWidget {
  final TelemetryController controller;
  final String activeViewMode; // 'DASHBOARD', 'GRID', or specific app ID
  final ValueChanged<String> onViewModeChanged;

  const AutomotiveLeftRail({  
    super.key,
    required this.controller,
    required this.activeViewMode,
    required this.onViewModeChanged,
  });

  @override
  State<AutomotiveLeftRail> createState() => _AutomotiveLeftRailState();
}

class _AutomotiveLeftRailState extends State<AutomotiveLeftRail> {
  late String _timeStr;
  late String _dateStr;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _updateClock();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
  }

  void _updateClock() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    if (mounted) {
      setState(() {
        _timeStr = '$h:$m';
        _dateStr =
            '${days[now.weekday - 1]} ${now.day} ${months[now.month - 1]}';
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGrid = widget.activeViewMode == 'GRID';

    return Container(
      width: 88,
      decoration: BoxDecoration(
        color: App.isDark ? const Color(0xFF07090E) : const Color(0xFFE8ECF2),
        border: Border(
          right: BorderSide(
            color: App.isDark
                ? CockpitTheme.darkBorder
                : CockpitTheme.lightBorder,
            width: 1.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // ==========================================
            // 1. TOP SECTION: Time, Date, Signal, Battery
            // ==========================================
            _buildTopStatus(),

            const SizedBox(height: 14),
            Divider(
              height: 1,
              indent: 14,
              endIndent: 14,
              color: App.isDark ? Colors.white12 : Colors.black12,
            ),
            const SizedBox(height: 12),

            // ==========================================
            // 2. MIDDLE SECTION: Pinned / Recent App Dock
            // ==========================================
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RailAppIcon(
                    icon: Icons.map_rounded,
                    label: 'Map',
                    isSelected:
                        widget.activeViewMode == 'APP_MAP' ||
                        widget.activeViewMode == 'DASHBOARD',
                    gradient: const [Color(0xFF00C6FF), Color(0xFF0072FF)],
                    onTap: () => widget.onViewModeChanged('DASHBOARD'),
                  ),
                  const SizedBox(height: 12),
                  _RailAppIcon(
                    icon: Icons.music_note_rounded,
                    label: 'Music',
                    isSelected: widget.activeViewMode == 'APP_MEDIA',
                    gradient: const [Color(0xFFFF0844), Color(0xFFFFB199)],
                    onTap: () => widget.onViewModeChanged('APP_MEDIA'),
                  ),
                  const SizedBox(height: 12),
                  _RailAppIcon(
                    icon: Icons.speed_rounded,
                    label: 'Cluster',
                    isSelected: widget.activeViewMode == 'APP_CLUSTER',
                    gradient: const [Color(0xFFF857A6), Color(0xFFFF5858)],
                    onTap: () => widget.onViewModeChanged('APP_CLUSTER'),
                  ),
                  const SizedBox(height: 12),
                  _RailAppIcon(
                    icon: Icons.directions_car_filled_rounded,
                    label: 'Car',
                    isSelected: widget.activeViewMode == 'APP_CAR',
                    gradient: const [Color(0xFF11998E), Color(0xFF38EF7D)],
                    onTap: () => widget.onViewModeChanged('APP_CAR'),
                  ),
                  const SizedBox(height: 12),
                  _RailAppIcon(
                    icon: Icons.electric_bolt_rounded,
                    label: 'OBD',
                    isSelected: widget.activeViewMode == 'APP_OBD',
                    gradient: const [Color(0xFF7F00FF), Color(0xFFE100FF)],
                    onTap: () => widget.onViewModeChanged('APP_OBD'),
                  ),
                ],
              ),
            ),

            // ==========================================
            // 3. BOTTOM SECTION: Layout View Switcher
            // ==========================================
            Divider(
              height: 1,
              indent: 14,
              endIndent: 14,
              color: App.isDark ? Colors.white12 : Colors.black12,
            ),
            const SizedBox(height: 12),

            _buildLayoutSwitcher(isGrid),

            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildTopStatus() {
    return Column(
      children: [
        // Time
        Text(
          _timeStr,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            color: App.isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 2),

        // Date
        Text(
          _dateStr,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: App.isDark ? Colors.white60 : Colors.black54,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),

        // 5G Signal Bars Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _SignalBar(height: 4, isFilled: true),
                _SignalBar(height: 7, isFilled: true),
                _SignalBar(height: 10, isFilled: true),
                _SignalBar(height: 13, isFilled: true),
              ],
            ),
            const SizedBox(width: 4),
            Text(
              '5G',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: CockpitTheme.cyanGlow,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Battery SoC Level Indicator
        Watch((_) {
          final battery = widget.controller.batteryLevel.value;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 22,
                height: 11,
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: battery > 20
                        ? CockpitTheme.statusGreen
                        : CockpitTheme.alertRed,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: (17 * (battery / 100.0)).clamp(2.0, 17.0),
                      decoration: BoxDecoration(
                        color: battery > 20
                            ? CockpitTheme.statusGreen
                            : CockpitTheme.alertRed,
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$battery%',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                  color: battery > 20
                      ? CockpitTheme.statusGreen
                      : CockpitTheme.alertRed,
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildLayoutSwitcher(bool isGrid) {
    return InkWell(
      onTap: () {
        if (isGrid) {
          widget.onViewModeChanged('DASHBOARD');
        } else {
          widget.onViewModeChanged('GRID');
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: isGrid
              ? CockpitTheme.cyanGlow
              : (App.isDark ? const Color(0xFF141A26) : Colors.white),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isGrid
                ? CockpitTheme.cyanGlow
                : (App.isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isGrid
                  ? CockpitTheme.cyanGlow.withValues(alpha: 0.35)
                  : Colors.black26,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: isGrid
              ? const Icon(
                  Icons.dashboard_rounded,
                  color: Colors.black,
                  size: 26,
                )
              : const Icon(Icons.apps_rounded, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}

class _RailAppIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _RailAppIcon({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Active Indicator Pill (left edge)
          if (isSelected)
            Positioned(
              left: 0,
              child: Container(
                width: 3.5,
                height: 32,
                decoration: BoxDecoration(
                  color: CockpitTheme.cyanGlow,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CockpitTheme.cyanGlow.withValues(alpha: 0.8),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),

          // Squircle App Icon Container (CarPlay / AAOS Style)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isSelected
                    ? gradient
                    : [const Color(0xFF1B2230), const Color(0xFF101520)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.8)
                    : Colors.white12,
                width: isSelected ? 1.5 : 1.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: gradient.first.withValues(alpha: 0.4),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              size: 24,
              color: isSelected ? Colors.white : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalBar extends StatelessWidget {
  final double height;
  final bool isFilled;

  const _SignalBar({required this.height, required this.isFilled});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2.5,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: isFilled ? Colors.white : Colors.white24,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}
