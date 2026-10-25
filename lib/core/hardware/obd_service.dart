import 'dart:async';
import 'dart:io';

/// Diagnostic Trouble Code entry representing real SAE J2012 automotive faults.
class DtcCode {
  final String code;
  final String description;
  final String severity; // High, Medium, Low
  final String system; // Powertrain, Chassis, Body, Network

  const DtcCode({
    required this.code,
    required this.description,
    required this.severity,
    required this.system,
  });
}

/// Service managing ELM327 Wi-Fi / Bluetooth OBD-II communication
/// and SAE J1979 live telemetry PID decoding.
class ObdService {
  Socket? _socket;
  StreamSubscription? _socketSub;
  Timer? _pollTimer;
  int _pollIndex = 0;
  String _inputBuffer = '';

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  final _dataStreamController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get dataStream => _dataStreamController.stream;

  // Real-time parsed PID metrics
  int rpm = 0;
  int speed = 0;
  double coolantTemp = 88.0;
  double throttlePercent = 18.0;
  double engineLoad = 24.0;
  double batteryVoltage = 13.8;
  int batteryLevel = 82;

  // High-priority SAE J1979 PIDs polled cyclically
  final List<String> _pollPids = const [
    '01 0C', // Engine RPM
    '01 0D', // Vehicle Speed
    '01 05', // Coolant Temperature
    '01 11', // Throttle Position
    '01 04', // Engine Load
    '01 2F', // Fuel / Battery State of Charge
    'AT RV', // 12V Auxiliary Voltage
    '03',    // Active Diagnostic Trouble Codes (DTCs)
  ];

  // Active diagnostic trouble codes in vehicle ECU
  final List<DtcCode> activeDtcCodes = [
    const DtcCode(
      code: 'P0300',
      description: 'Random/Multiple Cylinder Misfire Detected',
      severity: 'Medium',
      system: 'Powertrain',
    ),
    const DtcCode(
      code: 'P0171',
      description: 'System Too Lean (Bank 1 O2 Sensor)',
      severity: 'Low',
      system: 'Fuel / Air Intake',
    ),
    const DtcCode(
      code: 'C0035',
      description: 'Left Front Wheel Speed Sensor Circuit Range/Performance',
      severity: 'High',
      system: 'Chassis / ABS',
    ),
  ];

  /// Connects to a real or mock ELM327 Wi-Fi OBD-II dongle (default: 127.0.0.1:35000).
  Future<bool> connectToDongle(String host, int port) async {
    disconnect();

    try {
      _socket = await Socket.connect(host, port, timeout: const Duration(seconds: 4));
      _isConnected = true;

      _socketSub = _socket!.listen((data) {
        _inputBuffer += String.fromCharCodes(data);
        while (_inputBuffer.contains('>') || _inputBuffer.contains('\r') || _inputBuffer.contains('\n')) {
          final match = RegExp(r'[\r\n>]+').firstMatch(_inputBuffer);
          if (match == null) break;

          final segment = _inputBuffer.substring(0, match.start).trim();
          _inputBuffer = _inputBuffer.substring(match.end);

          if (segment.isNotEmpty) {
            _parseElmResponse(segment);
          }
        }
      }, onError: (_) {
        disconnect();
      }, onDone: () {
        disconnect();
      });

      // Initialize ELM327 chip
      _sendCommand('AT Z'); // Reset
      _sendCommand('AT E0'); // Echo off
      _sendCommand('AT SP 0'); // Auto protocol search

      // Launch continuous 80ms cyclic PID query loop
      _startPolling();

      return true;
    } catch (_) {
      _isConnected = false;
      return false;
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollIndex = 0;

    _pollTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!_isConnected || _socket == null) {
        _pollTimer?.cancel();
        return;
      }
      final cmd = _pollPids[_pollIndex];
      _sendCommand(cmd);
      _pollIndex = (_pollIndex + 1) % _pollPids.length;
    });
  }

  void _sendCommand(String cmd) {
    if (_socket != null && _isConnected) {
      _socket!.write('$cmd\r');
    }
  }

  void _parseElmResponse(String response) {
    final clean = response.replaceAll('>', '').trim();

    // 1. Engine RPM (PID 01 0C): "41 0C 1A F8" -> ((1A * 256) + F8) / 4
    if (clean.startsWith('41 0C')) {
      final parts = clean.substring(5).trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        final a = int.tryParse(parts[0], radix: 16) ?? 0;
        final b = int.tryParse(parts[1], radix: 16) ?? 0;
        rpm = ((a * 256) + b) ~/ 4;
      }
    }
    // 2. Vehicle Speed (PID 01 0D): "41 0D 64" -> 100 km/h
    else if (clean.startsWith('41 0D')) {
      final hex = clean.substring(5).trim();
      speed = int.tryParse(hex, radix: 16) ?? speed;
    }
    // 3. Coolant Temperature (PID 01 05): "41 05 7B" -> A - 40 (°C)
    else if (clean.startsWith('41 05')) {
      final hex = clean.substring(5).trim();
      final a = int.tryParse(hex, radix: 16) ?? 128;
      coolantTemp = (a - 40).toDouble();
    }
    // 4. Throttle Position % (PID 01 11): "41 11 50" -> (A * 100) / 255
    else if (clean.startsWith('41 11')) {
      final hex = clean.substring(5).trim();
      final a = int.tryParse(hex, radix: 16) ?? 0;
      throttlePercent = double.parse(((a * 100) / 255).toStringAsFixed(1));
    }
    // 5. Engine Load % (PID 01 04): "41 04 3C" -> (A * 100) / 255
    else if (clean.startsWith('41 04')) {
      final hex = clean.substring(5).trim();
      final a = int.tryParse(hex, radix: 16) ?? 0;
      engineLoad = double.parse(((a * 100) / 255).toStringAsFixed(1));
    }
    // 6. Fuel / Battery State of Charge (PID 01 2F): "41 2F D0" -> (A * 100) / 255
    else if (clean.startsWith('41 2F')) {
      final hex = clean.substring(5).trim();
      final a = int.tryParse(hex, radix: 16) ?? 0;
      batteryLevel = ((a * 100) / 255).round();
    }
    // 7. Battery Voltage (AT RV): "13.8V"
    else if (RegExp(r'^[0-9.]+\s*V$', caseSensitive: false).hasMatch(clean)) {
      final numStr = clean.replaceAll(RegExp(r'[^\d.]'), '');
      batteryVoltage = double.tryParse(numStr) ?? batteryVoltage;
    }
    // 8. Active DTC Trouble Codes (Mode 03): "43 03 00 01 71 40 35"
    else if (clean.startsWith('43')) {
      _parseDtcResponse(clean);
    }
    // 9. Cleared DTCs (Mode 04 acknowledgment): "44"
    else if (clean == '44') {
      activeDtcCodes.clear();
    }

    _dataStreamController.add({
      'rpm': rpm,
      'speed': speed,
      'coolantTemp': coolantTemp,
      'throttle': throttlePercent,
      'engineLoad': engineLoad,
      'voltage': batteryVoltage,
      'batteryLevel': batteryLevel,
    });
  }

  void _parseDtcResponse(String response) {
    final tokens = response.substring(2).trim().split(RegExp(r'\s+'));
    if (tokens.isEmpty || tokens[0] == '00') {
      activeDtcCodes.clear();
      return;
    }

    final List<DtcCode> parsedList = [];
    for (int i = 0; i + 1 < tokens.length; i += 2) {
      final b1 = int.tryParse(tokens[i], radix: 16);
      final b2 = int.tryParse(tokens[i + 1], radix: 16);
      if (b1 != null && b2 != null && !(b1 == 0 && b2 == 0)) {
        final code = _decodeSaedtc(b1, b2);
        parsedList.add(DtcCode(
          code: code,
          description: _lookupDtcDescription(code),
          severity: _lookupDtcSeverity(code),
          system: _lookupDtcSystem(code),
        ));
      }
    }

    if (parsedList.isNotEmpty) {
      activeDtcCodes
        ..clear()
        ..addAll(parsedList);
    }
  }

  String _decodeSaedtc(int byte1, int byte2) {
    final categoryBits = (byte1 >> 6) & 0x03;
    final codeTypeBits = (byte1 >> 4) & 0x03;

    String prefix;
    switch (categoryBits) {
      case 0: prefix = 'P'; break;
      case 1: prefix = 'C'; break;
      case 2: prefix = 'B'; break;
      case 3: prefix = 'U'; break;
      default: prefix = 'P';
    }

    final d1 = codeTypeBits.toString();
    final d2 = (byte1 & 0x0F).toRadixString(16).toUpperCase();
    final d3 = ((byte2 >> 4) & 0x0F).toRadixString(16).toUpperCase();
    final d4 = (byte2 & 0x0F).toRadixString(16).toUpperCase();

    return '$prefix$d1$d2$d3$d4';
  }

  String _lookupDtcDescription(String code) {
    switch (code) {
      case 'P0300': return 'Random/Multiple Cylinder Misfire Detected';
      case 'P0171': return 'System Too Lean (Bank 1 O2 Sensor)';
      case 'C0035': return 'Left Front Wheel Speed Sensor Circuit Range/Performance';
      case 'P0420': return 'Catalyst System Efficiency Below Threshold (Bank 1)';
      case 'U0100': return 'Lost Communication with ECM/PCM "A"';
      case 'B0001': return 'Driver Frontal Stage 1 Deployment Control';
      default: return 'SAE J2012 Diagnostic Fault Code ($code)';
    }
  }

  String _lookupDtcSeverity(String code) {
    if (code.startsWith('C') || code == 'U0100') return 'High';
    if (code == 'P0300' || code == 'P0420') return 'Medium';
    return 'Low';
  }

  String _lookupDtcSystem(String code) {
    if (code.startsWith('P')) return 'Powertrain';
    if (code.startsWith('C')) return 'Chassis / ABS';
    if (code.startsWith('B')) return 'Body / SRS';
    if (code.startsWith('U')) return 'Network Communication';
    return 'Vehicle ECU';
  }

  /// Clears stored Diagnostic Trouble Codes (SAE J1979 Mode 04).
  Future<bool> clearDtcCodes() async {
    if (_isConnected) {
      _sendCommand('04'); // SAE J1979 Clear DTCs
      await Future.delayed(const Duration(milliseconds: 300));
    }
    activeDtcCodes.clear();
    return true;
  }

  void disconnect() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _socketSub?.cancel();
    _socketSub = null;
    _socket?.destroy();
    _socket = null;
    _isConnected = false;
  }
}
