import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/bluetooth/bluetooth_manager.dart';
import '../../core/obd/obd_models.dart';
import '../../core/obd/obd_protocol_handler.dart';
import '../../core/providers.dart';
import 'mock_obd_data.dart';

class ScanController {
  final Ref ref;

  ScanController(this.ref);

  /// Scan for OBD devices
  Future<void> scanForDevices() async {
    ref.read(scanStatusProvider.notifier).setScanning();
    ref.read(scanErrorProvider.notifier).clear();

    try {
      final btManager = ref.read(bluetoothManagerProvider);

      // Check if Bluetooth is available
      if (!await btManager.isBTAvailable()) {
        throw Exception('Bluetooth is not available or disabled');
      }

      // Scan for devices
      final devices = await btManager.scanForOBDDevices(
        timeout: const Duration(seconds: 10),
      );

      if (devices.isEmpty) {
        ref.read(scanErrorProvider.notifier)
            .setError('No OBD devices found. Ensure device is paired and in range.');
      } else {
        ref.read(scannedDevicesProvider.notifier).setDevices(devices);
      }

      ref.read(scanStatusProvider.notifier).setCompleted();
    } catch (e) {
      ref.read(scanErrorProvider.notifier).setError(e.toString());
      ref.read(scanStatusProvider.notifier).setError();
    }
  }

  /// Connect to selected device
  Future<bool> connectToDevice(BTDevice device) async {
    try {
      final btManager = ref.read(bluetoothManagerProvider);

      final connected = await btManager.connect(device);

      if (connected) {
        ref.read(connectedDeviceProvider.notifier).setDevice(device);
        return true;
      } else {
        throw Exception('Failed to connect to device');
      }
    } catch (e) {
      ref.read(scanErrorProvider.notifier).setError('Connection failed: $e');
      return false;
    }
  }

  /// Disconnect from device
  Future<void> disconnectDevice() async {
    try {
      final btManager = ref.read(bluetoothManagerProvider);
      await btManager.disconnect();
      ref.read(connectedDeviceProvider.notifier).clear();
    } catch (e) {
      ref.read(scanErrorProvider.notifier).setError('Disconnect error: $e');
    }
  }

  /// Perform full OBD scan
  Future<void> performOBDScan() async {
    try {
      ref.read(scanProgressProvider.notifier).reset();
      ref.read(scanErrorProvider.notifier).clear();

      final useMock = ref.read(useMockDataProvider);

      if (useMock) {
        // Use mock data for testing
        await _performMockScan();
      } else {
        await _performRealScan();
      }
    } catch (e) {
      ref.read(scanErrorProvider.notifier)
          .setError('OBD scan failed: ${e.toString()}');
    }
  }

  Future<void> _performMockScan() async {
    // Simulate scanning with progress updates
    for (int i = 0; i <= 100; i += 10) {
      ref.read(scanProgressProvider.notifier).setProgress(i);
      await Future.delayed(const Duration(milliseconds: 200));
    }

    // Return good vehicle data as default mock
    final mockData = MockOBDData.getGoodVehicleData();
    ref.read(obdDiagnosticDataProvider.notifier).setData(mockData);

    // Perform analysis
    final engine = ref.read(healthAnalysisEngineProvider);
    final result = engine.analyzeHealth(mockData);
    ref.read(healthAnalysisResultProvider.notifier).setResult(result);
  }

  Future<void> _performRealScan() async {
    final connectedDevice = ref.read(connectedDeviceProvider);
    if (connectedDevice == null) {
      throw Exception('No device connected');
    }

    final btManager = ref.read(bluetoothManagerProvider);
    final protocolHandler = ref.read(obdProtocolHandlerProvider);

    // Step 1: Initialize connection (send ATZ reset)
    ref.read(scanProgressProvider.notifier).setProgress(5);
    try {
      await btManager.sendCommandWithResponse('ATZ\r',
          timeout: const Duration(seconds: 2));
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      // Ignore initialization errors
    }

    // Step 2: Get stored DTCs
    ref.read(scanProgressProvider.notifier).setProgress(20);
    final storedDTCs = await protocolHandler.requestStoredDTCs(
      (cmd) => btManager.sendCommandWithResponse(cmd),
    );

    // Step 3: Get pending DTCs
    ref.read(scanProgressProvider.notifier).setProgress(30);
    final pendingDTCs = await protocolHandler.requestPendingDTCs(
      (cmd) => btManager.sendCommandWithResponse(cmd),
    );

    // Step 4: Get live sensor data
    ref.read(scanProgressProvider.notifier).setProgress(40);
    final liveSensorData = <String, double>{};

    for (int i = 0; i < OBDPIDs.allLiveDataPIDs.length; i++) {
      final pid = OBDPIDs.allLiveDataPIDs[i];
      final reading = await protocolHandler.requestLiveData(
        pid,
        (cmd) => btManager.sendCommandWithResponse(cmd),
      );

      if (reading != null) {
        liveSensorData[reading.name] = reading.value;
      }

      // Update progress
      final progress = 40 + ((i + 1) / OBDPIDs.allLiveDataPIDs.length * 30).toInt();
      ref.read(scanProgressProvider.notifier).setProgress(progress);
    }

    // Step 5: Get vehicle info
    ref.read(scanProgressProvider.notifier).setProgress(75);
    final vehicleInfo = await protocolHandler.requestVehicleInfo(
      (cmd) => btManager.sendCommandWithResponse(cmd),
    );

    // Step 6: Get readiness monitors
    ref.read(scanProgressProvider.notifier).setProgress(85);
    final monitors = await protocolHandler.requestReadinessMonitors(
      (cmd) => btManager.sendCommandWithResponse(cmd),
    );

    // Complete scan
    ref.read(scanProgressProvider.notifier).setProgress(95);

    final diagnosticData = OBDDiagnosticData(
      storedDTCs: storedDTCs,
      pendingDTCs: pendingDTCs,
      liveSensorData: liveSensorData,
      vehicleInfo: vehicleInfo,
      readinessMonitors: monitors,
      scanTime: DateTime.now(),
    );

    ref.read(obdDiagnosticDataProvider.notifier).setData(diagnosticData);

    // Perform analysis
    final engine = ref.read(healthAnalysisEngineProvider);
    final result = engine.analyzeHealth(diagnosticData);
    ref.read(healthAnalysisResultProvider.notifier).setResult(result);

    ref.read(scanProgressProvider.notifier).setProgress(100);
  }
}

/// Provider for ScanController
final scanControllerProvider = Provider<ScanController>((ref) {
  return ScanController(ref);
});
