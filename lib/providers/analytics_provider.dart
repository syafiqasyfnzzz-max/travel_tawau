import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/services/api_client.dart';
/// Data model for a single {date/label, count} chart point.
class ChartPoint {
  final String label;
  final double value;
  const ChartPoint(this.label, this.value);
}

/// Provider for the Analytics screen.
class AnalyticsProvider with ChangeNotifier {
  final ApiClient _api = ApiClient();

  bool _isLoading = false;
  String? _error;
  String _period = 'week'; // today | week | month | year

  // Summary
  int _totalViews = 0;
  int _totalBookings = 0;
  double _totalRevenue = 0;
  int _totalReviews = 0;

  // Chart data
  List<ChartPoint> _viewsOverTime = [];
  List<ChartPoint> _bookingStatus = [];
  List<ChartPoint> _topDestinations = [];
  List<ChartPoint> _ratingDistribution = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get period => _period;
  int get totalViews => _totalViews;
  int get totalBookings => _totalBookings;
  double get totalRevenue => _totalRevenue;
  int get totalReviews => _totalReviews;
  List<ChartPoint> get viewsOverTime => _viewsOverTime;
  List<ChartPoint> get bookingStatus => _bookingStatus;
  List<ChartPoint> get topDestinations => _topDestinations;
  List<ChartPoint> get ratingDistribution => _ratingDistribution;

  /// Maps display label → API period param
  static const Map<String, String> periodMap = {
    'Today': 'today',
    'This Week': 'week',
    'This Month': 'month',
    'This Year': 'year',
  };

  Future<void> loadAnalytics([String? displayPeriod]) async {
    if (displayPeriod != null) {
      _period = periodMap[displayPeriod] ?? 'week';
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final db = FirebaseFirestore.instance;

      // Views and Top Destinations
      final destinationsSnap = await db.collection('destinations').get();
      _totalViews = 0;
      _topDestinations = [];
      for (var doc in destinationsSnap.docs) {
        final data = doc.data();
        final views = (data['total_views'] as num?)?.toInt() ?? 0;
        _totalViews += views;
        _topDestinations.add(ChartPoint(data['destination_name'] ?? 'Unknown', views.toDouble()));
      }
      _topDestinations.sort((a, b) => b.value.compareTo(a.value));
      if (_topDestinations.length > 5) {
        _topDestinations = _topDestinations.sublist(0, 5);
      }

      // Bookings and Revenue
      final bookingsSnap = await db.collection('bookings').get();
      _totalBookings = bookingsSnap.docs.length;
      _totalRevenue = 0;
      
      int confirmed = 0;
      int pending = 0;
      int completed = 0;
      int cancelled = 0;

      for (var doc in bookingsSnap.docs) {
        final data = doc.data();
        if (data['booking_status'] == 'confirmed') {
          _totalRevenue += ((data['total_price'] as num?) ?? 0).toDouble();
          confirmed++;
        } else if (data['booking_status'] == 'pending') {
          pending++;
        } else if (data['booking_status'] == 'completed') {
          completed++;
        } else if (data['booking_status'] == 'cancelled') {
          cancelled++;
        }
      }

      _bookingStatus = [
        ChartPoint('Confirmed', confirmed.toDouble()),
        ChartPoint('Pending', pending.toDouble()),
        ChartPoint('Completed', completed.toDouble()),
        ChartPoint('Cancelled', cancelled.toDouble()),
      ];

      // Reviews and Ratings
      final reviewsSnap = await db.collection('reviews').get();
      _totalReviews = reviewsSnap.docs.length;
      
      final ratingMap = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      for (var doc in reviewsSnap.docs) {
        final data = doc.data();
        final rating = ((data['rating'] as num?) ?? 0).toInt();
        if (rating >= 1 && rating <= 5) {
          ratingMap[rating] = ratingMap[rating]! + 1;
        }
      }
      
      _ratingDistribution = ratingMap.entries
          .map((e) => ChartPoint(e.key.toString(), e.value.toDouble()))
          .toList();

      // Mock views over time
      _viewsOverTime = [
        ChartPoint('Mon', 12),
        ChartPoint('Tue', 19),
        ChartPoint('Wed', 15),
        ChartPoint('Thu', 22),
        ChartPoint('Fri', 30),
        ChartPoint('Sat', 45),
        ChartPoint('Sun', 38),
      ];

    } catch (e) {
      _error = e.toString();
      debugPrint('AnalyticsProvider.loadAnalytics error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<ChartPoint> _mapPoints(
    List items, {
    required String labelKey,
    required String valueKey,
  }) {
    return items.map<ChartPoint>((item) {
      final label = item[labelKey]?.toString() ?? '';
      final value = ((item[valueKey] as num?) ?? 0).toDouble();
      return ChartPoint(label, value);
    }).toList();
  }
}
