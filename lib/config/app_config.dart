/// Application Configuration
class AppConfig {
  // API Configuration
  // For Android Emulator use: 10.0.2.2
  // For iOS Simulator use: localhost
  // For Physical Device use: Your computer's IP address
  static const String baseUrl = 'http://192.168.18.24/TravelTawau/backend/api/';
  static const String uploadUrl = 'http://192.168.18.24/TravelTawau/backend/uploads';

  // API Endpoints
  static const String authEndpoint = '/auth';
  static const String usersEndpoint = '/users';
  static const String destinationsEndpoint = '/destinations';
  static const String categoriesEndpoint = '/categories';
  static const String reviewsEndpoint = '/reviews';
  static const String bookingsEndpoint = '/bookings';
  static const String favoritesEndpoint = '/favorites';
  static const String messagesEndpoint = '/messages';
  static const String notificationsEndpoint = '/notifications';
  static const String searchEndpoint = '/search';
  static const String adminEndpoint = '/admin';

  // App Info
  static const String appName = 'TravelTawau';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String roleKey = 'user_role';
  static const String biometricEnabledKey = 'biometric_enabled';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image Upload
  static const int maxImageSize = 10485760; // 10MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png'];

  // Map Configuration
  static const double defaultLat = 4.2447;
  static const double defaultLng = 117.8903; // Tawau coordinates
  static const double defaultZoom = 12.0;

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 1);

  /// Resolve an image path/URL returned by the API to a full usable URL.
  /// - If already an absolute URL (http/https), returns as-is.
  /// - If null or empty, returns a generic placeholder.
  /// - Google Drive share links are converted to direct download URLs.
  /// - Otherwise prepends [uploadUrl].
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) {
      return 'https://picsum.photos/seed/placeholder/800/600';
    }

    // Extract file ID from any known Google Drive URL format
    String? fileId;

    if (path.contains('drive.google.com/file/d/')) {
      final match = RegExp(r'drive\.google\.com/file/d/([^/?]+)').firstMatch(path);
      fileId = match?.group(1);
    } else if (path.contains('drive.google.com/open?id=')) {
      final match = RegExp(r'id=([^&]+)').firstMatch(path);
      fileId = match?.group(1);
    } else if (path.contains('drive.google.com/thumbnail?id=')) {
      final match = RegExp(r'id=([^&]+)').firstMatch(path);
      fileId = match?.group(1);
    } else if (path.contains('drive.google.com/uc?')) {
      final match = RegExp(r'id=([^&]+)').firstMatch(path);
      fileId = match?.group(1);
    } else if (path.contains('lh3.googleusercontent.com/d/')) {
      final match = RegExp(r'lh3\.googleusercontent\.com/d/([^/?]+)').firstMatch(path);
      fileId = match?.group(1);
    }

    if (fileId != null) {
      return 'https://lh3.googleusercontent.com/d/$fileId';
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return '$uploadUrl/$path';
  }
}
