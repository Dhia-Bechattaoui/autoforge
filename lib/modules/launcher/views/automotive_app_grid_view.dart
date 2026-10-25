import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Legacy Automotive Application Grid Launcher (CarPlay / Android Auto App Drawer).
///
/// Displays all in-vehicle applications in a tactile, high-contrast squircle icon grid.
class AutomotiveAppGridView extends StatelessWidget {
  final ValueChanged<String> onSelectApp;

  const AutomotiveAppGridView({super.key, required this.onSelectApp});

  @override
  Widget build(BuildContext context) {
    final apps = [
      _CarAppItem(
        id: 'APP_MAP',
        title: 'Navigation',
        subtitle: 'Live Maps & GPS',
        icon: Icons.map_rounded,
        gradient: const [Color(0xFF0072FF), Color(0xFF00C6FF)],
      ),
      _CarAppItem(
        id: 'APP_MEDIA',
        title: 'Media Player',
        subtitle: 'Bluetooth & Hi-Fi',
        icon: Icons.music_note_rounded,
        gradient: const [Color(0xFFFF0844), Color(0xFFFFB199)],
      ),
      _CarAppItem(
        id: 'APP_CLUSTER',
        title: 'Digital Cluster',
        subtitle: 'Gauges & ADAS',
        icon: Icons.speed_rounded,
        gradient: const [Color(0xFFF857A6), Color(0xFFFF5858)],
      ),
      _CarAppItem(
        id: 'APP_CAR',
        title: 'Vehicle Body',
        subtitle: 'Doors, Lights, Lids',
        icon: Icons.directions_car_filled_rounded,
        gradient: const [Color(0xFF11998E), Color(0xFF38EF7D)],
      ),
      _CarAppItem(
        id: 'APP_OBD',
        title: 'OBD-II Telemetry',
        subtitle: 'SAE J1979 & DTCs',
        icon: Icons.electric_bolt_rounded,
        gradient: const [Color(0xFF7F00FF), Color(0xFFE100FF)],
      ),
      _CarAppItem(
        id: 'APP_CLIMATE',
        title: 'Climate HVAC',
        subtitle: 'Dual-Zone Air & Seats',
        icon: Icons.air_rounded,
        gradient: const [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
      ),
      _CarAppItem(
        id: 'APP_PHONE',
        title: 'Phone & Calls',
        subtitle: 'Hands-Free Dialing',
        icon: Icons.phone_in_talk_rounded,
        gradient: const [Color(0xFF00B09B), Color(0xFF96C93D)],
      ),
      _CarAppItem(
        id: 'APP_RADIO',
        title: 'Radio & Tuner',
        subtitle: 'FM / DAB+ Stations',
        icon: Icons.radio_rounded,
        gradient: const [Color(0xFFF2994A), Color(0xFFF2C94C)],
      ),
      _CarAppItem(
        id: 'APP_SETTINGS',
        title: 'Settings',
        subtitle: 'Profiles & Language',
        icon: Icons.settings_rounded,
        gradient: const [Color(0xFF434343), Color(0xFF000000)],
      ),
      _CarAppItem(
        id: 'APP_THEATER',
        title: 'Theater',
        subtitle: 'Video When Parked',
        icon: Icons.smart_display_rounded,
        gradient: const [Color(0xFFE50914), Color(0xFFB81D24)],
      ),
      _CarAppItem(
        id: 'APP_BROWSER',
        title: 'Web Browser',
        subtitle: 'Internet Access',
        icon: Icons.public_rounded,
        gradient: const [Color(0xFF2980B9), Color(0xFF6DD5FA)],
      ),
      _CarAppItem(
        id: 'APP_FILES',
        title: 'USB Drive',
        subtitle: 'Files & Dashcam',
        icon: Icons.usb_rounded,
        gradient: const [Color(0xFF3A6073), Color(0xFF16222F)],
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      child: GridView.builder(
        itemCount: apps.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 20,
          mainAxisSpacing: 18,
          childAspectRatio: 2.1,
        ),
        itemBuilder: (context, index) {
          final app = apps[index];
          return _AppGridTile(
            app: app,
            onTap: () => onSelectApp(app.id),
          );
        },
      ),
    );
  }
}

class _CarAppItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;

  const _CarAppItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}

class _AppGridTile extends StatelessWidget {
  final _CarAppItem app;
  final VoidCallback onTap;

  const _AppGridTile({required this.app, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            // Squircle Gradient Icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: LinearGradient(
                  colors: app.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: app.gradient.first.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(app.icon, color: Colors.white, size: 26),
              ),
            ),
            const SizedBox(width: 14),

            // App Title and Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    app.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: App.isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    app.subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: App.isDark ? Colors.white54 : Colors.black54,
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
  }
}
