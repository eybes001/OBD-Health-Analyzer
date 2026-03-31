import 'package:equatable/equatable.dart';

/// Represents a PID (Parameter ID) in OBD-II
class PID extends Equatable {
  final String mode;
  final String pid;
  final String name;
  final String unit;
  final int responseLength; // Expected number of data bytes
  final double Function(List<int>) decoder; // Function to decode raw bytes
  
  const PID({
    required this.mode,
    required this.pid,
    required this.name,
    required this.unit,
    required this.responseLength,
    required this.decoder,
  });

  String get command => mode + pid;

  @override
  List<Object?> get props => [mode, pid, name];
}

/// OBD-II supported PIDs
class OBDPIDs {
  // Mode 01: Live Data
  static final rpm = PID(
    mode: '01',
    pid: '0C',
    name: 'Engine RPM',
    unit: 'rpm',
    responseLength: 2,
    decoder: (bytes) => ((bytes[0] * 256 + bytes[1]) / 4).toDouble(),
  );

  static final speed = PID(
    mode: '01',
    pid: '0D',
    name: 'Vehicle Speed',
    unit: 'km/h',
    responseLength: 1,
    decoder: (bytes) => bytes[0].toDouble(),
  );

  static final coolantTemp = PID(
    mode: '01',
    pid: '05',
    name: 'Coolant Temperature',
    unit: '°C',
    responseLength: 1,
    decoder: (bytes) => bytes[0] - 40.0,
  );

  static final intakeTemp = PID(
    mode: '01',
    pid: '0F',
    name: 'Intake Air Temperature',
    unit: '°C',
    responseLength: 1,
    decoder: (bytes) => bytes[0] - 40.0,
  );

  static final mafFlow = PID(
    mode: '01',
    pid: '10',
    name: 'MAF Flow Rate',
    unit: 'g/s',
    responseLength: 2,
    decoder: (bytes) => (bytes[0] * 256 + bytes[1]) / 100.0,
  );

  static final stft = PID(
    mode: '01',
    pid: '06',
    name: 'Short Term Fuel Trim',
    unit: '%',
    responseLength: 1,
    decoder: (bytes) => ((bytes[0] - 128) / 128.0) * 100.0,
  );

  static final ltft = PID(
    mode: '01',
    pid: '07',
    name: 'Long Term Fuel Trim',
    unit: '%',
    responseLength: 1,
    decoder: (bytes) => ((bytes[0] - 128) / 128.0) * 100.0,
  );

  static final o2Sensor1 = PID(
    mode: '01',
    pid: '14',
    name: 'O2 Sensor 1 (Bank 1)',
    unit: 'V',
    responseLength: 2,
    decoder: (bytes) => bytes[0] / 200.0,
  );

  static final o2Sensor2 = PID(
    mode: '01',
    pid: '15',
    name: 'O2 Sensor 2 (Bank 1)',
    unit: 'V',
    responseLength: 2,
    decoder: (bytes) => bytes[0] / 200.0,
  );

  static final batteryVoltage = PID(
    mode: '01',
    pid: '42',
    name: 'Control Module Voltage',
    unit: 'V',
    responseLength: 2,
    decoder: (bytes) => (bytes[0] * 256 + bytes[1]) / 1000.0,
  );

  static final allLiveDataPIDs = [
    rpm,
    speed,
    coolantTemp,
    intakeTemp,
    mafFlow,
    stft,
    ltft,
    o2Sensor1,
    o2Sensor2,
    batteryVoltage,
  ];
}

/// Diagnostic Trouble Code
class DTC extends Equatable {
  final String code; // e.g., "P0101"
  final String description;
  final bool isPending;

  const DTC({
    required this.code,
    required this.description,
    required this.isPending,
  });

  @override
  List<Object?> get props => [code, isPending];
}

/// OBD-II Sensor Reading
class SensorReading extends Equatable {
  final String name;
  final double value;
  final String unit;
  final DateTime timestamp;

  const SensorReading({
    required this.name,
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [name, value, unit, timestamp];
}

/// Vehicle Information from Mode 09
class VehicleInfo extends Equatable {
  final String? vin;
  final String? calibrationId;
  final String? calibrationVerification;

  const VehicleInfo({
    this.vin,
    this.calibrationId,
    this.calibrationVerification,
  });

  @override
  List<Object?> get props => [vin, calibrationId, calibrationVerification];
}

/// Monitor readiness status
class ReadinessMonitor extends Equatable {
  final String name;
  final bool isReady;

  const ReadinessMonitor({
    required this.name,
    required this.isReady,
  });

  @override
  List<Object?> get props => [name, isReady];
}

/// Complete OBD-II diagnostic data
class OBDDiagnosticData extends Equatable {
  final List<DTC> storedDTCs;
  final List<DTC> pendingDTCs;
  final Map<String, double> liveSensorData;
  final VehicleInfo vehicleInfo;
  final List<ReadinessMonitor> readinessMonitors;
  final DateTime scanTime;

  const OBDDiagnosticData({
    required this.storedDTCs,
    required this.pendingDTCs,
    required this.liveSensorData,
    required this.vehicleInfo,
    required this.readinessMonitors,
    required this.scanTime,
  });

  @override
  List<Object?> get props => [
    storedDTCs,
    pendingDTCs,
    liveSensorData,
    vehicleInfo,
    readinessMonitors,
    scanTime,
  ];
}
