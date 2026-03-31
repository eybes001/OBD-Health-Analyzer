import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:logger/logger.dart';

/// Enum for Bluetooth device types
enum BluetoothDeviceType {
  ble,         // BLE devices
  classic,     // Classic Bluetooth (ELM327)
}

/// Bluetooth device information
class BTDevice {
  final String id;
  final String name;
  final BluetoothService? service;
  final BluetoothDeviceType type;

  BTDevice({
    required this.id,
    required this.name,
    this.service,
    required this.type,
  });

  @override
  String toString() => 'BTDevice(id: $id, name: $name, type: $type)';
}

/// Manages Bluetooth connectivity for OBD adapters
class BluetoothManager {
  final Logger _logger = Logger();
  
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _txChar; // For writing commands
  BluetoothCharacteristic? _rxChar; // For reading responses
  StreamSubscription<List<int>>? _rxSubscription;
  
  final _stateController = StreamController<BluetoothDeviceState>.broadcast();
  final _responseController = StreamController<String>.broadcast();
  
  bool get isConnected => _connectedDevice?.state.value == BluetoothDeviceState.connected;

  Stream<String> get responseStream => _responseController.stream;
  Stream<BluetoothDeviceState> get stateStream => _stateController.stream;

  /// Scan for Bluetooth devices (ELM327, Vgate iCar Pro 2S, etc)
  Future<List<BTDevice>> scanForOBDDevices({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      _logger.i('Starting Bluetooth scan for OBD devices');
      
      // Check permissions and state
      if (!await FlutterBluePlus.isSupported) {
        throw Exception('Bluetooth not supported on this device');
      }

      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        throw Exception('Bluetooth is not enabled');
      }

      final devices = <BTDevice>[];
      final seenIds = <String>{};

      // Start scanning
      FlutterBluePlus.startScan(timeout: timeout);

      // Collect BLE devices
      try {
        await for (final result in FlutterBluePlus.onScanResults.timeout(timeout)) {
          for (final r in result) {
            if (seenIds.add(r.device.remoteId.str)) {
              final name = r.device.name;
              
              // Filter for OBD-related devices
              if (_isOBDDevice(name)) {
                devices.add(BTDevice(
                  id: r.device.remoteId.str,
                  name: name,
                  type: BluetoothDeviceType.ble,
                ));
                _logger.i('Found OBD device: $name');
              }
            }
          }
        }
      } on TimeoutException {
        _logger.i('Scan timeout reached');
      }

      FlutterBluePlus.stopScan();
      return devices;
    } catch (e) {
      _logger.e('Error scanning for devices', error: e);
      FlutterBluePlus.stopScan();
      return [];
    }
  }

  /// Check if device name matches OBD adapter patterns
  bool _isOBDDevice(String name) {
    final lowerName = name.toLowerCase();
    
    // Common OBD adapter names
    const patterns = [
      'elm',
      'obd',
      'vgate',
      'icar',
      'utc',
      'cardiag',
      'xhorse',
      'obdlink',
      'adapter',
    ];

    return patterns.any((pattern) => lowerName.contains(pattern));
  }

  /// Connect to a Bluetooth device
  Future<bool> connect(BTDevice device) async {
    try {
      _logger.i('Connecting to device: ${device.name}');
      
      final bluetoothDevice = BluetoothDevice(
        remoteId: DeviceIdentifier(device.id),
      );

      // Set up connection timeout with retry
      await bluetoothDevice.connectAndUpdateStream(timeout: const Duration(seconds: 5));
      _connectedDevice = bluetoothDevice;

      _logger.i('Connected to ${device.name}');

      // Discover services and characteristics
      await _discoverCharacteristics();

      // Listen to connection state
      bluetoothDevice.connectionState.listen((state) {
        _stateController.add(state);
      });

      return true;
    } catch (e) {
      _logger.e('Failed to connect to device', error: e);
      return false;
    }
  }

  /// Discover and find UART characteristics
  Future<void> _discoverCharacteristics() async {
    try {
      if (_connectedDevice == null) return;

      final services = await _connectedDevice!.discoverServices();
      
      for (final service in services) {
        // Look for UART-like services (FFE0 for Nordic UART)
        if (_isUARTService(service.uuid)) {
          for (final char in service.characteristics) {
            if (char.properties.write || char.properties.writeWithoutResponse) {
              _txChar = char;
              _logger.i('Found TX characteristic: ${char.uuid}');
            }
            if (char.properties.notify || char.properties.indicate || char.properties.read) {
              _rxChar = char;
              _logger.i('Found RX characteristic: ${char.uuid}');
              
              // Enable notifications
              await char.setNotifyValue(true).catchError((_) => null);
            }
          }
        }
      }

      if (_rxChar != null) {
        _setupResponseListener();
      }
    } catch (e) {
      _logger.e('Error discovering services', error: e);
    }
  }

  bool _isUARTService(Guid uuid) {
    final uuidStr = uuid.toString().toUpperCase();
    
    // Common UART service UUIDs
    const patterns = [
      'FFE0',           // Nordic UART
      '6E40',           // Generic UART
      'FFF0',           // Some adapters
    ];

    return patterns.any((pattern) => uuidStr.contains(pattern));
  }

  /// Setup listener for device responses
  void _setupResponseListener() {
    if (_rxChar == null) return;

    _rxSubscription?.cancel();
    _rxSubscription = _rxChar!.onValueReceived.listen(
      (value) {
        try {
          final response = String.fromCharCodes(value);
          _logger.d('Response: $response');
          _responseController.add(response);
        } catch (e) {
          _logger.e('Error processing response', error: e);
        }
      },
      onError: (e) {
        _logger.e('Error in response stream', error: e);
      },
    );
  }

  /// Send command to device
  Future<bool> sendCommand(String command) async {
    try {
      if (_txChar == null) {
        _logger.e('TX characteristic not found');
        return false;
      }

      final bytes = command.codeUnits;
      await _txChar!.write(bytes, allowLongWrite: true);
      
      _logger.d('Command sent: $command');
      return true;
    } catch (e) {
      _logger.e('Error sending command', error: e);
      return false;
    }
  }

  /// Send command and wait for response (with timeout)
  Future<String> sendCommandWithResponse(
    String command, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    try {
      if (!isConnected) {
        throw Exception('Device not connected');
      }

      final completer = Completer<String>();
      late StreamSubscription subscription;

      subscription = _responseController.stream.listen(
        (response) {
          if (!completer.isCompleted) {
            completer.complete(response);
            subscription.cancel();
          }
        },
        onError: (e) {
          if (!completer.isCompleted) {
            completer.completeError(e);
          }
        },
      );

      await sendCommand(command);

      return completer.future.timeout(
        timeout,
        onTimeout: () {
          subscription.cancel();
          throw TimeoutException('No response from device');
        },
      );
    } catch (e) {
      _logger.e('Error in sendCommandWithResponse', error: e);
      rethrow;
    }
  }

  /// Disconnect from device
  Future<void> disconnect() async {
    try {
      _rxSubscription?.cancel();
      await _connectedDevice?.disconnect();
      _connectedDevice = null;
      _txChar = null;
      _rxChar = null;
      _logger.i('Disconnected');
    } catch (e) {
      _logger.e('Error disconnecting', error: e);
    }
  }

  /// Auto-reconnect logic
  Future<bool> reconnect(BTDevice device, {int maxRetries = 3}) async {
    for (int i = 0; i < maxRetries; i++) {
      _logger.i('Reconnect attempt ${i + 1}/$maxRetries');
      
      if (await connect(device)) {
        return true;
      }
      
      await Future.delayed(Duration(seconds: (i + 1) * 2));
    }
    
    return false;
  }

  /// Check Bluetooth availability
  Future<bool> isBTAvailable() async {
    try {
      if (!await FlutterBluePlus.isSupported) return false;
      
      final state = await FlutterBluePlus.adapterState.first;
      return state == BluetoothAdapterState.on;
    } catch (e) {
      _logger.e('Error checking BT availability', error: e);
      return false;
    }
  }

  void dispose() {
    _responseController.close();
    _stateController.close();
    _rxSubscription?.cancel();
  }
}
