#!/bin/bash

# Keystore Setup Script for Device Owner App
# This script generates a release keystore for signing the APK

set -e

echo "🔐 Device Owner App - Keystore Setup"
echo "===================================="
echo ""

# Keystore configuration from gradle.properties
KEYSTORE_FILE="release.keystore"
KEYSTORE_PASSWORD="deviceowner123"
KEY_ALIAS="deviceowner"
KEY_PASSWORD="deviceowner123"
VALIDITY_DAYS=10000

# Check if keystore already exists
if [ -f "$KEYSTORE_FILE" ]; then
    echo "⚠️  Keystore already exists: $KEYSTORE_FILE"
    read -p "Do you want to overwrite it? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ Keystore generation cancelled"
        exit 1
    fi
    rm "$KEYSTORE_FILE"
fi

echo "📝 Generating new keystore..."
echo ""

# Generate keystore
keytool -genkeypair \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity $VALIDITY_DAYS \
    -keystore "$KEYSTORE_FILE" \
    -storepass "$KEYSTORE_PASSWORD" \
    -keypass "$KEY_PASSWORD" \
    -dname "CN=Device Owner App, OU=Development, O=DeviceOwner, L=City, ST=State, C=US"

echo ""
echo "✅ Keystore generated successfully!"
echo ""
echo "📋 Keystore Details:"
echo "   File: $KEYSTORE_FILE"
echo "   Alias: $KEY_ALIAS"
echo "   Password: $KEYSTORE_PASSWORD"
echo ""
echo "⚠️  IMPORTANT: Keep this keystore file safe!"
echo "   You'll need it to sign future updates of your app."
echo ""

# Verify keystore
echo "🔍 Verifying keystore..."
keytool -list -v -keystore "$KEYSTORE_FILE" -storepass "$KEYSTORE_PASSWORD" -alias "$KEY_ALIAS"

echo ""
echo "✅ Keystore setup complete!"
