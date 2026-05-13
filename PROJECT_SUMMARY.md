# Travel Tawau - Complete Mobile Booking System

## Project Summary

**Project Name:** Travel Tawau Tourism Booking System  
**Type:** Cross-Platform Mobile Application (iOS & Android)  
**Frontend:** Flutter (Dart) with Provider State Management  
**Backend:** PHP 8+ with MySQL (XAMPP)  
**Status:** Fully Implemented

---

## What's Included

### 1. Complete Database Design

- **Location:** `database/`
- **Schema:** `travel_tawau_schema.sql` — 14 tables
- **Sample Data:** `sample_data.sql` — ready to import
- **Tables:** users, categories, destinations, destination_images, reviews, review_images, bookings, favorites, messages, view_analytics, engagement_stats, password_reset_tokens, notifications

### 2. Backend API (PHP)

- **Location:** `backend/`
- **Architecture:** RESTful API with router (`backend/api/index.php`)
- **Authentication:** Custom JWT implementation
- **Utilities:** Database.php, JWT.php, Response.php, Validator.php
- **Endpoints** (11 files in `backend/api/endpoints/`):

| Endpoint      | File                | Methods                                                                        |
| ------------- | ------------------- | ------------------------------------------------------------------------------ |
| Auth          | `auth.php`          | POST login, POST register, POST forgot-password, POST reset-password           |
| Destinations  | `destinations.php`  | GET list (paginated/filtered), GET by ID, POST create, PUT update, DELETE      |
| Categories    | `categories.php`    | GET all                                                                        |
| Reviews       | `reviews.php`       | GET by destination, POST create, GET pending (admin), PUT approve/spam, DELETE |
| Bookings      | `bookings.php`      | POST create, GET list, GET by ID, PUT cancel/confirm/complete                  |
| Favorites     | `favorites.php`     | GET list, POST add, DELETE remove, GET check                                   |
| Notifications | `notifications.php` | GET list, PUT read/read-all, DELETE                                            |
| Users         | `users.php`         | GET list (admin), GET profile, PUT profile, PUT admin-update                   |
| Messages      | `messages.php`      | GET conversations, GET thread, POST send, PUT mark-read                        |
| Search        | `search.php`        | GET search with filters & pagination                                           |
| Admin         | `admin.php`         | GET stats, GET analytics                                                       |

### 3. Flutter Mobile App (29 Screens)

- **Location:** `lib/`
- **Entry Point:** `lib/main.dart` — MultiProvider setup, 30+ named routes
- **State Management:** Provider (ChangeNotifier pattern)
- **HTTP Client:** Dio with JWT bearer interceptor
- **Design System:** Material Design 3 with custom AppTheme

#### Screen Breakdown

| Category           | Count  | Screens                                                                                                                   |
| ------------------ | ------ | ------------------------------------------------------------------------------------------------------------------------- |
| Auth               | 4      | Splash, Login, Register, Forgot Password, Reset Password                                                                  |
| Home & Destination | 2      | Home/Explore, Destination Details                                                                                         |
| Profile            | 4      | Profile, Edit Profile, Settings, Notifications                                                                            |
| Booking            | 4      | Booking Form, Booking Confirmation, My Bookings, Booking Details                                                          |
| Discovery          | 4      | Search Results, Category View, Favorites, All Reviews                                                                     |
| Admin              | 8      | Dashboard, Manage Listings, Review Moderation, Add Listing, Edit Listing, Analytics, User Management, Bookings Management |
| Utility            | 2      | Map (Google Maps), Image Viewer                                                                                           |
| **Total**          | **29** |                                                                                                                           |

### 4. Models

- **Location:** `lib/models/`
- User, Destination, Category, Review, Booking — all with `fromJson`/`toJson`

### 5. Services (API Integration)

- **Location:** `lib/services/`
- AuthService, DestinationService, ReviewService, BookingService, FavoriteService, CategoryService
- ApiClient (Dio singleton with JWT), StorageService (SharedPreferences + FlutterSecureStorage)

### 6. Providers (State Management)

- **Location:** `lib/providers/`
- AuthProvider, DestinationProvider, ReviewProvider, BookingProvider, CategoryProvider

### 7. Reusable Widgets

- **Location:** `lib/widgets/`
- CustomButton, DestinationCard, DifficultyBadge, ReviewCard

### 8. Configuration

- **Location:** `lib/config/`
- `app_config.dart` — API base URL, all endpoint paths
- `theme.dart` — AppTheme with colors, typography, spacing, radius

---

## Technology Stack

### Mobile Frontend

- **Framework:** Flutter 3.x (Dart)
- **State:** Provider (ChangeNotifier)
- **HTTP:** Dio
- **Storage:** SharedPreferences + FlutterSecureStorage
- **Maps:** google_maps_flutter
- **Charts:** fl_chart
- **Images:** cached_network_image, image_picker
- **UI:** google_fonts, carousel_slider, flutter_rating_bar, shimmer, badges
- **Utilities:** qr_flutter, intl, url_launcher, share_plus

### Backend

- **Language:** PHP 8+
- **Server:** Apache (XAMPP)
- **Database:** MySQL 8+
- **Auth:** JWT tokens
- **API:** RESTful with JSON responses

---

## Quick Setup

### Backend (10 minutes)

1. Start XAMPP (Apache + MySQL)
2. Import `database/travel_tawau_schema.sql` into MySQL
3. Import `database/sample_data.sql` for test data
4. Update `backend/config/config.php` with database credentials
5. Test: `http://localhost/TravelTawau/backend/api/index.php`

### Mobile App (5 minutes)

```bash
flutter pub get
flutter run
```

---

## Feature Summary

### Tourist Features

- Browse destinations with category filters & search
- View detailed destination info with image gallery
- Book destinations with date/people selection
- Write reviews with star ratings
- Save favorites (swipe to remove)
- View booking history with QR codes
- Manage profile & settings
- Receive notifications
- Map view for destinations

### Admin Features

- Dashboard with statistics & charts
- Manage listings (add/edit/delete destinations)
- Moderate reviews (approve/delete/spam detection)
- View analytics (views, bookings, top destinations)
- Manage users (toggle active, change roles)
- Manage all bookings (confirm/cancel/complete)

---

## Project Completion Status

| Component                  | Status      | Location         |
| -------------------------- | ----------- | ---------------- |
| Database Schema            | ✅ Complete | `database/`      |
| Sample Data                | ✅ Complete | `database/`      |
| Backend API (11 endpoints) | ✅ Complete | `backend/`       |
| Flutter App (29 screens)   | ✅ Complete | `lib/`           |
| Models (5)                 | ✅ Complete | `lib/models/`    |
| Services (8)               | ✅ Complete | `lib/services/`  |
| Providers (5)              | ✅ Complete | `lib/providers/` |
| Widgets (4)                | ✅ Complete | `lib/widgets/`   |
| Config & Theme             | ✅ Complete | `lib/config/`    |
| Route Definitions          | ✅ Complete | `lib/main.dart`  |
| Documentation              | ✅ Complete | Root directory   |

**Overall: 100% Complete**
