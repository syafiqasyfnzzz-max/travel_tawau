import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id; // Firestore doc ID
  final int bookingId;
  final String destinationId; // Firestore doc ID of destination
  final String destinationName;
  final String? destinationImage;
  final String userId; // Firebase Auth UID
  final DateTime bookingDate;
  final int numberOfPeople;
  String bookingStatus; // 'pending', 'confirmed', 'cancelled', 'completed'
  final double? totalPrice;
  final String? specialRequests;
  final String bookingReference;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.bookingId,
    required this.destinationId,
    required this.destinationName,
    this.destinationImage,
    required this.userId,
    required this.bookingDate,
    required this.numberOfPeople,
    required this.bookingStatus,
    this.totalPrice,
    this.specialRequests,
    required this.bookingReference,
    this.confirmedAt,
    this.cancelledAt,
    required this.createdAt,
  });

  factory Booking.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> json = doc.data() as Map<String, dynamic>;
    try {
      return Booking(
        id: doc.id,
        // Use num→int conversion for all integer fields (dart2js 'is int' unreliable)
        bookingId: int.tryParse(json['booking_id']?.toString() ?? '0') ?? 0,
        destinationId: json['destination_id_str']?.toString() ?? json['destination_id']?.toString() ?? '',
        destinationName: json['destination_name']?.toString() ?? '',
        destinationImage: json['destination_image']?.toString(),
        // uid takes priority over user_id (handles both Firebase UID string and legacy int)
        userId: json['uid']?.toString() ?? json['user_id']?.toString() ?? '',
        bookingDate: json['booking_date'] != null
            ? (json['booking_date'] is Timestamp
                ? (json['booking_date'] as Timestamp).toDate()
                : DateTime.tryParse(json['booking_date'].toString()) ?? DateTime.now())
            : DateTime.now(),
        numberOfPeople: int.tryParse(json['number_of_people']?.toString() ?? '1') ?? 1,
        bookingStatus: json['booking_status']?.toString() ?? 'pending',
        totalPrice: double.tryParse(json['total_price']?.toString() ?? '0') ?? 0.0,
        specialRequests: json['special_requests']?.toString(),
        bookingReference: json['booking_reference']?.toString() ?? '',
        confirmedAt: json['confirmed_at'] != null ? (json['confirmed_at'] is Timestamp ? (json['confirmed_at'] as Timestamp).toDate() : DateTime.tryParse(json['confirmed_at'].toString())) : null,
        cancelledAt: json['cancelled_at'] != null ? (json['cancelled_at'] is Timestamp ? (json['cancelled_at'] as Timestamp).toDate() : DateTime.tryParse(json['cancelled_at'].toString())) : null,
        createdAt: json['created_at'] != null ? (json['created_at'] is Timestamp ? (json['created_at'] as Timestamp).toDate() : DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()) : DateTime.now(),
      );
    } catch (e) {
      print('fromFirestore error for doc ${doc.id}, data: $json, error: $e');
      // Return a minimal placeholder booking instead of crashing
      return Booking(
        id: doc.id,
        bookingId: 0,
        destinationId: '',
        destinationName: json['destination_name']?.toString() ?? 'Unknown',
        userId: json['uid']?.toString() ?? json['user_id']?.toString() ?? '',
        bookingDate: DateTime.now(),
        numberOfPeople: 1,
        bookingStatus: json['booking_status']?.toString() ?? 'pending',
        bookingReference: json['booking_reference']?.toString() ?? '',
        createdAt: DateTime.now(),
      );
    }
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] ?? '',
      bookingId: json['booking_id'] ?? 0,
      destinationId: json['destination_id']?.toString() ?? '',
      destinationName: json['destination_name'] ?? '',
      destinationImage: json['destination_image'],
      userId: json['user_id']?.toString() ?? '',
      bookingDate: json['booking_date'] != null
          ? DateTime.parse(json['booking_date'])
          : DateTime.now(),
      numberOfPeople: json['number_of_people'] ?? 1,
      bookingStatus: json['booking_status'] ?? 'pending',
      totalPrice: (json['total_price'] ?? 0.0).toDouble(),
      specialRequests: json['special_requests'],
      bookingReference: json['booking_reference'] ?? '',
      confirmedAt: json['confirmed_at'] != null ? DateTime.parse(json['confirmed_at']) : null,
      cancelledAt: json['cancelled_at'] != null ? DateTime.parse(json['cancelled_at']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'booking_id': bookingId,
      'destination_id_str': destinationId,
      'user_id': userId,
      'booking_date': bookingDate.toIso8601String(),
      'number_of_people': numberOfPeople,
      'booking_status': bookingStatus,
      'total_price': totalPrice,
      'special_requests': specialRequests,
      'booking_reference': bookingReference,
      'confirmed_at': confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'cancelled_at': cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  bool get isPending => bookingStatus == 'pending';
  bool get isConfirmed => bookingStatus == 'confirmed';
  bool get isCancelled => bookingStatus == 'cancelled';
  bool get isCompleted => bookingStatus == 'completed';
}
