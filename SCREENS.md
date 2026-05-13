# TravelTawau Mobile App - Screens Overview

## Project Status: ✅ 100% COMPLETE (28 Screens)

All screens have been fully implemented as a Flutter (Dart) application with Provider state management, Dio HTTP client, and a PHP/MySQL backend.

---

## Authentication Screens (4 screens)

### 1. Splash Screen

**File**: `lib/screens/splash_screen.dart`

- Animated logo & app name
- Auto-navigation to login after delay

### 2. Login Screen

**File**: `lib/screens/auth/login_screen.dart`

- Email and password input with validation
- Role selection (Tourist/Admin)
- Gradient design, forgot password & register links

### 3. Register Screen

**File**: `lib/screens/auth/register_screen.dart`

- Full name, email, phone, password, confirm password
- Form validation, loading states
- Auto-login after successful registration

### 4. Forgot Password Screen

**File**: `lib/screens/auth/forgot_password_screen.dart`

- Email-based password reset request
- Success confirmation UI

### 5. Reset Password Screen

**File**: `lib/screens/auth/reset_password_screen.dart`

- Token-based password reset
- New password + confirm password with validation

---

## Home & Destination Screens (3 screens)

### 6. Home / Explore Screen

**File**: `lib/screens/home/home_screen.dart`

- Search bar, horizontal category filters
- Destination cards with hero image, rating, difficulty badge, favorite button
- Pull to refresh, infinite scroll

### 7. Destination Details Screen

**File**: `lib/screens/destination/destination_details_screen.dart`

- Image carousel/gallery, verified badge, status indicator
- Difficulty level, distance & duration cards
- Full description, WhatsApp contact, Book Now, share & favorite
- Reviews section with rating distribution and write-review dialog

---

## Profile Screens (4 screens)

### 8. Profile Screen

**File**: `lib/screens/profile/profile_screen.dart`

- User avatar, stats (bookings, reviews, favorites)
- Menu items for bookings, favorites, settings

### 9. Edit Profile Screen

**File**: `lib/screens/profile/edit_profile_screen.dart`

- Edit name, phone, email, profile picture (image picker)
- Form validation, save with API call

### 10. Settings Screen

**File**: `lib/screens/profile/settings_screen.dart`

- Notifications toggle, theme options
- About, privacy, terms sections, logout

### 11. Notifications Screen

**File**: `lib/screens/profile/notifications_screen.dart`

- Notification list with mark-read, delete, filter by type
- Unread count badge, empty state

---

## Booking Screens (4 screens)

### 12. Booking Form Screen

**File**: `lib/screens/booking/booking_form_screen.dart`

- Date picker, people counter, price calculator
- Special requests field, form validation

### 13. Booking Confirmation Screen

**File**: `lib/screens/booking/booking_confirmation_screen.dart`

- Success animation, QR code display
- Booking reference, detail rows (destination, date, people, total)

### 14. My Bookings Screen

**File**: `lib/screens/booking/my_bookings_screen.dart`

- TabController with 4 tabs (All / Pending / Confirmed / Completed)
- Booking cards with status badges, pull to refresh

### 15. Booking Details Screen

**File**: `lib/screens/booking/booking_details_screen.dart`

- Status header with color coding, QR code
- Booking info rows, cancel action with confirmation

---

## Discovery Screens (4 screens)

### 16. Search Results Screen

**File**: `lib/screens/discovery/search_results_screen.dart`

- Search bar with real-time results
- Filter bottom sheet (difficulty, category)
- Infinite scroll pagination, result count

### 17. Category View Screen

**File**: `lib/screens/discovery/category_view_screen.dart`

- Category-filtered destination list
- Sort options, grid/list toggle

### 18. Favorites Screen

**File**: `lib/screens/discovery/favorites_screen.dart`

- RefreshIndicator, swipe-to-remove (Dismissible)
- Favorite destination cards, empty state

### 19. All Reviews Screen

**File**: `lib/screens/discovery/all_reviews_screen.dart`

- Rating summary with star bar chart
- Sort options (newest, highest, lowest)
- Individual review cards with user info

---

## Admin Screens (8 screens)

### 20. Admin Dashboard Screen

**File**: `lib/screens/admin/admin_dashboard_screen.dart`

- Statistics cards (views, messages, pending reviews)
- Weekly engagement chart, quick action cards

### 21. Manage Listings Screen

**File**: `lib/screens/admin/manage_listings_screen.dart`

- Destination list with thumbnails
- Edit/delete actions, add new button, pull to refresh

### 22. Review Moderation Screen

**File**: `lib/screens/admin/review_moderation_screen.dart`

- Pending review cards with SPAM badge detection
- Approve/delete actions, pull to refresh

### 23. Add Listing Screen

**File**: `lib/screens/admin/add_listing_screen.dart`

- Multi-image picker, category/difficulty dropdowns
- Full form: name, description, duration, distance, WhatsApp, location
- Form validation, submit to API

### 24. Edit Listing Screen

**File**: `lib/screens/admin/edit_listing_screen.dart`

- Pre-populated form from existing Destination data
- Existing images display, new image upload
- Update/delete via API

### 25. Analytics Screen

**File**: `lib/screens/admin/analytics_screen.dart`

- LineChart (views over time), PieChart (booking status)
- BarChart (top destinations), stat cards
- Uses fl_chart package

### 26. User Management Screen

**File**: `lib/screens/admin/user_management_screen.dart`

- User list with role/status badges
- Filter by role (all/tourist/admin)
- Toggle active/inactive, change role

### 27. Bookings Management Screen

**File**: `lib/screens/admin/bookings_management_screen.dart`

- TabController with 4 tabs (All / Pending / Confirmed / Completed)
- Confirm/cancel/complete actions per booking

---

## Utility Screens (2 screens)

### 28. Map Screen

**File**: `lib/screens/utility/map_screen.dart`

- Google Maps with marker for destination
- Map type switcher (normal/satellite/terrain)
- Zoom controls, directions via url_launcher

### 29. Image Viewer Screen

**File**: `lib/screens/utility/image_viewer_screen.dart`

- PageView with InteractiveViewer (pinch-to-zoom)
- CachedNetworkImage loading, page indicator dots

---

## UI Components

### Widgets

- **CustomButton** — `lib/widgets/custom_button.dart`
- **DestinationCard** — `lib/widgets/destination_card.dart`
- **DifficultyBadge** — `lib/widgets/difficulty_badge.dart`
- **ReviewCard** — `lib/widgets/review_card.dart`

### Theme

- **AppTheme** — `lib/config/theme.dart`
  - Colors: primary (#00B4D8), secondary (#9D4EDD), accent (#FF006E)
  - Typography, spacing (4–48px), border radius, elevation
  - Material Design 3

---

## Services & Providers

### Services (API Integration)

- **AuthService** — Login, Register, Logout, Password Reset
- **DestinationService** — CRUD destinations
- **ReviewService** — CRUD reviews, moderation
- **BookingService** — CRUD bookings
- **FavoriteService** — Add/Remove/Check favorites
- **CategoryService** — Get categories
- **ApiClient** — Dio HTTP client with JWT interceptor
- **StorageService** — SharedPreferences + FlutterSecureStorage

### Providers (State Management)

- **AuthProvider** — Authentication state & user data
- **DestinationProvider** — Destinations list & details
- **ReviewProvider** — Reviews state
- **BookingProvider** — Bookings state
- **CategoryProvider** — Categories state

---

## Screen Completion Status

| #   | Screen               | Status      | File                                                      |
| --- | -------------------- | ----------- | --------------------------------------------------------- |
| 1   | Splash               | ✅ Complete | `lib/screens/splash_screen.dart`                          |
| 2   | Login                | ✅ Complete | `lib/screens/auth/login_screen.dart`                      |
| 3   | Register             | ✅ Complete | `lib/screens/auth/register_screen.dart`                   |
| 4   | Forgot Password      | ✅ Complete | `lib/screens/auth/forgot_password_screen.dart`            |
| 5   | Reset Password       | ✅ Complete | `lib/screens/auth/reset_password_screen.dart`             |
| 6   | Home / Explore       | ✅ Complete | `lib/screens/home/home_screen.dart`                       |
| 7   | Destination Details  | ✅ Complete | `lib/screens/destination/destination_details_screen.dart` |
| 8   | Profile              | ✅ Complete | `lib/screens/profile/profile_screen.dart`                 |
| 9   | Edit Profile         | ✅ Complete | `lib/screens/profile/edit_profile_screen.dart`            |
| 10  | Settings             | ✅ Complete | `lib/screens/profile/settings_screen.dart`                |
| 11  | Notifications        | ✅ Complete | `lib/screens/profile/notifications_screen.dart`           |
| 12  | Booking Form         | ✅ Complete | `lib/screens/booking/booking_form_screen.dart`            |
| 13  | Booking Confirmation | ✅ Complete | `lib/screens/booking/booking_confirmation_screen.dart`    |
| 14  | My Bookings          | ✅ Complete | `lib/screens/booking/my_bookings_screen.dart`             |
| 15  | Booking Details      | ✅ Complete | `lib/screens/booking/booking_details_screen.dart`         |
| 16  | Search Results       | ✅ Complete | `lib/screens/discovery/search_results_screen.dart`        |
| 17  | Category View        | ✅ Complete | `lib/screens/discovery/category_view_screen.dart`         |
| 18  | Favorites            | ✅ Complete | `lib/screens/discovery/favorites_screen.dart`             |
| 19  | All Reviews          | ✅ Complete | `lib/screens/discovery/all_reviews_screen.dart`           |
| 20  | Admin Dashboard      | ✅ Complete | `lib/screens/admin/admin_dashboard_screen.dart`           |
| 21  | Manage Listings      | ✅ Complete | `lib/screens/admin/manage_listings_screen.dart`           |
| 22  | Review Moderation    | ✅ Complete | `lib/screens/admin/review_moderation_screen.dart`         |
| 23  | Add Listing          | ✅ Complete | `lib/screens/admin/add_listing_screen.dart`               |
| 24  | Edit Listing         | ✅ Complete | `lib/screens/admin/edit_listing_screen.dart`              |
| 25  | Analytics            | ✅ Complete | `lib/screens/admin/analytics_screen.dart`                 |
| 26  | User Management      | ✅ Complete | `lib/screens/admin/user_management_screen.dart`           |
| 27  | Bookings Management  | ✅ Complete | `lib/screens/admin/bookings_management_screen.dart`       |
| 28  | Map                  | ✅ Complete | `lib/screens/utility/map_screen.dart`                     |
| 29  | Image Viewer         | ✅ Complete | `lib/screens/utility/image_viewer_screen.dart`            |

---

## Route Map (main.dart)

All routes are defined in `lib/main.dart` with `onGenerateRoute`:

| Route                        | Screen                    |
| ---------------------------- | ------------------------- |
| `/`                          | SplashScreen              |
| `/login`                     | LoginScreen               |
| `/register`                  | RegisterScreen            |
| `/forgot-password`           | ForgotPasswordScreen      |
| `/reset-password`            | ResetPasswordScreen       |
| `/home`                      | HomeScreen                |
| `/destination-details`       | DestinationDetailsScreen  |
| `/profile`                   | ProfileScreen             |
| `/edit-profile`              | EditProfileScreen         |
| `/settings`                  | SettingsScreen            |
| `/notifications`             | NotificationsScreen       |
| `/booking-form`              | BookingFormScreen         |
| `/booking-confirmation`      | BookingConfirmationScreen |
| `/my-bookings`               | MyBookingsScreen          |
| `/booking-details`           | BookingDetailsScreen      |
| `/search`                    | SearchResultsScreen       |
| `/category-view`             | CategoryViewScreen        |
| `/favorites`                 | FavoritesScreen           |
| `/all-reviews`               | AllReviewsScreen          |
| `/admin/dashboard`           | AdminDashboardScreen      |
| `/admin/manage-listings`     | ManageListingsScreen      |
| `/admin/review-moderation`   | ReviewModerationScreen    |
| `/admin/add-listing`         | AddListingScreen          |
| `/admin/edit-listing`        | EditListingScreen         |
| `/admin/analytics`           | AnalyticsScreen           |
| `/admin/user-management`     | UserManagementScreen      |
| `/admin/bookings-management` | BookingsManagementScreen  |
| `/map`                       | MapScreen                 |
| `/image-viewer`              | ImageViewerScreen         |

---

**Total Screens**: 29 fully implemented
**Completion**: 100%
**All Features**: Authentication, Browse, Destination Details, Bookings, Reviews, Favorites, Search, Profile, Admin Dashboard, Analytics, User Management, Maps, Image Viewer
