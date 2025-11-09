# Kata Mutiara Harian - Complete Setup Guide

This guide will walk you through setting up the Kata Mutiara Harian Flutter app from scratch.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Initial Setup](#initial-setup)
3. [Firebase Configuration](#firebase-configuration)
4. [Backend API Setup](#backend-api-setup)
5. [Code Generation](#code-generation)
6. [Running the App](#running-the-app)
7. [Building for Production](#building-for-production)

## Prerequisites

### Required Tools

1. **Flutter SDK** (3.19.0 or higher)
   ```bash
   # Check Flutter installation
   flutter doctor
   ```

2. **Dart SDK** (3.0.0 or higher)
   - Comes bundled with Flutter

3. **IDE** (choose one)
   - Android Studio (recommended)
   - Visual Studio Code with Flutter extension
   - IntelliJ IDEA

4. **For Android Development:**
   - Android Studio
   - Android SDK (API 21 or higher)
   - Java JDK 8 or higher

5. **For iOS Development:**
   - macOS
   - Xcode 14 or higher
   - CocoaPods

## Initial Setup

### Step 1: Clone and Install Dependencies

```bash
# Navigate to project directory
cd kata-mutiara-harian-flutter

# Get dependencies
flutter pub get

# Verify installation
flutter doctor -v
```

### Step 2: Update Package Name (Optional)

If you want to use your own package name instead of `com.yourdomain.katamutiara`:

#### Android

1. Update `android/app/build.gradle`:
   ```gradle
   android {
       namespace "com.yourcompany.yourapp"
       defaultConfig {
           applicationId "com.yourcompany.yourapp"
           ...
       }
   }
   ```

2. Update `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <manifest xmlns:android="http://schemas.android.com/apk/res/android">
   ```

3. Rename Kotlin package directory:
   ```bash
   # From: android/app/src/main/kotlin/com/yourdomain/katamutiara/
   # To: android/app/src/main/kotlin/com/yourcompany/yourapp/
   ```

4. Update `MainActivity.kt`:
   ```kotlin
   package com.yourcompany.yourapp
   ```

#### iOS

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner > General
3. Change Bundle Identifier to `com.yourcompany.yourapp`

#### App Constants

Update `lib/core/constants/app_constants.dart`:
```dart
static const String packageName = 'com.yourcompany.yourapp';
```

## Firebase Configuration

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name (e.g., "Kata Mutiara Harian")
4. Enable Google Analytics (optional)
5. Create project

### Step 2: Add Android App

1. In Firebase Console, click "Add app" > Android
2. Register app:
   - **Package name**: `com.yourdomain.katamutiara` (or your custom package)
   - **App nickname**: Kata Mutiara (optional)
   - **Debug signing certificate**: (optional for now)
3. Download `google-services.json`
4. Place file in `android/app/` directory
5. Click "Next" and follow the setup steps (already configured in build.gradle)

### Step 3: Add iOS App

1. In Firebase Console, click "Add app" > iOS
2. Register app:
   - **Bundle ID**: `com.yourdomain.katamutiara` (or your custom bundle ID)
   - **App nickname**: Kata Mutiara (optional)
3. Download `GoogleService-Info.plist`
4. Place file in `ios/Runner/` directory
5. Open `ios/Runner.xcworkspace` in Xcode
6. Right-click on Runner folder > Add Files to "Runner"
7. Select `GoogleService-Info.plist` and ensure "Copy items if needed" is checked

### Step 4: Enable Firebase Services

In Firebase Console:

1. **Cloud Messaging**:
   - Go to Project Settings > Cloud Messaging
   - Enable Cloud Messaging API
   - Note down the Server Key (for backend)

2. **Analytics** (Optional):
   - Automatically enabled when you created the project

3. **App Check** (Recommended for production):
   - Go to Build > App Check
   - Register your app
   - Set up reCAPTCHA for web and SafetyNet/DeviceCheck for mobile

### Step 5: iOS Additional Configuration

For iOS, add notification capability:

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Go to "Signing & Capabilities"
4. Click "+ Capability"
5. Add "Push Notifications"
6. Add "Background Modes"
7. Check "Remote notifications" and "Background fetch"

### Step 6: Get APNs Key (iOS)

1. Go to [Apple Developer Portal](https://developer.apple.com/)
2. Certificates, Identifiers & Profiles > Keys
3. Create new key with APNs enabled
4. Download the .p8 file
5. Upload to Firebase Console:
   - Project Settings > Cloud Messaging
   - Under iOS app configuration
   - Upload APNs Authentication Key

## Backend API Setup

### Step 1: Update API Base URL

Edit `lib/core/constants/api_constants.dart`:

```dart
class ApiConstants {
  static const String baseUrl = 'https://your-api-domain.com';
  // ... rest of the code
}
```

### Step 2: Implement Backend Endpoints

Your backend should implement these endpoints (see README.md for details):

- `GET /api/public/quotes/daily` - Get daily quote
- `GET /api/public/quotes/history` - Get quote history
- `POST /api/public/fcm/register` - Register FCM token
- `POST /api/public/analytics/view` - Increment view count
- `POST /api/public/analytics/share` - Increment share count

### Step 3: Test API Connection

1. Use Postman or curl to test endpoints
2. Verify response format matches QuoteModel structure

Example test:
```bash
curl https://your-api-domain.com/api/public/quotes/daily
```

Expected response:
```json
{
  "id": "1",
  "content": "The only way to do great work is to love what you do.",
  "author": "Steve Jobs",
  "category": "Motivasi",
  "imageUrl": null,
  "publishedAt": "2024-01-15T00:00:00Z",
  "viewCount": 100,
  "shareCount": 25
}
```

## Code Generation

Generate necessary code for:
- JSON serialization
- Retrofit API client
- Hive type adapters
- Dependency injection

```bash
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Run code generation
flutter pub run build_runner build --delete-conflicting-outputs

# If you encounter issues, try:
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

Expected generated files:
- `*.g.dart` - JSON serialization & Hive adapters
- `api_service.g.dart` - Retrofit client
- `injection.config.dart` - Dependency injection

## Running the App

### Development Mode

```bash
# List available devices
flutter devices

# Run on connected device
flutter run

# Run on specific device
flutter run -d <device-id>

# Run with hot reload enabled (default)
flutter run --hot

# Run in debug mode with verbose logging
flutter run -v
```

### Test on Emulator/Simulator

#### Android Emulator

```bash
# List available emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator-id>

# Run app
flutter run
```

#### iOS Simulator

```bash
# Open simulator
open -a Simulator

# Run app
flutter run
```

### Debugging

Enable debug logging in development:

```dart
// main.dart already has debug logging enabled
debugPrint('Your debug message');
```

## Building for Production

### Android

#### Step 1: Create Keystore

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

#### Step 2: Configure Signing

Create `android/key.properties`:

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=/path/to/upload-keystore.jks
```

Update `android/app/build.gradle`:

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            ...
        }
    }
}
```

#### Step 3: Build Release

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release

# Build with specific flavor (if configured)
flutter build appbundle --release --flavor production
```

Output locations:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

### iOS

#### Step 1: Configure Xcode

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Set Team under Signing & Capabilities
4. Set Bundle Identifier
5. Set Version and Build number

#### Step 2: Build Archive

```bash
# Build iOS app
flutter build ios --release

# Open in Xcode for archiving
open ios/Runner.xcworkspace
```

In Xcode:
1. Product > Archive
2. Upload to App Store Connect
3. Or export IPA for distribution

#### Step 3: Test on Physical Device

```bash
flutter run --release -d <device-id>
```

## Verification Checklist

Before deploying to production, verify:

- [ ] Firebase configuration files are in place
- [ ] API endpoints are working
- [ ] Code generation completed successfully
- [ ] App runs without errors in release mode
- [ ] Push notifications work
- [ ] Offline mode works
- [ ] All features tested on both Android and iOS
- [ ] ProGuard rules configured (Android)
- [ ] App icons and splash screens configured
- [ ] Privacy policy and terms of service links updated
- [ ] Analytics tracking verified

## Common Issues and Solutions

### Issue: Build Runner Fails

**Solution:**
```bash
flutter clean
rm -rf .dart_tool
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Firebase Not Initialized

**Solution:**
- Verify `google-services.json` is in `android/app/`
- Verify `GoogleService-Info.plist` is in `ios/Runner/`
- Check package name/bundle ID matches Firebase configuration

### Issue: Notifications Not Working

**Solution:**
- Request permissions in app
- Check FCM token is generated
- Verify Firebase Cloud Messaging is enabled
- For Android 13+, ensure POST_NOTIFICATIONS permission

### Issue: Gradle Build Failed (Android)

**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

### Issue: Pod Install Failed (iOS)

**Solution:**
```bash
cd ios
pod deintegrate
pod cache clean --all
pod install
cd ..
```

## Next Steps

1. Customize app theme and colors
2. Add your app logo and assets
3. Configure deep linking (optional)
4. Set up Crashlytics (optional)
5. Implement additional analytics
6. Add app rating/review prompts
7. Implement in-app purchases (if needed)

## Support

For additional help:
- Check the main [README.md](README.md)
- Review Flutter documentation: https://flutter.dev/docs
- Review Firebase documentation: https://firebase.google.com/docs

---

Happy coding! 🚀
