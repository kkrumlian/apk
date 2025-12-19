# Device Owner App

Enterprise Android Device Management Solution with QR code provisioning support.

## 🚀 Quick Start

This project provides a complete Android Device Owner application that can be provisioned via QR code and deployed to GitHub Pages.

### Prerequisites

- JDK 17 or higher
- Android SDK (API 28+)
- Git

### Building the APK

1. **Generate Keystore** (first time only):
   ```bash
   chmod +x keystore-setup.sh
   ./keystore-setup.sh
   ```

2. **Build Release APK**:
   ```bash
   chmod +x build-release.sh
   ./build-release.sh
   ```

3. **Deploy to GitHub Pages**:
   ```bash
   chmod +x deploy-to-github.sh
   ./deploy-to-github.sh
   ```

## 📱 Features

- **Device Lock**: Remotely lock devices instantly
- **Remote Reboot**: Restart devices remotely
- **Camera Control**: Enable/disable device cameras
- **Device Information**: View detailed device info
- **Policy Management**: Enforce security policies
- **App Management**: Control installed applications

## 🔧 Device Provisioning

### Method 1: QR Code Provisioning (Recommended)

1. **Enable GitHub Pages**:
   - Go to your repository Settings → Pages
   - Source: Deploy from branch
   - Branch: `main` (or `master`)
   - Folder: `/docs`
   - Save and wait for deployment

2. **Generate QR Code**:
   - Visit `https://YOUR_USERNAME.github.io/apk/qr-generator.html`
   - Enter your WiFi credentials and GitHub username
   - Click "Generate QR Code"
   - Download the QR code image

3. **Provision Device**:
   - Factory reset your Android device
   - During setup, tap the welcome screen **6 times**
   - Scan the QR code when prompted
   - The device will automatically:
     - Connect to WiFi
     - Download the APK from GitHub Pages
     - Install the app
     - Set it as Device Owner

### Method 2: Manual ADB Installation

1. **Factory Reset Device**:
   - Ensure device is factory reset with no accounts

2. **Install APK**:
   ```bash
   adb install app/build/outputs/apk/release/app-release.apk
   ```

3. **Set Device Owner**:
   ```bash
   adb shell dpm set-device-owner com.deviceowner.app/.MyDeviceAdminReceiver
   ```

## 📦 Project Structure

```
apk/
├── app/                          # Android app source code
│   ├── src/main/
│   │   ├── java/com/deviceowner/app/
│   │   │   ├── MainActivity.java
│   │   │   └── DeviceAdminReceiver.java
│   │   ├── res/                  # Resources (layouts, strings, etc.)
│   │   └── AndroidManifest.xml
│   └── build.gradle              # App-level build config
├── docs/                         # GitHub Pages content
│   ├── index.html               # Landing page
│   ├── qr-generator.html        # QR code generator
│   ├── provisioning.json        # Provisioning config
│   └── app-release.apk          # Signed APK (generated)
├── .github/workflows/
│   └── deploy.yml               # GitHub Actions workflow
├── build.gradle                 # Root build config
├── settings.gradle              # Project settings
├── gradle.properties            # Gradle properties
├── keystore-setup.sh           # Keystore generation script
├── build-release.sh            # Build script
└── deploy-to-github.sh         # Deployment script
```

## 🔐 Keystore Management

The keystore is used to sign your APK. **Keep it safe!**

- **Location**: `release.keystore`
- **Password**: `deviceowner123` (change in `gradle.properties`)
- **Alias**: `deviceowner`

⚠️ **Important**: 
- Never commit the keystore to version control (it's in `.gitignore`)
- Store it securely - you'll need it for all future app updates
- If you lose it, you won't be able to update your app

## 🌐 GitHub Pages Setup

1. **Push to GitHub**:
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/YOUR_USERNAME/apk.git
   git push -u origin main
   ```

2. **Enable GitHub Pages**:
   - Repository Settings → Pages
   - Source: Deploy from branch
   - Branch: `main`, Folder: `/docs`

3. **Access Your Site**:
   - `https://YOUR_USERNAME.github.io/apk/`

## 🤖 GitHub Actions (Optional)

The project includes a GitHub Actions workflow that automatically:
- Builds the APK on every push
- Signs it with your keystore
- Deploys to GitHub Pages

To use it:
1. Encode your keystore: `base64 release.keystore > keystore.txt`
2. Add as GitHub Secret: `KEYSTORE_BASE64` (copy content from keystore.txt)
3. Push to trigger the workflow

## 📋 Requirements

- **Android Version**: 9.0 (API 28) or higher
- **Device State**: Factory reset (for Device Owner provisioning)
- **Network**: WiFi connection during setup
- **HTTPS**: GitHub Pages provides this automatically

## 🛠️ Development

### Running in Debug Mode

```bash
./gradlew installDebug
```

### Viewing Logs

```bash
adb logcat | grep DeviceOwner
```

### Testing Device Owner Features

The app will only have full functionality when set as Device Owner. Use the QR provisioning or ADB method to enable Device Owner mode.

## 📖 Documentation

- [Android Device Administration](https://developer.android.com/guide/topics/admin/device-admin)
- [QR Code Provisioning](https://developers.google.com/android/work/play/emm-api/prov-devices#qr_code_method)
- [GitHub Pages](https://docs.github.com/en/pages)

## ⚠️ Important Notes

- **Device Owner Limitations**: Can only be set on factory-reset devices with no accounts
- **Removal**: Once set, Device Owner can only be removed by factory reset
- **Testing**: Use a test device, not your personal device
- **Security**: Keep your keystore and credentials secure

## 🤝 Support

For issues or questions:
1. Check the [implementation plan](IMPLEMENTATION_PLAN.md)
2. Review Android's [Device Admin documentation](https://developer.android.com/guide/topics/admin/device-admin)
3. Test with ADB commands first before QR provisioning

## 📄 License

This project is provided as-is for educational and enterprise use.

---

**Built with ❤️ for Enterprise Device Management**
