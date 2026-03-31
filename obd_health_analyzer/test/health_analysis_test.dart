import 'package:flutter_test/flutter_test.dart';
import 'package:obd_health_analyzer/core/analysis/health_analysis_engine.dart';
import 'package:obd_health_analyzer/core/obd/obd_models.dart';

void main() {
  group('HealthAnalysisEngine Tests', () {
    final engine = HealthAnalysisEngine();

    group('analyzeHealth - Scoring', () {
      test('returns perfect score for healthy vehicle', () {
        final data = OBDDiagnosticData(
          storedDTCs: [],
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 2.0,
            'Long Term Fuel Trim': 1.5,
            'Coolant Temperature': 85.0,
            'O2 Sensor 1 (Bank 1)': 0.45,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [
            const ReadinessMonitor(name: 'Catalyst Monitor', isReady: true),
          ],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.score, equals(100));
        expect(result.riskLevel, equals(HealthRiskLevel.good));
      });

      test('deducts points for stored DTCs', () {
        final data = OBDDiagnosticData(
          storedDTCs: [
            const DTC(
              code: 'P0101',
              description: 'Mass Air Flow',
              isPending: false,
            ),
          ],
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 2.0,
            'Long Term Fuel Trim': 1.5,
            'Coolant Temperature': 85.0,
            'O2 Sensor 1 (Bank 1)': 0.45,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [
            const ReadinessMonitor(name: 'Catalyst Monitor', isReady: true),
          ],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.score, equals(70)); // 100 - 30 = 70
        expect(result.riskLevel, equals(HealthRiskLevel.caution));
      });

      test('deducts points for pending DTCs', () {
        final data = OBDDiagnosticData(
          storedDTCs: [],
          pendingDTCs: [
            const DTC(
              code: 'P0101',
              description: 'Mass Air Flow',
              isPending: true,
            ),
          ],
          liveSensorData: {
            'Short Term Fuel Trim': 2.0,
            'Long Term Fuel Trim': 1.5,
            'Coolant Temperature': 85.0,
            'O2 Sensor 1 (Bank 1)': 0.45,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [
            const ReadinessMonitor(name: 'Catalyst Monitor', isReady: true),
          ],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.score, equals(85)); // 100 - 15 = 85
        expect(result.riskLevel, equals(HealthRiskLevel.good));
      });

      test('deducts points for high fuel trim', () {
        final data = OBDDiagnosticData(
          storedDTCs: [],
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 18.0,
            'Long Term Fuel Trim': 22.0,
            'Coolant Temperature': 85.0,
            'O2 Sensor 1 (Bank 1)': 0.45,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [
            const ReadinessMonitor(name: 'Catalyst Monitor', isReady: true),
          ],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.score, equals(75)); // 100 - 25 = 75
        expect(result.riskLevel, equals(HealthRiskLevel.caution));
      });

      test('deducts points for high coolant temperature', () {
        final data = OBDDiagnosticData(
          storedDTCs: [],
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 2.0,
            'Long Term Fuel Trim': 1.5,
            'Coolant Temperature': 110.0, // Too high
            'O2 Sensor 1 (Bank 1)': 0.45,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [
            const ReadinessMonitor(name: 'Catalyst Monitor', isReady: true),
          ],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.score, equals(85)); // 100 - 15 = 85
        expect(result.riskLevel, equals(HealthRiskLevel.good));
      });

      test('score is clamped between 0 and 100', () {
        final data = OBDDiagnosticData(
          storedDTCs: List.generate(
            10,
            (i) => const DTC(code: 'P0000', description: 'Test', isPending: false),
          ),
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 30.0,
            'Long Term Fuel Trim': 30.0,
            'Coolant Temperature': 120.0,
            'O2 Sensor 1 (Bank 1)': 0.05,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.score, greaterThanOrEqualTo(0));
        expect(result.score, lessThanOrEqualTo(100));
      });
    });

    group('analyzeHealth - Risk Levels', () {
      test('GOOD risk level for score >= 85', () {
        final data = OBDDiagnosticData(
          storedDTCs: [],
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 2.0,
            'Long Term Fuel Trim': 1.5,
            'Coolant Temperature': 85.0,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.riskLevel, equals(HealthRiskLevel.good));
      });

      test('CAUTION risk level for score 60-84', () {
        final data = OBDDiagnosticData(
          storedDTCs: [
            const DTC(code: 'P0101', description: 'Test', isPending: false),
          ],
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 2.0,
            'Long Term Fuel Trim': 1.5,
            'Coolant Temperature': 85.0,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.riskLevel, equals(HealthRiskLevel.caution));
      });

      test('HIGH RISK level for score < 60', () {
        final data = OBDDiagnosticData(
          storedDTCs: [
            const DTC(code: 'P0101', description: 'Test', isPending: false),
            const DTC(code: 'P0102', description: 'Test', isPending: false),
            const DTC(code: 'P0300', description: 'Test', isPending: false),
          ],
          pendingDTCs: [],
          liveSensorData: {
            'Short Term Fuel Trim': 25.0,
            'Long Term Fuel Trim': 25.0,
            'Coolant Temperature': 110.0,
          },
          vehicleInfo: const VehicleInfo(),
          readinessMonitors: [],
          scanTime: DateTime.now(),
        );

        final result = engine.analyzeHealth(data);
        expect(result.riskLevel, equals(HealthRiskLevel.highRisk));
      });
    });

    group('calculateRollingAverage', () {
      test('calculates average of values', () {
        final values = [1.0, 2.0, 3.0, 4.0, 5.0];
        final avg = engine.calculateRollingAverage(values, window: 5);
        expect(avg, equals(3.0));
      });

      test('respects window size', () {
        final values = [1.0, 2.0, 3.0, 4.0, 5.0];
        final avg = engine.calculateRollingAverage(values, window: 3);
        // Should average last 3: (3 + 4 + 5) / 3 = 4
        expect(avg, equals(4.0));
      });

      test('handles empty list', () {
        final values = <double>[];
        final avg = engine.calculateRollingAverage(values);
        expect(avg, equals(0.0));
      });
    });

    group('normalizeSensorValue', () {
      test('normalizes value to 0-1 range', () {
        const min = 0.0;
        const max = 100.0;
        const value = 50.0;
        final normalized = engine.normalizeSensorValue(value, min, max);
        expect(normalized, equals(0.5));
      });

      test('clamps value above max to 1.0', () {
        const min = 0.0;
        const max = 100.0;
        const value = 150.0;
        final normalized = engine.normalizeSensorValue(value, min, max);
        expect(normalized, equals(1.0));
      });

      test('clamps value below min to 0.0', () {
        const min = 0.0;
        const max = 100.0;
        const value = -50.0;
        final normalized = engine.normalizeSensorValue(value, min, max);
        expect(normalized, equals(0.0));
      });

      test('returns 0 for invalid range', () {
        const min = 100.0;
        const max = 100.0;
        const value = 50.0;
        final normalized = engine.normalizeSensorValue(value, min, max);
        expect(normalized, equals(0.0));
      });
    });
  });
}
