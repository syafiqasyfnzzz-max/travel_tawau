// ignore_for_file: unnecessary_import

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:travel_tawau/models/destination.dart';

class DestinationService {
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final String _collection = 'destinations';

  /// Get all destinations
  Future<List<Destination>> getDestinations({
    int? categoryId,
    String? difficulty,
    String? search,
  }) async {
    try {
      Query query = _db.collection(_collection);

      if (categoryId != null) {
        query = query.where('category_id', isEqualTo: categoryId);
      }

      if (difficulty != null) {
        query = query.where('difficulty_level', isEqualTo: difficulty);
      }

      final querySnapshot = await query.get();
      
      List<Destination> destinations = querySnapshot.docs
          .map((doc) => Destination.fromFirestore(doc))
          .toList();

      // Client-side search if needed
      if (search != null && search.isNotEmpty) {
        destinations = destinations.where((d) => 
          d.destinationName.toLowerCase().contains(search.toLowerCase()) ||
          d.description.toLowerCase().contains(search.toLowerCase())
        ).toList();
      }

      return destinations;
    } catch (e) {
      debugPrint('Error getting destinations from Firestore: $e');
      return [];
    }
  }

  /// Get destination by ID
  Future<Destination?> getDestinationById(String id) async {
    try {
      final doc = await _db.collection(_collection).doc(id).get();
      if (doc.exists) {
        return Destination.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting destination: $e');
      return null;
    }
  }

  /// Upload a single image to Firebase Storage.
  /// Accepts either a local file path (mobile) or raw bytes (web).
  Future<String?> _uploadImage({
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    try {
      final name = fileName ??
          '${DateTime.now().millisecondsSinceEpoch}_image.jpg';
      final ref = _storage.ref().child('destinations/$name');

      if (fileBytes != null) {
        // Web: upload raw bytes
        await ref.putData(fileBytes, SettableMetadata(contentType: 'image/jpeg'));
      } else if (filePath != null && !kIsWeb) {
        // Mobile: upload file
        final file = File(filePath);
        if (!file.existsSync()) {
          debugPrint('Image file not found, skipping: $filePath');
          return null;
        }
        await ref.putFile(file);
      } else {
        return null;
      }

      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  /// Process a list of image items for upload.
  /// Each item can be:
  /// - A String starting with "http" → used as-is (Google Drive / existing URL)
  /// - A Map with 'bytes' (Uint8List) and 'name' (String) → uploaded to Storage
  /// - A String file path → uploaded to Storage (mobile only)
  Future<List<String>> _processImages(List<dynamic> imageItems) async {
    final List<String> imageUrls = [];
    for (final item in imageItems) {
      if (item is String && item.startsWith('http')) {
        // Already a URL — use directly
        imageUrls.add(item);
      } else if (item is Map) {
        // Bytes-based upload (web)
        final bytes = item['bytes'] as Uint8List?;
        final name = item['name'] as String? ??
            '${DateTime.now().millisecondsSinceEpoch}_image.jpg';
        if (bytes != null) {
          final url = await _uploadImage(fileBytes: bytes, fileName: name);
          if (url != null) imageUrls.add(url);
        }
      } else if (item is String) {
        // File path (mobile)
        final name =
            '${DateTime.now().millisecondsSinceEpoch}_${item.split('/').last}';
        final url = await _uploadImage(filePath: item, fileName: name);
        if (url != null) imageUrls.add(url);
      }
    }
    return imageUrls;
  }

  /// Create destination (Admin only)
  Future<Map<String, dynamic>> createDestination({
    required String name,
    required int categoryId,
    required String categoryName,
    String? categoryIcon,
    required String difficulty,
    required String description,
    String? duration,
    String? distance,
    String? whatsappContact,
    double? lat,
    double? lng,
    String? address,
    double? price,
    String? priceUnit,
    List<dynamic>? imagePaths,
    String? mapsUrl,
  }) async {
    try {
      // 1. Upload images to Firebase Storage
      final imageUrls = await _processImages(imagePaths ?? []);

      // 2. Prepare data
      final data = {
        'destination_name': name,
        'category_id': categoryId,
        'category_name': categoryName,
        'category_icon': categoryIcon,
        'difficulty_level': difficulty,
        'description': description,
        'duration': duration,
        'distance': distance,
        'whatsapp_contact': whatsappContact,
        'location_lat': lat,
        'location_lng': lng,
        'address': address,
        'price': price,
        'price_unit': priceUnit,
        'images': imageUrls,
        'status': 'Open Now',
        'is_verified': true,
        'average_rating': 0.0,
        'total_reviews': 0,
        'total_views': 0,
        'created_at': FieldValue.serverTimestamp(),
        'maps_url': mapsUrl,
      };

      // 3. Save to Firestore
      final docRef = await _db.collection(_collection).add(data);

      return {
        'success': true,
        'message': 'Destination created successfully',
        'id': docRef.id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  /// Update destination (Admin only)
  Future<Map<String, dynamic>> updateDestination({
    required String id,
    String? name,
    int? categoryId,
    String? categoryName,
    String? categoryIcon,
    String? difficulty,
    String? description,
    String? duration,
    String? distance,
    String? whatsappContact,
    double? lat,
    double? lng,
    String? address,
    String? status,
    double? price,
    String? priceUnit,
    List<dynamic>? imagePaths,
    List<String>? existingImages,
    String? mapsUrl,
  }) async {
    try {
      List<String> imageUrls = existingImages ?? [];

      // Upload new images
      if (imagePaths != null && imagePaths.isNotEmpty) {
        final newUrls = await _processImages(imagePaths);
        imageUrls.addAll(newUrls);
      }

      final data = {
        if (name != null) 'destination_name': name,
        if (categoryId != null) 'category_id': categoryId,
        if (categoryName != null) 'category_name': categoryName,
        if (categoryIcon != null) 'category_icon': categoryIcon,
        if (difficulty != null) 'difficulty_level': difficulty,
        if (description != null) 'description': description,
        if (duration != null) 'duration': duration,
        if (distance != null) 'distance': distance,
        if (whatsappContact != null) 'whatsapp_contact': whatsappContact,
        if (lat != null) 'location_lat': lat,
        if (lng != null) 'location_lng': lng,
        if (address != null) 'address': address,
        if (mapsUrl != null) 'maps_url': mapsUrl,
        if (status != null) 'status': status,
        if (price != null) 'price': price,
        if (priceUnit != null) 'price_unit': priceUnit,
        'images': imageUrls,
      };

      await _db.collection(_collection).doc(id).update(data);

      return {
        'success': true,
        'message': 'Destination updated successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  /// Delete destination (Admin only)
  Future<Map<String, dynamic>> deleteDestination(String id) async {
    try {
      await _db.collection(_collection).doc(id).delete();
      return {
        'success': true,
        'message': 'Destination deleted successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: ${e.toString()}',
      };
    }
  }

  /// Search destinations
  Future<List<Destination>> searchDestinations(String query) async {
    return getDestinations(search: query);
  }

  /// Track view
  Future<void> trackView(String id) async {
    try {
      await _db.collection(_collection).doc(id).update({
        'total_views': FieldValue.increment(1),
      });
    } catch (e) {
      debugPrint('Error tracking view: $e');
    }
  }
}
