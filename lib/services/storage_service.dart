import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert';

/// Storage Service for handling local data persistence
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late SharedPreferences _prefs;
  // flutter_secure_storage doesn't support web — use SharedPreferences as fallback
  final _secureStorage = kIsWeb ? null : const FlutterSecureStorage();

  /// Initialize storage
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Secure Storage (for sensitive data like tokens)
  // On web, falls back to regular SharedPreferences
  Future<void> writeSecure(String key, String value) async {
    if (kIsWeb || _secureStorage == null) {
      await _prefs.setString('secure_$key', value);
    } else {
      await _secureStorage!.write(key: key, value: value);
    }
  }

  Future<String?> readSecure(String key) async {
    if (kIsWeb || _secureStorage == null) {
      return _prefs.getString('secure_$key');
    }
    return await _secureStorage!.read(key: key);
  }

  Future<void> deleteSecure(String key) async {
    if (kIsWeb || _secureStorage == null) {
      await _prefs.remove('secure_$key');
    } else {
      await _secureStorage!.delete(key: key);
    }
  }

  Future<void> clearSecure() async {
    if (kIsWeb || _secureStorage == null) {
      final keys = _prefs.getKeys().where((k) => k.startsWith('secure_'));
      for (final key in keys) {
        await _prefs.remove(key);
      }
    } else {
      await _secureStorage!.deleteAll();
    }
  }

  // Regular Storage
  Future<bool> setString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<bool> setBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  Future<bool> setInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  Future<bool> setDouble(String key, double value) async {
    return await _prefs.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  Future<bool> setObject(String key, Map<String, dynamic> value) async {
    return await _prefs.setString(key, jsonEncode(value));
  }

  Map<String, dynamic>? getObject(String key) {
    final str = _prefs.getString(key);
    if (str == null) return null;
    return jsonDecode(str);
  }

  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  Future<bool> clear() async {
    return await _prefs.clear();
  }

  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }
}
