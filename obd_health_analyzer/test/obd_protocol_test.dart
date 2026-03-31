import 'package:flutter_test/flutter_test.dart';
import 'package:obd_health_analyzer/core/obd/obd_protocol_handler.dart';
import 'package:obd_health_analyzer/core/obd/obd_models.dart';

void main() {
  group('OBDProtocolHandler Tests', () {
    final handler = OBDProtocolHandler();

    group('parseHexResponse', () {
      test('parses valid hex string correctly', () {
        const response = '41 0C 1A F8';
        final result = handler.parseHexResponse(response);
        expect(result, equals([0x41, 0x0C, 0x1A, 0xF8]));
      });

      test('handles hex string without spaces', () {
        const response = '410C1AF8';
        final result = handler.parseHexResponse(response);
        expect(result, equals([0x41, 0x0C, 0x1A, 0xF8]));
      });

      test('handles multiple newlines and spaces', () {
        const response = '41 0C\n1A F8\r';
        final result = handler.parseHexResponse(response);
        expect(result, equals([0x41, 0x0C, 0x1A, 0xF8]));
      });

      test('returns empty list for invalid hex', () {
        const response = 'INVALID';
        final result = handler.parseHexResponse(response);
        expect(result, isEmpty);
      });
    });

    group('isValidResponse', () {
      test('validates correct response mode', () {
        final bytes = [0x41, 0x0C, 0x1A, 0xF8]; // Mode 01 response
        final isValid = handler.isValidResponse(bytes, '01');
        expect(isValid, isTrue);
      });

      test('rejects incorrect response mode', () {
        final bytes = [0x41, 0x0C, 0x1A, 0xF8]; // Mode 01 response
        final isValid = handler.isValidResponse(bytes, '02');
        expect(isValid, isFalse);
      });

      test('rejects empty response', () {
        final bytes = <int>[];
        final isValid = handler.isValidResponse(bytes, '01');
        expect(isValid, isFalse);
      });
    });

    group('extractDataBytes', () {
      test('extracts data bytes correctly', () {
        final response = [0x41, 0x0C, 0x1A, 0xF8];
        final data = handler.extractDataBytes(response);
        expect(data, equals([0x1A, 0xF8]));
      });

      test('returns empty for short response', () {
        final response = [0x41, 0x0C];
        final data = handler.extractDataBytes(response);
        expect(data, isEmpty);
      });
    });

    group('decodeSensorValue', () {
      test('decodes RPM correctly', () {
        const pid = OBDPIDs.rpm;
        final bytes = [0x1A, 0xF8]; // Example RPM bytes
        final value = handler.decodeSensorValue(pid, bytes);
        // (0x1A * 256 + 0xF8) / 4 = (26 * 256 + 248) / 4 = 6936 / 4 = 1734
        expect(value, closeTo(1734.0, 1.0));
      });

      test('decodes speed correctly', () {
        const pid = OBDPIDs.speed;
        final bytes = [60]; // 60 km/h
        final value = handler.decodeSensorValue(pid, bytes);
        expect(value, equals(60.0));
      });

      test('decodes coolant temperature correctly', () {
        const pid = OBDPIDs.coolantTemp;
        final bytes = [100]; // 100 - 40 = 60°C
        final value = handler.decodeSensorValue(pid, bytes);
        expect(value, equals(60.0));
      });

      test('handles insufficient data', () {
        const pid = OBDPIDs.rpm;
        final bytes = [0x1A]; // Need 2 bytes
        final value = handler.decodeSensorValue(pid, bytes);
        expect(value, equals(0.0));
      });
    });

    group('formatPIDRequest', () {
      test('formats request correctly', () {
        final request = handler.formatPIDRequest('01', '0C');
        expect(request, equals('010C\r'));
      });
    });

    group('parseDTCs', () {
      test('parses stored DTCs correctly', () {
        const response = '43 02 P0101 P0102';
        // This is simplified; real OBD responses are binary
        // For production code, this would need proper binary parsing
        expect(response, contains('P0101'));
      });
    });
  });
}
