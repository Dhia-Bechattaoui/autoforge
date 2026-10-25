import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Complete Vehicle State payload mirrored from the Node.js CAN-bus / ECU mock server.
class CarStateData {
  final int speed;
  final int rpm;
  final String gear;
  final String driveMode;
  final double powerKw;
  final int batteryLevel;
  final double batteryVoltage;
  final double coolantTemp;
  final double cabinTemp;
  final double throttlePercent;
  final double engineLoad;
  final double odometerKm;
  final double tripKm;
  final Map<String, bool> doors;
  final bool isLocked;
  final bool sentryActive;
  final List<String> dtcCodes;
  final bool autoCruise;

  CarStateData({
    required this.speed,
    required this.rpm,
    required this.gear,
    required this.driveMode,
    required this.powerKw,
    required this.batteryLevel,
    required this.batteryVoltage,
    required this.coolantTemp,
    required this.cabinTemp,
    required this.throttlePercent,
    required this.engineLoad,
    required this.odometerKm,
    required this.tripKm,
    required this.doors,
    required this.isLocked,
    required this.sentryActive,
    required this.dtcCodes,
    required this.autoCruise,
  });

  factory CarStateData.fromJson(Map<String, dynamic> json) {
    final rawDoors = json['doors'] as Map<String, dynamic>? ?? {};
    final doorsMap = rawDoors.map((k, v) => MapEntry(k, v == true));

    final rawDtcs = json['dtcCodes'] as List<dynamic>? ?? [];
    final dtcs = rawDtcs.map((e) => e.toString()).toList();

    return CarStateData(
      speed: (json['speed'] as num?)?.toInt() ?? 0,
      rpm: (json['rpm'] as num?)?.toInt() ?? 0,
      gear: json['gear'] as String? ?? 'P',
      driveMode: json['driveMode'] as String? ?? 'Comfort',
      powerKw: (json['powerKw'] as num?)?.toDouble() ?? 0.0,
      batteryLevel: (json['batteryLevel'] as num?)?.toInt() ?? 80,
      batteryVoltage: (json['batteryVoltage'] as num?)?.toDouble() ?? 13.8,
      coolantTemp: (json['coolantTemp'] as num?)?.toDouble() ?? 88.0,
      cabinTemp: (json['cabinTemp'] as num?)?.toDouble() ?? 21.0,
      throttlePercent: (json['throttlePercent'] as num?)?.toDouble() ?? 0.0,
      engineLoad: (json['engineLoad'] as num?)?.toDouble() ?? 10.0,
      odometerKm: (json['odometerKm'] as num?)?.toDouble() ?? 12450.0,
      tripKm: (json['tripKm'] as num?)?.toDouble() ?? 34.0,
      doors: doorsMap,
      isLocked: json['isLocked'] == true,
      sentryActive: json['sentryActive'] == true,
      dtcCodes: dtcs,
      autoCruise: json['autoCruise'] == true,
    );
  }
}

/// Client facilitating bidirectional communication between the AutoForge Flutter IVI
/// and the standalone Node.js Mock Car Server (Ports: 35000 ELM327 OBD-II, 35001 REST/SSE).
class MockCarClient {
  final String host;
  final int httpPort;
  final int obdPort;

  HttpClient? _httpClient;
  StreamSubscription? _sseSubscription;
  final _stateStreamController = StreamController<CarStateData>.broadcast();
  Stream<CarStateData> get stateStream => _stateStreamController.stream;

  bool _isStreaming = false;
  bool get isStreaming => _isStreaming;

  MockCarClient({
    this.host = '127.0.0.1',
    this.httpPort = 35001,
    this.obdPort = 35000,
  });

  /// Pings the Node.js Mock Car Server REST API to verify it is online.
  Future<bool> checkServerOnline() async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
      final request = await client.getUrl(Uri.parse('http://$host:$httpPort/api/car/state'));
      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Fetches an instant snapshot of the vehicle telemetry.
  Future<CarStateData?> fetchState() async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
      final request = await client.getUrl(Uri.parse('http://$host:$httpPort/api/car/state'));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();
      final json = jsonDecode(body) as Map<String, dynamic>;
      return CarStateData.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Starts listening to the 30 Hz real-time Server-Sent Events (SSE) CAN-bus stream.
  Future<bool> startEventStream() async {
    if (_isStreaming) return true;

    try {
      _httpClient = HttpClient();
      final request = await _httpClient!.getUrl(Uri.parse('http://$host:$httpPort/api/car/stream'));
      final response = await request.close();

      if (response.statusCode != 200) {
        _isStreaming = false;
        return false;
      }

      _isStreaming = true;
      String lineBuffer = '';

      _sseSubscription = response.transform(utf8.decoder).listen((chunk) {
        lineBuffer += chunk;
        while (lineBuffer.contains('\n\n')) {
          final idx = lineBuffer.indexOf('\n\n');
          final rawEvent = lineBuffer.substring(0, idx).trim();
          lineBuffer = lineBuffer.substring(idx + 2);

          if (rawEvent.startsWith('data:')) {
            final jsonStr = rawEvent.substring(5).trim();
            try {
              final json = jsonDecode(jsonStr) as Map<String, dynamic>;
              final state = CarStateData.fromJson(json);
              _stateStreamController.add(state);
            } catch (_) {}
          }
        }
      }, onError: (_) {
        stopEventStream();
      }, onDone: () {
        stopEventStream();
      });

      return true;
    } catch (_) {
      _isStreaming = false;
      return false;
    }
  }

  /// Sends vehicle body actuator or control changes back to the Node.js mock car server.
  Future<bool> sendControl(Map<String, dynamic> controlPayload) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
      final request = await client.postUrl(Uri.parse('http://$host:$httpPort/api/car/control'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(controlPayload));
      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Injects a Diagnostic Trouble Code into the mock vehicle's ECU.
  Future<bool> injectDtc(String code) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
      final request = await client.postUrl(Uri.parse('http://$host:$httpPort/api/car/dtc/inject'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'code': code}));
      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Clears active DTCs on the mock vehicle's ECU.
  Future<bool> clearDtcs() async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
      final request = await client.postUrl(Uri.parse('http://$host:$httpPort/api/car/dtc/clear'));
      request.headers.contentType = ContentType.json;
      request.write('{}');
      final response = await request.close();
      client.close();
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Stops the real-time event stream.
  void stopEventStream() {
    _sseSubscription?.cancel();
    _sseSubscription = null;
    _httpClient?.close(force: true);
    _httpClient = null;
    _isStreaming = false;
  }
}
