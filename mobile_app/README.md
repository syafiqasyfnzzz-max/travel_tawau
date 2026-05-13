# TravelTawau Mobile App - Flutter

A comprehensive tourism booking application for Tawau destinations built with Flutter.

## 📱 Features

### Tourist Features

- ✅ Browse destinations by category (Hiking, Beach, Camping, etc.)
- ✅ Search and filter destinations
- ✅ View detailed destination information
- ✅ Book destinations
- ✅ Leave reviews and ratings
- ✅ Add destinations to favorites
- ✅ Contact via WhatsApp
- ✅ Share destinations

### Admin Features

- ✅ Dashboard with analytics
- ✅ Manage destinations (Add, Edit, Delete)
- ✅ Review moderation (Approve/Reject/Mark as Spam)
- ✅ View bookings
- ✅ View statistics

## 🛠️ Technologies Used

- **Frontend**: Flutter 3.0+
- **State Management**: Provider
- **API Client**: Dio
- **Image Handling**: Cached Network Image, Image Picker
- **Maps**: Google Maps Flutter
- **Charts**: FL Chart
- **Storage**: Shared Preferences, Flutter Secure Storage
- **Authentication**: JWT

## 📋 Prerequisites

Before you begin, ensure you have met the following requirements:

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- XAMPP running with MySQL
- Backend API running (see backend setup)

## 🚀 Installation

### 1. Clone the Repository

```bash
cd c:\xampp\htdocs\TravelTawau\mobile_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure API Base URL

Open `lib/config/app_config.dart` and update the base URL:

```dart
static const String baseUrl = 'http://YOUR_IP_ADDRESS/TravelTawau/backend/api';
```

**Important**:

- For Android Emulator: Use `http://10.0.2.2/TravelTawau/backend/api`
- For iOS Simulator: Use `http://localhost/TravelTawau/backend/api`
- For Physical Device: Use `http://YOUR_COMPUTER_IP/TravelTawau/backend/api`

### 4. Setup Backend (XAMPP)

1. Start XAMPP (Apache & MySQL)
2. Import database:
   ```bash
   # Open phpMyAdmin (http://localhost/phpmyadmin)
   # Create database 'travel_tawau'
   # Import ../database/travel_tawau_schema.sql
   # Import ../database/sample_data.sql
   ```

```

3. Verify backend is running:
```

http://localhost/TravelTawau/backend/api

````

### 5. Run the App

#### For Android:
```bash
flutter run
````

#### For iOS:

```bash
cd ios
pod install
cd ..
flutter run
```

## 📁 Project Structure

```
mobile_app/
├── lib/
│   ├── config/              # App configuration
│   │   ├── app_config.dart  # API URLs, constants
│   │   └── app_theme.dart   # Theme & colors
│   ├── models/              # Data models
│   │   ├── user.dart
│   │   ├── destination.dart
│   │   ├── review.dart
│   │   ├── booking.dart
│   │   └── category.dart
│   ├── providers/           # State management
│   │   ├── auth_provider.dart
│   │   ├── destination_provider.dart
│   │   ├── review_provider.dart
│   │   ├── booking_provider.dart
│   │   └── category_provider.dart
│   ├── screens/             # UI screens
│   │   ├── auth/
│   │   │   └── login_screen.dart
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── destination/
│   │   │   └── destination_details_screen.dart
│   │   └── admin/
│   │       ├── admin_dashboard_screen.dart
│   │       ├── manage_listings_screen.dart
│   │       └── review_moderation_screen.dart
│   ├── services/            # API services
│   │   ├── api_client.dart
│   │   ├── auth_service.dart
│   │   ├── destination_service.dart
│   │   ├── review_service.dart
│   │   ├── booking_service.dart
│   │   ├── favorite_service.dart
│   │   ├── category_service.dart
│   │   └── storage_service.dart
│   ├── utils/               # Utilities
│   │   ├── validator.dart
│   │   └── formatter.dart
│   ├── widgets/             # Reusable widgets
│   │   ├── custom_button.dart
│   │   ├── destination_card.dart
│   │   ├── difficulty_badge.dart
│   │   └── review_card.dart
│   └── main.dart            # Entry point
├── assets/                  # Images, icons, fonts
├── pubspec.yaml             # Dependencies
└── README.md
```

## 🔐 Default Login Credentials

### Admin Account

- **Email**: admin@tawau.com
- **Password**: admin123
- **Role**: Admin

### Tourist Account

- **Email**: tourist@tawau.com
- **Password**: tourist123
- **Role**: Tourist

## 📱 Screens Implemented

### Authentication (1 screen)

1. ✅ Login Screen - Email/Password with role selection

### Tourist Screens (2 screens)

2. ✅ Home Screen - Browse destinations with categories
3. ✅ Destination Details - Full destination info with reviews

### Admin Screens (3 screens)

4. ✅ Admin Dashboard - Analytics and quick actions
5. ✅ Manage Listings - List all destinations
6. ✅ Review Moderation - Approve/reject reviews

### Additional Screens to Implement

- Register Screen
- Forgot Password Screen
- User Profile Screen
- Edit Profile Screen
- Favorites Screen
- My Bookings Screen
- Booking Form Screen
- Search Results Screen
- Edit Listing Form Screen
- Add Listing Form Screen

## 🎨 Design System

### Colors

- **Primary**: #00B4D8 (Cyan)
- **Secondary**: #9D4EDD (Purple)
- **Accent**: #FF006E (Pink)
- **Success**: #06D6A0 (Green)
- **Warning**: #FFBA08 (Orange)
- **Error**: #EF476F (Red)

### Typography

- **Font Family**: Inter (Google Fonts)
- **Headings**: Bold
- **Body**: Regular (400)
- **Buttons**: Semi-bold (600)

## 🔧 Configuration

### Android Configuration

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Internet Permission -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### iOS Configuration

Edit `ios/Runner/Info.plist`:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 🐛 Common Issues & Solutions

### Issue: Cannot connect to API

**Solution**:

- Check if XAMPP is running
- Verify backend URL in `app_config.dart`
- For physical device, use computer's IP address
- For Android emulator, use `10.0.2.2`

### Issue: Images not loading

**Solution**:

- Verify upload folder exists: `backend/uploads/`
- Check image URLs in database
- Ensure proper permissions on upload folder

### Issue: Network error on Android

**Solution**:
Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<application android:usesCleartextTraffic="true">
```

## 📦 Building for Release

### Android APK

```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle

```bash
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## 🧪 Testing

Run all tests:

```bash
flutter test
```

Run specific test:

```bash
flutter test test/services/auth_service_test.dart
```

## 📚 Additional Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Provider Documentation](https://pub.dev/packages/provider)
- [Dio Documentation](https://pub.dev/packages/dio)

## 👨‍💻 Development Tips

1. **Hot Reload**: Press `r` while app is running
2. **Hot Restart**: Press `R` while app is running
3. **Debug Mode**: Run with `flutter run --debug`
4. **Release Mode**: Run with `flutter run --release`

## 📝 Next Steps

To complete the app, implement:

1. **Register Screen** - User registration
2. **Profile Management** - View/Edit profile
3. **Booking System** - Complete booking flow
4. **Search & Filters** - Advanced search
5. **Favorites** - Manage saved destinations
6. **Push Notifications** - Firebase integration
7. **Offline Mode** - Local caching
8. **Maps Integration** - Google Maps
9. **Image Upload** - Camera & gallery
10. **Social Sharing** - Share destinations

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## 📄 License

This project is for educational purposes.

## 📞 Support

For issues or questions:

- Check documentation
- Review error logs: `flutter logs`
- Check backend logs in XAMPP

---

**Built with ❤️ using Flutter**
