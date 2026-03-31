# ⚠️ Installation Required Before Building

Your Flutter project is **ready to build**, but your Mac is missing the required build tools. Follow these steps to install everything needed.

## What's Missing

```
[✗] Xcode - needed for iOS and macOS builds
[✗] Android SDK - needed for Android APK builds  
[✗] CocoaPods - needed for iOS/macOS dependencies
```

---

## Installation Steps (20-30 minutes)

### Step 1: Install Xcode Command Line Tools (Required)

**Option A: Install via App Store (Recommended)**
1. Open **App Store**
2. Search for "Xcode"
3. Click "Get" then "Install"
4. Wait for installation (2-5 minutes)
5. Open Xcode to complete setup
6. Accept license: `sudo xcode-select --license`

**Option B: Install just Command Line Tools (Faster)**
```bash
xcode-select --install
# A system dialog will appear
# Click "Install" and follow prompts
# Takes about 10 minutes
```

**Verify Installation:**
```bash
xcode-select -p
# Should print: /Applications/Xcode.app/Contents/Developer
# Or: /Library/Developer/CommandLineTools

# Then run:
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
```

### Step 2: Install CocoaPods (For iOS/macOS)

```bash
# Install CocoaPods
sudo gem install cocoapods

# Verify
pod --version
# Should print version number like: 1.14.3
```

### Step 3: Install Android SDK (For Android APK) - Optional

If you only want iOS/macOS, **skip this step**.

**For Android APK builds:**
1. Download [Android Studio](https://developer.android.com/studio)
2. Install and launch it
3. Complete setup wizard (installs Android SDK automatically)
4. Set SDK path in Flutter:
```bash
flutter config --android-sdk ~/Library/Android/sdk
```

---

## Verification Checklist

After installation, verify everything works:

```bash
# Check all tools
flutter doctor

# Should show ✓ (checkmarks) for:
# ✓ Flutter (Channel stable, ...)
# ✓ macOS (for macOS builds)
# ✓ Xcode (for iOS/macOS builds)
# ✓ CocoaPods (for iOS/macOS)
# ✓ Android toolchain (for APK - optional)
```

---

## Build Commands (After Installation)

Once tools are installed, build your apps with:

```bash
# Build for macOS
flutter build macos --release
# Output: build/macos/Build/Products/Release/obd_health_analyzer.app

# Build for iOS
flutter build ios --release
# Output: Can be installed via Xcode or TestFlight

# Build for Android (optional)
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# Or use the automated script
./build.sh
```

---

## Quick Installation (Copy-Paste)

If you want to install everything at once:

```bash
# 1. Accept Xcode license
sudo xcode-select --license

# 2. Install/update Command Line Tools
xcode-select --install

# 3. Install CocoaPods
sudo gem install cocoapods

# 4. Verify
flutter doctor
```

---

## Troubleshooting

### "Xcode installation is incomplete"
```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
```

### "CocoaPods not installed"
```bash
sudo gem install cocoapods

# If error about sudo gem, try:
brew install cocoapods
```

### "Android SDK not found"
```bash
# Set Android SDK path
flutter config --android-sdk ~/Library/Android/sdk

# Then verify
flutter doctor
```

### "xcodebuild: error"
```bash
# Ensure Xcode is fully installed
xcode-select --install

# Then run again
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
```

---

## Time Estimates

| Tool | Download | Installation | Total |
|------|----------|--------------|-------|
| Xcode CLI Tools | 1-2 GB | 10-15 min | 15-20 min |
| CocoaPods | Small | 2-3 min | 2-3 min |
| Android Studio | 1-2 GB | 10-15 min | 20-30 min |
| **Total** | **2-5 GB** | **15-30 min** | **20-50 min** |

---

## After Installation

Once you have all tools installed:

1. Run verification:
   ```bash
   flutter doctor
   ```
   All should show ✓

2. Build your apps:
   ```bash
   cd /Users/eyadbeshier/Downloads/OBD/obd_health_analyzer
   
   # macOS
   flutter build macos --release
   
   # iOS  
   flutter build ios --release
   
   # Android (optional)
   flutter build apk --release
   ```

3. Find your apps:
   ```bash
   # macOS .app
   open build/macos/Build/Products/Release/obd_health_analyzer.app
   
   # iOS (for Xcode/TestFlight)
   open ios/Runner.xcworkspace
   
   # Android APK
   ls -lh build/app/outputs/flutter-apk/
   ```

---

## Next Steps

1. **Install Xcode Command Line Tools** (required)
   - Takes ~10 minutes
   - Apple's secure download

2. **Install CocoaPods** (required for iOS/macOS)
   - Takes ~2 minutes
   - Standard Ruby package manager

3. **Install Android Studio** (optional, only if you want APK)
   - Takes ~20 minutes
   - Google's official Android tool

4. **Run flutter doctor** to verify
   - Should show all ✓ marks

5. **Build your apps:**
   ```bash
   cd /Users/eyadbeshier/Downloads/OBD/obd_health_analyzer
   ./build.sh
   ```

---

## Support

- **macOS Issues**: See Apple's Xcode documentation
- **CocoaPods Issues**: See https://guides.cocoapods.org
- **Flutter Issues**: See https://flutter.dev/docs
- **Android Issues**: See https://developer.android.com/studio/install

---

**Your app code is ready!** Install the build tools above, and builds will take 10-20 minutes each.

Questions? Check [BUILD_AND_INSTALL.md](BUILD_AND_INSTALL.md) for more details.

---

**Status**: ✅ App code ready | ⏳ Waiting for build tools installation
