# Travel Tawau - Mobile App Project Overview

## Project Type: Mobile Application

**Platform:** iOS & Android  
**Development Framework Options:**

1. **React Native** (Recommended - Cross-platform)
2. **Flutter** (Alternative - Cross-platform)
3. **Native Development** (iOS: Swift/SwiftUI, Android: Kotlin/Jetpack Compose)

---

## Project Architecture

### Mobile App Structure (React Native Example)

```
Travel-Tawau-Mobile/
├── android/                    # Android native code
├── ios/                        # iOS native code
├── src/
│   ├── screens/               # All mobile screens (30+ screens)
│   │   ├── auth/
│   │   │   ├── LoginScreen.js
│   │   │   ├── RegisterScreen.js
│   │   │   ├── ForgotPasswordScreen.js
│   │   │   └── ResetPasswordScreen.js
│   │   ├── home/
│   │   │   ├── HomeScreen.js
│   │   │   ├── SearchScreen.js
│   │   │   └── SearchFiltersScreen.js
│   │   ├── destination/
│   │   │   ├── DestinationDetailsScreen.js
│   │   │   ├── AllReviewsScreen.js
│   │   │   └── WriteReviewScreen.js
│   │   ├── booking/
│   │   │   ├── BookingFormScreen.js
│   │   │   ├── BookingConfirmationScreen.js
│   │   │   ├── MyBookingsScreen.js
│   │   │   └── BookingDetailsScreen.js
│   │   ├── profile/
│   │   │   ├── ProfileScreen.js
│   │   │   ├── EditProfileScreen.js
│   │   │   └── SettingsScreen.js
│   │   ├── favorites/
│   │   │   └── FavoritesScreen.js
│   │   ├── messages/
│   │   │   ├── MessagesScreen.js
│   │   │   └── MessageThreadScreen.js
│   │   ├── notifications/
│   │   │   └── NotificationsScreen.js
│   │   └── admin/
│   │       ├── AdminDashboardScreen.js
│   │       ├── ManageListingsScreen.js
│   │       ├── EditListingScreen.js
│   │       ├── ReviewModerationScreen.js
│   │       ├── AdminMessagesScreen.js
│   │       └── AnalyticsScreen.js
│   ├── navigation/
│   │   ├── AppNavigator.js      # Main navigation
│   │   ├── AuthNavigator.js     # Auth stack
│   │   ├── TouristNavigator.js  # Tourist tab navigator
│   │   └── AdminNavigator.js    # Admin tab navigator
│   ├── components/
│   │   ├── common/
│   │   │   ├── Button.js
│   │   │   ├── Input.js
│   │   │   ├── Card.js
│   │   │   ├── Badge.js
│   │   │   ├── Loading.js
│   │   │   └── Avatar.js
│   │   ├── destination/
│   │   │   ├── DestinationCard.js
│   │   │   ├── CategoryFilter.js
│   │   │   └── DifficultyBadge.js
│   │   ├── review/
│   │   │   ├── ReviewCard.js
│   │   │   ├── StarRating.js
│   │   │   └── RatingDistribution.js
│   │   └── booking/
│   │       ├── BookingCard.js
│   │       └── QRCodeDisplay.js
│   ├── services/
│   │   ├── api.js              # API client setup
│   │   ├── authService.js
│   │   ├── destinationService.js
│   │   ├── bookingService.js
│   │   ├── reviewService.js
│   │   └── storageService.js
│   ├── store/                  # State management (Redux/Context)
│   │   ├── slices/
│   │   │   ├── authSlice.js
│   │   │   ├── destinationSlice.js
│   │   │   ├── bookingSlice.js
│   │   │   └── favoriteSlice.js
│   │   └── store.js
│   ├── utils/
│   │   ├── validation.js
│   │   ├── formatters.js
│   │   ├── constants.js
│   │   └── helpers.js
│   ├── hooks/
│   │   ├── useAuth.js
│   │   ├── useAPI.js
│   │   └── useDebounce.js
│   ├── assets/
│   │   ├── images/
│   │   ├── icons/
│   │   └── fonts/
│   └── theme/
│       ├── colors.js
│       ├── typography.js
│       └── spacing.js
├── package.json
├── app.json
├── babel.config.js
└── README.md
```

---

## Technology Stack

### Mobile Frontend

- **Framework:** React Native 0.72+
- **Navigation:** React Navigation 6
- **State Management:** Redux Toolkit / Context API
- **UI Components:** React Native Paper / Native Base / Custom
- **HTTP Client:** Axios
- **Image Handling:** React Native Fast Image
- **Camera/Photos:** React Native Image Picker
- **Maps:** React Native Maps
- **Push Notifications:** React Native Firebase / OneSignal
- **Storage:** AsyncStorage / MMKV
- **Forms:** Formik + Yup
- **Icons:** React Native Vector Icons

### Backend (Already Created)

- **Server:** PHP 8.x with XAMPP
- **Database:** MySQL (via XAMPP)
- **API:** RESTful API
- **Authentication:** JWT tokens
- **File Upload:** PHP file handling

---

## Mobile App Features by User Role

### Tourist Features

1. **Authentication**
   - Login/Register
   - Password recovery
   - Biometric authentication (Face ID/Touch ID)

2. **Discovery & Browse**
   - Browse destinations
   - Search with filters
   - Category filtering
   - Sort by rating/distance/popularity

3. **Destination Details**
   - View full details
   - Image gallery (swipe)
   - View on map
   - Share destination
   - Add to favorites

4. **Booking System**
   - Book destinations
   - View booking status
   - QR code for check-in
   - Cancel/modify bookings

5. **Reviews & Ratings**
   - Write reviews
   - Upload photos
   - View all reviews
   - Rating distribution

6. **User Profile**
   - Edit profile
   - Upload profile picture
   - View booking history
   - Manage favorites

7. **Messaging**
   - Chat with admins
   - Inquire about destinations
   - Push notifications

8. **Favorites**
   - Save destinations
   - Quick access to saved places

### Admin Features

1. **Dashboard**
   - View statistics
   - Weekly engagement charts
   - Quick actions

2. **Listing Management**
   - Add new destinations
   - Edit existing listings
   - Delete destinations
   - Upload multiple photos

3. **Review Moderation**
   - Spam detection
   - Approve/reject reviews
   - Bulk actions

4. **Booking Management**
   - View all bookings
   - Confirm/cancel bookings
   - Booking calendar

5. **Analytics**
   - Views tracking
   - Booking statistics
   - User engagement metrics
   - Revenue reports

6. **User Management**
   - View all users
   - Suspend/activate accounts
   - User activity logs

7. **Messages**
   - Respond to inquiries
   - Bulk message handling

---

## Mobile-Specific Features

### Native Capabilities

1. **Camera Integration**
   - Take photos for reviews
   - Upload from gallery
   - Multiple photo selection

2. **Location Services**
   - GPS integration
   - Distance calculation
   - Directions to destination
   - Nearby destinations

3. **Push Notifications**
   - Booking confirmations
   - Review approvals
   - New messages
   - Promotional offers

4. **Offline Mode**
   - Cache favorite destinations
   - Offline booking queue
   - Sync when online

5. **Deep Linking**
   - Share destination links
   - Direct access to specific screens

6. **Biometric Authentication**
   - Face ID (iOS)
   - Touch ID (iOS)
   - Fingerprint (Android)

7. **Share Integration**
   - Share to WhatsApp
   - Share to social media
   - Share booking confirmations

8. **Calendar Integration**
   - Add bookings to calendar
   - Reminder notifications

---

## API Integration

### Base Configuration

```javascript
// src/services/api.js
import axios from "axios";
import AsyncStorage from "@react-native-async-storage/async-storage";

const API_BASE_URL = "http://localhost/travel-tawau/backend/api";

const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000,
  headers: {
    "Content-Type": "application/json",
  },
});

// Request interceptor for JWT token
api.interceptors.request.use(
  async (config) => {
    const token = await AsyncStorage.getItem("jwt_token");
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error),
);

export default api;
```

---

## Navigation Structure

### App Navigator (Root)

```
AppNavigator
├── AuthNavigator (Not logged in)
│   ├── LoginScreen
│   ├── RegisterScreen
│   ├── ForgotPasswordScreen
│   └── ResetPasswordScreen
│
├── TouristNavigator (Tourist role)
│   └── BottomTabNavigator
│       ├── HomeStack
│       │   ├── HomeScreen
│       │   ├── DestinationDetailsScreen
│       │   ├── AllReviewsScreen
│       │   ├── WriteReviewScreen
│       │   └── CategoryScreen
│       ├── SearchStack
│       │   ├── SearchScreen
│       │   └── SearchFiltersScreen
│       ├── BookingsStack
│       │   ├── MyBookingsScreen
│       │   ├── BookingDetailsScreen
│       │   ├── BookingFormScreen
│       │   └── BookingConfirmationScreen
│       ├── MessagesStack
│       │   ├── MessagesScreen
│       │   └── MessageThreadScreen
│       └── ProfileStack
│           ├── ProfileScreen
│           ├── EditProfileScreen
│           ├── FavoritesScreen
│           ├── NotificationsScreen
│           └── SettingsScreen
│
└── AdminNavigator (Admin role)
    └── BottomTabNavigator
        ├── DashboardStack
        │   └── AdminDashboardScreen
        ├── ListingsStack
        │   ├── ManageListingsScreen
        │   └── EditListingScreen
        ├── ReviewsStack
        │   └── ReviewModerationScreen
        ├── MessagesStack
        │   ├── AdminMessagesScreen
        │   └── MessageThreadScreen
        └── MoreStack
            ├── AnalyticsScreen
            ├── UserManagementScreen
            └── SettingsScreen
```

---

## Design System (Mobile)

### Color Palette

```javascript
// src/theme/colors.js
export const colors = {
  primary: "#00B8D4", // Cyan/Turquoise
  secondary: "#FF6B9D", // Pink
  accent: "#FF9800", // Orange
  success: "#10C469", // Green
  danger: "#FF5B5B", // Red
  warning: "#FFC107", // Yellow

  text: {
    primary: "#1F2937",
    secondary: "#6B7280",
    tertiary: "#9CA3AF",
  },

  background: {
    default: "#F3F4F6",
    paper: "#FFFFFF",
    elevated: "#FFFFFF",
  },

  border: "#E5E7EB",

  difficulty: {
    easy: "#10C469",
    medium: "#FF9800",
    hard: "#FF5B5B",
  },
};
```

### Typography

```javascript
// src/theme/typography.js
export const typography = {
  h1: {
    fontSize: 32,
    fontWeight: "bold",
    lineHeight: 40,
  },
  h2: {
    fontSize: 24,
    fontWeight: "bold",
    lineHeight: 32,
  },
  h3: {
    fontSize: 20,
    fontWeight: "600",
    lineHeight: 28,
  },
  body: {
    fontSize: 16,
    fontWeight: "normal",
    lineHeight: 24,
  },
  caption: {
    fontSize: 14,
    fontWeight: "normal",
    lineHeight: 20,
  },
  button: {
    fontSize: 16,
    fontWeight: "600",
    lineHeight: 24,
  },
};
```

### Spacing

```javascript
// src/theme/spacing.js
export const spacing = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
};
```

---

## Screen Dimensions & Safe Area

### iOS (iPhone with Notch)

- Status Bar Height: 44px
- Safe Area Top: 44px
- Safe Area Bottom: 34px (Home Indicator)
- Screen Width: 390px (iPhone 12/13/14 Pro)
- Screen Height: 844px

### Android

- Status Bar Height: 24px
- Navigation Bar Height: 48px
- Varies by device

### Implementation

```javascript
import { SafeAreaView } from "react-native-safe-area-context";

<SafeAreaView style={styles.container}>{/* Content */}</SafeAreaView>;
```

---

## Development Setup

### Prerequisites

- Node.js 16+
- npm or yarn
- Xcode (for iOS development on Mac)
- Android Studio (for Android development)
- XAMPP (for backend API)

### Installation Steps

1. **Initialize React Native Project**

```bash
npx react-native init TravelTawau
cd TravelTawau
```

2. **Install Dependencies**

```bash
npm install @react-navigation/native @react-navigation/stack @react-navigation/bottom-tabs
npm install react-native-screens react-native-safe-area-context
npm install @react-native-async-storage/async-storage
npm install axios
npm install @reduxjs/toolkit react-redux
npm install react-native-vector-icons
npm install react-native-image-picker
npm install react-native-maps
npm install formik yup
```

3. **Setup Backend (XAMPP)**

```bash
# Copy backend files to XAMPP htdocs
cp -r backend/ C:/xampp/htdocs/travel-tawau/backend/

# Start MySQL and Apache in XAMPP
# Import database schema from database/travel_tawau_schema.sql
# Import sample data from database/sample_data.sql
```

4. **Run Mobile App**

```bash
# iOS
npx react-native run-ios

# Android
npx react-native run-android
```

---

## Build & Deployment

### iOS (App Store)

1. Xcode configuration
2. App Store Connect setup
3. TestFlight for beta testing
4. App Store submission

### Android (Google Play)

1. Generate signed APK/AAB
2. Google Play Console setup
3. Internal/Beta testing
4. Production release

---

## Testing Strategy

### Unit Testing

- Jest for component testing
- Test business logic

### Integration Testing

- React Native Testing Library
- API integration tests

### E2E Testing

- Detox or Appium
- Full user flow testing

### Manual Testing

- Device testing (various screen sizes)
- iOS and Android testing
- Performance testing

---

## Performance Optimization

1. **Image Optimization**
   - Use Fast Image for caching
   - Compress images before upload
   - Lazy loading for long lists

2. **List Performance**
   - Use FlatList with optimization props
   - Implement pagination
   - Virtual scrolling

3. **State Management**
   - Minimize re-renders
   - Use memoization
   - Efficient Redux selectors

4. **Network Optimization**
   - API caching
   - Debounce search inputs
   - Retry failed requests

5. **Bundle Size**
   - Code splitting
   - Remove unused dependencies
   - Optimize assets

---

## Security Considerations

1. **API Security**
   - JWT token storage in secure storage
   - Token refresh mechanism
   - API request encryption (HTTPS)

2. **Data Protection**
   - Secure storage for sensitive data
   - Biometric authentication
   - Auto-logout on inactivity

3. **Code Security**
   - Obfuscate code for production
   - Protect API keys
   - Validate all user inputs

---

## Future Enhancements

1. **Social Features**
   - Follow other users
   - Share itineraries
   - Social media integration

2. **Advanced Booking**
   - Group bookings
   - Payment integration
   - Booking waitlist

3. **Gamification**
   - Achievement badges
   - Loyalty points
   - Leaderboards

4. **AI Features**
   - Personalized recommendations
   - Smart search
   - Auto-tagging of photos

5. **Multi-language**
   - English
   - Bahasa Malaysia
   - Chinese

---

## Total Screen Count: 30+ Mobile Screens

**Platform:** iOS & Android
**Development Time:** 3-4 months (2 developers)
