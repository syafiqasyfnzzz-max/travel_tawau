class Category {
  final int categoryId;
  final String categoryName;
  final String? categoryIcon;
  final String? description;
  final int? destinationCount;

  Category({
    required this.categoryId,
    required this.categoryName,
    this.categoryIcon,
    this.description,
    this.destinationCount,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'] ?? json['categoryId'] ?? 0,
      categoryName: json['category_name'] ?? json['categoryName'] ?? '',
      categoryIcon: json['category_icon'] ?? json['categoryIcon'],
      description: json['description'],
      destinationCount: json['destination_count'] ?? json['destinationCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'category_icon': categoryIcon,
      'description': description,
      'destination_count': destinationCount,
    };
  }
}
