// ignore_for_file: prefer_final_fields

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:travel_tawau/models/booking.dart';

/// Provider for admin statistics and dashboard data using Firestore
class AdminProvider with ChangeNotifier {
  final _db = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _error;

  // Stats
  int _totalDestinations = 0;
  int _totalUsers = 0;
  int _totalBookings = 0;
  int _totalReviews = 0;
  int _pendingBookings = 0;
  int _pendingReviews = 0;
  double _totalRevenue = 0.0;
  List<int> _weeklyBookings = [0, 0, 0, 0, 0, 0, 0];
  List<Booking> _recentBookings = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalDestinations => _totalDestinations;
  int get totalUsers => _totalUsers;
  int get totalBookings => _totalBookings;
  int get totalReviews => _totalReviews;
  int get pendingBookings => _pendingBookings;
  int get pendingReviews => _pendingReviews;
  double get totalRevenue => _totalRevenue;
  List<int> get weeklyBookings => _weeklyBookings;
  List<Booking> get recentBookings => _recentBookings;

  /// Load admin stats from Firestore
  Future<void> loadStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get counts (Firestore aggregation)
      final destinationsCount = await _db.collection('destinations').count().get();
      _totalDestinations = destinationsCount.count ?? 0;

      final usersCount = await _db.collection('users').count().get();
      _totalUsers = usersCount.count ?? 0;

      final bookingsCount = await _db.collection('bookings').count().get();
      _totalBookings = bookingsCount.count ?? 0;

      final reviewsCount = await _db.collection('reviews').count().get();
      _totalReviews = reviewsCount.count ?? 0;

      // Pending stats
      final pendingBookingsCount = await _db.collection('bookings')
          .where('booking_status', isEqualTo: 'pending').count().get();
      _pendingBookings = pendingBookingsCount.count ?? 0;

      // Recent Bookings
      final recentSnap = await _db.collection('bookings')
          .orderBy('created_at', descending: true)
          .limit(5)
          .get();
      
      _recentBookings = recentSnap.docs.map((doc) => Booking.fromFirestore(doc)).toList();

      // Total Revenue Calculation (Simple sum of all confirmed bookings)
      final revenueSnap = await _db.collection('bookings')
          .where('booking_status', isEqualTo: 'confirmed')
          .get();
      
      _totalRevenue = 0;
      for (var doc in revenueSnap.docs) {
        _totalRevenue += (doc.data()['total_price'] ?? 0).toDouble();
      }

      // Weekly Bookings Mock/Calc (Placeholder for now)
      _weeklyBookings = [5, 8, 3, 10, 12, 7, 9];

    } catch (e) {
      _error = e.toString();
      debugPrint('AdminProvider.loadStats error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
