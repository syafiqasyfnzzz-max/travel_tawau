import 'package:flutter/material.dart';
import 'package:travel_tawau/models/user.dart';
import 'package:travel_tawau/services/auth_service.dart';
import 'package:travel_tawau/services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();

  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Check authentication status on app start
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        _user = await _authService.getCurrentUser();
        _token = await _authService.getToken();
      } else {
        _user = null;
        _token = null;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Login
  Future<Map<String, dynamic>> login(String email, String password, String role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(email, password, role);
      if (result['success'] == true) {
        _user = result['user'];
        _token = result['token'];
        
        // Save token or status if needed in storage
        await _storageService.writeSecure('auth_token', _token!);
      } else {
        _errorMessage = result['message'];
      }
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Register
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        role: role,
      );
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Logout
  Future<void> logout() async {
    await _authService.logout();
    await _storageService.deleteSecure('auth_token');
    _user = null;
    _token = null;
    notifyListeners();
  }

  /// Forgot Password
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.forgotPassword(email);
    _isLoading = false;
    notifyListeners();
    return result;
  }

  /// Reset Password
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    _isLoading = true;
    notifyListeners();
    final result = await _authService.resetPassword(
      token: token,
      newPassword: newPassword,
    );
    _isLoading = false;
    notifyListeners();
    return result;
  }

  /// Update Profile
  Future<Map<String, dynamic>> updateProfile({
    required String uid,
    String? fullName,
    String? phoneNumber,
    String? profilePicturePath,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    final result = await _authService.updateProfile(
      uid: uid,
      fullName: fullName,
      phoneNumber: phoneNumber,
      profilePicturePath: profilePicturePath,
    );

    if (result['success'] == true) {
      // Refresh current user data
      _user = await _authService.getCurrentUser();
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}