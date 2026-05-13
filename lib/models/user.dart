
class User {
  final String? uid;
  final int userId;
  final String email;
  final String fullName;
  final String role;
  final String? phoneNumber;
  final String? profilePicture;
  final DateTime createdAt;
  final bool isActive;

  User({
    this.uid,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    this.phoneNumber,
    this.profilePicture,
    required this.createdAt,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      uid: json['uid'],
      userId: json['user_id'] ?? json['userId'] ?? 0,
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      role: json['role'] ?? 'tourist',
      phoneNumber: json['phone_number'] ?? json['phoneNumber'],
      profilePicture: json['profile_picture'] ?? json['profilePicture'],
      createdAt: json['created_at'] != null 
          ? (json['created_at'] is String 
              ? DateTime.parse(json['created_at']) 
              : (json['created_at'] as dynamic).toDate())
          : DateTime.now(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'user_id': userId,
      'email': email,
      'full_name': fullName,
      'role': role,
      'phone_number': phoneNumber,
      'profile_picture': profilePicture,
      'created_at': createdAt.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  bool get isAdmin => role.toLowerCase() == 'admin';
}