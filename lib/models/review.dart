import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id; // Firestore doc ID
  final String destinationId; // Firestore doc ID of destination
  final String userId; // Firebase Auth UID
  final String userName;
  final String? userProfilePicture;
  final double rating;
  final String? reviewText;
  final String status; // 'pending', 'approved', 'rejected', 'spam'
  final bool isSpam;
  final List<String> images;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.destinationId,
    required this.userId,
    required this.userName,
    this.userProfilePicture,
    required this.rating,
    this.reviewText,
    required this.status,
    this.isSpam = false,
    this.images = const [],
    required this.createdAt,
  });

  factory Review.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> json = doc.data() as Map<String, dynamic>;

    DateTime parsedDate = DateTime.now();
    final rawDate = json['created_at'];
    if (rawDate != null) {
      if (rawDate is Timestamp) {
        parsedDate = rawDate.toDate();
      } else {
        parsedDate = DateTime.tryParse(rawDate.toString()) ?? DateTime.now();
      }
    }

    return Review(
      id: doc.id,
      destinationId: json['destination_id_str']?.toString() ?? json['destination_id']?.toString() ?? '',
      // user_id can be int (legacy MySQL) or String (Firebase UID)
      userId: json['uid']?.toString() ?? json['user_id']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? json['userName']?.toString() ?? 'User',
      userProfilePicture: json['user_image']?.toString() ?? json['user_profile_picture']?.toString(),
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      reviewText: json['comment']?.toString() ?? json['review_text']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      isSpam: json['is_spam'] == true,
      images: json['images'] != null
          ? List<String>.from((json['images'] as List).map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty))
          : [],
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'destination_id_str': destinationId,
      'user_id': userId,
      'user_name': userName,
      'user_image': userProfilePicture,
      'rating': rating,
      'comment': reviewText,
      'status': status,
      'is_spam': isSpam,
      'images': images,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}
