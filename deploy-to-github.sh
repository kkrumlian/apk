#!/bin/bash

# Deploy to GitHub Pages Script
# This script builds the APK and deploys it to GitHub Pages

set -e

echo "🚀 Device Owner App - GitHub Pages Deployment"
echo "=============================================="
echo ""

# Check if we're in a git repository
if [ ! -d ".git" ]; then
    echo "❌ Not a git repository. Please initialize git first:"
    echo "   git init"
    echo "   git remote add origin YOUR_GITHUB_REPO_URL"
    exit 1
fi

# Get GitHub username from remote URL
REMOTE_URL=$(git config --get remote.origin.url || echo "")
if [ -z "$REMOTE_URL" ]; then
    echo "⚠️  No git remote found. Please add your GitHub repository:"
    echo "   git remote add origin https://github.com/YOUR_USERNAME/apk.git"
    exit 1
fi

# Extract username from URL
if [[ $REMOTE_URL =~ github.com[:/]([^/]+)/([^/.]+) ]]; then
    GITHUB_USERNAME="${BASH_REMATCH[1]}"
    REPO_NAME="${BASH_REMATCH[2]}"
    echo "📝 GitHub Username: $GITHUB_USERNAME"
    echo "📝 Repository: $REPO_NAME"
else
    read -p "Enter your GitHub username: " GITHUB_USERNAME
    REPO_NAME="apk"
fi

echo ""

# Build the release APK
echo "🏗️  Building release APK..."
./build-release.sh

echo ""
echo "📦 Copying files to docs/ directory..."

# Ensure docs directory exists
mkdir -p docs

# Copy APK to docs
APK_PATH="app/build/outputs/apk/release/app-release.apk"
if [ -f "$APK_PATH" ]; then
    cp "$APK_PATH" docs/
    echo "✅ Copied APK to docs/"
else
    echo "❌ APK not found at $APK_PATH"
    exit 1
fi

# Update provisioning.json with correct GitHub Pages URL
GITHUB_PAGES_URL="https://${GITHUB_USERNAME}.github.io/${REPO_NAME}"
echo ""
echo "🔧 Updating provisioning.json with URL: $GITHUB_PAGES_URL"

cat > docs/provisioning.json << EOF
{
  "android.app.extra.PROVISIONING_DEVICE_ADMIN_COMPONENT_NAME": "com.deviceowner.app/.MyDeviceAdminReceiver",
  "android.app.extra.PROVISIONING_DEVICE_ADMIN_PACKAGE_DOWNLOAD_LOCATION": "${GITHUB_PAGES_URL}/app-release.apk",
  "android.app.extra.PROVISIONING_SKIP_ENCRYPTION": true,
  "android.app.extra.PROVISIONING_WIFI_SSID": "YOUR_WIFI_SSID",
  "android.app.extra.PROVISIONING_WIFI_PASSWORD": "YOUR_WIFI_PASSWORD",
  "android.app.extra.PROVISIONING_WIFI_SECURITY_TYPE": "WPA",
  "android.app.extra.PROVISIONING_LEAVE_ALL_SYSTEM_APPS_ENABLED": true,
  "android.app.extra.PROVISIONING_ADMIN_EXTRAS_BUNDLE": {
    "configured": true
  }
}
EOF

echo "✅ Updated provisioning.json"
echo ""

# Add and commit changes
echo "📝 Committing changes..."
git add docs/
git add -A

if git diff-index --quiet HEAD --; then
    echo "ℹ️  No changes to commit"
else
    git commit -m "Deploy Device Owner App to GitHub Pages"
    echo "✅ Changes committed"
fi

echo ""
echo "📤 Pushing to GitHub..."
git push origin main || git push origin master

echo ""
echo "✅ Deployment complete!"
echo ""
echo "🌐 Your app will be available at:"
echo "   $GITHUB_PAGES_URL"
echo ""
echo "📋 Next Steps:"
echo "   1. Enable GitHub Pages in repository settings:"
echo "      Settings → Pages → Source: Deploy from branch → Branch: main → Folder: /docs"
echo "   2. Wait a few minutes for GitHub Pages to deploy"
echo "   3. Visit ${GITHUB_PAGES_URL}/qr-generator.html to create QR codes"
echo ""
