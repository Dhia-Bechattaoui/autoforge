import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/graphics/car_3d_engine.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';
import '../widgets/interactive_car_canvas.dart';

/// Comprehensive Vehicle Controls & Dynamics Screen.
class VehicleControlsView extends StatefulWidget {
  const VehicleControlsView({super.key});

  @override
  State<VehicleControlsView> createState() => _VehicleControlsViewState();
}

class _VehicleControlsViewState extends State<VehicleControlsView> {
  bool _is3DView = true;

  Widget _buildToggleChip(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? CockpitTheme.cyanGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.black : Colors.white70,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Left: Real 3D Vehicle Model / Interactive Body Canvas
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _is3DView ? Icons.view_in_ar_rounded : Icons.layers_rounded,
                            size: 18,
                            color: CockpitTheme.cyanGlow,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _is3DView ? 'Real-Time 3D Vehicle Model' : 'Vehicle Schematic',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildToggleChip('3D MODEL', _is3DView, () => setState(() => _is3DView = true)),
                            const SizedBox(width: 4),
                            _buildToggleChip('SCHEMATIC', !_is3DView, () => setState(() => _is3DView = false)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _is3DView
                        ? Watch((_) => InteractiveCar3DView(
                              isBraking: controller.powerKw.value < -2.0,
                              headlightsOn: controller.exteriorLightMode.value != 'OFF',
                              hazardsOn: controller.hazardsOn.value,
                              initialYaw: 0.75, // 3/4 Isometric stance
                              initialPitch: 0.18,
                            ))
                        : InteractiveCarCanvas(controller: controller),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Right: Dynamics, Lights, and Suspension Controls
          Expanded(
            flex: 5,
            child: Watch((_) {
              return ListView(
                children: [
                  // 1. Exterior Lights Segmented Control
                  _ControlCard(
                    title: 'Exterior Lights',
                    icon: Icons.lightbulb_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: ['OFF', 'PARKING', 'ON', 'AUTO'].map((mode) {
                            final isSel = controller.exteriorLightMode.value == mode;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: InkWell(
                                  onTap: () => controller.exteriorLightMode.value = mode,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isSel ? CockpitTheme.cyanGlow : Colors.white10,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        mode,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isSel ? Colors.black : Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _ToggleOption(
                              label: 'High Beams',
                              isActive: controller.highBeamsOn.value,
                              onTap: () => controller.toggleHighBeams(),
                            ),
                            const SizedBox(width: 10),
                            _ToggleOption(
                              label: 'Fog Lights',
                              isActive: controller.fogLightsOn.value,
                              onTap: () => controller.toggleFogLights(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. Ambient Lighting Palette Selector
                  _ControlCard(
                    title: 'Cabin Ambient Lighting',
                    icon: Icons.palette_rounded,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(5, (index) {
                        final colors = [
                          CockpitTheme.cyanGlow,
                          CockpitTheme.electricViolet,
                          CockpitTheme.sportOrange,
                          CockpitTheme.alertRed,
                          CockpitTheme.statusGreen,
                        ];
                        final names = ['Cyan', 'Violet', 'Amber', 'Crimson', 'Emerald'];
                        final isSel = controller.ambientColorIndex.value == index;

                        return InkWell(
                          onTap: () => controller.setAmbientColor(index),
                          borderRadius: BorderRadius.circular(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: colors[index],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSel ? Colors.white : Colors.transparent,
                                    width: 3,
                                  ),
                                  boxShadow: isSel
                                      ? [
                                          BoxShadow(
                                            color: colors[index].withValues(alpha: 0.6),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                names[index],
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                  color: isSel ? Colors.white : Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. Driving Dynamics & Steering Feel
                  _ControlCard(
                    title: 'Driving Dynamics',
                    icon: Icons.tune_rounded,
                    child: Column(
                      children: [
                        _PillSelectorRow(
                          label: 'Acceleration',
                          options: const ['Chill', 'Standard', 'Insane'],
                          selected: controller.accelerationMode.value,
                          onSelected: (val) => controller.accelerationMode.value = val,
                        ),
                        const SizedBox(height: 10),
                        _PillSelectorRow(
                          label: 'Steering Feel',
                          options: const ['Comfort', 'Standard', 'Sport'],
                          selected: controller.steeringMode.value,
                          onSelected: (val) => controller.steeringMode.value = val,
                        ),
                        const SizedBox(height: 10),
                        _PillSelectorRow(
                          label: 'Stopping Mode',
                          options: const ['Creep', 'Roll', 'Hold'],
                          selected: controller.stoppingMode.value,
                          onSelected: (val) => controller.stoppingMode.value = val,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Save Settings Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CockpitTheme.cyanGlow,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => controller.saveSettingsToStorage(),
                    icon: const Icon(Icons.save_rounded),
                    label: const Text(
                      'Save Settings to AppStorage',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ControlCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ControlCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: CockpitTheme.cyanGlow),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? CockpitTheme.cyanGlow.withValues(alpha: 0.2)
                : Colors.white10,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive ? CockpitTheme.cyanGlow : Colors.transparent,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isActive ? CockpitTheme.cyanGlow : Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillSelectorRow extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const _PillSelectorRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: Colors.white70),
          ),
        ),
        Expanded(
          child: Row(
            children: options.map((opt) {
              final isSel = opt == selected;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    onTap: () => onSelected(opt),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: isSel ? CockpitTheme.cyanGlow : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          opt,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            color: isSel ? Colors.black : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
