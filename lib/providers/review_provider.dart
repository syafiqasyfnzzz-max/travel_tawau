// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_tawau/models/review.dart';
import 'package:travel_tawau/services/review_service.dart';

class ReviewProvider with ChangeNotifier {
  final ReviewService _reviewService = ReviewService();

  List<Review> _reviews = [];
  List<Review> _userReviews = []; // Current user's own reviews
  bool _isLoading = false;
  String? _errorMessage;

  List<Review> get reviews => _reviews;
  List<Review> get userReviews => _userReviews;
  // Show reviews that are pending OR don't have an approved/spam status
  List<Review> get pendingReviews => _reviews
      .where((r) => r.status == 'pending' || r.status == '')
      .toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load reviews written by the current user (for profile stats)
  Future<void> loadUserReviews() async {
    try {
      _userReviews = await _reviewService.getReviewsByCurrentUser();
      notifyListeners();
    } catch (e) {
      print('Error loading user reviews: $e');
    }
  }

  /// Load reviews for a destination (Using String ID)
  Future<void> loadReviews(String destinationId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reviews = await _reviewService.getReviewsByDestination(destinationId);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load all reviews for admin and filter pending
  Future<void> loadPendingReviews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reviews = await _reviewService.getAllReviews();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Create review
  Future<Map<String, dynamic>> createReview({
    required String destinationId,
    required double rating,
    String? reviewText,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _reviewService.addReview(
        destinationId: destinationId,
        rating: rating,
        comment: reviewText ?? '',
      );

      if (result['success']) {
        await loadReviews(destinationId);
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

  /// Approve review (Admin)
  Future<Map<String, dynamic>> approveReview(String reviewId) async {
    final result = await _reviewService.updateReviewStatus(reviewId, 'approved');
    if (result['success'] == true) {
      await loadPendingReviews();
    }
    return result;
  }

  /// Mark review as spam (Admin)
  Future<Map<String, dynamic>> markAsSpam(String reviewId, String reason) async {
    try {
      // Direct Firestore update for spam details
      await FirebaseFirestore.instance.collection('reviews').doc(reviewId).update({
        'status': 'spam',
        'is_spam': true,
        'spam_reason': reason,
      });
      await loadPendingReviews();
      return {'success': true, 'message': 'Review marked as spam'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Delete review (Admin)
  Future<Map<String, dynamic>> deleteReview(String reviewId) async {
    final result = await _reviewService.deleteReview(reviewId);
    if (result['success'] == true) {
      await loadPendingReviews();
    }
    return result;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
