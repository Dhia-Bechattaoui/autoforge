import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/theme/cockpit_theme.dart';

/// In-Car Automotive Web Browser.
///
/// Designed with automotive safety interlocks, high-contrast readability,
/// and quick-access bookmarks for owner manuals, charging networks, and road weather.
class CarBrowserView extends StatefulWidget {
  const CarBrowserView({super.key});

  @override
  State<CarBrowserView> createState() => _CarBrowserViewState();
}

class _CarBrowserViewState extends State<CarBrowserView> {
  final TextEditingController _urlController = TextEditingController(
    text: 'https://manual.autoforge.internal/ev-specs',
  );
  String _pageTitle =
      'AutoForge Model GT — Interactive Owner Manual & High-Voltage Architecture';
  String _activeSnippet =
      'Dual-Motor All-Wheel Drive with SiC Inverter (Silicon Carbide). Peak output: 450 kW (603 hp), 0-100 km/h in 3.1 seconds. 800V High-Voltage Architecture supporting up to 350 kW DC Ultra-Fast Charging (10% to 80% in 18 minutes). Active thermal battery conditioning automatically pre-heats pack when navigating to Supercharger stations.';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _bookmarks = [
    {
      'title': 'Vehicle Manual',
      'url': 'https://manual.autoforge.internal/ev-specs',
      'icon': Icons.menu_book_rounded,
      'summary': 'Interactive digital owner guide, fuse diagrams, and warranty service intervals.',
    },
    {
      'title': 'ChargePoint Hub',
      'url': 'https://chargenetwork.org/live-chargers',
      'icon': Icons.ev_station_rounded,
      'summary': 'Live real-time status of 350kW CCS2 and NACS fast chargers on current route.',
    },
    {
      'title': 'Highway Radar',
      'url': 'https://weather.noaa.gov/highway-alerts',
      'icon': Icons.thunderstorm_rounded,
      'summary': 'Severe crosswind alerts, road surface temperature, and precipitation radar.',
    },
    {
      'title': 'EV Fleet News',
      'url': 'https://electrek.co/latest',
      'icon': Icons.newspaper_rounded,
      'summary': 'Automotive software updates, OTA release notes, and electric mobility updates.',
    },
  ];

  void _loadUrl(String url, String title, String snippet) {
    setState(() {
      _isLoading = true;
      _urlController.text = url;
      _pageTitle = title;
      _activeSnippet = snippet;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = App.isDark;

    return Container(
      color: isDark ? const Color(0xFF000000) : const Color(0xFFF2F4F7),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // 1. Browser Navigation & URL Bar
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                onPressed: () {},
                color: isDark ? Colors.white54 : Colors.black54,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                onPressed: () {},
                color: isDark ? Colors.white54 : Colors.black54,
              ),
              IconButton(
                icon: Icon(
                  _isLoading ? Icons.close_rounded : Icons.refresh_rounded,
                  size: 20,
                ),
                onPressed: () {
                  setState(() => _isLoading = !_isLoading);
                  if (_isLoading) {
                    Future.delayed(const Duration(milliseconds: 400), () {
                      if (mounted) setState(() => _isLoading = false);
                    });
                  }
                },
                color: isDark ? Colors.white70 : Colors.black87,
              ),
              const SizedBox(width: 8),

              // Omnibox URL Bar
              Expanded(
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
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
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        size: 15,
                        color: CockpitTheme.statusGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _urlController,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? Colors.white : Colors.black87,
                            fontFamily: 'monospace',
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onSubmitted: (val) {
                            _loadUrl(
                              val,
                              'Web Search: $val',
                              'Retrieving requested automotive web document...',
                            );
                          },
                        ),
                      ),
                      if (_isLoading)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: CockpitTheme.cyanGlow,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Safety Mode Indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: CockpitTheme.cyanGlow.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: CockpitTheme.cyanGlow.withValues(alpha: 0.3),
                  ),
                ),
                child: const Text(
                  'SAFE GLANCE',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: CockpitTheme.cyanGlow,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2. Active Web Page Viewport
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _pageTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'HTTPS 256-BIT',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: CockpitTheme.statusGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24, thickness: 1),
                    Text(
                      _activeSnippet,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF07090E)
                            : const Color(0xFFE2E6EC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? CockpitTheme.darkBorder
                              : CockpitTheme.lightBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: CockpitTheme.cyanGlow,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'AutoForge In-Car Web Runtime incorporates strict crash-prevention isolation, sandboxed WebKit rendering, and automatic input silencing when vehicle speed exceeds 5 km/h.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // 3. Quick Automotive Bookmarks
          Expanded(
            flex: 2,
            child: GridView.builder(
              itemCount: _bookmarks.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 12,
                childAspectRatio: 3.5,
              ),
              itemBuilder: (context, index) {
                final b = _bookmarks[index];
                return InkWell(
                  onTap: () => _loadUrl(b['url'], b['title'], b['summary']),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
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
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: CockpitTheme.cyanGlow.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            b['icon'] as IconData,
                            color: CockpitTheme.cyanGlow,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                b['title'],
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                b['summary'],
                                style: TextStyle(
                                  fontSize: 11,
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
}
