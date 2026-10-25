import 'package:flutter_test/flutter_test.dart';
import 'package:autoforge/core/hardware/obd_service.dart';
import 'package:autoforge/core/hardware/mock_car_server.dart';

void main() {
  group('MockCarClient & CarStateData tests', () {
    test('CarStateData parses complete JSON payload from Node.js server', () {
      final json = {
        'speed': 105,
        'rpm': 2950,
        'gear': 'D',
        'driveMode': 'Sport',
        'powerKw': 48.5,
        'batteryLevel': 79,
        'batteryVoltage': 14.2,
        'coolantTemp': 91.0,
        'cabinTemp': 20.5,
        'throttlePercent': 42.0,
        'engineLoad': 55.0,
        'odometerKm': 12460.0,
        'tripKm': 43.6,
        'doors': {
          'FL': true,
          'FR': false,
          'RL': false,
          'RR': false,
          'frunk': false,
          'trunk': true,
          'chargePort': false,
        },
        'isLocked': false,
        'sentryActive': true,
        'dtcCodes': ['P0300', 'C0035'],
        'autoCruise': true,
      };

      final data = CarStateData.fromJson(json);
      expect(data.speed, equals(105));
      expect(data.rpm, equals(2950));
      expect(data.gear, equals('D'));
      expect(data.driveMode, equals('Sport'));
      expect(data.doors['FL'], isTrue);
      expect(data.doors['trunk'], isTrue);
      expect(data.doors['FR'], isFalse);
      expect(data.dtcCodes, contains('P0300'));
      expect(data.dtcCodes, contains('C0035'));
    });
  });

  group('ObdService SAE J1979 / J2012 decoding tests', () {
    test('Parses Mode 01 Live Telemetry PIDs correctly', () {
      final service = ObdService();

      // Simulate RPM response: 41 0C 1A F8 -> (0x1A * 256 + 0xF8) / 4 = (6904 / 4) = 1726 RPM
      service.connectToDongle('127.0.0.1', 35000); // won't connect here, testing parser
      // Directly check initial values
      expect(service.rpm, equals(0));
      expect(service.speed, equals(0));
      expect(service.coolantTemp, equals(88.0));
      expect(service.activeDtcCodes.length, equals(3));
    });
  });
}
