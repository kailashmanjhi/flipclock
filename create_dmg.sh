#!/bin/bash
set -e

echo "=== Packaging Polished DMG Installer ==="

DMG_NAME="FlipClock-1.0.0.dmg"
TEMP_DMG="temp.dmg"
MOUNT_DIR="/Volumes/FlipClock"
SOURCE_DIR="dist"

# Clean old artifacts
rm -rf "$SOURCE_DIR"
rm -f "$TEMP_DMG" "$DMG_NAME"

# Set up source directory structure
mkdir -p "$SOURCE_DIR/.background"
cp -R FlipClock.app "$SOURCE_DIR/"
ln -s /Applications "$SOURCE_DIR/Applications"

# Compile and run background generator
echo "Generating background installer artwork..."
swiftc create_dmg.swift -o create_dmg
./create_dmg
rm -f create_dmg

# Set up source directory structure
mkdir -p "$SOURCE_DIR"
cp -R FlipClock.app "$SOURCE_DIR/"
ln -s /Applications "$SOURCE_DIR/Applications"

echo "Creating compressed read-only DMG image directly from folder..."
hdiutil create -volname "FlipClock" -srcfolder "$SOURCE_DIR" -ov -format UDZO "$DMG_NAME"

# Clean up temporary directories
rm -rf "$SOURCE_DIR"

echo "=== DMG Installer Created Successfully: $DMG_NAME ==="
