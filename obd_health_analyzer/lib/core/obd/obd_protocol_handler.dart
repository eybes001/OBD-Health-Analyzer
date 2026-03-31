import 'package:logger/logger.dart';
import 'obd_models.dart';

/// Handles OBD-II protocol communication and parsing
class OBDProtocolHandler {
  final Logger _logger = Logger();

  /// Format a PID request for serial transmission
  String formatPIDRequest(String mode, String pid) {
    return '$mode$pid\r';
  }

  /// Parse a raw HEX response from OBD device
  /// Standard OBD-II response format: [MODE+0x40] [PID] [Data...]
  /// Example: "41 0C 1A F8" for RPM request
  List<int> parseHexResponse(String response) {
    try {
      final cleaned = response.replaceAll(' ', '').replaceAll('\n', '').replaceAll('\r', '').trim();
      final bytes = <int>[];
      
      for (int i = 0; i < cleaned.length; i += 2) {
        if (i + 1 < cleaned.length) {
          bytes.add(int.parse(cleaned.substring(i, i + 2), radix: 16));
        }
      }
      
      return bytes;
    } catch (e) {
      _logger.e('Error parsing HEX response: $response', error: e);
      return [];
    }
  }

  /// Validate OBD response
  bool isValidResponse(List<int> bytes, String requestMode) {
    if (bytes.isEmpty) return false;
    
    // Expected response mode is request mode + 0x40
    final expectedMode = int.parse(requestMode, radix: 16) + 0x40;
    return bytes[0] == expectedMode;
  }

  /// Extract data bytes from response (skips mode and PID)
  List<int> extractDataBytes(List<int> responseBytes) {
    if (responseBytes.length < 3) return [];
    // Skip mode (1 byte) and PID (1 byte), return data
    return responseBytes.sublist(2);
  }

  /// Parse DTC from OBD response (Mode 03 or 07)
  /// Format: [STATUS] [DTC1_HIGH] [DTC1_LOW] [FRAME_DATA]
  List<DTC> parseDTCs(String response, bool isPending) {
    final bytes = parseHexResponse(response);
    final dtcs = <DTC>[];

    // DTC bytes come in pairs: first byte is high, second is low
    for (int i = 2; i < bytes.length; i += 2) {
      if (i + 1 < bytes.length) {
        final high = bytes[i];
        final low = bytes[i + 1];
        
        if (high == 0 && low == 0) continue; // No more DTCs
        
        final code = _dtcBytesToCode(high, low);
        final description = _getDTCDescription(code);
        
        dtcs.add(DTC(
          code: code,
          description: description,
          isPending: isPending,
        ));
      }
    }

    return dtcs;
  }

  /// Convert DTC bytes to DTC code (e.g., "P0101")
  String _dtcBytesToCode(int high, int low) {
    // First character based on bit 7+6 of high byte
    final first = ((high >> 6) & 0x03);
    final dtcClass = _dtcClassMap[first] ?? 'U';
    
    // Remaining bits of high byte
    final hexHigh = (high & 0x3F).toRadixString(16).toUpperCase().padLeft(2, '0');
    final hexLow = low.toRadixString(16).toUpperCase().padLeft(2, '0');
    
    return '$dtcClass${hexHigh.substring(0, 1)}${(int.parse(hexHigh.substring(1), radix: 16) ~/100).toString()}$hexLow';
  }

  static const Map<int, String> _dtcClassMap = {
    0: 'P', // Powertrain
    1: 'C', // Chassis
    2: 'B', // Body
    3: 'U', // Network / Undefined
  };

  /// Generic DTC descriptions (production app would use full database)
  String _getDTCDescription(String code) {
    const descriptions = {
      'P0101': 'Mass or Volume Air Flow Circuit Range/Performance',
      'P0102': 'Mass or Volume Air Flow Circuit Low Input',
      'P0103': 'Mass or Volume Air Flow Circuit High Input',
      'P0105': 'Manifold Absolute Pressure/Barometric Pressure Circuit Malfunction',
      'P0106': 'Manifold Absolute Pressure/Barometric Pressure Circuit Range/Performance',
      'P0107': 'Manifold Absolute Pressure/Barometric Pressure Circuit Low Input',
      'P0108': 'Manifold Absolute Pressure/Barometric Pressure Circuit High Input',
      'P0110': 'Intake Air Temperature Circuit Malfunction',
      'P0115': 'Engine Coolant Temperature Circuit Malfunction',
      'P0116': 'Engine Coolant Temperature Circuit Range/Performance',
      'P0117': 'Engine Coolant Temperature Circuit Low Input',
      'P0118': 'Engine Coolant Temperature Circuit High Input',
      'P0120': 'Throttle/Pedal Position Switch A Circuit Malfunction',
      'P0300': 'Random/Multiple Cylinder Misfire Detected',
      'P0430': 'Catalyst System Efficiency Below Threshold (Bank 2)',
      'P0500': 'Vehicle Speed Sensor Malfunction',
      'P0505': 'Idle Air Control System Malfunction',
      'P0600': 'Serial Communication Link Malfunction',
      'P0700': 'Transmission Control System Malfunction',
      'P1000': 'OBD System Ready',
    };
    
    return descriptions[code] ?? 'Unknown Diagnostic Code';
  }

  /// Decode sensor value using PID decoder
  double decodeSensorValue(PID pid, List<int> dataBytes) {
    try {
      if (dataBytes.length < pid.responseLength) {
        _logger.w('Insufficient data bytes for ${pid.name}');
        return 0.0;
      }
      
      final relevantBytes = dataBytes.take(pid.responseLength).toList();
      return pid.decoder(relevantBytes);
    } catch (e) {
      _logger.e('Error decoding ${pid.name}: $e');
      return 0.0;
    }
  }

  /// Request Mode 01 (live data)
  Future<SensorReading?> requestLiveData(
    PID pid,
    Future<String> Function(String) sendCommand,
  ) async {
    try {
      final command = formatPIDRequest(pid.mode, pid.pid);
      final response = await sendCommand(command).timeout(
        const Duration(seconds: 2),
        onTimeout: () {
          _logger.w('Timeout requesting ${pid.name}');
          return '';
        },
      );

      if (response.isEmpty) return null;

      final bytes = parseHexResponse(response);
      if (!isValidResponse(bytes, pid.mode)) {
        _logger.w('Invalid response for ${pid.name}');
        return null;
      }

      final dataBytes = extractDataBytes(bytes);
      final value = decodeSensorValue(pid, dataBytes);

      return SensorReading(
        name: pid.name,
        value: value,
        unit: pid.unit,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      _logger.e('Error requesting live data ${pid.name}: $e');
      return null;
    }
  }

  /// Request Mode 03 (stored DTC)
  Future<List<DTC>> requestStoredDTCs(
    Future<String> Function(String) sendCommand,
  ) async {
    try {
      final response = await sendCommand('03\r').timeout(
        const Duration(seconds: 3),
        onTimeout: () => '',
      );

      if (response.isEmpty) return [];
      return parseDTCs(response, false);
    } catch (e) {
      _logger.e('Error requesting stored DTCs: $e');
      return [];
    }
  }

  /// Request Mode 07 (pending DTC)
  Future<List<DTC>> requestPendingDTCs(
    Future<String> Function(String) sendCommand,
  ) async {
    try {
      final response = await sendCommand('07\r').timeout(
        const Duration(seconds: 3),
        onTimeout: () => '',
      );

      if (response.isEmpty) return [];
      return parseDTCs(response, true);
    } catch (e) {
      _logger.e('Error requesting pending DTCs: $e');
      return [];
    }
  }

  /// Request vehicle info (Mode 09)
  Future<VehicleInfo> requestVehicleInfo(
    Future<String> Function(String) sendCommand,
  ) async {
    try {
      // Request VIN (0902)
      final vinResponse = await sendCommand('0902\r').timeout(
        const Duration(seconds: 2),
        onTimeout: () => '',
      );

      String? vin;
      if (vinResponse.isNotEmpty) {
        vin = _parseVIN(vinResponse);
      }

      return VehicleInfo(vin: vin);
    } catch (e) {
      _logger.e('Error requesting vehicle info: $e');
      return const VehicleInfo();
    }
  }

  String? _parseVIN(String response) {
    try {
      final bytes = parseHexResponse(response);
      if (bytes.length < 3) return null;
      
      // Skip mode and data count, convert remaining bytes to ASCII
      final vinBytes = bytes.skip(3);
      return String.fromCharCodes(vinBytes.where((b) => b > 31 && b < 127));
    } catch (e) {
      _logger.e('Error parsing VIN: $e');
      return null;
    }
  }

  /// Get readiness monitors (Mode 01, PID 01)
  Future<List<ReadinessMonitor>> requestReadinessMonitors(
    Future<String> Function(String) sendCommand,
  ) async {
    try {
      final response = await sendCommand('0101\r').timeout(
        const Duration(seconds: 2),
        onTimeout: () => '',
      );

      if (response.isEmpty) return [];

      final bytes = parseHexResponse(response);
      if (bytes.length < 5) return []; // Need at least mode, pid, and 4 data bytes

      // Bit 0-7 of byte 3 (index 3) contains monitor status
      final byte3 = bytes[3];

      return [
        ReadinessMonitor(name: 'Catalyst Monitor', isReady: (byte3 & 0x01) == 0),
        ReadinessMonitor(name: 'Heated Catalyst Monitor', isReady: (byte3 & 0x02) == 0),
        ReadinessMonitor(name: 'Evaporative System Monitor', isReady: (byte3 & 0x04) == 0),
        ReadinessMonitor(name: 'Secondary Air System Monitor', isReady: (byte3 & 0x08) == 0),
        ReadinessMonitor(name: 'A/C Refrigerant Monitor', isReady: (byte3 & 0x10) == 0),
        ReadinessMonitor(name: 'Oxygen Sensor Monitor', isReady: (byte3 & 0x20) == 0),
        ReadinessMonitor(name: 'Oxygen Sensor Heater Monitor', isReady: (byte3 & 0x40) == 0),
        ReadinessMonitor(name: 'EGR System Monitor', isReady: (byte3 & 0x80) == 0),
      ];
    } catch (e) {
      _logger.e('Error requesting readiness monitors: $e');
      return [];
    }
  }
}
