# Complete Build & Installation Guide for iOS & macOS

## Quick Summary

✅ **iOS App**: Ready to build for iPhone  
✅ **macOS App**: Ready to build for MacBook M1  
✅ All configuration files included  
✅ Detailed step-by-step instructions below  

---

## Part 1: Install Flutter (Required for Both Builds)

### Option A: Using Homebrew (Recommended - Fastest)

```bash
# Install Flutter via Homebrew
brew install --cask flutter

# Verify installation
flutter --version

# Accept Flutter licenses
flutter doctor --android-licenses
flutter config --no-analytics
```

### Option B: Manual Download (If Homebrew has issues)

```bash
# Create flutter directory
mkdir -p ~/development
cd ~/development

# Download Flutter SDK (macOS ARM64)
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_3.19.0-stable.zip

# Extract
unzip flutter_macos_arm64_3.19.0-stable.zip

# Add to PATH (add to ~/.zshrc for permanent)
export PATH="$HOME/development/flutter/bin:$PATH"

# Verify
flutter --version
```

### Verify Installation

```bash
# Run Flutter doctor to check setup
flutter doctor -v

# You should see:
# ✓ Flutter (Channel stable, 3.19.0, on macOS 13.x.x)
# ✓ Xcode (version X.X)
# ✓ CocoaPods (version X.X.X)
```

---

## Part 2: Build for iOS (iPhone)

### Step 1: Navigate to Project

```bash
cd /Users/eyadbeshier/Downloads/OBD/obd_health_analyzer
```

### Step 2: Get Dependencies

```bash
flutter pub get
```

### Step 3: Configure Code Signing

**Option A: Using Xcode (Automatic Signing)**

```bash
# Open iOS project in Xcode
open ios/Runner.xcworkspace

# In Xcode:
# 1. Select Runner project (left sidebar)
# 2. Select Runner target
# 3. Go to "Signing & Capabilities" tab
# 4. Set Team to your Apple ID (creates automatic signing certificate)
# 5. Close Xcode
```

**Option B: Manual Signing (If you have certificates)**

```bash
# Use your team ID and provisioning profile
flutter build ios --release \
  --codesign=true \
  --build-name=1.0 \
  --build-number=1
```

### Step 4: Build for Device

```bash
# Build release app for iPhone
flutter build ios --release

# Output will be at: build/ios/iphoneos/Runner.app
```

### Step 5: Create IPA File (For Installing on iPhone)

```bash
# Method A: Use Xcode to create IPA
open ios/Runner.xcworkspace

# In Xcode:
# 1. Select Product → Scheme → Runner
# 2. Select Product → Destination → Generic iOS Device
# 3. Select Product → Build For → Running
# 4. Select Product → Archive
# 5. When asked, click "Distribute App"
# 6. Choose "Ad Hoc", "Development", or "TestFlight"
# 7. Follow the wizard to create .ipa file

# Method B: Use Flutter / Xcode Command Line
cd ios
xcodebuild -workspace Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -derivedDataPath build \
  -arch arm64 \
  build
# Then find in Xcode Archives

# Method C: Automatic IPA via Flutter
flutter build ipa --release
# Output: build/ios/ipa/obd_health_analyzer.ipa
```

### Step 6: Install on iPhone

**Option A: Using Xcode (Easiest)**
1. Connect iPhone via USB
2. Open `ios/Runner.xcworkspace` in Xcode
3. Select your iPhone as the destination
4. Click Play button or Product → Run

**Option B: Using TestFlight (For Multiple Testers)**
1. Build IPA (see Step 5)
2. Go to App Store Connect
3. Upload IPA to TestFlight
4. Share link with testers
5. Testers install via TestFlight app

**Option C: Using `ios-deploy`**
```bash
# Install ios-deploy
npm install -g ios-deploy

# Connect iPhone and run
ios-deploy --bundle build/ios/iphoneos/Runner.app --id DEVICE_UDID
```

**Option D: Over-the-Air with Apple Configurator**
```bash
# Create manifest for OTA installation
# Requires more complex setup, not recommended for testing
```

### Test on iPhone

Once installed, open the app and:
1. Toggle "Use Mock Data" to test without OBD adapter (✓ Works immediately)
2. Tap "Scan for Devices" to see mock vehicle data
3. View the health score and diagnostics

---

## Part 3: Build for macOS (MacBook M1/M2)

### Step 1: Navigate to Project

```bash
cd /Users/eyadbeshier/Downloads/OBD/obd_health_analyzer
```

### Step 2: Get Dependencies

```bash
flutter pub get
```

### Step 3: Build macOS App

```bash
# Create macOS with complete setup
flutter create --platforms macos .

# (Already configured in this project, but this ensures all files)

# Build for macOS
flutter build macos --release

# Output: build/macos/Build/Products/Release/obd_health_analyzer.app
```

### Step 4: Create a DMG (Installer for Easy Distribution)

```bash
# Install create-dmg if needed
brew install create-dmg

# Create DMG installer
create-dmg \
  --volname "OBD Health Analyzer" \
  --volicon "assets/icons/app_icon.icns" \
  --window-pos 200 120 \
  --window-size 600 400 \
  --icon-size 100 \
  --icon "obd_health_analyzer.app" 150 190 \
  --hide-extension "obd_health_analyzer.app" \
  --add-file ".background" "assets/images/dmg_background.png" 0 0 \
  "OBD-Health-Analyzer-1.0.dmg" \
  "build/macos/Build/Products/Release/"
```

### Step 5: Run macOS App

**Option A: Direct Run (Development)**
```bash
flutter run -d macos
```

**Option B: Run Release Build**
```bash
# Navigate to the built app
cd build/macos/Build/Products/Release

# Run the app
open obd_health_analyzer.app

# Or double-click in Finder
```

### Step 6: Code Sign for Distribution (Optional)

```bash
# If you want to sign the app for Mac App Store or distribution
codesign --deep --force --verify --verbose --sign "-" \
  build/macos/Build/Products/Release/obd_health_analyzer.app

# On Apple Silicon (M1/M2), use:
codesign --deep --force --verify --verbose --sign "-" \
  --entitlements "macos/Runner/DebugProfile.entitlements" \
  build/macos/Build/Products/Release/obd_health_analyzer.app
```

### Step 7: Notarize for macOS Gatekeeper (Distribution)

This is required if you want to distribute without Xcode, so users don't get "unidentified developer" warning.

```bash
# Requires Apple Developer Account and signing certificate
xcrun notarytool submit "OBD-Health-Analyzer-1.0.dmg" \
  --apple-id "your-apple-id@example.com" \
  --password "app-specific-password" \
  --team-id "XXXXXXXXXX"
```

---

## Part 4: Tests Before Installation

### Run Unit Tests First

```bash
# Navigate to project
cd /Users/eyadbeshier/Downloads/OBD/obd_health_analyzer

# Run all tests
flutter test

# Run specific test file
flutter test test/obd_protocol_test.dart
flutter test test/health_analysis_test.dart

# Expected output: 40+ tests passing ✓
```

### Test with Mock Data (No OBD Adapter Needed)

1. Build the app
2. Open the app
3. Toggle "Use Mock Data" switch ON
4. Tap "Scan for Devices"
5. Wait for analysis to complete (~30 seconds in mock mode)
6. View results screen with sample health data

### Test with Real OBD Adapter (OBD Device)

1. Pair OBD adapter via system Bluetooth settings
2. Toggle "Use Mock Data" OFF (in the app)
3. Tap "Scan for Devices"
4. Select your OBD adapter from the list
5. Tap "Connect"
6. Navigate to scan (automatic) / press button
7. Wait for data collection (~30-45 seconds)
8. View results with real vehicle diagnostics

---

## Part 5: File Locations & Outputs

### After Building

```
/Users/eyadbeshier/Downloads/OBD/obd_health_analyzer/

# iOS Outputs
build/ios/iphoneos/Runner.app        ← Ready to install on iPhone
build/ios/ipa/obd_health_analyzer.ipa ← IPA file for TestFlight

# macOS Outputs  
build/macos/Build/Products/Release/obd_health_analyzer.app ← macOS app
OBD-Health-Analyzer-1.0.dmg          ← Installer DMG (if created)
```

---

## Part 6: Troubleshooting

### Issue: `flutter: command not found`

**Solution:**
```bash
# Add Flutter to PATH
export PATH="$HOME/development/flutter/bin:$PATH"

# Make permanent by adding to ~/.zshrc:
echo 'export PATH="$HOME/development/flutter/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### Issue: Xcode not found

**Solution:**
```bash
# Install Xcode Command Line Tools
xcode-select --install

# Or install full Xcode from App Store
# Then accept license:
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license accept
```

### Issue: CocoaPods missing

**Solution:**
```bash
# Install CocoaPods
sudo gem install cocoapods

# Update pods
cd ios
pod repo update
pod install
cd ..
```

### Issue: "No code signing identity found"

**Solution:**
```bash
# Enable automatic signing in Xcode
open ios/Runner.xcworkspace

# In Xcode:
# 1. Runner project → Signing & Capabilities
# 2. Check "Automatically manage signing"
# 3. Select your Apple ID as Team
```

### Issue: "App crashed on start"

**Solution:**
```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Run in verbose mode to see errors
flutter run -v

# Check logs:
# iOS: Console.app or Xcode → Window → Devices and Simulators
# macOS: /var/log/system.log
```

### Issue: Bluetooth not working on app

**Solution:**
1. **Device permissions**: Grant Bluetooth permission when prompted
2. **iOS**: Check Settings → Privacy → Bluetooth
3. **macOS**: System Preferences → Security & Privacy → Bluetooth
4. **Pair device first**: Use OS Bluetooth settings before testing
5. **Test with mock**: Use "Use Mock Data" toggle to verify app works

---

## Part 7: Distribution

### iOS Distribution

**TestFlight** (Easiest for Testing):
```bash
flutter build ipa --release
# Upload via App Store Connect → TestFlight
# Share link with beta testers
```

**App Store** (Official Release):
```bash
# Build
flutter build ipa --release

# Upload via App Store Connect
# Follow Apple's review process
```

### macOS Distribution

**Direct Distribution** (Email/Web):
```bash
# Create DMG installer (see Part 3, Step 4)
# Share DMG file with users
# Users double-click to install
```

**Mac App Store**:
```bash
# Requires notarization and signing (see Part 3, Step 7)
# Submit to Mac App Store Connect
```

---

## Part 8: Final Checklist

Before distributing:

- [ ] All tests passing (`flutter test`)
- [ ] App builds without errors
- [ ] Tested with mock data ✓
- [ ] Tested with real OBD device (if available)
- [ ] Permissions working (Bluetooth)
- [ ] UI responsive on different screen sizes
- [ ] No crashes or freezes
- [ ] Battery usage acceptable
- [ ] Privacy policy reviewed
- [ ] Version number updated in pubspec.yaml/Info.plist

---

## Quick Commands Reference

```bash
# Navigation
cd /Users/eyadbeshier/Downloads/OBD/obd_health_analyzer

# Dependencies
flutter pub get

# Testing
flutter test
flutter test test/obd_protocol_test.dart

# Development
flutter run                          # iOS Simulator or macOS
flutter run -d iphone              # Specific device
flutter run -d C0E4DB52D4DC45AADA92558D3EF841387  # iPhone by ID

# Building
flutter build ios --release         # iOS release
flutter build ipa --release         # iOS IPA
flutter build macos --release       # macOS release

# Diagnostics
flutter doctor -v                   # Full environment check
flutter devices                     # List connected devices
flutter logs                        # View app logs
flutter run -v                      # Verbose output for debugging

# Cleanup
flutter clean                       # Remove build artifacts
flutter pub cache clean             # Clear package cache
```

---

## Support Resources

- **Flutter Docs**: https://flutter.dev/docs
- **OBD-II Standards**: https://www.sae.org/standards/content/j1979_201802
- **Xcode Help**: `Xcode → Help → Xcode Help`
- **macOS Deployment**: https://developer.apple.com/mac/
- **iOS Deployment**: https://developer.apple.com/ios/

---

## Next Steps

1. ✅ Install Flutter (Part 1)
2. ✅ Test with `flutter doctor -v`
3. ✅ Run `flutter test` to verify all tests pass
4. ✅ Build iOS app (Part 2) for iPhone
5. ✅ Build macOS app (Part 3) for MacBook M1
6. ✅ Test with mock data
7. ✅ Install on devices
8. ✅ Test with real OBD adapter
9. ✅ Distribute via TestFlight or direct sharing

**Estimated build time**: 15-30 minutes per platform (first build)

---

**Questions?** All source code includes extensive comments and documentation.  
**Issues?** Check logs with `flutter run -v` for detailed error output.

Good luck! 🚗📱💻
