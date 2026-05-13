import 'package:intl/intl.dart';

/// Formatter utility class
class Formatter {
  /// Format date
  static String date(DateTime date, {String format = 'MMM dd, yyyy'}) {
    return DateFormat(format).format(date);
  }

  /// Format date time
  static String dateTime(
    DateTime dateTime, {
    String format = 'MMM dd, yyyy hh:mm a',
  }) {
    return DateFormat(format).format(dateTime);
  }

  /// Format time
  static String time(DateTime time, {String format = 'hh:mm a'}) {
    return DateFormat(format).format(time);
  }

  /// Format relative time (e.g., "2 hours ago")
  static String relativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    }
  }

  /// Format currency
  static String currency(double amount, {String symbol = 'RM'}) {
    return '$symbol ${amount.toStringAsFixed(2)}';
  }

  /// Format number with commas
  static String number(int number) {
    return NumberFormat('#,###').format(number);
  }

  /// Format rating (e.g., "4.5")
  static String rating(double rating) {
    return rating.toStringAsFixed(1);
  }

  /// Format phone number
  static String phone(String phone) {
    // Remove all non-numeric characters
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');

    // Format based on length
    if (cleaned.length >= 10) {
      return '+${cleaned.substring(0, 2)} ${cleaned.substring(2, 4)}-${cleaned.substring(4)}';
    }

    return phone;
  }

  /// Truncate text
  static String truncate(String text, int maxLength, {String suffix = '...'}) {
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength - suffix.length) + suffix;
  }

  /// Capitalize first letter
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Format file size
  static String fileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  /// Format duration (e.g., "3-4 hrs")
  static String duration(String? duration) {
    if (duration == null || duration.isEmpty) return 'N/A';
    return duration;
  }

  /// Format distance (e.g., "8.5 km")
  static String distance(String? distance) {
    if (distance == null || distance.isEmpty) return 'N/A';
    return distance;
  }
}
