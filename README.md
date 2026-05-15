# TravelTawau Mobile App - Flutter + Firebase

TravelTawau is a mobile tourism application developed using Flutter and Firebase. The application focuses on tourism destinations around Tawau, especially Batu Payung and Tinagat areas. It allows tourists to browse destinations, make bookings, add favourites, write reviews, and contact destination owners through WhatsApp. The system also provides an admin module for managing destinations, bookings, reviews, users, and analytics.

## 📱 Features

### Tourist Features

- Browse destinations by category such as Hiking Trails, Beach, Camping Site, and Homestay
- Search and filter destinations
- View detailed destination information
- View Google Maps location through Maps link
- Add destinations to favourites
- Make bookings
- Track booking status
- Cancel bookings
- Write reviews and ratings
- View submitted reviews in profile
- Contact destination owner through WhatsApp
- Share destinations

### Admin Features

- Admin dashboard
- Manage destinations using CRUD functions
- Add, edit, and delete destination listings
- Add Google Maps link for each destination
- Review moderation: approve or delete user reviews
- Booking management
- User management
- Deactivate users
- View all users, tourists, and admins
- View analytics by Today, This Week, This Month, and This Year

## 🛠️ Technologies Used

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Provider State Management
- Shared Preferences
- Flutter Secure Storage
- Image Picker
- Cached Network Image
- URL Launcher
- Share Plus
- FL Chart
- Lottie Animation
- Google Fonts

## 📋 Prerequisites

Before running this project, make sure you have:

- Flutter SDK installed
- Dart SDK installed
- Android Studio or VS Code
- Firebase project created
- Firebase configuration completed
- Android emulator or Android physical device

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone https://github.com/syafiqasyfnzzz-max/travel_tawau.git
cd travel_tawau

### 2. Install Dependencies

```bash
flutter pub get

###3. Firebase Setup
This project uses Firebase instead of XAMPP or MySQL.

Make sure Firebase is already configured for the app:

Firebase Authentication
Cloud Firestore
Firebase Storage
google-services.json inside android/app/
firebase_options.dart inside lib/

If Firebase is not configured yet, run:
flutterfire configure

### 4. Run the App
flutter run

To build APK:

flutter build apk --release

APK location:

build/app/outputs/flutter-apk/app-release.apk


### 🔥 Firebase Collections

The app uses several Firebase collections, such as:

-users
-destinations
-categories
-bookings
-reviews
-favorites
-Destination Document Example

### Each destination should contain fields such as:

-destination_name
-category_id
-category_name
-difficulty_level
-description
-duration
-distance
-whatsapp_contact
-address
-location_lat
-location_lng
-maps_url
-images
-status
-is_verified
-average_rating
-total_reviews
-total_views
-price
-price_unit
-created_at

For Google Maps, use:

maps_url

Type:

string

Example:

https://maps.app.goo.gl/xxxxxxxx
🔐 Login Credentials
Admin Account
Email: admin@gmail.com
Password: admin123
Role: Admin

Tourist users can create an account using the Register/Sign Up function in the app.

### 📁 Project Structure
travel_tawau/
├── lib/
│   ├── config/
│   │   ├── app_config.dart
│   │   └── app_theme.dart
│   ├── models/
│   │   ├── user.dart
│   │   ├── destination.dart
│   │   ├── review.dart
│   │   ├── booking.dart
│   │   └── category.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── destination_provider.dart
│   │   ├── review_provider.dart
│   │   ├── booking_provider.dart
│   │   ├── admin_provider.dart
│   │   └── category_provider.dart
│   ├── screens/
│   │   ├── auth/
│   │   │   └── login_screen.dart
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── destination/
│   │   ├── booking/
│   │   ├── profile/
│   │   ├── discovery/
│   │   └── admin/
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── destination_service.dart
│   │   ├── review_service.dart
│   │   ├── booking_service.dart
│   │   ├── favorite_service.dart
│   │   ├── category_service.dart
│   │   └── storage_service.dart
│   ├── utils/
│   ├── widgets/
│   ├── firebase_options.dart
│   └── main.dart
├── assets/
│   ├── images/
│   ├── logo/
│   └── animations/
├── android/
├── pubspec.yaml
└── README.md

###🎨 Design System
-Main Colours
-Primary: Cyan / Blue
-Secondary: Purple
-Accent: Pink
-Success: Green
-Warning: Orange
-Error: Red
-Typography
-Google Fonts
-Clean and modern mobile interface
-Tourism-inspired visual style

### 📱 Main Screens
-Tourist Screens
-Splash Screen
-Onboarding Screen
-Login Screen
-Register Screen
-Home Screen
-Destination Details Screen
-Booking Form Screen
-My Bookings Screen
-Booking Details Screen
-Favourite Screen
-Profile Screen
-My Reviews Screen
-Admin Screens
-Admin Dashboard
-Manage Listings
-Add Listing
-Edit Listing
-Review Moderation
-Booking Management
-User Management
-Analytics


🧪 Testing

1. Run Flutter test:

flutter test

2. Run app in debug mode:

flutter run

3. Run app in release mode:

flutter run --release
📦 Build for Release
Android APK
flutter build apk --release

APK file location:

build/app/outputs/flutter-apk/app-release.apk
Android Split APK
flutter build apk --split-per-abi

APK files location:

build/app/outputs/flutter-apk/
🐛 Common Issues and Solutions
Issue: Firebase not working

Solution:

Make sure Firebase project is created
Make sure google-services.json exists in android/app/
Make sure firebase_options.dart exists in lib/
Run flutter pub get
Restart the app fully
Issue: Images not loading

Solution:

Check Firebase Storage rules
Check image URL in Firestore
Make sure images field is stored correctly
Make sure internet permission exists in AndroidManifest.xml
Issue: Google Maps link not opening

Solution:

Make sure maps_url exists in Firestore
Make sure the value is a valid Google Maps link
Make sure url_launcher is installed
Use external application mode when launching URL
Issue: Lottie animation not loading

Solution:

Make sure animation files exist in:
assets/animations/
Make sure pubspec.yaml includes:
assets:
  - assets/images/
  - assets/logo/
  - assets/animations/
Run:
flutter pub get
📌 Notes



The application now uses Firebase services for authentication, database, storage, and app data management.

📄 License

This project is developed for educational and final year project purposes.

👩‍💻 Developer

Nurul Shafiqa Syahfinaz Binti Sahabu

Built with Flutter and Firebase.

