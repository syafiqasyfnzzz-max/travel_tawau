// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_tawau/models/review.dart';

class ReviewService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final String _collection = 'reviews';

  /// Get reviews for a specific destination
  Future<List<Review>> getReviewsByDestination(String destinationId) async {
    try {
      final querySnapshot = await _db
          .collection(_collection)
          .where('destination_id_str', isEqualTo: destinationId)
          .where('status', isEqualTo: 'approved')
          .orderBy('created_at', descending: true)
          .get();

      return querySnapshot.docs.map((doc) => Review.fromFirestore(doc)).toList();
    } catch (e) {
      // Fallback if index is not ready or field not exists
      try {
        final querySnapshot = await _db
            .collection(_collection)
            .where('destination_id_str', isEqualTo: destinationId)
            .get();
        return querySnapshot.docs
            .map((doc) => Review.fromFirestore(doc))
            .where((r) => r.status == 'approved')
            .toList();
      } catch (e2) {
        print('Error getting reviews: $e2');
        return [];
      }
    }
  }

  /// Add a review
  Future<Map<String, dynamic>> addReview({
    required String destinationId,
    required double rating,
    required String comment,
    String? destinationName,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      // Fetch destination name if not provided
      String resolvedName = destinationName ?? '';
      if (resolvedName.isEmpty) {
        try {
          final destDoc = await _db.collection('destinations').doc(destinationId).get();
          resolvedName = destDoc.data()?['destination_name'] ?? '';
        } catch (_) {}
      }

      final data = {
        'destination_id_str': destinationId,
        'destination_name': resolvedName,
        'user_id': user.uid,
        'user_name': user.displayName ?? 'User',
        'user_image': user.photoURL,
        'rating': rating,
        'comment': comment,
        'status': 'pending',
        'created_at': FieldValue.serverTimestamp(),
      };

      await _db.collection(_collection).add(data);

      return {
        'success': true,
        'message': 'Review submitted! It will be visible after moderation.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<void> _updateDestinationRating(String destinationId) async {
    final reviews = await getReviewsByDestination(destinationId);
    if (reviews.isEmpty) return;

    double totalRating = 0;
    for (var r in reviews) {
      totalRating += r.rating;
    }
    double avgRating = totalRating / reviews.length;

    await _db.collection('destinations').doc(destinationId).update({
      'average_rating': avgRating,
      'total_reviews': reviews.length,
    });
  }

  /// Get all reviews (Admin)
  Future<List<Review>> getAllReviews() async {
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

      final reviews = <Review>[];
      for (final doc in querySnapshot.docs) {
        try {
          reviews.add(Review.fromFirestore(doc));
        } catch (e) {
          print('Skipping bad review doc ${doc.id}: $e');
        }
      }

      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reviews;
    } catch (e) {
      return [];
    }
  }

  /// Update review status (Admin)
  Future<Map<String, dynamic>> updateReviewStatus(String reviewId, String status) async {
    try {
      await _db.collection(_collection).doc(reviewId).update({
        'status': status,
      });

      if (status == 'approved') {
        // Find the destination ID and update the rating
        final doc = await _db.collection(_collection).doc(reviewId).get();
        if (doc.exists) {
          final destId = doc.data()?['destination_id_str'];
          if (destId != null) {
            await _updateDestinationRating(destId);
          }
        }
      }

      return {'success': true, 'message': 'Review status updated'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Delete review (Admin)
  Future<Map<String, dynamic>> deleteReview(String reviewId) async {
    try {
      await _db.collection(_collection).doc(reviewId).delete();
      return {'success': true, 'message': 'Review deleted successfully'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Get reviews written by the currently logged-in user
  Future<List<Review>> getReviewsByCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      // Field stored by addReview is 'user_id', not 'uid'
      final snapshot = await _db
          .collection(_collection)
          .where('user_id', isEqualTo: user.uid)
          .get();

      final reviews = <Review>[];
      for (final doc in snapshot.docs) {
        try {
          reviews.add(Review.fromFirestore(doc));
        } catch (e) {
          print('Skipping bad user review doc ${doc.id}: $e');
        }
      }
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reviews;
    } catch (e) {
      print('Error getting user reviews: $e');
      return [];
    }
  }
}
