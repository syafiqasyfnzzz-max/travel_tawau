import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:travel_tawau/models/category.dart';

class CategoryService {
  final _db = FirebaseFirestore.instance;
  final String _collection = 'categories';

  /// Get all categories from Firestore
  Future<List<Category>> getCategories() async {
    try {
      final querySnapshot = await _db.collection(_collection).get();

      if (querySnapshot.docs.isEmpty) {
        // Return default categories if Firestore is empty
        return _getDefaultCategories();
      }

      return querySnapshot.docs.map((doc) => Category.fromJson({
        'category_id': doc.data()['category_id'] ?? 0,
        'category_name': doc.data()['category_name'] ?? 'Unknown',
        'category_icon': doc.data()['category_icon'] ?? '📍',
        'description': doc.data()['description'] ?? '',
      })).toList();
    } catch (e) {
      debugPrint('Error getting categories: $e');
      return _getDefaultCategories();
    }
  }

  List<Category> _getDefaultCategories() {
    return [
      Category(categoryId: 1, categoryName: 'Pantai', categoryIcon: '🏖️'),
      Category(categoryId: 2, categoryName: 'Hutan', categoryIcon: '🌲'),
      Category(categoryId: 3, categoryName: 'Kuliner', categoryIcon: '🍜'),
      Category(categoryId: 4, categoryName: 'Homestay', categoryIcon: '🏠'),
    ];
  }
}
