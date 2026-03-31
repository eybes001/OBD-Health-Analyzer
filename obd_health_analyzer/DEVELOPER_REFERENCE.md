# Developer Quick Reference Guide

## Quick Links

| Resource | Location |
|----------|----------|
| **Main App** | `lib/main.dart` |
| **OBD Protocol** | `lib/core/obd/obd_protocol_handler.dart` |
| **Health Scoring** | `lib/core/analysis/health_analysis_engine.dart` |
| **Bluetooth** | `lib/core/bluetooth/bluetooth_manager.dart` |
| **Scan Screen** | `lib/features/scan/presentation/scan_screen.dart` |
| **Results Screen** | `lib/features/results/presentation/results_screen.dart` |
| **Tests** | `test/` |
| **Docs** | `README.md`, `PLATFORM_SETUP.md`, `ANALYSIS_ALGORITHM.md` |

---

## Common Tasks

### Adding a New PID

**File**: `lib/core/obd/obd_models.dart`

```dart
// 1. Define the PID in OBDPIDs class
static final myPID = PID(
  mode: '01',
  pid: '2F',  // Your PID code
  name: 'Your Sensor Name',
  unit: 'units',
  responseLength: 1,  // Number of data bytes
  decoder: (bytes) => bytes[0].toDouble(),  // Parse function
);

// 2. Add to allLiveDataPIDs list
static final allLiveDataPIDs = [
  rpm,
  speed,
  myPID,  // ← Add here
  // ... others
];
```

**Decoder Examples**:
```dart
// Single byte, direct
decoder: (bytes) => bytes[0].toDouble()

// Two bytes, combined
decoder: (bytes) => (bytes[0] * 256 + bytes[1]).toDouble()

// With math formula
decoder: (bytes) => ((bytes[0] * 256 + bytes[1]) / 4).toDouble()

// Negative offset
decoder: (bytes) => bytes[0] - 40.0
```

### Adding a Scoring Rule

**File**: `lib/core/analysis/health_analysis_engine.dart`

```dart
// 1. Add constant at top
static const int myNewPenalty = 25;

// 2. Create analyze method
void _analyzeMyMetric(
  Map<String, double> sensorData,
  int currentScore,
  List<DiagnosticInsight> insights,
) {
  final value = sensorData['My Metric'] ?? 0.0;
  
  if (value > threshold) {
    currentScore -= myNewPenalty;
    insights.add(DiagnosticInsight(
      title: 'Issue Title',
      description: 'What went wrong',
      severityScore: myNewPenalty,
      recommendation: 'How to fix it',
    ));
  }
}

// 3. Call from analyzeHealth()
_analyzeMyMetric(sensorData, score, insights);
```

### Handling a New OBD Mode

**File**: `lib/core/obd/obd_protocol_handler.dart`

```dart
Future<MyData> requestMode00(
  Future<String> Function(String) sendCommand,
) async {
  try {
    final response = await sendCommand('00\r').timeout(
      const Duration(seconds: 3),
      onTimeout: () => '',
    );

    if (response.isEmpty) return MyData.empty();
    
    final bytes = parseHexResponse(response);
    if (!isValidResponse(bytes, '00')) return MyData.empty();
    
    // Parse your data
    return MyData.fromBytes(bytes);
  } catch (e) {
    _logger.e('Error in Mode 00', error: e);
    return MyData.empty();
  }
}

// Then call from performOBDScan() in scan_controller.dart
final myData = await protocolHandler.requestMode00(...);
```

### Customizing UI Colors

**File**: `lib/main.dart`

```dart
// Edit the theme
theme: ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.greenAccent,  // ← Change color
  ),
  // ...
),
```

**Screen Customization**:
```dart
// In any screen
Container(
  color: Colors.blueAccent,  // ← Edit background
  child: Text('Custom Text'),
)
```

### Adjusting Health Score Penalties

**File**: `lib/core/analysis/health_analysis_engine.dart`

Edit the constants at the top:
```dart
static const int initialScore = 100;
static const int storedDTCPenalty = 30;      // ← Increase to 40
static const int fuelTrimCaut10Penalty = 10; // ← Lower to 5
// ... adjust as needed
```

### Adding Mock Data Scenarios

**File**: `lib/features/scan/data/mock_obd_data.dart`

```dart
static OBDDiagnosticData getMyScenarioData() {
  return OBDDiagnosticData(
    storedDTCs: [/* your DTCs */],
    pendingDTCs: [/* your DTCs */],
    liveSensorData: {
      'Engine RPM': 1500.0,
      // ... your sensor data
    },
    vehicleInfo: const VehicleInfo(vin: '1HGCB41JXMN109186'),
    readinessMonitors: [/* your monitors */],
    scanTime: DateTime.now(),
  );
}
```

### Extending the Results Screen

**File**: `lib/features/results/presentation/results_screen.dart`

Add a new section:
```dart
// In CustomScrollView sliver list
SliverToBoxAdapter(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My New Section', style: Theme.of(context).textTheme.titleMedium),
            // Add your content here
          ],
        ),
      ),
    ),
  ),
),
```

---

## Debugging Tips

### Enable Logging

The app uses logger package. Logs are printed in debug console:

```bash
# Run with logs visible
flutter run -v

# Filter logs
flutter run -v 2>&1 | grep "OBD"
```

### Check Bluetooth State

In the scan screen, you can see:
- Connected device status
- Device list
- Error messages

### Test Without Device

Toggle "Use Mock Data" on scan screen to:
- Test UI without BLE adapter
- Test analysis with known data
- Verify scoring algorithm

### Unit Tests

```bash
# Run all tests
flutter test

# Run specific test
flutter test test/obd_protocol_test.dart

# Watch mode (re-run on changes)
flutter test --watch

# With coverage
flutter test --coverage
```

### Performance Profiling

```bash
# Release mode (better performance)
flutter run --release

# Profile mode
flutter run --profile
```

---

## Common Issues & Solutions

### Issue: No Devices Found
**Cause**: Bluetooth off, device out of range, or not paired
**Solution**:
1. Enable Bluetooth in OS settings
2. Ensure OBD adapter is powered
3. Pair device in OS Bluetooth menu
4. Make sure app has permissions (may need location)

### Issue: Connection Fails
**Cause**: Device timeout, corrupted BLE stack
**Solution**:
1. Restart phone Bluetooth
2. Unpair and re-pair device
3. Restart app
4. Check adapter firmware version

### Issue: Invalid Response Errors
**Cause**: Adapter not responding correctly
**Solution**:
1. Verify adapter type (ELM327 compatible?)
2. Test with external OBD software
3. Check adapter is in OBD mode (not Bluetooth HID)
4. May need adapter firmware update

### Issue: Slow Scanning
**Cause**: Device is responding slowly, network latency
**Solution**:
1. Reduce polling interval in code
2. Increase timeout values
3. Use closer to device
4. Try different adapter

### Issue: Memory Issues
**Cause**: Large historical data, memory leak
**Solution**:
1. Clear app data
2. Restart app
3. Use release build (faster, less memory)
4. Report if leak persists

---

## File Modification Checklist

When modifying core files, ensure you:

### Modifying `obd_models.dart`
- [ ] Test new PID decoders with unit tests
- [ ] Update mock data if adding to allLiveDataPIDs
- [ ] Document formula in comments
- [ ] Verify data types (int vs double)

### Modifying `health_analysis_engine.dart`
- [ ] Update constants for scoring
- [ ] Test new penalty rules with unit tests
- [ ] Verify scores stay in 0-100 range
- [ ] Update ANALYSIS_ALGORITHM.md docs
- [ ] Test with all mock scenarios

### Modifying `bluetooth_manager.dart`
- [ ] Test on both iOS and Android
- [ ] Verify permissions handling
- [ ] Check connection lifecycle
- [ ] Test disconnect & reconnect
- [ ] Memory: no dangling subscriptions

### Modifying UI Screens
- [ ] Test responsiveness (different screen sizes)
- [ ] Verify navigation flows
- [ ] Check error cases
- [ ] Test with real data and mock data
- [ ] Verify Material Design compliance

### Adding Dependencies
- [ ] Check pubspec.yaml
- [ ] Test on both iOS and Android
- [ ] Verify no version conflicts
- [ ] Document usage in README
- [ ] Update CHANGELOG

---

## Testing Checklist

### Before Committing
- [ ] All tests pass: `flutter test`
- [ ] No lint warnings: `flutter analyze`
- [ ] Code formatted: `dart format .`
- [ ] Documentation updated
- [ ] Changes tested manually

### Testing New Features
```dart
// Unit test template
test('should do something', () {
  // Arrange
  final input = someData;
  
  // Act
  final result = functionUnderTest(input);
  
  // Assert
  expect(result, expectedValue);
});
```

### Testing OBD Responses
```dart
// Test HEX parsing
final bytes = handler.parseHexResponse('41 0C 1A F8');
expect(bytes, equals([0x41, 0x0C, 0x1A, 0xF8]));

// Test sensor decoding
final value = handler.decodeSensorValue(OBDPIDs.rpm, [0x1A, 0xF8]);
expect(value, closeTo(1734.0, 1.0));
```

---

## Release Checklist

### Before Release
- [ ] All tests passing (100%)
- [ ] Code reviewed
- [ ] Documentation complete
- [ ] Version bumped in pubspec.yaml
- [ ] CHANGELOG updated
- [ ] Performance tested
- [ ] Memory leaks checked
- [ ] Battery impact measured

### iOS Release
- [ ] Build runs on device
- [ ] Permissions working
- [ ] Screenshots prepared
- [ ] TestFlight build created
- [ ] Privacy policy ready

### Android Release
- [ ] APK builds successfully
- [ ] Tested on Android 6+ devices
- [ ] Release keystore signed
- [ ] App Bundle created
- [ ] App Store listing prepared

### Post-Release
- [ ] Monitor crash logs
- [ ] Collect user feedback
- [ ] Fix critical bugs
- [ ] Plan v1.1 improvements

---

## Performance Optimization Tips

### For Faster Builds
```bash
flutter clean
flutter pub get
flutter run --no-fast-start
```

### For Better Performance
```bash
# Release builds are 3-4x faster
flutter run --release

# Profile mode for profiling
flutter run --profile
```

### For Smaller APK
```bash
flutter build apk --split-per-abi
```

### Code Optimization
- Use const constructors where possible
- Cache expensive computations
- Use StreamBuilder carefully
- Profile with DevTools

---

## Useful Commands

```bash
# Development
flutter pub get              # Get dependencies
flutter run                  # Run app
flutter run --release        # Release mode
flutter test                 # Run tests
flutter analyze              # Check for issues
dart format lib              # Format code

# Debugging
flutter run -v               # Verbose output
flutter logs                 # View logs
flutter devices              # List devices
flutter emulators            # List emulators

# Building
flutter build apk --release          # Android
flutter build appbundle --release    # Android Play Store
flutter build ios --release          # iOS
flutter build web                    # Web

# Cleanup
flutter clean                # Clean build
flutter pub cache clean      # Clear package cache
flutter doctor               # Check environment

# Devices
flutter run -d iphone        # Run on iPhone
flutter run -d android       # Run on Android device
flutter run -d chrome        # Run on web
```

---

## Resources

| Topic | Link |
|-------|------|
| OBD-II Standards | [SAE J1979](https://www.sae.org/) |
| DTC Codes | [OBD-Codes.com](https://www.obd-codes.com/) |
| Flutter Docs | [flutter.dev](https://flutter.dev/docs) |
| Dart Language | [dart.dev](https://dart.dev/) |
| Riverpod | [riverpod.dev](https://riverpod.dev/) |
| BLE Package | [pub.dev/packages/flutter_blue_plus](https://pub.dev/packages/flutter_blue_plus) |

---

**Happy coding! 🚗📱**
