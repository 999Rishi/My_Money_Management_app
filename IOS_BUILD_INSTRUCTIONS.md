# iOS App Build Instructions for Money POV

## Prerequisites
To build the iOS app, you need:
1. A Mac computer with macOS 10.15 or later
2. Xcode 12.0 or later installed
3. Flutter SDK installed and configured
4. CocoaPods (usually installed with Flutter)

## Steps to Build iOS App

### 1. Transfer Project to Mac
Transfer the entire project folder to your Mac computer.

### 2. Install Dependencies
Open Terminal and navigate to the project directory:
```bash
cd /path/to/your/hisapp/project
```

Install Flutter dependencies:
```bash
flutter pub get
```

### 3. Generate iOS Files
Navigate to the iOS directory and install pods:
```bash
cd ios
pod install
cd ..
```

### 4. Open in Xcode
Open the iOS project in Xcode:
```bash
open ios/Runner.xcworkspace
```

### 5. Configure Signing
In Xcode:
1. Select the Runner project in the left sidebar
2. Select the Runner target
3. Go to the "Signing & Capabilities" tab
4. Select your development team
5. Set the bundle identifier to `com.example.hisapp`

### 6. Build the App
You can build the app in two ways:

#### Option A: Using Flutter CLI
```bash
flutter build ios --release
```

#### Option B: Using Xcode
1. In Xcode, select "Product" → "Archive"
2. After the archive is created, you can distribute it to the App Store or export it as an IPA file

### 7. Running on Simulator/Device
To run on a simulator or connected device:
```bash
flutter run
```

Or select a specific iOS device:
```bash
flutter devices
flutter run -d <device-id>
```

## App Information
- App Name: Money POV
- Bundle Identifier: com.example.money_pov
- Version: 1.0.0
- Minimum iOS Version: 13.0

## Troubleshooting
If you encounter any issues:

1. **Pod Installation Issues**: Run `pod install --repo-update` in the ios directory
2. **Signing Issues**: Make sure you're enrolled in the Apple Developer Program
3. **Build Failures**: Try running `flutter clean` followed by `flutter pub get`

## Additional Notes
- The app uses various plugins that require proper iOS permissions
- Make sure all required permissions are configured in Info.plist
- The app name "His₹ap" is already configured in Info.plist