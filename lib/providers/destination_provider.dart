import 'package:flutter/material.dart';
import 'package:travel_tawau/models/destination.dart';
import 'package:travel_tawau/services/destination_service.dart';
import 'package:travel_tawau/services/favorite_service.dart';

class DestinationProvider with ChangeNotifier {
  final DestinationService _destinationService = DestinationService();
  final FavoriteService _favoriteService = FavoriteService();

  // Master list — always holds ALL destinations loaded from Firestore
  List<Destination> _allDestinations = [];

  // Displayed list — filtered view of _allDestinations
  List<Destination> _destinations = [];
  List<Destination> _favoriteDestinations = [];
  Destination? _selectedDestination;
  bool _isLoading = false;
  String? _errorMessage;

  // Filters
  int? _selectedCategoryId;
  String? _selectedDifficulty;
  String? _searchQuery;

  List<Destination> get destinations => _destinations;
  List<Destination> get favoriteDestinations => _favoriteDestinations;
  Destination? get selectedDestination => _selectedDestination;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get selectedCategoryId => _selectedCategoryId;
  String? get selectedDifficulty => _selectedDifficulty;

  /// Load destinations from Firestore
  Future<void> loadDestinations({bool refresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    if (refresh) notifyListeners();

    try {
      final newDestinations = await _destinationService.getDestinations(
        categoryId: null, // We filter client-side for better UX
        difficulty: null,
        search: _searchQuery,
      );

      _allDestinations = newDestinations;
      _applyFilters();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Apply category / difficulty / search filters client-side.
  void _applyFilters() {
    List<Destination> result = List.from(_allDestinations);

    if (_selectedCategoryId != null) {
      result = result
          .where((d) => d.categoryId == _selectedCategoryId)
          .toList();
    }

    if (_selectedDifficulty != null && _selectedDifficulty!.isNotEmpty) {
      result = result
          .where((d) =>
              d.difficultyLevel.toLowerCase() ==
              _selectedDifficulty!.toLowerCase())
          .toList();
    }

    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      final q = _searchQuery!.toLowerCase();
      result = result
          .where((d) =>
              d.destinationName.toLowerCase().contains(q) ||
              d.description.toLowerCase().contains(q) ||
              d.categoryName.toLowerCase().contains(q))
          .toList();
    }

    _destinations = result;
  }

  /// Search destinations
  Future<void> searchDestinations(String query) async {
    _searchQuery = query.isEmpty ? null : query;
    _applyFilters();
    notifyListeners();

    if (_allDestinations.isEmpty) {
      await loadDestinations(refresh: true);
    }
  }

  /// Filter by category
  void filterByCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    _applyFilters();
    notifyListeners();

    if (_allDestinations.isEmpty) {
      loadDestinations(refresh: true);
    }
  }

  /// Filter by difficulty
  void filterByDifficulty(String? difficulty) {
    _selectedDifficulty = difficulty;
    _applyFilters();
    notifyListeners();
  }

  /// Clear all filters
  void clearFilters() {
    _selectedCategoryId = null;
    _selectedDifficulty = null;
    _searchQuery = null;
    _applyFilters();
    notifyListeners();
  }

  /// Load destination by ID (Firestore String ID)
  Future<void> loadDestinationById(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedDestination = await _destinationService.getDestinationById(id);
      if (_selectedDestination != null) {
        await _destinationService.trackView(id);
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load favorites (Firestore version)
  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      _favoriteDestinations = await _favoriteService.getFavorites();

      // Sync isFavorite flag on _allDestinations so heart icon shows correctly
      final favoriteIds = _favoriteDestinations.map((d) => d.id).toSet();
      _allDestinations = _allDestinations.map((d) {
        return d.copyWith(isFavorite: favoriteIds.contains(d.id));
      }).toList();
      _applyFilters();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Toggle favorite (Firestore version)
  Future<bool> toggleFavorite(String id) async {
    try {
      final index = _allDestinations.indexWhere((d) => d.id == id);

      if (index != -1) {
        final isFavorite = _allDestinations[index].isFavorite;

        final result = isFavorite
            ? await _favoriteService.removeFavorite(id)
            : await _favoriteService.addFavorite(id);

        if (result['success'] == true) {
          _allDestinations[index] = _allDestinations[index].copyWith(
            isFavorite: !isFavorite,
          );

          if (_selectedDestination?.id == id) {
            _selectedDestination = _selectedDestination?.copyWith(
              isFavorite: !isFavorite,
            );
          }

          _applyFilters();
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  /// Create destination (Admin)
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
    final result = await _destinationService.createDestination(
      name: name,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryIcon: categoryIcon,
      difficulty: difficulty,
      description: description,
      duration: duration,
      distance: distance,
      whatsappContact: whatsappContact,
      lat: lat,
      lng: lng,
      address: address,
      price: price,
      priceUnit: priceUnit,
      imagePaths: imagePaths,
      mapsUrl: mapsUrl,
    );
    
    if (result['success']) {
      await loadDestinations(refresh: true);
    }
    return result;
  }

  /// Update destination (Admin)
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
    String? mapsUrl,
    String? status,
    double? price,
    String? priceUnit,
    List<dynamic>? imagePaths,
    List<String>? existingImages,
  }) async {
    final result = await _destinationService.updateDestination(
      id: id,
      name: name,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryIcon: categoryIcon,
      difficulty: difficulty,
      description: description,
      duration: duration,
      distance: distance,
      whatsappContact: whatsappContact,
      lat: lat,
      lng: lng,
      address: address,
      mapsUrl: mapsUrl,
      status: status,
      price: price,
      priceUnit: priceUnit,
      imagePaths: imagePaths,
      existingImages: existingImages,
    );

    if (result['success']) {
      await loadDestinations(refresh: true);
    }
    return result;
  }

  /// Delete destination (Admin)
  Future<Map<String, dynamic>> deleteDestination(String id) async {
    final result = await _destinationService.deleteDestination(id);
    if (result['success']) {
      _allDestinations.removeWhere((d) => d.id == id);
      _applyFilters();
      notifyListeners();
    }
    return result;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
