import '../core/obd/obd_models.dart';
import '../core/analysis/health_analysis_engine.dart';

/// Mock OBD data for testing without a real device
class MockOBDData {
  static OBDDiagnosticData getGoodVehicleData() {
    return OBDDiagnosticData(
      storedDTCs: [],
      pendingDTCs: [],
      liveSensorData: {
        'Engine RPM': 1200.0,
        'Vehicle Speed': 0.0,
        'Coolant Temperature': 85.0,
        'Intake Air Temperature': 22.0,
        'MAF Flow Rate': 3.5,
        'Short Term Fuel Trim': 2.0,
        'Long Term Fuel Trim': 1.5,
        'O2 Sensor 1 (Bank 1)': 0.45,
        'O2 Sensor 2 (Bank 1)': 0.50,
        'Control Module Voltage': 13.8,
      },
      vehicleInfo: const VehicleInfo(vin: '1HGCB41JXMN109186'),
      readinessMonitors: [
        const ReadinessMonitor(name: 'Catalyst Monitor', isReady: true),
        const ReadinessMonitor(name: 'Heated Catalyst Monitor', isReady: true),
        const ReadinessMonitor(name: 'Evaporative System Monitor', isReady: true),
        const ReadinessMonitor(name: 'Secondary Air System Monitor', isReady: true),
        const ReadinessMonitor(name: 'A/C Refrigerant Monitor', isReady: true),
        const ReadinessMonitor(name: 'Oxygen Sensor Monitor', isReady: true),
        const ReadinessMonitor(name: 'Oxygen Sensor Heater Monitor', isReady: true),
        const ReadinessMonitor(name: 'EGR System Monitor', isReady: true),
      ],
      scanTime: DateTime.now(),
    );
  }

  static OBDDiagnosticData getCautionVehicleData() {
    return OBDDiagnosticData(
      storedDTCs: [
        const DTC(
          code: 'P0101',
          description: 'Mass Air Flow Circuit Range/Performance',
          isPending: false,
        ),
      ],
      pendingDTCs: [],
      liveSensorData: {
        'Engine RPM': 1500.0,
        'Vehicle Speed': 0.0,
        'Coolant Temperature': 95.0,
        'Intake Air Temperature': 25.0,
        'MAF Flow Rate': 4.2,
        'Short Term Fuel Trim': 8.0,
        'Long Term Fuel Trim': 6.5,
        'O2 Sensor 1 (Bank 1)': 0.55,
        'O2 Sensor 2 (Bank 1)': 0.60,
        'Control Module Voltage': 13.5,
      },
      vehicleInfo: const VehicleInfo(vin: '1HGCB41JXMN109186'),
      readinessMonitors: [
        const ReadinessMonitor(name: 'Catalyst Monitor', isReady: true),
        const ReadinessMonitor(name: 'Heated Catalyst Monitor', isReady: true),
        const ReadinessMonitor(name: 'Evaporative System Monitor', isReady: false),
        const ReadinessMonitor(name: 'Secondary Air System Monitor', isReady: true),
        const ReadinessMonitor(name: 'A/C Refrigerant Monitor', isReady: true),
        const ReadinessMonitor(name: 'Oxygen Sensor Monitor', isReady: true),
        const ReadinessMonitor(name: 'Oxygen Sensor Heater Monitor', isReady: true),
        const ReadinessMonitor(name: 'EGR System Monitor', isReady: true),
      ],
      scanTime: DateTime.now(),
    );
  }

  static OBDDiagnosticData getHighRiskVehicleData() {
    return OBDDiagnosticData(
      storedDTCs: [
        const DTC(
          code: 'P0300',
          description: 'Random/Multiple Cylinder Misfire Detected',
          isPending: false,
        ),
        const DTC(
          code: 'P0430',
          description: 'Catalyst System Efficiency Below Threshold',
          isPending: false,
        ),
      ],
      pendingDTCs: [
        const DTC(
          code: 'P0101',
          description: 'Mass Air Flow Circuit Range/Performance',
          isPending: true,
        ),
      ],
      liveSensorData: {
        'Engine RPM': 1800.0,
        'Vehicle Speed': 0.0,
        'Coolant Temperature': 108.0,
        'Intake Air Temperature': 35.0,
        'MAF Flow Rate': 6.5,
        'Short Term Fuel Trim': 18.0,
        'Long Term Fuel Trim': 22.0,
        'O2 Sensor 1 (Bank 1)': 0.05,
        'O2 Sensor 2 (Bank 1)': 0.92,
        'Control Module Voltage': 12.8,
      },
      vehicleInfo: const VehicleInfo(vin: '1HGCB41JXMN109186'),
      readinessMonitors: [
        const ReadinessMonitor(name: 'Catalyst Monitor', isReady: false),
        const ReadinessMonitor(name: 'Heated Catalyst Monitor', isReady: false),
        const ReadinessMonitor(name: 'Evaporative System Monitor', isReady: false),
        const ReadinessMonitor(name: 'Secondary Air System Monitor', isReady: false),
        const ReadinessMonitor(name: 'A/C Refrigerant Monitor', isReady: false),
        const ReadinessMonitor(name: 'Oxygen Sensor Monitor', isReady: false),
        const ReadinessMonitor(name: 'Oxygen Sensor Heater Monitor', isReady: false),
        const ReadinessMonitor(name: 'EGR System Monitor', isReady: false),
      ],
      scanTime: DateTime.now(),
    );
  }
}
