import 'package:cloud_firestore/cloud_firestore.dart';

class Destination {
  final String id; // Firestore document ID
  final int destinationId;
  final String destinationName;
  final int categoryId;
  final String categoryName;
  final String? categoryIcon;
  final String difficultyLevel;
  final String description;
  final String? duration;
  final String? distance;
  final String? whatsappContact;
  final double? locationLat;
  final double? locationLng;
  final String? address;
  final String? mapsUrl;
  final bool isVerified;
  final String status;
  final List<String> images;
  final String? heroImage;
  final double averageRating;
  final int totalReviews;
  final int totalViews;
  final bool isFavorite;
  final double? price;
  final String? priceUnit;
  final DateTime createdAt;

  Destination({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.categoryId,
    required this.categoryName,
    this.categoryIcon,
    required this.difficultyLevel,
    required this.description,
    this.duration,
    this.distance,
    this.whatsappContact,
    this.locationLat,
    this.locationLng,
    this.address,
    this.mapsUrl,
    required this.isVerified,
    required this.status,
    this.images = const [],
    this.heroImage,
    required this.averageRating,
    required this.totalReviews,
    this.totalViews = 0,
    this.isFavorite = false,
    this.price,
    this.priceUnit,
    required this.createdAt,
  });

  /// Utility to convert Google Drive share links to direct viewable links.
  /// Uses lh3.googleusercontent.com which serves images directly without redirects.
  static String fixDriveUrl(String url) {
    String? fileId;

    // 1. Standard share link: drive.google.com/file/d/FILE_ID/...
    if (url.contains('drive.google.com/file/d/')) {
      final match = RegExp(r'drive\.google\.com/file/d/([^/?]+)').firstMatch(url);
      fileId = match?.group(1);
    }
    // 2. Old open link: drive.google.com/open?id=FILE_ID
    else if (url.contains('drive.google.com/open?id=')) {
      final match = RegExp(r'id=([^&]+)').firstMatch(url);
      fileId = match?.group(1);
    }
    // 3. Thumbnail link: drive.google.com/thumbnail?id=FILE_ID
    else if (url.contains('drive.google.com/thumbnail?id=')) {
      final match = RegExp(r'id=([^&]+)').firstMatch(url);
      fileId = match?.group(1);
    }
    // 4. UC export link: drive.google.com/uc?export=view&id=FILE_ID
    else if (url.contains('drive.google.com/uc?')) {
      final match = RegExp(r'id=([^&]+)').firstMatch(url);
      fileId = match?.group(1);
    }
    // 5. Already lh3 — extract ID and re-normalize
    else if (url.contains('lh3.googleusercontent.com/d/')) {
      final match = RegExp(r'lh3\.googleusercontent\.com/d/([^/?]+)').firstMatch(url);
      fileId = match?.group(1);
    }

    if (fileId != null) {
      return 'https://lh3.googleusercontent.com/d/$fileId';
    }
    return url;
  }

  static bool _parseBool(dynamic v, {bool fallback = false}) =>
      v == null ? fallback : (v is bool ? v : v != 0);

  factory Destination.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> json = doc.data() as Map<String, dynamic>;
    
    // Parse images: Firestore data shows images as an array with a single comma-separated string
    List<String> imagesList = [];
    if (json['images'] is List) {
      final rawImages = json['images'] as List;
      for (var item in rawImages) {
        if (item.toString().contains(',')) {
          // Handle comma separated string inside array
          imagesList.addAll(item.toString().split(',').map((e) => fixDriveUrl(e.trim())));
        } else {
          imagesList.add(fixDriveUrl(item.toString().trim()));
        }
      }
    }

    return Destination(
      id: doc.id,
      destinationId: json['destination_id'] ?? 0,
      destinationName: json['destination_name'] ?? '',
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      categoryIcon: json['category_icon'],
      difficultyLevel: json['difficulty_level'] ?? 'Medium',
      description: json['description'] ?? '',
      duration: json['duration'],
      distance: json['distance'],
      whatsappContact: json['whatsapp_contact'],
      locationLat: json['location_lat']?.toDouble(),
      locationLng: json['location_lng']?.toDouble(),
      address: json['address'],
      mapsUrl: json['maps_url'],
      isVerified: _parseBool(json['is_verified']),
      status: json['status'] ?? 'Open Now',
      images: imagesList,
      heroImage: imagesList.isNotEmpty ? imagesList.first : null,
      averageRating: (json['average_rating'] ?? 0.0).toDouble(),
      totalReviews: json['total_reviews'] ?? 0,
      totalViews: json['total_views'] ?? 0,
      isFavorite: false, // Will be updated by FavoritesService
      price: json['price']?.toDouble(),
      priceUnit: json['price_unit'],
      createdAt: json['created_at'] != null 
          ? (json['created_at'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  factory Destination.fromJson(Map<String, dynamic> json) {
    List<String> imagesList = [];
    if (json['images'] is List) {
      imagesList = (json['images'] as List).map((e) => fixDriveUrl(e.toString())).toList();
    } else if (json['image_url'] != null) {
      imagesList = [fixDriveUrl(json['image_url'])];
    }

    return Destination(
      id: json['id'] ?? '',
      destinationId: json['destination_id'] ?? 0,
      destinationName: json['destination_name'] ?? '',
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      categoryIcon: json['category_icon'],
      difficultyLevel: json['difficulty_level'] ?? 'Medium',
      description: json['description'] ?? '',
      duration: json['duration'],
      distance: json['distance'],
      whatsappContact: json['whatsapp_contact'],
      locationLat: json['location_lat']?.toDouble(),
      locationLng: json['location_lng']?.toDouble(),
      address: json['address'],
      mapsUrl: json['maps_url'],
      isVerified: _parseBool(json['is_verified']),
      status: json['status'] ?? 'Open Now',
      images: imagesList,
      heroImage: imagesList.isNotEmpty ? imagesList.first : null,
      averageRating: (json['average_rating'] ?? 0.0).toDouble(),
      totalReviews: json['total_reviews'] ?? 0,
      totalViews: json['total_views'] ?? 0,
      isFavorite: _parseBool(json['is_favorite']),
      price: json['price']?.toDouble(),
      priceUnit: json['price_unit'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'destination_id': destinationId,
      'destination_name': destinationName,
      'category_id': categoryId,
      'category_name': categoryName,
      'category_icon': categoryIcon,
      'difficulty_level': difficultyLevel,
      'description': description,
      'duration': duration,
      'distance': distance,
      'whatsapp_contact': whatsappContact,
      'location_lat': locationLat,
      'location_lng': locationLng,
      'address': address,
      'maps_url': mapsUrl,
      'is_verified': isVerified,
      'status': status,
      'images': images,
      'average_rating': averageRating,
      'total_reviews': totalReviews,
      'total_views': totalViews,
      'price': price,
      'price_unit': priceUnit,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  Destination copyWith({
    bool? isFavorite,
    int? totalReviews,
    double? averageRating,
  }) {
    return Destination(
      id: id,
      destinationId: destinationId,
      destinationName: destinationName,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryIcon: categoryIcon,
      difficultyLevel: difficultyLevel,
      description: description,
      duration: duration,
      distance: distance,
      whatsappContact: whatsappContact,
      locationLat: locationLat,
      locationLng: locationLng,
      address: address,
      mapsUrl: mapsUrl,
      isVerified: isVerified,
      status: status,
      images: images,
      heroImage: heroImage,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      totalViews: totalViews,
      isFavorite: isFavorite ?? this.isFavorite,
      price: price,
      priceUnit: priceUnit,
      createdAt: createdAt,
    );
  }
}
