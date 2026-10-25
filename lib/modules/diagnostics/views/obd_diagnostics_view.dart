import 'dart:async';
import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/services/telemetry_controller.dart';
import '../../../core/theme/cockpit_theme.dart';

/// Real OBD-II SAE J1979 Diagnostics, ECU Live Sensor Stream & DTC Fault Scanner.
class ObdDiagnosticsView extends StatefulWidget {
  const ObdDiagnosticsView({super.key});

  @override
  State<ObdDiagnosticsView> createState() => _ObdDiagnosticsViewState();
}

class _ObdDiagnosticsViewState extends State<ObdDiagnosticsView> {
  final TextEditingController _ipController = TextEditingController(
    text: '127.0.0.1',
  );
  final TextEditingController _portController = TextEditingController(
    text: '35000',
  );
  bool _isConnecting = false;
  StreamSubscription? _obdSub;

  @override
  void initState() {
    super.initState();
    final controller = App.find<TelemetryController>();
    _obdSub = controller.obdService.dataStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _obdSub?.cancel();
    _ipController.dispose();
    _portController.dispose();
    super.dispose();
  }

  void _handleConnect(TelemetryController controller) async {
    if (controller.obdService.isConnected) {
      controller.obdService.disconnect();
      controller.mockCarClient.stopEventStream();
      setState(() {});
      App.snackbar(
        'Disconnected',
        'Disconnected from OBD-II adapter.',
        type: AppSnackbarType.info,
      );
      return;
    }

    setState(() => _isConnecting = true);
    final ip = _ipController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 35000;

    final success = await controller.obdService.connectToDongle(ip, port);
    if (success) {
      controller.mockCarClient.startEventStream();
    }

    if (mounted) {
      setState(() => _isConnecting = false);
      if (success) {
        App.snackbar(
          'OBD-II Connected',
          'Live connection active to vehicle ECU at $ip:$port',
          type: AppSnackbarType.success,
        );
      } else {
        App.snackbar(
          'OBD-II Dongle Offline',
          'Could not reach $ip:$port. Run `node server/mock_car_server.js` or verify adapter IP.',
          type: AppSnackbarType.warning,
        );
      }
    }
  }

  void _handleClearDtc(TelemetryController controller) async {
    await controller.obdService.clearDtcCodes();
    await controller.mockCarClient.clearDtcs();
    if (mounted) setState(() {});
    App.snackbar(
      'ECU Reset',
      'Diagnostic Trouble Codes (DTCs) cleared successfully.',
      type: AppSnackbarType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = App.find<TelemetryController>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Watch((_) {
        return Row(
          children: [
            // Left Column: ELM327 Connection & Live ECU PID Stream
            Expanded(
              flex: 5,
              child: ListView(
                children: [
                  // 1. Connection Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: App.isDark
                          ? CockpitTheme.darkCard
                          : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: App.isDark
                            ? CockpitTheme.darkBorder
                            : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.router_rounded,
                                  color: CockpitTheme.cyanGlow,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'ELM327 OBD-II Interface',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: controller.obdService.isConnected
                                    ? CockpitTheme.statusGreen.withValues(
                                        alpha: 0.2,
                                      )
                                    : CockpitTheme.sportOrange.withValues(
                                        alpha: 0.2,
                                      ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                controller.obdService.isConnected
                                    ? 'ONLINE'
                                    : 'CAN SIMULATOR',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: controller.obdService.isConnected
                                      ? CockpitTheme.statusGreen
                                      : CockpitTheme.sportOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: TextField(
                                controller: _ipController,
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  labelText: 'Adapter IP',
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 4,
                              child: TextField(
                                controller: _portController,
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  labelText: 'Port',
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: controller.obdService.isConnected
                                    ? CockpitTheme.alertRed
                                    : CockpitTheme.cyanGlow,
                                foregroundColor: controller.obdService.isConnected
                                    ? Colors.white
                                    : Colors.black,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: _isConnecting
                                  ? null
                                  : () => _handleConnect(controller),
                              child: _isConnecting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      controller.obdService.isConnected
                                          ? 'Disconnect'
                                          : 'Connect',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            ActionChip(
                              avatar: const Icon(
                                Icons.computer_rounded,
                                size: 14,
                                color: CockpitTheme.cyanGlow,
                              ),
                              label: const Text(
                                'Local Mock (127.0.0.1)',
                                style: TextStyle(fontSize: 11),
                              ),
                              backgroundColor: App.isDark
                                  ? Colors.white10
                                  : Colors.black12,
                              onPressed: () {
                                setState(() {
                                  _ipController.text = '127.0.0.1';
                                  _portController.text = '35000';
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            ActionChip(
                              avatar: const Icon(
                                Icons.wifi_rounded,
                                size: 14,
                                color: CockpitTheme.statusGreen,
                              ),
                              label: const Text(
                                'Wi-Fi Dongle (192.168.0.10)',
                                style: TextStyle(fontSize: 11),
                              ),
                              backgroundColor: App.isDark
                                  ? Colors.white10
                                  : Colors.black12,
                              onPressed: () {
                                setState(() {
                                  _ipController.text = '192.168.0.10';
                                  _portController.text = '35000';
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. Real-Time SAE J1979 Sensor Telemetry Grid
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: App.isDark
                          ? CockpitTheme.darkCard
                          : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: App.isDark
                            ? CockpitTheme.darkBorder
                            : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Live SAE J1979 Parameters (PIDs)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.2,
                          children: [
                            _PidCard(
                              pid: '010C',
                              name: 'Engine RPM',
                              value: controller.obdService.isConnected
                                  ? '${controller.obdService.rpm}'
                                  : '${(controller.rpm.value * 1000).toInt()}',
                              unit: 'RPM',
                              color: CockpitTheme.cyanGlow,
                            ),
                            _PidCard(
                              pid: '010D',
                              name: 'Vehicle Speed',
                              value: controller.obdService.isConnected
                                  ? '${controller.obdService.speed}'
                                  : '${controller.speed.value}',
                              unit: 'km/h',
                              color: CockpitTheme.cyanGlow,
                            ),
                            _PidCard(
                              pid: '0105',
                              name: 'Coolant Temp',
                              value: controller.obdService.isConnected
                                  ? controller.obdService.coolantTemp.toStringAsFixed(1)
                                  : '88.5',
                              unit: '°C',
                              color: CockpitTheme.sportOrange,
                            ),
                            _PidCard(
                              pid: '0111',
                              name: 'Throttle Position',
                              value: controller.obdService.isConnected
                                  ? controller.obdService.throttlePercent.toStringAsFixed(1)
                                  : (controller.speed.value * 0.45).clamp(12.0, 95.0).toStringAsFixed(1),
                              unit: '%',
                              color: CockpitTheme.statusGreen,
                            ),
                            _PidCard(
                              pid: '0104',
                              name: 'Engine Load',
                              value: controller.obdService.isConnected
                                  ? controller.obdService.engineLoad.toStringAsFixed(1)
                                  : (controller.powerKw.value.abs() * 0.35).clamp(8.0, 99.0).toStringAsFixed(1),
                              unit: '%',
                              color: CockpitTheme.electricViolet,
                            ),
                            _PidCard(
                              pid: '12V BUS',
                              name: 'System Voltage',
                              value: controller.obdService.isConnected
                                  ? controller.obdService.batteryVoltage.toStringAsFixed(1)
                                  : '14.1',
                              unit: 'V',
                              color: CockpitTheme.statusGreen,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Right Column: Diagnostic Trouble Codes (DTCs) & High Voltage Pack
            Expanded(
              flex: 5,
              child: ListView(
                children: [
                  // 1. DTC Fault Codes Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: App.isDark
                          ? CockpitTheme.darkCard
                          : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: App.isDark
                            ? CockpitTheme.darkBorder
                            : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: CockpitTheme.alertRed,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Diagnostic Trouble Codes (${controller.obdService.activeDtcCodes.length})',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (controller.obdService.activeDtcCodes.isNotEmpty)
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: CockpitTheme.alertRed,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () => _handleClearDtc(controller),
                                child: const Text(
                                  'Clear Codes',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: CockpitTheme.alertRed,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (controller.obdService.activeDtcCodes.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            alignment: Alignment.center,
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: CockpitTheme.statusGreen,
                                  size: 40,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No Diagnostic Trouble Codes Found',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...controller.obdService.activeDtcCodes.map((dtc) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: CockpitTheme.alertRed.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: CockpitTheme.alertRed.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CockpitTheme.alertRed,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      dtc.code,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          dtc.description,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'System: ${dtc.system} • Severity: ${dtc.severity}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.white54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. High Voltage Battery Pack Telemetry
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: App.isDark
                          ? CockpitTheme.darkCard
                          : CockpitTheme.lightCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: App.isDark
                            ? CockpitTheme.darkBorder
                            : CockpitTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.battery_charging_full_rounded,
                              color: CockpitTheme.statusGreen,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'High-Voltage EV Traction Pack',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _BatteryStat(label: 'Pack Voltage', val: '394 V'),
                            _BatteryStat(label: 'Max Power', val: '240 kW'),
                            _BatteryStat(label: 'Health (SOH)', val: '98.4%'),
                            _BatteryStat(label: 'Pack Temp', val: '28°C'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PidCard extends StatelessWidget {
  final String pid;
  final String name;
  final String value;
  final String unit;
  final Color color;

  const _PidCard({
    required this.pid,
    required this.name,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: App.isDark ? const Color(0xFF131924) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: App.isDark
              ? CockpitTheme.darkBorder
              : CockpitTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 11,
                  color: App.isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              Text(
                pid,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: App.isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BatteryStat extends StatelessWidget {
  final String label;
  final String val;

  const _BatteryStat({required this.label, required this.val});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: App.isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          val,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: App.isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }
}
