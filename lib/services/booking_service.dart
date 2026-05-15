// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_tawau/models/booking.dart';

class BookingService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final String _collection = 'bookings';

  /// Get user bookings
  Future<List<Booking>> getUserBookings() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      QuerySnapshot querySnapshot;
      try {
        querySnapshot = await _db
            .collection(_collection)
            .where('user_id', isEqualTo: user.uid)
            .orderBy('created_at', descending: true)
            .get();
      } catch (_) {
        // Fallback: no orderBy (composite index may not exist yet)
        querySnapshot = await _db
            .collection(_collection)
            .where('user_id', isEqualTo: user.uid)
            .get();
      }

      final bookings = <Booking>[];
      for (final doc in querySnapshot.docs) {
        try {
          bookings.add(Booking.fromFirestore(doc));
        } catch (e) {
          print('Skipping bad booking doc ${doc.id}: $e');
        }
      }

      // Sort client-side descending
      bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return bookings;
    } catch (e) {
      print('Error getting user bookings: $e');
      return [];
    }
  }

  /// Get booking by ID
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      final doc = await _db.collection(_collection).doc(bookingId).get();
      if (doc.exists) {
        return Booking.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting booking by ID: $e');
      return null;
    }
  }

  /// Create a new booking
  Future<Map<String, dynamic>> createBooking({
    required String destinationId,
    required String destinationName,
    String? destinationImage,
    required DateTime bookingDate,
    required int numberOfPeople,
    String? specialRequests,
    required double totalPrice,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      // Generate a simple reference
      final ref = 'BK${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      final data = {
        'destination_id_str': destinationId,
        'destination_name': destinationName,
        'destination_image': destinationImage,
        'user_id': user.uid,
        'booking_date': Timestamp.fromDate(bookingDate),
        'number_of_people': numberOfPeople,
        'special_requests': specialRequests,
        'total_price': totalPrice,
        'booking_status': 'pending',
        'booking_reference': ref,
        'created_at': FieldValue.serverTimestamp(),
      };

      final docRef = await _db.collection(_collection).add(data);

      return {
        'success': true,
        'message': 'Booking successful! Reference: $ref',
        'id': docRef.id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  /// Cancel booking
  Future<Map<String, dynamic>> cancelBooking(String bookingId) async {
    try {
      await _db.collection(_collection).doc(bookingId).update({
        'booking_status': 'cancelled',
        'cancelled_at': FieldValue.serverTimestamp(),
      });
      return {'success': true, 'message': 'Booking cancelled'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Get all bookings (Admin only)
  Future<List<Booking>> getAllBookings() async {
    try {
      QuerySnapshot querySnapshot;
      try {
        querySnapshot = await _db
            .collection(_collection)
            .orderBy('created_at', descending: true)
            .get();
      } catch (_) {
        // Fallback: no orderBy (index may not exist)
        querySnapshot = await _db.collection(_collection).get();
      }

      final bookings = <Booking>[];
      for (final doc in querySnapshot.docs) {
        try {
          bookings.add(Booking.fromFirestore(doc));
        } catch (e) {
          print('Skipping bad booking doc ${doc.id}: $e');
        }
      }

      bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return bookings;
    } catch (e) {
      print('Error getting all bookings: $e');
      return [];
    }
  }

  /// Update booking status (Admin only)
  Future<Map<String, dynamic>> updateBookingStatus(String bookingId, String status) async {
    try {
      final updateData = {
        'booking_status': status,
        if (status == 'confirmed') 'confirmed_at': FieldValue.serverTimestamp(),
        if (status == 'cancelled') 'cancelled_at': FieldValue.serverTimestamp(),
      };

      await _db.collection(_collection).doc(bookingId).update(updateData);
      return {'success': true, 'message': 'Booking status updated to $status'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}
