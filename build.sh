#!/bin/bash
set -e

echo "=== Building FlipClock Native macOS App ==="

# Automatically detect Xcode location to resolve CLI framework paths
if [ -d "/Applications/Xcode-beta.app" ]; then
    export DEVELOPER_DIR="/Applications/Xcode-beta.app/Contents/Developer"
    echo "Using developer tools from Xcode-beta: $DEVELOPER_DIR"
elif [ -d "/Applications/Xcode.app" ]; then
    export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
    echo "Using developer tools from Xcode: $DEVELOPER_DIR"
else
    echo "Using system default developer tools"
fi

# Clean previous builds
echo "Cleaning old build files..."
rm -rf FlipClock.app
swift package clean

# Compile the project using Swift Package Manager
echo "Compiling project using Swift Package Manager..."
swift build -c release

# Compile programmatically drawn application icon
echo "Generating application icon..."
swiftc generate_icon.swift -o generate_icon
./generate_icon
iconutil -c icns AppIcon.iconset -o AppIcon.icns
rm -f generate_icon
rm -rf AppIcon.iconset

# Create the .app bundle structure
echo "Creating app bundle directories..."
mkdir -p FlipClock.app/Contents/MacOS
mkdir -p FlipClock.app/Contents/Resources

# Copy the compiled binary and Info.plist into the bundle
echo "Packaging application..."
cp .build/release/FlipClock FlipClock.app/Contents/MacOS/FlipClock
cp Info.plist FlipClock.app/Contents/Info.plist
cp AppIcon.icns FlipClock.app/Contents/Resources/AppIcon.icns
cp Credits.rtf FlipClock.app/Contents/Resources/Credits.rtf

# Clean up root temp assets
rm -f AppIcon.icns

# Make binary executable
chmod +x FlipClock.app/Contents/MacOS/FlipClock

# Codesigning the App Bundle
echo "Signing application bundle..."
IDENTITY="-"
DIST_IDENTITY=$(security find-identity -v -p codesigning | grep "Developer ID Application" | head -n 1 | cut -d'"' -f2)
DEV_IDENTITY=$(security find-identity -v -p codesigning | grep "Apple Development" | head -n 1 | cut -d'"' -f2)

if [ -n "$DIST_IDENTITY" ]; then
    IDENTITY="$DIST_IDENTITY"
    echo "Found Developer ID Application signing identity: $IDENTITY"
elif [ -n "$DEV_IDENTITY" ]; then
    IDENTITY="$DEV_IDENTITY"
    echo "Found Apple Development signing identity: $IDENTITY"
else
    echo "No developer certificate found. Performing ad-hoc signing (-)..."
fi

codesign --force --options runtime --entitlements FlipClock.entitlements --deep --sign "$IDENTITY" FlipClock.app
echo "App signed successfully with identity: $IDENTITY"

# Create a notarization-ready release archive (ZIP)
echo "Archiving application..."
rm -f FlipClock.zip
zip -q -r FlipClock.zip FlipClock.app

echo "=== Build Complete ==="
echo "Final App Bundle: /Volumes/DataDisk/DEV/FlipClock/FlipClock.app"
echo "Notarization-Ready Archive: /Volumes/DataDisk/DEV/FlipClock/FlipClock.zip"
echo "You can launch the app by running: open FlipClock.app"
