import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> login(String email, String password, String role) async {
    try {
      fb.UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (result.user != null) {
        DocumentSnapshot doc = await _db.collection('users').doc(result.user!.uid).get();
        if (!doc.exists) return {'success': false, 'message': 'Profile not found in database.'};

        final data = doc.data() as Map<String, dynamic>;
        
        // Match your Model: userId is int, but Firebase UID is String.
        int numericId = data['user_id'] ?? result.user!.uid.hashCode;

        User currentUser = User(
          uid: result.user!.uid,
          userId: numericId,
          email: result.user!.email!,
          fullName: data['full_name'] ?? data['fullName'] ?? 'User',
          role: data['role'] ?? 'tourist',
          phoneNumber: data['phone_number'] ?? data['phoneNumber'],
          profilePicture: data['profile_picture'] ?? data['profilePicture'],
          isActive: data['is_active'] ?? true,
          createdAt: data['created_at'] != null 
              ? (data['created_at'] as Timestamp).toDate() 
              : DateTime.now(),
        );

        if (currentUser.role.toLowerCase() != role.toLowerCase()) {
          return {'success': false, 'message': 'Incorrect role selected.'};
        }

        return {'success': true, 'user': currentUser, 'token': await result.user!.getIdToken()};
      }
      return {'success': false, 'message': 'Login failed.'};
    } on fb.FirebaseAuthException catch (e) {
      return {'success': false, 'message': e.message ?? 'Auth Error'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Necessary methods for your AuthProvider
  Future<bool> isLoggedIn() async => _auth.currentUser != null;
  Future<String?> getToken() async => await _auth.currentUser?.getIdToken();
  Future<void> logout() async => await _auth.signOut();
  Future<User?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;
    
    final data = doc.data() as Map<String, dynamic>;
    return User.fromJson({...data, 'uid': user.uid});
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    required String role,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      
      if (cred.user != null) {
        final data = {
          'full_name': fullName,
          'email': email,
          'phone_number': phoneNumber,
          'role': role,
          'is_active': true,
          'created_at': FieldValue.serverTimestamp(),
          'user_id': cred.user!.uid.hashCode, // Legacy int support
        };
        
        await _db.collection('users').doc(cred.user!.uid).set(data);
        return {'success': true, 'message': 'Registration successful'};
      }
      return {'success': false, 'message': 'Registration failed'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String uid,
    String? fullName,
    String? phoneNumber,
    String? profilePicturePath,
  }) async {
    try {
      final data = {
        if (fullName != null) 'full_name': fullName,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (profilePicturePath != null) 'profile_picture': profilePicturePath,
      };
      
      await _db.collection('users').doc(uid).update(data);
      return {'success': true, 'message': 'Profile updated successfully'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return {'success': true, 'message': 'Password reset link sent to your email'};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    // Note: Firebase reset is usually handled via link, but we keep the placeholder if needed
    return {'success': false, 'message': 'Reset password via app is not supported by Firebase Auth directly. Please use the link sent to your email.'};
  }
}