import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';
import 'package:audioplayers/audioplayers.dart';
import '../hardware/obd_service.dart';
import '../hardware/mock_car_server.dart';

/// Audio Track item for automotive media player
class MediaTrack {
  final String title;
  final String artist;
  final String album;
  final int durationSeconds;
  final List<Color> gradient;
  final String? audioUrl;

  const MediaTrack({
    required this.title,
    required this.artist,
    required this.album,
    required this.durationSeconds,
    required this.gradient,
    this.audioUrl,
  });
}

/// Central Automotive Vehicle Telemetry & Controller.
///
/// Powers real-time CAN-bus signals, OBD-II ECU queries, interactive car body controls,
/// dual-zone HVAC, navigation guidance, and media playback.
class TelemetryController extends AppController {
  final ObdService obdService = ObdService();
  final MockCarClient mockCarClient = MockCarClient();
  final AudioPlayer audioPlayer = AudioPlayer();

  // Active View Tab (0: Cluster, 1: Vehicle Controls, 2: Live Map, 3: Climate, 4: Media, 5: OBD Diagnostics)
  final activeTabIndex = 0.obs;

  // --- Real-time Powertrain Telemetry ---
  final speed = 0.obs;
  final rpm = 0.0.obs;
  final batteryLevel = 82.obs; // %
  final powerKw = 0.0.obs; // Negative = Regen, Positive = Motor output
  final gear = 'P'.obs; // P, R, N, D
  final driveMode = 'Comfort'.obs; // Comfort, Sport, Eco
  final estimatedRangeKm = 435.obs;
  final lifetimeOdometer = 12450.6.obs;
  final tripDistanceKm = 34.2.obs;
  final cabinTemp = 21.0.obs;
  final isVehicleReady = true.obs;

  // --- Units System (Metric vs Imperial) ---
  final unitSystem = 'metric'.obs; // 'metric' or 'imperial'

  bool get isUxRestricted => gear.value != 'P' || speed.value > 0;

  int get displayedSpeed =>
      unitSystem.value == 'imperial'
          ? (speed.value * 0.621371).round()
          : speed.value;

  String get speedUnit => unitSystem.value == 'imperial' ? 'mph' : 'km/h';

  double getDisplayTemp(double cVal) =>
      unitSystem.value == 'imperial'
          ? double.parse((cVal * 9 / 5 + 32).toStringAsFixed(1))
          : cVal;

  String get tempUnit => unitSystem.value == 'imperial' ? '°F' : '°C';

  // --- Vehicle Body Controls (Doors, Lids, Locks) ---
  final doorFL = false.obs;
  final doorFR = false.obs;
  final doorRL = false.obs;
  final doorRR = false.obs;
  final frunkOpen = false.obs;
  final trunkOpen = false.obs;
  final chargePortOpen = false.obs;
  final isVehicleLocked = false.obs;
  final sentryModeActive = false.obs;

  // --- Lighting & Visibility ---
  final exteriorLightMode = 'AUTO'.obs; // OFF, PARKING, ON, AUTO
  final highBeamsOn = false.obs;
  final fogLightsOn = false.obs;
  final hazardsOn = false.obs;
  final ambientColorIndex = 0.obs; // 0: Cyan, 1: Violet, 2: Amber, 3: Crimson, 4: Emerald
  final cabinDomeLightsOn = false.obs;

  // --- Driving Dynamics & Chassis ---
  final accelerationMode = 'Standard'.obs; // Chill, Standard, Insane
  final steeringMode = 'Standard'.obs; // Comfort, Standard, Sport
  final stoppingMode = 'Hold'.obs; // Creep, Roll, Hold
  final suspensionHeight = 'Standard'.obs; // Low, Standard, High, Very High
  final regenBrakingMode = 'Standard'.obs; // Low, Standard

  // --- ADAS & Road Perspective ---
  final isLaneAssistActive = true.obs;
  final laneRoadOffset = 0.0.obs;
  final cruiseControlSpeed = 120.obs;
  final isCruiseControlActive = false.obs;

  // --- Dual-Zone Climate HVAC ---
  final driverTemp = 21.5.obs;
  final passengerTemp = 22.0.obs;
  final fanSpeed = 3.obs; // 1 - 5
  final isAcAuto = true.obs;
  final isAcCompressorOn = true.obs;
  final isFrontDefrost = false.obs;
  final isRearDefrost = false.obs;
  final seatWarmerLeft = 1.obs; // 0 (off), 1, 2, 3
  final seatWarmerRight = 0.obs;
  final isAirRecirc = true.obs;

  // --- Tire Pressure Monitoring System (TPMS in PSI) ---
  final tpmsFL = 35.obs;
  final tpmsFR = 35.obs;
  final tpmsRL = 34.obs;
  final tpmsRR = 34.obs;

  // --- Automotive Media Player & Audio Engine ---
  final playlist = const [
    MediaTrack(
      title: 'Midnight City',
      artist: 'M83',
      album: 'Hurry Up, We\'re Dreaming',
      durationSeconds: 244,
      gradient: [Color(0xFF00E5FF), Color(0xFF7C4DFF)],
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    ),
    MediaTrack(
      title: 'Nightcall',
      artist: 'Kavinsky',
      album: 'OutRun',
      durationSeconds: 259,
      gradient: [Color(0xFFFF3D00), Color(0xFF651FFF)],
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    ),
    MediaTrack(
      title: 'Starboy',
      artist: 'The Weeknd ft. Daft Punk',
      album: 'Starboy',
      durationSeconds: 230,
      gradient: [Color(0xFFFF9100), Color(0xFFD50000)],
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    ),
    MediaTrack(
      title: 'Resonance',
      artist: 'HOME',
      album: 'Odyssey',
      durationSeconds: 212,
      gradient: [Color(0xFF00E676), Color(0xFF00B0FF)],
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    ),
  ];

  final currentTrackIndex = 0.obs;
  final mediaPlaying = true.obs;
  final mediaElapsedSeconds = 48.obs;
  final mediaVolume = 65.obs; // 0 - 100
  final audioPreset = 'Dolby Atmos Surround'.obs;
  final eqSpectrumBars = List.generate(16, (i) => 0.4).obs;

  // --- Simulation & Telemetry Loop ---
  final isSimulating = false.obs;
  Timer? _telemetryTimer;
  Timer? _mediaTimer;
  bool _simAccelerating = true;

  @override
  void onInit() {
    super.onInit();
    _loadPersistedSettings();
    _startBackgroundTimers();
    _setupHardwareStreams();
  }

  void _setupHardwareStreams() {
    // 1. Listen to ELM327 OBD-II live cyclic PID updates
    obdService.dataStream.listen((data) {
      if (obdService.isConnected) {
        if (data.containsKey('speed')) {
          speed.value = data['speed'] as int;
        }
        if (data.containsKey('rpm')) {
          final int rawRpm = data['rpm'] as int;
          rpm.value = double.parse((rawRpm / 1000.0).toStringAsFixed(2));
        }
        if (data.containsKey('batteryLevel')) {
          batteryLevel.value = data['batteryLevel'] as int;
        }
        if (data.containsKey('coolantTemp')) {
          cabinTemp.value = double.parse(((data['coolantTemp'] as double) / 4.1).toStringAsFixed(1));
        }
      }
    });

    // 2. Listen to 30 Hz Node.js Mock Car Server REST/SSE CAN-bus updates
    mockCarClient.stateStream.listen((state) {
      speed.value = state.speed;
      rpm.value = double.parse((state.rpm / 1000.0).toStringAsFixed(2));
      gear.value = state.gear;
      powerKw.value = state.powerKw;
      batteryLevel.value = state.batteryLevel;
      cabinTemp.value = state.cabinTemp;
      doorFL.value = state.doors['FL'] ?? doorFL.value;
      doorFR.value = state.doors['FR'] ?? doorFR.value;
      doorRL.value = state.doors['RL'] ?? doorRL.value;
      doorRR.value = state.doors['RR'] ?? doorRR.value;
      frunkOpen.value = state.doors['frunk'] ?? frunkOpen.value;
      trunkOpen.value = state.doors['trunk'] ?? trunkOpen.value;
      chargePortOpen.value = state.doors['chargePort'] ?? chargePortOpen.value;
      isVehicleLocked.value = state.isLocked;
    });
  }

  @override
  void onClose() {
    _telemetryTimer?.cancel();
    _mediaTimer?.cancel();
    audioPlayer.dispose();
    obdService.disconnect();
    mockCarClient.stopEventStream();
    super.onClose();
  }

  void setGear(String g) {
    gear.value = g;
    if (g == 'P') {
      speed.value = 0;
      powerKw.value = 0.0;
      rpm.value = 0.0;
      isSimulating.value = false;
    }
  }

  void accelerate(double targetSpeed) {
    if (gear.value == 'P' || gear.value == 'N') {
      gear.value = 'D';
    }
    speed.value = targetSpeed.round().clamp(0, 250);
    rpm.value = double.parse((speed.value / 28.0).toStringAsFixed(1));
    powerKw.value = (speed.value * 0.95).clamp(-60.0, 320.0);
    laneRoadOffset.value = (laneRoadOffset.value + (speed.value / 18.0)) % 100.0;
    tripDistanceKm.value = double.parse((tripDistanceKm.value + 0.01).toStringAsFixed(2));
    lifetimeOdometer.value = double.parse((lifetimeOdometer.value + 0.01).toStringAsFixed(2));
  }

  void brake(double brakeForce) {
    if (speed.value > 0) {
      speed.value = max(0, (speed.value - (brakeForce * 14)).round());
      rpm.value = double.parse((speed.value / 28.0).toStringAsFixed(1));
      powerKw.value = -35.0 * brakeForce; // Regen braking
      if (speed.value == 0) {
        powerKw.value = 0.0;
      }
    }
  }

  void _startBackgroundTimers() {
    // 60 FPS / 20ms High-Frequency UI Telemetry Loop
    _telemetryTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      _tickTelemetry();
    });

    // 1-second Audio Progress Timer & EQ Waveform animator
    _mediaTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _tickMedia();
    });
  }

  void _loadPersistedSettings() {
    final storage = App.storageBox('autoforge_car');
    final savedDriverTemp = storage.read<double>('driver_temp');
    if (savedDriverTemp != null) driverTemp.value = savedDriverTemp;

    final savedPassengerTemp = storage.read<double>('passenger_temp');
    if (savedPassengerTemp != null) passengerTemp.value = savedPassengerTemp;

    final savedDriveMode = storage.read<String>('drive_mode');
    if (savedDriveMode != null) driveMode.value = savedDriveMode;

    final savedOdo = storage.read<double>('lifetime_odometer');
    if (savedOdo != null) lifetimeOdometer.value = savedOdo;

    final savedAmbient = storage.read<int>('ambient_color');
    if (savedAmbient != null) ambientColorIndex.value = savedAmbient;
  }

  Future<void> saveSettingsToStorage() async {
    App.showLoading(message: 'Saving vehicle settings to crash-safe storage...');
    await Future.delayed(const Duration(milliseconds: 500));

    final storage = App.storageBox('autoforge_car');
    storage.write('driver_temp', driverTemp.value);
    storage.write('passenger_temp', passengerTemp.value);
    storage.write('drive_mode', driveMode.value);
    storage.write('lifetime_odometer', lifetimeOdometer.value);
    storage.write('ambient_color', ambientColorIndex.value);
    await storage.save();

    App.hideLoading();
    App.snackbar('AutoForge', 'profile_saved'.tr, type: AppSnackbarType.success);
  }

  // --- Telemetry Physics Engine ---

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
  }

  void stopDriveSimulation() {
    isSimulating.value = false;
    _simAccelerating = false;
  }

  void _tickTelemetry() {
    if (obdService.isConnected || mockCarClient.isStreaming) {
      // Live vehicle hardware stream is active: do not override physics
      return;
    }

    double current = speed.value.toDouble();

    if (isSimulating.value) {
      if (current >= 124) {
        _simAccelerating = false;
      } else if (current <= 42) {
        _simAccelerating = true;
      }

      if (_simAccelerating) {
        current += 0.9 + (Random().nextDouble() * 0.4);
        powerKw.value = (powerKw.value * 0.92 + (current * 0.72)).clamp(-60.0, 240.0);
      } else {
        current -= 1.4 + (Random().nextDouble() * 0.3);
        powerKw.value = (powerKw.value * 0.88 - 32.0).clamp(-60.0, 240.0);
      }

      final newSpeed = current.clamp(0.0, 240.0).round();
      speed.value = newSpeed;
      rpm.value = double.parse((newSpeed / 28.0).toStringAsFixed(1));
      laneRoadOffset.value = (laneRoadOffset.value + (newSpeed / 18.0)) % 100.0;
      tripDistanceKm.value = double.parse((tripDistanceKm.value + 0.001).toStringAsFixed(2));
      lifetimeOdometer.value = double.parse((lifetimeOdometer.value + 0.001).toStringAsFixed(2));
    } else {
      // Decelerate to 0 when not simulating
      if (current > 0) {
        current = max(0.0, current - 1.8);
        speed.value = current.round();
        rpm.value = double.parse((current / 28.0).toStringAsFixed(1));
        powerKw.value = max(0.0, powerKw.value * 0.85);
        if (speed.value == 0) {
          gear.value = 'P';
          powerKw.value = 0.0;
        }
      }
    }
  }

  void _tickMedia() {
    if (mediaPlaying.value) {
      final currentTrack = playlist[currentTrackIndex.value];
      if (mediaElapsedSeconds.value < currentTrack.durationSeconds) {
        mediaElapsedSeconds.value++;
      } else {
        nextTrack();
      }

      // Generate dancing audio spectrum bars
      final rand = Random();
      final updated = List<double>.generate(16, (i) {
        final base = (sin(mediaElapsedSeconds.value * 1.5 + i * 0.6) + 1.0) / 2.0;
        return (base * 0.65 + rand.nextDouble() * 0.35).clamp(0.1, 1.0);
      });
      eqSpectrumBars.value = updated;
    }
  }

  // --- Interactive Vehicle Body Methods ---

  void toggleDoor(String door) {
    switch (door) {
      case 'FL':
        doorFL.value = !doorFL.value;
      case 'FR':
        doorFR.value = !doorFR.value;
      case 'RL':
        doorRL.value = !doorRL.value;
      case 'RR':
        doorRR.value = !doorRR.value;
      case 'FRUNK':
        frunkOpen.value = !frunkOpen.value;
      case 'TRUNK':
        trunkOpen.value = !trunkOpen.value;
      case 'CHARGE':
        chargePortOpen.value = !chargePortOpen.value;
    }
  }

  void cycleExteriorLights() {
    switch (exteriorLightMode.value) {
      case 'OFF':
        exteriorLightMode.value = 'PARKING';
      case 'PARKING':
        exteriorLightMode.value = 'ON';
      case 'ON':
        exteriorLightMode.value = 'AUTO';
      case 'AUTO':
        exteriorLightMode.value = 'OFF';
    }
  }

  void toggleHighBeams() => highBeamsOn.value = !highBeamsOn.value;
  void toggleFogLights() => fogLightsOn.value = !fogLightsOn.value;
  void toggleHazards() => hazardsOn.value = !hazardsOn.value;
  void toggleLock() => isVehicleLocked.value = !isVehicleLocked.value;
  void toggleSentryMode() => sentryModeActive.value = !sentryModeActive.value;

  void setAmbientColor(int index) {
    ambientColorIndex.value = index;
    App.storageBox('autoforge_car').write('ambient_color', index);
  }

  // --- HVAC Controls ---

  void adjustDriverTemp(double delta) {
    final v = (driverTemp.value + delta).clamp(16.0, 30.0);
    driverTemp.value = double.parse(v.toStringAsFixed(1));
  }

  void adjustPassengerTemp(double delta) {
    final v = (passengerTemp.value + delta).clamp(16.0, 30.0);
    passengerTemp.value = double.parse(v.toStringAsFixed(1));
  }

  void setFanSpeed(int s) => fanSpeed.value = s.clamp(1, 5);
  void toggleAcAuto() => isAcAuto.value = !isAcAuto.value;
  void toggleFrontDefrost() => isFrontDefrost.value = !isFrontDefrost.value;
  void toggleRearDefrost() => isRearDefrost.value = !isRearDefrost.value;

  void cycleSeatWarmer(bool isLeft) {
    if (isLeft) {
      seatWarmerLeft.value = (seatWarmerLeft.value + 1) % 4;
    } else {
      seatWarmerRight.value = (seatWarmerRight.value + 1) % 4;
    }
  }

  // --- Media Controls ---

  Future<void> togglePlay() async {
    mediaPlaying.value = !mediaPlaying.value;
    if (mediaPlaying.value) {
      final current = playlist[currentTrackIndex.value];
      if (current.audioUrl != null) {
        try {
          await audioPlayer.play(UrlSource(current.audioUrl!));
          await audioPlayer.setVolume(mediaVolume.value / 100.0);
        } catch (_) {}
      }
    } else {
      try {
        await audioPlayer.pause();
      } catch (_) {}
    }
  }

  Future<void> nextTrack() async {
    currentTrackIndex.value = (currentTrackIndex.value + 1) % playlist.length;
    mediaElapsedSeconds.value = 0;
    if (mediaPlaying.value) {
      final current = playlist[currentTrackIndex.value];
      if (current.audioUrl != null) {
        try {
          await audioPlayer.stop();
          await audioPlayer.play(UrlSource(current.audioUrl!));
        } catch (_) {}
      }
    }
  }

  Future<void> prevTrack() async {
    if (mediaElapsedSeconds.value > 4) {
      mediaElapsedSeconds.value = 0;
      try {
        await audioPlayer.seek(Duration.zero);
      } catch (_) {}
    } else {
      currentTrackIndex.value =
          (currentTrackIndex.value - 1 + playlist.length) % playlist.length;
      mediaElapsedSeconds.value = 0;
      if (mediaPlaying.value) {
        final current = playlist[currentTrackIndex.value];
        if (current.audioUrl != null) {
          try {
            await audioPlayer.stop();
            await audioPlayer.play(UrlSource(current.audioUrl!));
          } catch (_) {}
        }
      }
    }
  }

  void seekTrack(double progress) {
    final current = playlist[currentTrackIndex.value];
    mediaElapsedSeconds.value = (progress * current.durationSeconds).round();
    try {
      audioPlayer.seek(Duration(seconds: mediaElapsedSeconds.value));
    } catch (_) {}
  }

  Future<void> setVolume(double val) async {
    mediaVolume.value = val.round().clamp(0, 100);
    try {
      await audioPlayer.setVolume(mediaVolume.value / 100.0);
    } catch (_) {}
  }

  // --- Emergency Alerts ---

  void triggerTpmsWarning() {
    tpmsFL.value = 24; // Critical drop
    App.dialog(
      Dialog(
        backgroundColor: const Color(0xFF140D0D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFFF3D00), width: 2),
        ),
        child: Container(
          padding: const EdgeInsets.all(28),
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF3D00), size: 60),
              const SizedBox(height: 16),
              Text(
                'tpms_alert_title'.tr,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                'tpms_alert_body'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.5, color: Colors.white70, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF3D00),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                ),
                onPressed: () {
                  App.back();
                  tpmsFL.value = 35; // Restore
                },
                child: const Text('Acknowledge / Dismiss', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
