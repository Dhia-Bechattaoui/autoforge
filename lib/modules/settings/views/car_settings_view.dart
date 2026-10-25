import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Full-Featured Automotive Vehicle Settings & Driver Profiles View.
class CarSettingsView extends StatefulWidget {
  const CarSettingsView({super.key});

  @override
  State<CarSettingsView> createState() => _CarSettingsViewState();
}

class _CarSettingsViewState extends State<CarSettingsView> {
  final TextEditingController _driverNameController =
      TextEditingController(text: 'Dhia');
  String _selectedUnits = 'km/h';
  String _selectedTempUnit = '°C';

  @override
  void initState() {
    super.initState();
    final savedName = App.storageBox('autoforge_car').read<String>('driver_name');
    if (savedName != null && savedName.isNotEmpty) {
      _driverNameController.text = savedName;
    }
    final savedUnits = App.storageBox('autoforge_car').read<String>('units');
    if (savedUnits != null) {
      _selectedUnits = savedUnits;
    }
    final savedTemp = App.storageBox('autoforge_car').read<String>('temp_unit');
    if (savedTemp != null) {
      _selectedTempUnit = savedTemp;
    }
  }

  void _saveSettings(TelemetryController controller) async {
    final name = _driverNameController.text.trim();
    App.storageBox('autoforge_car').write('driver_name', name);
    App.storageBox('autoforge_car').write('units', _selectedUnits);
    App.storageBox('autoforge_car').write('temp_unit', _selectedTempUnit);
    controller.unitSystem.value = _selectedUnits == 'mph' ? 'imperial' : 'metric';
    await App.storageBox('autoforge_car').save();

    App.snackbar('Settings Saved', 'Driver profile and preferences written to AppStorage.',
        type: AppSnackbarType.success);
  }

  void _switchLanguage(String code) {
    AppLocalization.instance.setLocale(Locale(code));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // ==========================================
          // 1. LEFT: Driver Profile & Unit Preferences
          // ==========================================
          Expanded(
            flex: 5,
            child: ListView(
              children: [
                // Driver Profile Card
                _SettingsCard(
                  title: 'Driver Profile & Memory',
                  icon: Icons.person_pin_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 26,
                            backgroundColor: CockpitTheme.cyanGlow,
                            child: Icon(Icons.person_rounded, size: 30, color: Colors.black),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextField(
                              controller: _driverNameController,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                labelText: 'Driver Name',
                                isDense: true,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Stores seat memory, climate targets, and mirror positions in atomic AppStorage.',
                        style: TextStyle(
                          fontSize: 12,
                          color: App.isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Units & Measurement
                _SettingsCard(
                  title: 'Units of Measurement',
                  icon: Icons.straighten_rounded,
                  child: Column(
                    children: [
                      _SettingsSelectorRow(
                        label: 'Speed & Distance',
                        options: const ['km/h', 'mph'],
                        selected: _selectedUnits,
                        onSelected: (u) {
                          setState(() => _selectedUnits = u);
                          controller.unitSystem.value = u == 'mph' ? 'imperial' : 'metric';
                        },
                      ),
                      const SizedBox(height: 10),
                      _SettingsSelectorRow(
                        label: 'Temperature',
                        options: const ['°C', '°F'],
                        selected: _selectedTempUnit,
                        onSelected: (u) => setState(() => _selectedTempUnit = u),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Save Button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CockpitTheme.cyanGlow,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => _saveSettings(controller),
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Save Profile to AppStorage',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          const SizedBox(width: 18),

          // ==========================================
          // 2. RIGHT: Language, Theme & Vehicle Info
          // ==========================================
          Expanded(
            flex: 5,
            child: ListView(
              children: [
                // Language & Localization Engine
                _SettingsCard(
                  title: 'Language & BiDi Localization',
                  icon: Icons.translate_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _LanguageOption(
                              label: 'English (US)',
                              isSelected: AppLocalization.instance.locale.languageCode == 'en',
                              onTap: () => _switchLanguage('en'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _LanguageOption(
                              label: 'العربية (Arabic)',
                              isSelected: AppLocalization.instance.locale.languageCode == 'ar',
                              onTap: () => _switchLanguage('ar'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Powered by AppForge BiDi engine with Unicode UAX #9 directional isolation.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: App.isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Vehicle System Information
                _SettingsCard(
                  title: 'Vehicle Hardware & OS Specs',
                  icon: Icons.info_outline_rounded,
                  child: Column(
                    children: [
                      _SystemSpecRow(label: 'Software Version', value: 'AutoForge OS 2.4.0 (Stable)'),
                      const Divider(height: 14),
                      _SystemSpecRow(label: 'Micro-Framework', value: 'AppForge 0.0.2 (0 External Deps)'),
                      const Divider(height: 14),
                      _SystemSpecRow(label: 'Vehicle Identification', value: '5YJ3E1EB8NF892301'),
                      const Divider(height: 14),
                      _SystemSpecRow(label: 'ECU Hardware', value: 'AGL Wayland / Renesas R-Car'),
                    ],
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

class _SettingsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: App.isDark ? CockpitTheme.darkCard : CockpitTheme.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: App.isDark ? CockpitTheme.darkBorder : CockpitTheme.lightBorder,
          width: 1.2,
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
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SettingsSelectorRow extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const _SettingsSelectorRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        Row(
          children: options.map((opt) {
            final isSel = opt == selected;
            return Padding(
              padding: const EdgeInsets.only(left: 6),
              child: InkWell(
                onTap: () => onSelected(opt),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSel ? CockpitTheme.cyanGlow : Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    opt,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                      color: isSel ? Colors.black : Colors.white70,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? CockpitTheme.cyanGlow.withValues(alpha: 0.2) : Colors.white10,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? CockpitTheme.cyanGlow : Colors.transparent,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: isSelected ? CockpitTheme.cyanGlow : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}

class _SystemSpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SystemSpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.5, color: App.isDark ? Colors.white60 : Colors.black54),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: App.isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }
}
