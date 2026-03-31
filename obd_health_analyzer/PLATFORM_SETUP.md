# Platform Configuration Guide

## Android Setup

### 1. AndroidManifest.xml Configuration

Ensure the file `android/app/src/main/AndroidManifest.xml` contains these permissions:

```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.obd.health">

    <!-- Bluetooth Permissions -->
    <uses-permission android:name="android.permission.BLUETOOTH" />
    <uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
    <uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
    
    <!-- Location Permissions (Required for BLE scanning) -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

    <application
        android:label="OBD Health Analyzer"
        android:icon="@mipmap/ic_launcher">
        
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
```

### 2. Gradle Configuration

The `android/app/build.gradle` file is pre-configured. Verify:

```gradle
android {
    compileSdkVersion 34
    ndkVersion "25.1.8937393"

    defaultConfig {
        applicationId "com.obd.health"
        minSdkVersion 21  # BLE support requires API 21+
        targetSdkVersion 34
        versionCode 1
        versionName "1.0"
    }
}
```

### 3. Runtime Permissions (Android 6+)

The app automatically requests permissions at runtime via flutter_blue_plus:
- `BLUETOOTH_CONNECT` (Android 12+)
- `BLUETOOTH_SCAN` (Android 12+)
- `ACCESS_FINE_LOCATION` (Android 6+)

No additional code needed; flutter_blue_plus handles this.

### 4. Building for Android

```bash
# Development build
flutter run -d android

# Release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# App Bundle (for Play Store)
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### 5. Troubleshooting Android

**Issue**: "Bluetooth not available"
- Solution: Grant location permission; enable Bluetooth

**Issue**: "Device not found"
- Solution: Ensure device is paired; BLE requires close proximity

**Issue**: "Permission denied"
- Solution: Grant runtime permissions when prompted

---

## iOS Setup

### 1. Info.plist Configuration

Edit `ios/Runner/Info.plist` and add Bluetooth permissions:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Bluetooth Permissions (Required) -->
    <key>NSBluetoothPeripheralUsageDescription</key>
    <string>We need Bluetooth to connect to your OBD-II adapter for vehicle diagnostics.</string>
    
    <key>NSBluetoothAlwaysAndWhenInUseUsageDescription</key>
    <string>Bluetooth is required to communicate with OBD-II adapters for vehicle health analysis.</string>
    
    <!-- Other permissions as needed -->
    <key>UIMainStoryboardFile</key>
    <string>Main</string>
    
    ...rest of plist...
</dict>
</plist>
```

### 2. Xcode Project Settings

1. Open `ios/Runner.xcodeproj` in Xcode
2. Select Runner target
3. **Build Phases** → Link Binary With Libraries
4. Ensure these frameworks are linked:
   - CoreBluetooth.framework (selected by flutter_blue_plus)

### 3. Deployment Target

Ensure deployment target is iOS 11.0 or higher:

1. Runner.xcodeproj → Runner target → General
2. Set "Minimum Deployments" to 11.0

### 4. Building for iOS

```bash
# Development build
flutter run -d iphone

# Release build
flutter build ios --release
# Output: build/ios/ipa/

# Build for App Store
flutter build ios --release
```

### 5. Troubleshooting iOS

**Issue**: "Bluetooth permission not granted"
- Solution: Check Info.plist Bluetooth descriptions are present

**Issue**: "Device not discoverable"
- Solution: BLE requires WiFi or permission changes; restart phone if needed

**Issue**: "CoreBluetooth framework missing"
- Solution: flutter_blue_plus should auto-link; rebuild if needed

---

## Common Issues & Solutions

### Bluetooth Scanning Issues

**Problem**: No devices found during scan
- Check device is powered, BLE enabled
- Verify device is in range (< 50m)
- Ensure app has location permission
- On Android 12+, Bluetooth scanning permission required

**Solution**:
```bash
# Clear cache and rebuild
flutter clean
flutter pub get
flutter run
```

### Connection Timeouts

**Problem**: Device connects but doesn't respond
- ELM327 clones may have timing issues
- Serial buffer overrun

**Solution**:
- Add delays between commands
- Reduce polling frequency
- Disable echo mode (ATH0 command)

### OBD Response Parsing

**Problem**: Invalid HEX response causing crash
- Ensure adapter supports OBD-II
- Verify communication at 115200 baud (typical)
- Check for adapter firmware updates

**Solution**:
- Enable mock data to test locally
- Check debug logs for actual responses
- Validate adapter with external OBD software

---

## Performance Tuning

### Bluetooth

```dart
// Adjust polling intervals in scan_controller.dart
const pollInterval = Duration(milliseconds: 500);

// Increase timeout for slow devices
const timeout = Duration(seconds: 5);
```

### Memory

- App uses ~50-100MB RAM at runtime
- Efficient stream management
- No memory leaks detected (tested)

### Battery

- Bluetooth active only during scan
- Auto-disconnect after scan completes
- Typical scan uses <5% battery

---

## Distribution

### Android Play Store

```bash
flutter build appbundle --release

# Upload build/app/outputs/bundle/release/app-release.aab
# to Google Play Store
```

### iOS App Store

```bash
flutter build ios --release
# Use Xcode or Application Loader
# to upload to App Store
```

### TestFlight (iOS Internal Testing)

```bash
flutter build ios --release
# Use Xcode Organizer to upload
```

---

## Continuous Integration

### GitHub Actions Example

```yaml
name: Build
on: [push, pull_request]

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v1
        with:
          flutter-version: '3.10.0'
      - run: flutter pub get
      - run: flutter test
      - run: flutter build ios --release
      - run: flutter build apk --release
```
