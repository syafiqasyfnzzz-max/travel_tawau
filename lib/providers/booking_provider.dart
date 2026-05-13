import 'package:flutter/material.dart';
import 'package:travel_tawau/models/booking.dart';
import 'package:travel_tawau/services/booking_service.dart';

class BookingProvider with ChangeNotifier {
  final BookingService _bookingService = BookingService();

  List<Booking> _bookings = [];
  Booking? _selectedBooking;
  bool _isLoading = false;
  String? _errorMessage;

  List<Booking> get bookings => _bookings;
  Booking? get selectedBooking => _selectedBooking;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get bookings by status
  List<Booking> getBookingsByStatus(String status) {
    return _bookings.where((b) => b.bookingStatus == status).toList();
  }

  /// Load booking by ID
  Future<void> loadBookingById(String bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedBooking = await _bookingService.getBookingById(bookingId);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load user's bookings (Firestore version)
  Future<void> loadMyBookings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _bookingService.getUserBookings();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load all bookings (Admin)
  Future<void> loadAllBookings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _bookingService.getAllBookings();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Create booking
  Future<Map<String, dynamic>> createBooking({
    required String destinationId,
    required String destinationName,
    String? destinationImage,
    required DateTime bookingDate,
    required int numberOfPeople,
    double? totalPrice,
    String? specialRequests,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _bookingService.createBooking(
        destinationId: destinationId,
        destinationName: destinationName,
        destinationImage: destinationImage,
        bookingDate: bookingDate,
        numberOfPeople: numberOfPeople,
        totalPrice: totalPrice ?? 0.0,
        specialRequests: specialRequests,
      );

      if (result['success']) {
        await loadMyBookings();
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    final result = await _bookingService.cancelBooking(bookingId);
    if (result['success'] == true) {
      await loadMyBookings();
    }
    return result;
  }

  /// Confirm booking (Admin)
  Future<Map<String, dynamic>> confirmBooking(String bookingId) async {
    return updateBookingStatus(bookingId, 'confirmed');
  }

  /// Complete booking (Admin)
  Future<Map<String, dynamic>> completeBooking(String bookingId) async {
    return updateBookingStatus(bookingId, 'completed');
  }

  /// Update status (Admin)
  Future<Map<String, dynamic>> updateBookingStatus(String bookingId, String status) async {
    final result = await _bookingService.updateBookingStatus(bookingId, status);
    if (result['success']) {
      await loadAllBookings(); // Reload all as this is admin action
    }
    return result;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
