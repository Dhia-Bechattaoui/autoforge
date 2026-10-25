import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';
import '../widgets/automotive_left_rail.dart';
import '../widgets/bottom_automotive_dock.dart';
import '../../launcher/views/automotive_dashboard_view.dart';
import '../../launcher/views/automotive_app_grid_view.dart';
import '../../cluster/views/cluster_view.dart';
import '../../vehicle/views/vehicle_controls_view.dart';
import '../../map/views/live_map_view.dart';
import '../../climate/views/climate_view.dart';
import '../../media/views/automotive_media_view.dart';
import '../../diagnostics/views/obd_diagnostics_view.dart';
import '../../phone/views/phone_dialer_view.dart';
import '../../settings/views/car_settings_view.dart';
import '../../radio/views/radio_tuner_view.dart';
import '../../theater/views/car_theater_view.dart';
import '../../browser/views/car_browser_view.dart';
import '../../dashcam/views/dashcam_files_view.dart';

/// Master Automotive Cockpit Shell.
///
/// Features the Left System Rail (Time, Date, 5G, Battery, Recent Apps, Layout Switcher),
/// the Central Display (Multi-Widget Dashboard, Legacy App Grid, or Fullscreen Apps),
/// and the Persistent Bottom HVAC Dock.
class CockpitHomeScreen extends StatefulWidget {
  const CockpitHomeScreen({super.key});

  @override
  State<CockpitHomeScreen> createState() => _CockpitHomeScreenState();
}

class _CockpitHomeScreenState extends State<CockpitHomeScreen> {
  // 'DASHBOARD', 'GRID', 'APP_CLUSTER', 'APP_CAR', 'APP_MAP', 'APP_CLIMATE', 'APP_MEDIA', 'APP_OBD'
  String _activeViewMode = 'DASHBOARD';

  void _setViewMode(String mode) {
    setState(() => _activeViewMode = mode);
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
      body: Row(
        children: [
          // ==========================================
          // 1. LEFT SIDE: Automotive Rail Toolbar
          // ==========================================
          AutomotiveLeftRail(
            controller: controller,
            activeViewMode: _activeViewMode,
            onViewModeChanged: _setViewMode,
          ),

          // ==========================================
          // 2. RIGHT SIDE: Main Display & Bottom Dock
          // ==========================================
          Expanded(
            child: Column(
              children: [
                // Top Status Bar
                _buildTopBar(controller),

                // Main Viewport (Dashboard, Grid, or Specific App)
                Expanded(child: _buildMainViewport(controller)),

                // Persistent Bottom Automotive Dock
                BottomAutomotiveDock(controller: controller),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(TelemetryController controller) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: App.isDark ? const Color(0xFF07090E) : const Color(0xFFE8ECF2),
        border: Border(
          bottom: BorderSide(
            color: App.isDark
                ? CockpitTheme.darkBorder
                : CockpitTheme.lightBorder,
          ),
        ),
      ),
      child: Watch((_) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left: Ready status & Active Mode Breadcrumb
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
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
                  _formatBreadcrumbTitle(),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    color: App.isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),

            // Right: Drive Mode, Weather, Language & Theme Switch
            Row(
              children: [
                // Drive Mode Chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: CockpitTheme.cyanGlow.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: CockpitTheme.cyanGlow.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    controller.driveMode.value.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: CockpitTheme.cyanGlow,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Outside Temperature
                Row(
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      size: 15,
                      color: CockpitTheme.sportOrange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '24°C',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: App.isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 14),

                // Language Switch (0ms hot-swap with BiDi isolation)
                InkWell(
                  onTap: _toggleLanguage,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      AppLocalization.instance.locale.languageCode == 'ar'
                          ? 'English'
                          : 'العربية',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: CockpitTheme.cyanGlow,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Theme Switcher
                IconButton(
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    App.isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    color: CockpitTheme.cyanGlow,
                  ),
                  onPressed: () => App.toggleTheme(),
                  tooltip: 'Toggle Theme',
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMainViewport(TelemetryController controller) {
    switch (_activeViewMode) {
      case 'DASHBOARD':
        return AutomotiveDashboardView(
          controller: controller,
          onOpenApp: _setViewMode,
        );
      case 'GRID':
        return AutomotiveAppGridView(onSelectApp: _setViewMode);
      case 'APP_CLUSTER':
        return const ClusterView();
      case 'APP_CAR':
        return const VehicleControlsView();
      case 'APP_MAP':
        return const LiveMapView();
      case 'APP_CLIMATE':
        return const ClimateView();
      case 'APP_MEDIA':
        return const AutomotiveMediaView();
      case 'APP_OBD':
        return const ObdDiagnosticsView();
      case 'APP_PHONE':
        return const PhoneDialerView();
      case 'APP_SETTINGS':
        return const CarSettingsView();
      case 'APP_RADIO':
        return const RadioTunerView();
      case 'APP_THEATER':
        return const CarTheaterView();
      case 'APP_BROWSER':
        return const CarBrowserView();
      case 'APP_FILES':
        return const DashcamFilesView();
      default:
        return AutomotiveDashboardView(
          controller: controller,
          onOpenApp: _setViewMode,
        );
    }
  }

  String _formatBreadcrumbTitle() {
    switch (_activeViewMode) {
      case 'DASHBOARD':
        return 'AutoForge • Multi-App Dashboard';
      case 'GRID':
        return 'AutoForge • Application Drawer';
      case 'APP_CLUSTER':
        return 'AutoForge • Digital Instrument Cluster';
      case 'APP_CAR':
        return 'AutoForge • Vehicle Body & Controls';
      case 'APP_MAP':
        return 'AutoForge • Navigation System';
      case 'APP_CLIMATE':
        return 'AutoForge • Climate HVAC';
      case 'APP_MEDIA':
        return 'AutoForge • Media & Soundstage';
      case 'APP_OBD':
        return 'AutoForge • SAE J1979 OBD-II Diagnostics';
      case 'APP_PHONE':
        return 'AutoForge • Hands-Free Phone';
      case 'APP_SETTINGS':
        return 'AutoForge • System Settings & Profiles';
      case 'APP_RADIO':
        return 'AutoForge • FM & DAB+ Radio Tuner';
      case 'APP_THEATER':
        return 'AutoForge • Theater & Video Streaming';
      case 'APP_BROWSER':
        return 'AutoForge • In-Car Web Browser';
      case 'APP_FILES':
        return 'AutoForge • Dashcam & Sentry USB Media';
      default:
        return 'AutoForge Cockpit';
    }
  }
}
