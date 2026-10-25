import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

/// Central Vehicle Telemetry Controller managing real-time CAN-Bus / OBD-II signals.
///
/// Extends [AppController] from `appforge` to gain automated OS lifecycle awareness,
/// high-frequency atomic observables ([Rx]), and context-free overlay dispatching.
class TelemetryController extends AppController {
  // Navigation Active Dock Index (0: Cluster, 1: Navigation, 2: Climate, 3: Media, 4: Diagnostics)
  final activeTabIndex = 0.obs;

  // Real-time Powertrain Telemetry
  final speed = 0.obs;
  final rpm = 0.0.obs;
  final batteryLevel = 84.obs;
  final powerKw = 0.0.obs; // Negative = Regenerative braking, Positive = Motor output
  final gear = 'P'.obs; // P, R, N, D, S
  final isVehicleReady = true.obs;
  final driveMode = 'Comfort'.obs; // Comfort, Sport, Eco
  final estimatedRangeKm = 428.obs;
  final lifetimeOdometer = 12450.6.obs;

  // ADAS / Lane Assist & Lighting
  final isLaneAssistActive = true.obs;
  final isHeadlightsOn = false.obs;
  final isHazardsOn = false.obs;
  final isCruiseControlOn = false.obs;
  final laneRoadOffset = 0.0.obs; // For animating lane lines

  // Dual-Zone Climate HVAC
  final driverTemp = 21.5.obs;
  final passengerTemp = 22.0.obs;
  final fanSpeed = 3.obs; // 1 - 5
  final isAcAuto = true.obs;
  final isFrontDefrost = false.obs;
  final isRearDefrost = false.obs;
  final seatWarmerLeft = 1.obs; // 0 (off), 1, 2, 3
  final seatWarmerRight = 0.obs;
  final isAirRecirc = true.obs;

  // Tire Pressure Monitoring System (TPMS in PSI)
  final tpmsFL = 34.obs;
  final tpmsFR = 34.obs;
  final tpmsRL = 33.obs;
  final tpmsRR = 33.obs;

  // Media Player State
  final mediaPlaying = true.obs;
  final mediaProgress = 0.35.obs; // 0.0 - 1.0
  final mediaVolume = 62.obs; // 0 - 100
  final currentArtist = 'M83'.obs;
  final currentTrack = 'Midnight City'.obs;

  // Simulation Engine State
  final isSimulating = false.obs;
  Timer? _simTimer;
  double _simTargetSpeed = 0.0;
  bool _simAccelerating = true;

  @override
  void onInit() {
    super.onInit();
    _loadPersistedProfile();
  }

  @override
  void onClose() {
    _simTimer?.cancel();
    super.onClose();
  }

  // --- AppStorage Persistence ---

  void _loadPersistedProfile() {
    // Read from POSIX crash-safe atomic AppStorage box
    final storage = App.storageBox('autoforge_car');
    final savedDriverTemp = storage.read<double>('driver_temp');
    if (savedDriverTemp != null) driverTemp.value = savedDriverTemp;

    final savedPassengerTemp = storage.read<double>('passenger_temp');
    if (savedPassengerTemp != null) passengerTemp.value = savedPassengerTemp;

    final savedDriveMode = storage.read<String>('drive_mode');
    if (savedDriveMode != null) driveMode.value = savedDriveMode;

    final savedOdo = storage.read<double>('lifetime_odometer');
    if (savedOdo != null) lifetimeOdometer.value = savedOdo;
  }

  Future<void> saveProfileToDisk() async {
    // Showcase App.showLoading() context-free loader
    App.showLoading(message: 'Saving profile to storage...');
    await Future.delayed(const Duration(milliseconds: 600));

    final storage = App.storageBox('autoforge_car');
    storage.write('driver_temp', driverTemp.value);
    storage.write('passenger_temp', passengerTemp.value);
    storage.write('drive_mode', driveMode.value);
    storage.write('lifetime_odometer', lifetimeOdometer.value);
    await storage.save();

    App.hideLoading();

    // Trigger context-free success snackbar
    App.snackbar(
      'AutoForge',
      'profile_saved'.tr,
      type: AppSnackbarType.success,
    );
  }

  // --- Telemetry Controls & Simulation Loop ---

  void toggleDriveSimulation() {
    if (isSimulating.value) {
      stopDriveSimulation();
    } else {
      startDriveSimulation();
    }
  }

  void startDriveSimulation() {
    isSimulating.value = true;
    gear.value = 'D';
    _simAccelerating = true;
    _simTargetSpeed = 118.0;

    _simTimer?.cancel();
    _simTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      _tickSimulation();
    });
  }

  void stopDriveSimulation() {
    isSimulating.value = false;
    _simAccelerating = false;
    _simTargetSpeed = 0.0;
  }

  void _tickSimulation() {
    double current = speed.value.toDouble();

    // Cycle between highway cruising (118 km/h) and deceleration
    if (current >= 115) {
      _simAccelerating = false;
      _simTargetSpeed = 45;
    } else if (current <= 50 && isSimulating.value) {
      _simAccelerating = true;
      _simTargetSpeed = 118;
    }

    if (!isSimulating.value && current <= 1) {
      speed.value = 0;
      rpm.value = 0.0;
      powerKw.value = 0.0;
      gear.value = 'P';
      _simTimer?.cancel();
      return;
    }

    // Smooth physics acceleration/deceleration interpolation
    if (_simAccelerating) {
      current += 1.2 + (Random().nextDouble() * 0.4);
      powerKw.value = (powerKw.value * 0.9 + (current * 0.65)).clamp(-50.0, 180.0);
    } else {
      current -= 1.8 + (Random().nextDouble() * 0.3);
      // Negative kW represents regenerative braking recapture!
      powerKw.value = (powerKw.value * 0.9 - 28.0).clamp(-50.0, 180.0);
    }

    final newSpeed = current.clamp(0.0, 220.0).round();
    speed.value = newSpeed;
    rpm.value = double.parse((newSpeed / 30.0).toStringAsFixed(1));

    // Update lane line animation offset for ADAS visualizer
    laneRoadOffset.value = (laneRoadOffset.value + (newSpeed / 20.0)) % 100.0;

    // Simulate odometer accumulation
    lifetimeOdometer.value = double.parse((lifetimeOdometer.value + 0.002).toStringAsFixed(2));

    // Advance media progress
    if (mediaPlaying.value) {
      mediaProgress.value = (mediaProgress.value + 0.0008) % 1.0;
    }
  }

  // --- Car Hardware Triggers ---

  void toggleHeadlights() {
    isHeadlightsOn.value = !isHeadlightsOn.value;
  }

  void toggleHazards() {
    isHazardsOn.value = !isHazardsOn.value;
  }

  void shiftGear(String newGear) {
    gear.value = newGear;
  }

  void adjustDriverTemp(double delta) {
    final updated = (driverTemp.value + delta).clamp(16.0, 30.0);
    driverTemp.value = double.parse(updated.toStringAsFixed(1));
  }

  void adjustPassengerTemp(double delta) {
    final updated = (passengerTemp.value + delta).clamp(16.0, 30.0);
    passengerTemp.value = double.parse(updated.toStringAsFixed(1));
  }

  void setFanSpeed(int speed) {
    fanSpeed.value = speed.clamp(1, 5);
  }

  void toggleAcAuto() {
    isAcAuto.value = !isAcAuto.value;
  }

  void cycleSeatWarmer(bool isLeft) {
    if (isLeft) {
      seatWarmerLeft.value = (seatWarmerLeft.value + 1) % 4;
    } else {
      seatWarmerRight.value = (seatWarmerRight.value + 1) % 4;
    }
  }

  void toggleMediaPlay() {
    mediaPlaying.value = !mediaPlaying.value;
  }

  void setVolume(double val) {
    mediaVolume.value = val.round().clamp(0, 100);
  }

  /// Triggers a simulated low tire pressure warning modal using context-free App.showDialog.
  void triggerTpmsWarning() {
    tpmsFL.value = 24; // Drop front-left pressure

    App.dialog(
      Dialog(
        backgroundColor: const Color(0xFF1B1414),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFFF3D00), width: 1.5),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF3D00), size: 54),
              const SizedBox(height: 16),
              Text(
                'tpms_alert_title'.tr,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                'tpms_alert_body'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF3D00),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: () {
                      App.back();
                      // Reset to normal pressure
                      tpmsFL.value = 34;
                    },
                    child: const Text('OK / Dismiss'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
