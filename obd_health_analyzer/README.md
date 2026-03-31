# OBD Health Analyzer

A production-ready Flutter application for analyzing vehicle health using OBD-II diagnostics. The app connects to Bluetooth OBD adapters (ELM327, Vgate iCar Pro 2S) and provides detailed vehicle health analysis.

## Features

### Core Functionality
- **Bluetooth Connectivity**: Scans for and connects to OBD-II Bluetooth adapters
- **OBD-II Protocol**: Full Mode 01, 03, 07, 09 support
- **Live Data**: RPM, speed, temperatures, fuel trims, O2 sensors, voltage
- **Diagnostic Codes**: Real and pending trouble codes
- **Health Scoring**: 0-100 score with risk assessment
- **Readiness Monitors**: Track OBD-II monitor status

### Intelligent Diagnostics
- Analyzer engine with rule-based insights
- Automatic issue detection and recommendations
- Fuel trim pattern recognition (vacuum leak detection)
- Coolant temperature anomaly detection
- Misfire pattern analysis

### User Interface
- Material Design 3 with adaptive iOS (Cupertino) support
- Device scan and connection management
- Real-time scanning progress
- Comprehensive results dashboard
- Detailed diagnostic insights

### Testing & Development
- Mock data for testing without device
- Comprehensive unit tests
- Production-ready error handling
- Offline-first design

## Project Structure

```
lib/
  core/
    analysis/
      health_analysis_engine.dart     # Scoring & analysis logic
    bluetooth/
      bluetooth_manager.dart          # BLE connectivity & lifecycle
    obd/
      obd_models.dart                 # Data models & PIDs
      obd_protocol_handler.dart       # OBD-II protocol parser
    providers.dart                    # Riverpod state management
  features/
    scan/
      data/
        mock_obd_data.dart           # Test data (good/caution/high-risk)
        scan_controller.dart         # Scan orchestration
      presentation/
        scan_screen.dart             # Device selection UI
        scan_in_progress_screen.dart # Progress tracking UI
    results/
      presentation/
        results_screen.dart          # Analysis results & dashboard
  main.dart                           # App entry point

test/
  obd_protocol_test.dart             # Protocol parsing tests
  health_analysis_test.dart          # Scoring engine tests
```

## Getting Started

### Prerequisites

1. **Flutter SDK** (3.0+)
   ```bash
   flutter --version
   ```

2. **Bluetooth OBD Adapter** (optional for real device testing)
   - ELM327
   - Vgate iCar Pro 2S (BLE compatible)
   - Any ELM327-compatible adapter

3. **Physical Device** (emulator BLE support is limited)
   - iOS 11+ with BLE support
   - Android 6+ with BLE

### Installation

1. **Clone/setup project**
   ```bash
   cd obd_health_analyzer
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run on device**
   ```bash
   # iOS
   flutter run -d iphone
   
   # Android
   flutter run -d android
   ```

### Configuration

#### iOS (in `ios/Runner/Info.plist`)
```xml
<key>NSBluetoothPeripheralUsageDescription</key>
<string>We need Bluetooth to connect to your OBD adapter for vehicle diagnostics</string>
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with OBD-II adapters</string>
```

#### Android (in `android/app/src/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

## Architecture

### Design Pattern: Clean Architecture
- **Core Layer**: Business logic (OBD protocol, analysis engine)
- **Features Layer**: Feature-specific UI and data access
- **State Management**: Riverpod for dependency injection and state

### Bluetooth Communication Flow
1. **Scan** → Find OBD devices
2. **Connect** → Establish BLE connection
3. **Discover Services** → Find UART characteristics
4. **Setup Listeners** → Enable notifications
5. **Send Commands** → OBD protocol requests
6. **Receive Responses** → Parse HEX data
7. **Analyze** → Generate health score

### OBD-II Protocol Flow
```
Request: 010C\r (RPM mode 01, PID 0C)
Response: 41 0C 1A F8 (Mode 41=01+40, PID 0C, Data: 0x1AF8)
Parse: (26*256 + 248)/4 = 1734 RPM
```

## Health Scoring Algorithm

**Starting Score**: 100

### Penalty Rules
- Stored DTC: −30 per code
- Pending DTC: −15 per code
- Fuel trim ±10-20%: −10
- Fuel trim >±20%: −25
- Coolant temp abnormal: −15
- Misfires detected: −30
- O2 sensor not switching: −15
- Monitors not ready: −20

### Risk Levels
- **GOOD** (85-100): Regular maintenance
- **CAUTION** (60-84): Schedule service soon
- **HIGH RISK** (<60): Urgent service required

## Key Features

### 1. OBD-II Support

**Live Data (Mode 01)**
- RPM (PID 0C)
- Speed (PID 0D)
- Engine coolant temp (PID 05)
- Intake air temp (PID 0F)
- MAF flow rate (PID 10)
- Fuel trims (PIDs 06, 07)
- Battery voltage (PID 42)
- O2 sensors (PIDs 14, 15)

**Diagnostic Codes**
- Mode 03: Stored fault codes
- Mode 07: Pending fault codes
- Mode 09: Vehicle information (VIN)

**System Status**
- Mode 01, PID 01: Readiness monitor status

### 2. Intelligent Analysis

**Fuel Trim Analysis**
- Detects vacuum leaks
- Identifies fuel system issues
- Normal range: ±10%

**Coolant Temperature**
- Monitors engine temperature
- Detects cooling system issues
- Normal range: 80-100°C

**O2 Sensor Monitoring**
- Checks sensor switching activity
- Detects sensor faults
- Normal voltage: 0.0-0.8V (switching)

**Readiness Monitors**
- Catalytic converter
- Evaporative system
- Oxygen sensors
- EGR system
- And more...

### 3. Bluetooth Management
- Auto-reconnect on disconnect
- Timeout/retry strategy
- UART service discovery
- Characteristic negotiation
- Stream-based data handling

## Testing

### Run Tests
```bash
flutter test                    # All tests
flutter test test/obd_protocol_test.dart   # OBD tests
flutter test test/health_analysis_test.dart # Health tests
```

### Test Coverage
```
obd_protocol_test.dart
  ✓ HEX response parsing
  ✓ Response validation
  ✓ Data byte extraction
  ✓ Sensor decoding
  ✓ PID request formatting

health_analysis_test.dart
  ✓ Perfect health scoring
  ✓ DTC penalties
  ✓ Fuel trim deduction
  ✓ Temperature anomalies
  ✓ Risk level classification
  ✓ Rolling averages
  ✓ Value normalization
```

### Mock Data Testing

Use the **"Use Mock Data"** toggle on the scan screen to test without a real device:
- **Good vehicle**: Score 100, no issues
- **Caution vehicle**: Score ~70, minor issues
- **High-risk vehicle**: Score <60, critical issues

## Dependencies

- **flutter_blue_plus** (1.31.0): BLE connectivity
- **flutter_riverpod** (2.4.0): State management & DI
- **logger** (2.0.0): Structured logging
- **equatable** (2.0.5): Value equality

## Build Instructions

### iOS Release Build
```bash
flutter build ios --release
```

### Android Release Build
```bash
flutter build apk --release
# or for App Bundle:
flutter build appbundle
```

## Performance Considerations

- **Polling Interval**: 500ms to 2s per PID (prevents battery drain)
- **Stream Operations**: Non-blocking async/await
- **Memory**: Efficient list handling, no memory leaks
- **Battery**: Managed Bluetooth connections, background disconnect

## Error Handling

All major operations have error handling:
- Bluetooth unavailable → User-friendly message
- Device disconnect → Auto-reconnect logic
- Invalid OBD response → Graceful degradation
- Timeout → UI feedback with retry
- Unsupported PIDs → Skip and continue

## Limitations & Future Work

### Current Limitations
- Limited to OBD-II standard PIDs
- No manufacturer-specific modes
- Single vehicle data per session
- No cloud sync

### Future Enhancements
- Save scan history to local DB
- Export PDF reports
- AI-based predictive diagnostics
- Multiple vehicle profiles
- Real-time gauge widgets
- CAN frame monitoring
- Custom PID support

## Known Issues

- iOS BLE requires "Always" location permission (iOS limitation)
- Some Android devices need Bluetooth scanning permission at runtime
- ELM327 clones may have timing issues (mitigated with retries)

## Contributing

1. Ensure tests pass
2. Follow Dart style guide
3. Add tests for new features
4. Update documentation

## License

Proprietary - Production Ready Code

## Support

For issues or questions:
1. Check logs in debug console
2. Enable mock data to test locally
3. Verify Bluetooth adapter compatibility
4. Ensure proper permissions are granted
