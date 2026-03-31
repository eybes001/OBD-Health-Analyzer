import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../bluetooth/bluetooth_manager.dart';
import '../obd/obd_protocol_handler.dart';
import '../obd/obd_models.dart';
import '../analysis/health_analysis_engine.dart';

/// Bluetooth Manager Provider
final bluetoothManagerProvider = Provider<BluetoothManager>((ref) {
  return BluetoothManager();
});

/// OBD Protocol Handler Provider
final obdProtocolHandlerProvider = Provider<OBDProtocolHandler>((ref) {
  return OBDProtocolHandler();
});

/// Health Analysis Engine Provider
final healthAnalysisEngineProvider = Provider<HealthAnalysisEngine>((ref) {
  return HealthAnalysisEngine();
});

/// Scanned BT Devices State
final scannedDevicesProvider = StateNotifierProvider<
    ScannedDevicesNotifier,
    List<BTDevice>>((ref) {
  return ScannedDevicesNotifier();
});

class ScannedDevicesNotifier extends StateNotifier<List<BTDevice>> {
  ScannedDevicesNotifier() : super([]);

  void setDevices(List<BTDevice> devices) {
    state = devices;
  }

  void addDevice(BTDevice device) {
    if (!state.any((d) => d.id == device.id)) {
      state = [...state, device];
    }
  }

  void clear() {
    state = [];
  }
}

/// Connected Device State
final connectedDeviceProvider =
    StateNotifierProvider<ConnectedDeviceNotifier, BTDevice?>((ref) {
  return ConnectedDeviceNotifier();
});

class ConnectedDeviceNotifier extends StateNotifier<BTDevice?> {
  ConnectedDeviceNotifier() : super(null);

  void setDevice(BTDevice? device) {
    state = device;
  }

  void clear() {
    state = null;
  }
}

/// OBD Diagnostic Data State
final obdDiagnosticDataProvider =
    StateNotifierProvider<OBDDiagnosticDataNotifier, OBDDiagnosticData?>(
        (ref) {
  return OBDDiagnosticDataNotifier();
});

class OBDDiagnosticDataNotifier extends StateNotifier<OBDDiagnosticData?> {
  OBDDiagnosticDataNotifier() : super(null);

  void setData(OBDDiagnosticData data) {
    state = data;
  }

  void clear() {
    state = null;
  }
}

/// Health Analysis Result State
final healthAnalysisResultProvider =
    StateNotifierProvider<HealthAnalysisResultNotifier, HealthAnalysisResult?>(
        (ref) {
  return HealthAnalysisResultNotifier();
});

class HealthAnalysisResultNotifier
    extends StateNotifier<HealthAnalysisResult?> {
  HealthAnalysisResultNotifier() : super(null);

  void setResult(HealthAnalysisResult result) {
    state = result;
  }

  void clear() {
    state = null;
  }
}

/// Scan Status
enum ScanStatus { idle, scanning, completed, error }

final scanStatusProvider =
    StateNotifierProvider<ScanStatusNotifier, ScanStatus>((ref) {
  return ScanStatusNotifier();
});

class ScanStatusNotifier extends StateNotifier<ScanStatus> {
  ScanStatusNotifier() : super(ScanStatus.idle);

  void setScanning() {
    state = ScanStatus.scanning;
  }

  void setCompleted() {
    state = ScanStatus.completed;
  }

  void setError() {
    state = ScanStatus.error;
  }

  void setIdle() {
    state = ScanStatus.idle;
  }
}

/// Scan Error Message
final scanErrorProvider =
    StateNotifierProvider<ScanErrorNotifier, String?>((ref) {
  return ScanErrorNotifier();
});

class ScanErrorNotifier extends StateNotifier<String?> {
  ScanErrorNotifier() : super(null);

  void setError(String message) {
    state = message;
  }

  void clear() {
    state = null;
  }
}

/// Scan Progress (0-100)
final scanProgressProvider =
    StateNotifierProvider<ScanProgressNotifier, int>((ref) {
  return ScanProgressNotifier();
});

class ScanProgressNotifier extends StateNotifier<int> {
  ScanProgressNotifier() : super(0);

  void setProgress(int value) {
    state = value;
  }

  void reset() {
    state = 0;
  }
}

/// Mock OBD Data Provider (for testing without device)
final useMockDataProvider =
    StateNotifierProvider<UseMockDataNotifier, bool>((ref) {
  return UseMockDataNotifier();
});

class UseMockDataNotifier extends StateNotifier<bool> {
  UseMockDataNotifier() : super(false);

  void toggle() {
    state = !state;
  }
}
