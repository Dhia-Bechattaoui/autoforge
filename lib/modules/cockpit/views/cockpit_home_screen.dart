import 'dart:async';
import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';
import '../../cluster/views/cluster_view.dart';
import '../../navigation/views/navigation_view.dart';
import '../../climate/views/climate_view.dart';
import '../../media/views/media_view.dart';
import '../../diagnostics/views/diagnostics_view.dart';

/// The master digital cockpit shell containing the top status bar,
/// the left vertical navigation dock, and the active module viewport.
class CockpitHomeScreen extends StatefulWidget {
  const CockpitHomeScreen({super.key});

  @override
  State<CockpitHomeScreen> createState() => _CockpitHomeScreenState();
}

class _CockpitHomeScreenState extends State<CockpitHomeScreen> {
  late String _currentTimeString;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    if (mounted) {
      setState(() => _currentTimeString = '$hour:$minute');
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _toggleLanguage() {
    final currentLocale = AppLocalization.instance.locale;
    final newLocale = currentLocale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    AppLocalization.instance.setLocale(newLocale);
  }

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Glanceable Infotainment Status Bar
            _buildStatusBar(controller),

            // 2. Main Body: Left Dock + Viewport
            Expanded(
              child: Row(
                children: [
                  // Left Vertical Touch Navigation Dock
                  _buildLeftDock(controller),

                  // Active Screen Module Viewport
                  Expanded(
                    child: Watch((_) {
                      final tabIndex = controller.activeTabIndex.value;
                      return IndexedStack(
                        index: tabIndex,
                        children: const [
                          ClusterView(),
                          NavigationView(),
                          ClimateView(),
                          MediaView(),
                          DiagnosticsView(),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(TelemetryController controller) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: App.isDark ? CockpitTheme.darkSurface : CockpitTheme.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Vehicle Ready State & Brand
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: CockpitTheme.statusGreen.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6.r,
                      height: 6.r,
                      decoration: const BoxDecoration(
                        color: CockpitTheme.statusGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    6.gapX,
                    Text(
                      'ready'.tr,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: CockpitTheme.statusGreen,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              16.gapX,
              Text(
                'app_name'.tr,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: App.isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),

          // Center: Time & Outside Temperature
          Row(
            children: [
              Icon(Icons.wb_sunny_outlined, size: 16.r, color: CockpitTheme.sportOrange),
              6.gapX,
              Text(
                '24°C',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: App.isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              16.gapX,
              Text(
                _currentTimeString,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: App.isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),

          // Right: Online connectivity, Theme Toggle & Language Switch
          Row(
            children: [
              // Online / Connectivity Observable
              Watch((_) {
                final isOnline = App.isOnline.value;
                return Row(
                  children: [
                    Icon(
                      isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                      size: 18.r,
                      color: isOnline ? CockpitTheme.cyanGlow : Colors.grey,
                    ),
                    6.gapX,
                    Text(
                      isOnline ? 'LTE 5G' : 'Offline',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: App.isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                );
              }),

              16.gapX,

              // Language Switch Button (English / Arabic)
              InkWell(
                onTap: _toggleLanguage,
                borderRadius: BorderRadius.circular(8.r),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: CockpitTheme.cyanGlow.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    AppLocalization.instance.locale.languageCode == 'ar' ? 'English' : 'العربية',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: CockpitTheme.cyanGlow,
                    ),
                  ),
                ),
              ),

              12.gapX,

              // Day / Night Mode Switch Button
              IconButton(
                iconSize: 20.r,
                icon: Icon(
                  App.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: CockpitTheme.cyanGlow,
                ),
                onPressed: () => App.toggleTheme(),
                tooltip: 'Toggle Theme',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeftDock(TelemetryController controller) {
    return Container(
      width: 76.w,
      decoration: BoxDecoration(
        color: App.isDark ? CockpitTheme.darkSurface : CockpitTheme.lightSurface,
        border: Border(
          right: BorderSide(
            color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
          ),
        ),
      ),
      child: Watch((_) {
        final current = controller.activeTabIndex.value;
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _DockIconItem(
              icon: Icons.speed_rounded,
              label: 'nav_cluster'.tr,
              isSelected: current == 0,
              onTap: () => controller.activeTabIndex.value = 0,
            ),
            _DockIconItem(
              icon: Icons.map_rounded,
              label: 'nav_navigation'.tr,
              isSelected: current == 1,
              onTap: () => controller.activeTabIndex.value = 1,
            ),
            _DockIconItem(
              icon: Icons.air_rounded,
              label: 'nav_climate'.tr,
              isSelected: current == 2,
              onTap: () => controller.activeTabIndex.value = 2,
            ),
            _DockIconItem(
              icon: Icons.music_note_rounded,
              label: 'nav_media'.tr,
              isSelected: current == 3,
              onTap: () => controller.activeTabIndex.value = 3,
            ),
            _DockIconItem(
              icon: Icons.tune_rounded,
              label: 'nav_diagnostics'.tr,
              isSelected: current == 4,
              onTap: () => controller.activeTabIndex.value = 4,
            ),
          ],
        );
      }),
    );
  }
}

class _DockIconItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DockIconItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: 60.r,
        height: 60.r,
        decoration: BoxDecoration(
          color: isSelected
              ? CockpitTheme.cyanGlow.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected ? CockpitTheme.cyanGlow : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 26.r,
              color: isSelected
                  ? CockpitTheme.cyanGlow
                  : (App.isDark ? Colors.white60 : Colors.black54),
            ),
            4.gapY,
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? CockpitTheme.cyanGlow
                    : (App.isDark ? Colors.white54 : Colors.black54),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
