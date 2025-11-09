# Kata Mutiara Harian - Daily Inspirational Quotes App

A production-ready Flutter application that delivers daily inspirational quotes to motivate and inspire users every day.

## Features

### Core Features
- **Daily Quote**: Get a fresh inspirational quote every day
- **Quote History**: Browse through previously viewed quotes with pagination
- **Favorites**: Save your favorite quotes for quick access
- **Categories**: Filter quotes by categories (Motivasi, Bijak, Cinta, etc.)
- **Search**: Search quotes by content or author
- **Share**: Share quotes on social media and messaging apps
- **Push Notifications**: Receive daily quote notifications at your preferred time

### UI/UX Features
- **Beautiful Design**: Modern Material Design 3 with custom theme
- **Dark Mode**: Full dark mode support
- **Smooth Animations**: Engaging animations and transitions
- **Offline Support**: Access cached quotes without internet
- **Shimmer Loading**: Elegant loading states
- **Pull to Refresh**: Refresh content with pull gesture
- **Infinite Scroll**: Load more quotes as you scroll

## Architecture

This app follows **Clean Architecture** principles with **BLoC** (Business Logic Component) pattern for state management.

### Project Structure

```
lib/
├── core/               # Core utilities, constants, and themes
│   ├── constants/      # App constants and API endpoints
│   ├── theme/          # Theme, colors, and text styles
│   ├── utils/          # Utility functions and extensions
│   ├── errors/         # Error handling and failures
│   └── network/        # Network configuration and Dio client
│
├── data/               # Data layer
│   ├── models/         # Data models with JSON serialization
│   ├── datasources/    # Remote (API) and Local (Hive) data sources
│   └── repositories/   # Repository implementations
│
├── domain/             # Domain layer (business logic)
│   ├── entities/       # Business entities
│   ├── repositories/   # Repository interfaces
│   └── usecases/       # Use cases (business operations)
│
├── presentation/       # Presentation layer (UI)
│   ├── bloc/           # BLoC state management
│   ├── pages/          # App screens/pages
│   └── widgets/        # Reusable widgets
│
├── services/           # App services
│   ├── fcm_service.dart           # Firebase Cloud Messaging
│   ├── notification_service.dart  # Local notifications
│   └── navigation_service.dart    # Navigation helper
│
├── injection.dart      # Dependency injection setup
├── app.dart            # App widget configuration
└── main.dart           # App entry point
```

## Tech Stack

### State Management
- **flutter_bloc** ^8.1.3 - BLoC pattern implementation
- **equatable** ^2.0.5 - Value equality for entities

### Dependency Injection
- **get_it** ^7.6.4 - Service locator
- **injectable** ^2.3.2 - Code generation for DI

### Network & API
- **dio** ^5.4.0 - HTTP client
- **retrofit** ^4.0.3 - Type-safe REST client
- **connectivity_plus** ^5.0.2 - Network connectivity check

### Local Storage
- **hive** ^2.2.3 - Fast NoSQL database
- **hive_flutter** ^1.1.0 - Hive Flutter integration
- **shared_preferences** ^2.2.2 - Key-value storage

### Firebase
- **firebase_core** ^2.24.2 - Firebase core functionality
- **firebase_messaging** ^14.7.9 - Push notifications
- **firebase_analytics** ^10.8.0 - Analytics tracking

### UI Components
- **google_fonts** ^6.1.0 - Custom fonts
- **cached_network_image** ^3.3.1 - Image caching
- **shimmer** ^3.0.0 - Loading effect
- **lottie** ^3.0.0 - Animations
- **flutter_svg** ^2.0.9 - SVG support

### Utilities
- **share_plus** ^7.2.1 - Share functionality
- **url_launcher** ^6.2.2 - Launch URLs
- **package_info_plus** ^5.0.1 - App version info
- **intl** ^0.19.0 - Internationalization

## Setup Instructions

### Prerequisites

- Flutter SDK 3.19.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / VS Code
- Xcode (for iOS development on Mac)

### 1. Clone the Repository

```bash
git clone <repository-url>
cd kata-mutiara-harian-flutter
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Code

Generate necessary code for JSON serialization, Retrofit API, Hive adapters, and dependency injection:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Firebase Setup

#### Android Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use existing one
3. Add Android app with package name: `com.yourdomain.katamutiara`
4. Download `google-services.json`
5. Place it in `android/app/` directory

#### iOS Setup

1. In Firebase Console, add iOS app
2. Use bundle ID: `com.yourdomain.katamutiara`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory

#### Enable Firebase Services

In Firebase Console, enable:
- **Cloud Messaging** (for push notifications)
- **Analytics** (optional, for tracking)

### 5. Backend API Setup

Update the API base URL in `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'YOUR_BACKEND_API_URL';
```

### 6. Configure Package Name

If you want to use a different package name:

1. Update in `android/app/build.gradle`:
   ```gradle
   namespace "com.yourdomain.katamutiara"
   applicationId "com.yourdomain.katamutiara"
   ```

2. Update in `ios/Runner.xcodeproj/project.pbxproj` (Bundle Identifier)

3. Update in `lib/core/constants/app_constants.dart`

### 7. Add Assets

Place the following assets in their respective directories:

- `assets/images/logo.png` - App logo
- `assets/images/placeholder.png` - Quote placeholder image
- `assets/lottie/loading.json` - Loading animation
- `assets/lottie/splash.json` - Splash screen animation
- `assets/icons/notification_icon.png` - Android notification icon

You can find free Lottie animations at [LottieFiles](https://lottiefiles.com/).

## Running the App

### Development Mode

```bash
# Run on connected device
flutter run

# Run on specific device
flutter devices
flutter run -d <device-id>

# Run with hot reload
flutter run --hot
```

### Build for Production

#### Android

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release

# Output location:
# APK: build/app/outputs/flutter-apk/app-release.apk
# AAB: build/app/outputs/bundle/release/app-release.aab
```

#### iOS

```bash
# Build iOS app
flutter build ios --release

# Then open in Xcode for archiving:
open ios/Runner.xcworkspace
```

## Backend API Requirements

The app expects the following API endpoints:

### 1. Get Daily Quote
```
GET /api/public/quotes/daily
Response: QuoteModel
```

### 2. Get Quote History
```
GET /api/public/quotes/history?page=1&limit=20&category=motivasi
Response: List<QuoteModel>
```

### 3. Register FCM Token
```
POST /api/public/fcm/register
Body: {
  "fcm_token": "string",
  "device_id": "string",
  "platform": "android" | "ios"
}
```

### 4. Increment View Count
```
POST /api/public/analytics/view
Body: {
  "quote_id": "string"
}
```

### 5. Increment Share Count
```
POST /api/public/analytics/share
Body: {
  "quote_id": "string"
}
```

### QuoteModel Structure

```json
{
  "id": "string",
  "content": "string",
  "author": "string (optional)",
  "category": "string (optional)",
  "imageUrl": "string (optional)",
  "publishedAt": "ISO 8601 date string",
  "viewCount": 0,
  "shareCount": 0
}
```

## Configuration

### Notification Settings

Default notification time is set to 9:00 AM. Users can change this in Settings.

To schedule daily notifications programmatically, the app uses `flutter_local_notifications` with timezone support.

### Theme Customization

Customize app colors in `lib/core/theme/app_colors.dart`:

```dart
static const Color primary = Color(0xFF673AB7); // Deep Purple
static const Color accent = Color(0xFFFFC107); // Amber
```

### Categories

Add or modify quote categories in `lib/core/constants/app_constants.dart`:

```dart
static const List<String> categories = [
  'All',
  'Motivasi',
  'Bijak',
  'Cinta',
  // Add more categories
];
```

## Troubleshooting

### Common Issues

#### 1. Build Runner Errors

```bash
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

#### 2. Firebase Not Working

- Ensure `google-services.json` (Android) is in `android/app/`
- Ensure `GoogleService-Info.plist` (iOS) is in `ios/Runner/`
- Check package name matches Firebase configuration

#### 3. Notifications Not Showing

- Check notification permissions are granted
- Verify FCM token is being registered
- Check Firebase Cloud Messaging is enabled
- For Android 13+, POST_NOTIFICATIONS permission is required

#### 4. API Connection Issues

- Verify API base URL in `api_constants.dart`
- Check network connectivity
- Review Dio error logs in debug console

### Debug Mode

Enable verbose logging:

```dart
// In main.dart
debugPrint('Your debug message');
```

## Testing

### Run Unit Tests

```bash
flutter test
```

### Run Widget Tests

```bash
flutter test test/widget_test.dart
```

### Run Integration Tests

```bash
flutter test integration_test/
```

## Performance Optimization

The app implements several optimizations:

- **Image Caching**: Using `cached_network_image`
- **Lazy Loading**: Pagination for quote history
- **Efficient State Management**: BLoC with Equatable
- **Code Splitting**: Organized modular architecture
- **Minification**: ProGuard rules for Android release builds

## Security

- API keys and sensitive data should be stored in environment variables
- ProGuard rules applied for release builds
- Network security configuration for Android
- App Transport Security for iOS

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues, questions, or contributions:
- Create an issue on GitHub
- Email: support@yourdomain.com

## Credits

- Developed by Your Company
- Icons: Material Design Icons
- Fonts: Google Fonts (Poppins)
- Animations: LottieFiles

## Changelog

### Version 1.0.0 (Initial Release)
- Daily inspirational quotes
- Quote history with pagination
- Favorites functionality
- Category filtering
- Search functionality
- Share quotes
- Push notifications
- Dark mode support
- Offline support
- Clean Architecture implementation

---

Made with ❤️ using Flutter
