// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_tawau/models/destination.dart';

class FavoriteService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Get user's favorite destinations
  Future<List<Destination>> getFavorites() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final querySnapshot = await _db
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      final List<String> favoriteIds = querySnapshot.docs.map((doc) => doc.id).toList();
      
      if (favoriteIds.isEmpty) return [];

      // Fetch the actual destination documents
      List<Destination> favoriteDestinations = [];
      for (String id in favoriteIds) {
        final doc = await _db.collection('destinations').doc(id).get();
        if (doc.exists) {
          favoriteDestinations.add(Destination.fromFirestore(doc).copyWith(isFavorite: true));
        }
      }

      return favoriteDestinations;
    } catch (e) {
      print('Error getting favorites: $e');
      return [];
    }
  }

  /// Add to favorites
  Future<Map<String, dynamic>> addFavorite(String destinationId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      await _db
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(destinationId)
          .set({
        'added_at': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Added to favorites'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Remove from favorites
  Future<Map<String, dynamic>> removeFavorite(String destinationId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      await _db
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(destinationId)
          .delete();

      return {'success': true, 'message': 'Removed from favorites'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Check if a destination is favorite
  Future<bool> isFavorite(String destinationId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final doc = await _db
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(destinationId)
          .get();

      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}
