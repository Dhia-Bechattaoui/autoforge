import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:appforge/appforge.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Real, interactive in-vehicle navigation map powered by OpenStreetMap & flutter_map.
class LiveMapView extends StatefulWidget {
  const LiveMapView({super.key});

  @override
  State<LiveMapView> createState() => _LiveMapViewState();
}

class _LiveMapViewState extends State<LiveMapView> {
  final MapController _mapController = MapController();

  // Baseline vehicle location (Silicon Oasis / Downtown Expressway)
  final LatLng _vehicleLocation = const LatLng(25.1245, 55.3789);
  final LatLng _destinationLocation = const LatLng(25.1972, 55.2744);

  final List<LatLng> _superchargers = const [
    LatLng(25.1350, 55.3620),
    LatLng(25.1680, 55.3150),
    LatLng(25.2010, 55.2690),
  ];

  double _currentZoom = 13.5;
  String _activeCategory = 'ALL';

  void _recenter() {
    _mapController.move(_vehicleLocation, 14.5);
    setState(() => _currentZoom = 14.5);
  }

  void _zoomIn() {
    _currentZoom = (_currentZoom + 1).clamp(3.0, 18.0);
    _mapController.move(_mapController.camera.center, _currentZoom);
    setState(() {});
  }

  void _zoomOut() {
    _currentZoom = (_currentZoom - 1).clamp(3.0, 18.0);
    _mapController.move(_mapController.camera.center, _currentZoom);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Real OpenStreetMap Canvas with Dark Automotive Filter
        ColorFiltered(
          colorFilter: ColorFilter.matrix(
            App.isDark
                ? const [
                    -0.85, 0, 0, 0, 240, // Invert and darken colors for night driving
                    0, -0.85, 0, 0, 240,
                    0, 0, -0.85, 0, 255,
                    0, 0, 0, 1.0, 0,
                  ]
                : const [
                    1, 0, 0, 0, 0,
                    0, 1, 0, 0, 0,
                    0, 0, 1, 0, 0,
                    0, 0, 0, 1, 0,
                  ],
          ),
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _vehicleLocation,
              initialZoom: _currentZoom,
              minZoom: 3.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.autoforge.autoforge',
                maxZoom: 19,
                errorTileCallback: (tile, error, stackTrace) {
                  // Gracefully handle offline or network restrictions
                },
              ),

              // Polyline Route from Vehicle to Destination
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [
                      _vehicleLocation,
                      const LatLng(25.1450, 55.3550),
                      const LatLng(25.1680, 55.3200),
                      const LatLng(25.1850, 55.2900),
                      _destinationLocation,
                    ],
                    strokeWidth: 6.0,
                    color: CockpitTheme.cyanGlow,
                  ),
                ],
              ),

              // Supercharger Station Markers
              MarkerLayer(
                markers: _superchargers.map((coord) {
                  return Marker(
                    point: coord,
                    width: 38,
                    height: 38,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF131A26),
                        shape: BoxShape.circle,
                        border: Border.all(color: CockpitTheme.sportOrange, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black45, blurRadius: 6),
                        ],
                      ),
                      child: const Icon(
                        Icons.ev_station_rounded,
                        color: CockpitTheme.sportOrange,
                        size: 20,
                      ),
                    ),
                  );
                }).toList(),
              ),

              // Destination Marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: _destinationLocation,
                    width: 44,
                    height: 44,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: CockpitTheme.alertRed,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.flag_rounded, color: Colors.white, size: 18),
                        ),
                      ],
                    ),
                  ),

                  // Vehicle Real Position Puck Marker
                  Marker(
                    point: _vehicleLocation,
                    width: 48,
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: CockpitTheme.cyanGlow.withValues(alpha: 0.25),
                            border: Border.all(color: CockpitTheme.cyanGlow, width: 1.5),
                          ),
                        ),
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: CockpitTheme.cyanGlow,
                          ),
                          child: const Center(
                            child: Icon(Icons.navigation_rounded, color: Colors.black, size: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 2. Top-Left Turn-by-Turn Guidance Banner
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF0C1018).withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CockpitTheme.darkBorder, width: 1.5),
              boxShadow: const [
                BoxShadow(color: Colors.black54, blurRadius: 16, offset: Offset(0, 4)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: CockpitTheme.cyanGlow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.turn_right_rounded, color: Colors.black, size: 30),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'nav_next_turn'.tr,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${'nav_eta_min'.tr} • ${'nav_distance_left'.tr}',
                      style: const TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // 3. Search and Quick Category Chips
        Positioned(
          top: 16,
          right: 16,
          child: Row(
            children: [
              _QuickCategoryChip(
                icon: Icons.ev_station_rounded,
                label: '350 kW Stalls',
                isSelected: _activeCategory == 'EV',
                onTap: () => setState(() => _activeCategory = 'EV'),
              ),
              const SizedBox(width: 8),
              _QuickCategoryChip(
                icon: Icons.local_cafe_rounded,
                label: 'Coffee',
                isSelected: _activeCategory == 'COFFEE',
                onTap: () => setState(() => _activeCategory = 'COFFEE'),
              ),
              const SizedBox(width: 8),
              _QuickCategoryChip(
                icon: Icons.local_parking_rounded,
                label: 'Parking',
                isSelected: _activeCategory == 'PARKING',
                onTap: () => setState(() => _activeCategory = 'PARKING'),
              ),
            ],
          ),
        ),

        // 4. Map Control Floating Actions (Recenter, Zoom In, Zoom Out)
        Positioned(
          bottom: 24,
          right: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MapFloatingButton(
                icon: Icons.my_location_rounded,
                onTap: _recenter,
                tooltip: 'Recenter on Vehicle',
              ),
              const SizedBox(height: 12),
              _MapFloatingButton(
                icon: Icons.add_rounded,
                onTap: _zoomIn,
                tooltip: 'Zoom In',
              ),
              const SizedBox(height: 8),
              _MapFloatingButton(
                icon: Icons.remove_rounded,
                onTap: _zoomOut,
                tooltip: 'Zoom Out',
              ),
            ],
          ),
        ),

        // 5. Speed Limit Sign (Standard European / Middle East circular sign)
        Positioned(
          bottom: 24,
          left: 20,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE53935), width: 4),
              boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8)],
            ),
            child: const Center(
              child: Text(
                '120',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickCategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _QuickCategoryChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? CockpitTheme.cyanGlow : const Color(0xFF0C1018).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? CockpitTheme.cyanGlow : CockpitTheme.darkBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.black : Colors.white70),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapFloatingButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _MapFloatingButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF0C1018).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CockpitTheme.darkBorder, width: 1.2),
          boxShadow: const [
            BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
