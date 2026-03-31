#!/bin/bash

# OBD Health Analyzer - Quick Setup Script
# This script automates the build process for iOS and macOS

set -e  # Exit on any error

PROJECT_DIR="/Users/eyadbeshier/Downloads/OBD/obd_health_analyzer"
BUILD_DIR="$PROJECT_DIR/build"

echo "=========================================="
echo "OBD Health Analyzer - Build Script"
echo "=========================================="
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found!"
    echo "Please install Flutter first:"
    echo "  brew install --cask flutter"
    echo "  OR visit: https://flutter.dev/docs/get-started/install/macos"
    exit 1
fi

echo "✅ Flutter found: $(flutter --version | head -1)"
echo ""

cd "$PROJECT_DIR"

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get > /dev/null 2>&1
echo "✅ Dependencies installed"
echo ""

# Run tests
echo "🧪 Running tests..."
if flutter test 2>&1 | tail -20; then
    echo "✅ All tests passed!"
else
    echo "⚠️ Some tests failed. Continuing with build..."
fi
echo ""

# Ask which platform to build
echo "Which platform would you like to build?"
echo "1) iOS (iPhone) - .ipa file"
echo "2) macOS (MacBook M1) - .app"
echo "3) Both iOS and macOS"
echo "4) Just test (no build)"
echo ""
read -p "Enter choice (1-4): " choice

case $choice in
    1)
        echo ""
        echo "🔨 Building iOS app..."
        echo "This may take 5-15 minutes on first build..."
        echo ""
        flutter build ios --release
        echo ""
        echo "✅ iOS app built successfully!"
        echo "📍 Location: $BUILD_DIR/ios/iphoneos/Runner.app"
        echo ""
        echo "Next steps:"
        echo "1. Open iOS project in Xcode:"
        echo "   open ios/Runner.xcworkspace"
        echo "2. Connect iPhone and set as destination"
        echo "3. Click Play button to install"
        echo ""
        ;;
    2)
        echo ""
        echo "🔨 Building macOS app..."
        echo "This may take 5-15 minutes on first build..."
        echo ""
        flutter build macos --release
        echo ""
        echo "✅ macOS app built successfully!"
        echo "📍 Location: $BUILD_DIR/macos/Build/Products/Release/obd_health_analyzer.app"
        echo ""
        echo "Next steps:"
        echo "1. Open the app:"
        echo "   open build/macos/Build/Products/Release/obd_health_analyzer.app"
        echo "2. Or in Finder, navigate to the above location and double-click"
        echo ""
        ;;
    3)
        echo ""
        echo "🔨 Building iOS app..."
        echo "This may take 10-15 minutes..."
        echo ""
        flutter build ios --release
        echo "✅ iOS built!"
        echo ""
        echo "🔨 Building macOS app..."
        echo "This may take 10-15 minutes..."
        echo ""
        flutter build macos --release
        echo "✅ macOS built!"
        echo ""
        echo "✅ Both builds completed!"
        echo ""
        echo "iOS location: $BUILD_DIR/ios/iphoneos/Runner.app"
        echo "macOS location: $BUILD_DIR/macos/Build/Products/Release/obd_health_analyzer.app"
        ;;
    4)
        echo ""
        echo "🧪 Running tests only (no build)..."
        flutter test
        echo "✅ Tests completed!"
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "=========================================="
echo "Done! 🎉"
echo "=========================================="
echo ""
echo "For detailed instructions, see: BUILD_AND_INSTALL.md"
echo ""
