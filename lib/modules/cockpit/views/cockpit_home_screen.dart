import 'dart:async';
import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';
import '../../cluster/views/cluster_view.dart';
import '../../vehicle/views/vehicle_controls_view.dart';
import '../../map/views/live_map_view.dart';
import '../../climate/views/climate_view.dart';
import '../../media/views/automotive_media_view.dart';
import '../../diagnostics/views/obd_diagnostics_view.dart';
import '../widgets/bottom_automotive_dock.dart';

/// The master automotive digital cockpit shell.
///
/// Features a glanceable top status bar, full-screen module viewport,
/// and the persistent bottom automotive control dock.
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
            // 1. Top Glanceable Automotive Status Bar
            _buildStatusBar(controller),

            // 2. Active Screen Module Viewport
            Expanded(
              child: Watch((_) {
                final tabIndex = controller.activeTabIndex.value;
                return IndexedStack(
                  index: tabIndex,
                  children: const [
                    ClusterView(),
                    VehicleControlsView(),
                    LiveMapView(),
                    ClimateView(),
                    AutomotiveMediaView(),
                    ObdDiagnosticsView(),
                  ],
                );
              }),
            ),

            // 3. Persistent Bottom Automotive Control Bar (Tesla / Polestar / MBUX)
            BottomAutomotiveDock(controller: controller),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(TelemetryController controller) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: App.isDark ? CockpitTheme.darkSurface : CockpitTheme.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
          ),
        ),
      ),
      child: Watch((_) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Vehicle Ready & Brand Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: CockpitTheme.statusGreen.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: CockpitTheme.statusGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'ready'.tr,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: CockpitTheme.statusGreen,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'app_name'.tr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: App.isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),

            // Center: Live Clock & Outside Weather
            Row(
              children: [
                const Icon(Icons.wb_sunny_outlined, size: 16, color: CockpitTheme.sportOrange),
                const SizedBox(width: 6),
                Text(
                  '24°C',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: App.isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  _currentTimeString,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: App.isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),

            // Right: Connectivity, Language Toggle, Drive Mode & Theme Switch
            Row(
              children: [
                // Connectivity status
                Row(
                  children: [
                    Icon(
                      App.isOnline.value ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                      size: 18,
                      color: App.isOnline.value ? CockpitTheme.cyanGlow : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      App.isOnline.value ? '5G LTE' : 'OFFLINE',
                      style: TextStyle(
                        fontSize: 11,
                        color: App.isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 16),

                // Language Switcher (0ms hot-swap with BiDi isolation)
                InkWell(
                  onTap: _toggleLanguage,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: CockpitTheme.cyanGlow.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      AppLocalization.instance.locale.languageCode == 'ar' ? 'English' : 'العربية',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: CockpitTheme.cyanGlow,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Day / Night Mode Switch
                IconButton(
                  iconSize: 20,
                  icon: Icon(
                    App.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: CockpitTheme.cyanGlow,
                  ),
                  onPressed: () => App.toggleTheme(),
                  tooltip: 'Toggle Day/Night Mode',
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
