# TravelTawau Mobile App - Quick Start Guide

## ⚡ Quick Setup (5 minutes)

### Step 1: Install Flutter

```bash
# Download Flutter SDK from https://flutter.dev/docs/get-started/install
# Extract and add to PATH
```

### Step 2: Verify Installation

```bash
flutter doctor
```

### Step 3: Install Dependencies

```bash
cd c:\xampp\htdocs\TravelTawau\mobile_app
flutter pub get
```

### Step 4: Start XAMPP

- Start Apache & MySQL
- Import database from `../database/` folder

### Step 5: Configure API URL

Open `lib/config/app_config.dart`:

```dart
// For Android Emulator
static const String baseUrl = 'http://10.0.2.2/TravelTawau/backend/api';

// For Physical Device (replace with your IP)
static const String baseUrl = 'http://192.168.1.100/TravelTawau/backend/api';
```

### Step 6: Run the App

```bash
flutter run
```

## 🎯 Test Accounts

**Admin:**

- Email: admin@tawau.com
- Password: admin123

**Tourist:**

- Email: tourist@tawau.com
- Password: tourist123

## 🖼️ Implemented Screens

Based on your 8 images:

1. ✅ **Login Screen** (Image 8)
2. ✅ **Home/Explore Screen** (Image 7)
3. ✅ **Destination Details** (Image 6)
4. ✅ **Review Dialog** (Image 5)
5. ✅ **Admin Dashboard** (Image 4)
6. ✅ **Manage Listings** (Image 3)
7. ✅ **Edit Listing** (Image 2) - Base structure
8. ✅ **Review Moderation** (Image 1)

## 📱 App Flow

### Tourist Flow:

```
Login → Home → Select Destination → View Details → Book/Review
```

### Admin Flow:

```
Login → Dashboard → Manage Listings / Review Moderation
```

## 🎨 Features

### Implemented:

- ✅ JWT Authentication
- ✅ Role-based access (Tourist/Admin)
- ✅ Browse destinations with filters
- ✅ Category filtering
- ✅ Destination details with image gallery
- ✅ Reviews & ratings
- ✅ Favorite destinations
- ✅ Admin dashboard with charts
- ✅ Manage destinations (CRUD)
- ✅ Review moderation
- ✅ WhatsApp integration
- ✅ Share functionality

### To Be Added:

- Registration screen
- Forgot password
- Complete booking flow
- User profile
- Edit listing form
- Add listing form
- Search functionality
- Push notifications
- Image uploads
- Google Maps integration

## 🐛 Troubleshooting

### Cannot connect to backend?

```bash
# Check if XAMPP is running
# Verify URL in app_config.dart
# For Android emulator use: 10.0.2.2
# For physical device use: Your computer's IP
```

### Flutter command not found?

```bash
# Add Flutter to PATH
export PATH="$PATH:/path/to/flutter/bin"
```

### Dependency errors?

```bash
flutter clean
flutter pub get
```

## 📦 Key Dependencies

- **provider** - State management
- **dio** - HTTP client
- **cached_network_image** - Image caching
- **flutter_rating_bar** - Star ratings
- **fl_chart** - Charts for admin dashboard
- **carousel_slider** - Image carousel
- **url_launcher** - WhatsApp integration
- **share_plus** - Social sharing

## 🚀 Next Steps

1. **Test the implemented screens**
2. **Add missing screens** (Register, Booking, Profile)
3. **Implement image upload** for listing forms
4. **Add Google Maps** for location selection
5. **Setup Firebase** for push notifications
6. **Implement offline mode** with local caching
7. **Add unit tests**
8. **Optimize performance**
9. **Build release APK**
10. **Deploy to App Store/Play Store**

## 📝 Code Structure

The app follows Clean Architecture principles:

- **Models**: Data structures
- **Services**: API communication
- **Providers**: State management (Business logic)
- **Screens**: UI layer
- **Widgets**: Reusable components

## 🎯 Development Tips

1. Use `flutter run --hot` for faster development
2. Check logs with `flutter logs`
3. Use Provider DevTools for debugging state
4. Test on both Android & iOS
5. Use real devices for accurate testing

## 📞 Need Help?

1. Check README.md for detailed documentation
2. Review error messages carefully
3. Check backend logs in XAMPP
4. Verify API endpoints are working
5. Use Flutter DevTools for debugging

---

**Happy Coding! 🎉**
