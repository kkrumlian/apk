# Android Device Owner App Implementation Plan

This plan outlines the creation of a complete Android Device Owner application with QR code provisioning support and release signing configuration.

## User Review Required

> [!IMPORTANT]
> **Release Keystore**: A new keystore will be generated for signing the APK. You'll need to securely store the keystore file and credentials for future updates.

> [!IMPORTANT]
> **HTTPS Hosting**: The provisioning JSON and APK will be hosted on GitHub Pages, which provides free HTTPS hosting automatically at `https://yourusername.github.io/apk/`.

> [!WARNING]
> **Device Owner Limitations**: Device Owner mode can only be set on factory-reset devices with no accounts added. The app will have extensive device management capabilities.

## Proposed Changes

### Android Application Structure

#### [NEW] [build.gradle](file:///Users/krikorkrumlian/projects2/apk/build.gradle)
Root-level Gradle build file with Android Gradle Plugin configuration.

#### [NEW] [app/build.gradle](file:///Users/krikorkrumlian/projects2/apk/app/build.gradle)
App-level build configuration including:
- Android SDK versions (targeting API 34)
- Release signing configuration with keystore
- Dependencies for Device Owner functionality
- Build types for debug and release

#### [NEW] [settings.gradle](file:///Users/krikorkrumlian/projects2/apk/settings.gradle)
Project settings and module configuration.

#### [NEW] [gradle.properties](file:///Users/krikorkrumlian/projects2/apk/gradle.properties)
Gradle properties for build optimization and keystore credentials.

---

### Device Owner Implementation

#### [NEW] [app/src/main/AndroidManifest.xml](file:///Users/krikorkrumlian/projects2/apk/app/src/main/AndroidManifest.xml)
Manifest declaring:
- Device admin permissions
- Device owner receiver
- Main activity
- Required features and permissions

#### [NEW] [app/src/main/java/com/deviceowner/app/DeviceAdminReceiver.java](file:///Users/krikorkrumlian/projects2/apk/app/src/main/java/com/deviceowner/app/DeviceAdminReceiver.java)
Custom DeviceAdminReceiver for handling device owner callbacks.

#### [NEW] [app/src/main/java/com/deviceowner/app/MainActivity.java](file:///Users/krikorkrumlian/projects2/apk/app/src/main/java/com/deviceowner/app/MainActivity.java)
Main activity with UI for:
- Device owner status display
- Device management controls
- Policy enforcement options
- App management features

#### [NEW] [app/src/main/res/xml/device_admin.xml](file:///Users/krikorkrumlian/projects2/apk/app/src/main/res/xml/device_admin.xml)
Device admin policies declaration.

#### [NEW] [app/src/main/res/layout/activity_main.xml](file:///Users/krikorkrumlian/projects2/apk/app/src/main/res/layout/activity_main.xml)
Modern Material Design UI layout with device management controls.

#### [NEW] [app/src/main/res/values/strings.xml](file:///Users/krikorkrumlian/projects2/apk/app/src/main/res/values/strings.xml)
String resources for the application.

#### [NEW] [app/src/main/res/values/colors.xml](file:///Users/krikorkrumlian/projects2/apk/app/src/main/res/values/colors.xml)
Color palette for Material Design theme.

---

### Provisioning Configuration

#### [NEW] [provisioning.json](file:///Users/krikorkrumlian/projects2/apk/provisioning.json)
QR code provisioning configuration with:
- Device owner package name
- Download location for APK
- WiFi configuration
- Device admin component
- Skip encryption option

#### [NEW] [qr-code-generator.html](file:///Users/krikorkrumlian/projects2/apk/qr-code-generator.html)
Standalone HTML tool to generate QR codes from the provisioning JSON for easy device setup.

---

### GitHub Pages Deployment

#### [NEW] [docs/index.html](file:///Users/krikorkrumlian/projects2/apk/docs/index.html)
Landing page for the provisioning site with:
- Project information
- Download links for APK
- QR code display
- Setup instructions

#### [NEW] [docs/qr-generator.html](file:///Users/krikorkrumlian/projects2/apk/docs/qr-generator.html)
Interactive QR code generator that creates provisioning QR codes from the JSON configuration.

#### [NEW] [docs/provisioning.json](file:///Users/krikorkrumlian/projects2/apk/docs/provisioning.json)
Provisioning configuration file (will be auto-generated with correct GitHub Pages URL).

#### [NEW] [.github/workflows/deploy.yml](file:///Users/krikorkrumlian/projects2/apk/.github/workflows/deploy.yml)
GitHub Actions workflow to:
- Build the Android APK on push
- Sign with release key (stored in GitHub Secrets)
- Deploy APK and provisioning files to GitHub Pages
- Update provisioning.json with correct URLs

#### [NEW] [deploy-to-github.sh](file:///Users/krikorkrumlian/projects2/apk/deploy-to-github.sh)
Local deployment script to:
- Build the release APK
- Copy files to docs/ directory
- Update provisioning.json with GitHub Pages URL
- Commit and push to GitHub

---

### Build & Deployment

#### [NEW] [keystore-setup.sh](file:///Users/krikorkrumlian/projects2/apk/keystore-setup.sh)
Shell script to generate the release keystore with proper configuration.

#### [NEW] [build-release.sh](file:///Users/krikorkrumlian/projects2/apk/build-release.sh)
Build script to compile and sign the release APK.

#### [NEW] [README.md](file:///Users/krikorkrumlian/projects2/apk/README.md)
Comprehensive documentation covering:
- Project overview
- Build instructions
- Provisioning setup
- QR code generation
- Device setup process
- Troubleshooting

## Verification Plan

### Automated Tests
```bash
# Build the release APK locally
./build-release.sh

# Verify APK signature
jarsigner -verify -verbose -certs app/build/outputs/apk/release/app-release.apk

# Deploy to GitHub Pages
./deploy-to-github.sh

# Test HTTPS access
curl -I https://yourusername.github.io/apk/provisioning.json
```

### Manual Verification
1. **GitHub Pages Setup**:
   - Push code to GitHub repository
   - Enable GitHub Pages in repository settings (use `/docs` folder)
   - Verify site is live at `https://yourusername.github.io/apk/`

2. **QR Code Generation**:
   - Access `https://yourusername.github.io/apk/qr-generator.html`
   - Verify provisioning JSON loads correctly
   - Generate and download QR code

3. **Device Provisioning**:
   - Factory reset a test Android device
   - During setup, scan the QR code
   - Verify the app downloads from GitHub Pages over HTTPS
   - Confirm the app becomes Device Owner

4. **App Testing**:
   - Test device management features
   - Verify policy enforcement
   - Check app management capabilities
