#!/bin/bash

# Build Release APK Script
# This script builds and signs the release APK

set -e

echo "🏗️  Device Owner App - Release Build"
echo "===================================="
echo ""

# Check if keystore exists
if [ ! -f "release.keystore" ]; then
    echo "⚠️  Keystore not found!"
    echo "Running keystore setup..."
    ./keystore-setup.sh
fi

echo "📦 Building release APK..."
echo ""

# Clean previous builds
./gradlew clean

# Build release APK
./gradlew assembleRelease

echo ""
echo "✅ Build complete!"
echo ""

# Find the APK
APK_PATH="app/build/outputs/apk/release/app-release.apk"

if [ -f "$APK_PATH" ]; then
    echo "📱 APK Location: $APK_PATH"
    
    # Get APK size
    APK_SIZE=$(du -h "$APK_PATH" | cut -f1)
    echo "📊 APK Size: $APK_SIZE"
    
    echo ""
    echo "🔍 Verifying APK signature..."
    jarsigner -verify -verbose -certs "$APK_PATH" | grep -A 3 "Signed by"
    
    echo ""
    echo "✅ APK is properly signed!"
    echo ""
    echo "📋 Next Steps:"
    echo "   1. Test the APK: adb install -r $APK_PATH"
    echo "   2. Deploy to GitHub Pages: ./deploy-to-github.sh"
else
    echo "❌ APK not found at expected location"
    exit 1
fi
