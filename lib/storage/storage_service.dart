import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Storage Service
/// 
/// Handles secure storage of sensitive data like JWT tokens
/// and non-sensitive data using SharedPreferences.

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;

  StorageService._internal();

  // Secure storage for sensitive data (tokens)
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  // SharedPreferences for non-sensitive data
  SharedPreferences? _prefs;

  /// Initialize the storage service
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Ensure SharedPreferences is initialized
  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ==================== Token Management ====================

  /// Save JWT token
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: AppConstants.tokenKey, value: token);
  }

  /// Get JWT token
  Future<String?> getToken() async {
    return await _secureStorage.read(key: AppConstants.tokenKey);
  }

  /// Check if token exists
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Remove JWT token
  Future<void> removeToken() async {
    await _secureStorage.delete(key: AppConstants.tokenKey);
  }

  /// Save refresh token
  Future<void> saveRefreshToken(String refreshToken) async {
    await _secureStorage.write(
      key: AppConstants.refreshTokenKey,
      value: refreshToken,
    );
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: AppConstants.refreshTokenKey);
  }

  /// Remove refresh token
  Future<void> removeRefreshToken() async {
    await _secureStorage.delete(key: AppConstants.refreshTokenKey);
  }

  /// Clear all tokens
  Future<void> clearTokens() async {
    await removeToken();
    await removeRefreshToken();
  }

  // ==================== User Data Management ====================

  /// Save user ID
  Future<void> saveUserId(String userId) async {
    await prefs.setString(AppConstants.userIdKey, userId);
  }

  /// Get user ID
  String? getUserId() {
    return prefs.getString(AppConstants.userIdKey);
  }

  /// Remove user ID
  Future<void> removeUserId() async {
    await prefs.remove(AppConstants.userIdKey);
  }

  /// Save user data as JSON
  Future<void> saveUserData(String userDataJson) async {
    await prefs.setString(AppConstants.userDataKey, userDataJson);
  }

  /// Get user data as JSON
  String? getUserData() {
    return prefs.getString(AppConstants.userDataKey);
  }

  /// Remove user data
  Future<void> removeUserData() async {
    await prefs.remove(AppConstants.userDataKey);
  }

  // ==================== Theme Management ====================

  /// Save theme mode
  Future<void> saveThemeMode(String themeMode) async {
    await prefs.setString(AppConstants.themeKey, themeMode);
  }

  /// Get theme mode
  String? getThemeMode() {
    return prefs.getString(AppConstants.themeKey);
  }

  /// Remove theme mode
  Future<void> removeThemeMode() async {
    await prefs.remove(AppConstants.themeKey);
  }

  // ==================== Language Management ====================

  /// Save language
  Future<void> saveLanguage(String language) async {
    await prefs.setString(AppConstants.languageKey, language);
  }

  /// Get language
  String? getLanguage() {
    return prefs.getString(AppConstants.languageKey);
  }

  /// Remove language
  Future<void> removeLanguage() async {
    await prefs.remove(AppConstants.languageKey);
  }

  // ==================== Notification Settings ====================

  /// Save notification preference
  Future<void> saveNotificationEnabled(bool enabled) async {
    await prefs.setBool(AppConstants.notificationKey, enabled);
  }

  /// Get notification preference
  bool? getNotificationEnabled() {
    return prefs.getBool(AppConstants.notificationKey);
  }

  /// Remove notification preference
  Future<void> removeNotificationEnabled() async {
    await prefs.remove(AppConstants.notificationKey);
  }

  // ==================== General Storage ====================

  /// Save any key-value pair (non-sensitive)
  Future<void> saveString(String key, String value) async {
    await prefs.setString(key, value);
  }

  /// Get string value
  String? getString(String key) {
    return prefs.getString(key);
  }

  /// Save boolean value
  Future<void> saveBool(String key, bool value) async {
    await prefs.setBool(key, value);
  }

  /// Get boolean value
  bool? getBool(String key) {
    return prefs.getBool(key);
  }

  /// Save integer value
  Future<void> saveInt(String key, int value) async {
    await prefs.setInt(key, value);
  }

  /// Get integer value
  int? getInt(String key) {
    return prefs.getInt(key);
  }

  /// Remove any key
  Future<void> remove(String key) async {
    await prefs.remove(key);
    await _secureStorage.delete(key: key);
  }

  /// Clear all data (both secure and non-secure)
  Future<void> clearAll() async {
    await prefs.clear();
    await _secureStorage.deleteAll();
  }

  /// Clear all non-secure data only
  Future<void> clearNonSecure() async {
    await prefs.clear();
  }

  /// Clear all secure data only
  Future<void> clearSecure() async {
    await _secureStorage.deleteAll();
  }
}
