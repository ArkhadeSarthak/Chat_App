import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../storage/storage_service.dart';

/// Auth Provider
/// 
/// Manages authentication state including login, register, logout,
/// and user session persistence using Provider pattern.

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storage = StorageService();

  User? _user;
  AuthResponse? _authResponse;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  User? get user => _user;
  AuthResponse? get authResponse => _authResponse;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  String? get token => _authResponse?.token;

  /// Initialize auth provider - check for existing session
  Future<void> init() async {
    await _storage.init();
    final hasToken = await _storage.hasToken();
    
    if (hasToken) {
      try {
        final userData = _storage.getUserData();
        if (userData != null) {
          _user = User.fromJson(jsonDecode(userData));
          _authResponse = AuthResponse(
            user: _user!,
            token: await _storage.getToken() ?? '',
            refreshToken: await _storage.getRefreshToken() ?? '',
          );
          notifyListeners();
        }
      } catch (e) {
        // If there's an error loading user data, clear the session
        await clearSession();
      }
    }
  }

  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _authResponse = await _authService.login(email: email, password: password);
      _user = _authResponse!.user;

      // Save to storage
      await _storage.saveToken(_authResponse!.token);
      await _storage.saveRefreshToken(_authResponse!.refreshToken);
      await _storage.saveUserId(_user!.id);
      await _storage.saveUserData(jsonEncode(_user!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Register new user
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _authResponse = await _authService.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      _user = _authResponse!.user;

      // Save to storage
      await _storage.saveToken(_authResponse!.token);
      await _storage.saveRefreshToken(_authResponse!.refreshToken);
      await _storage.saveUserId(_user!.id);
      await _storage.saveUserData(jsonEncode(_user!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      await clearSession();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear user session
  Future<void> clearSession() async {
    _user = null;
    _authResponse = null;
    _errorMessage = null;
    await _storage.clearTokens();
    await _storage.removeUserId();
    await _storage.removeUserData();
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? name,
    String? phone,
    String? about,
    String? status,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedUser = await _authService.updateProfile(
        name: name,
        phone: phone,
        about: about,
        status: status,
      );
      _user = updatedUser;
      await _storage.saveUserData(jsonEncode(_user!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Refresh user data from server
  Future<void> refreshUserData() async {
    try {
      final userData = await _authService.getCurrentUser();
      _user = userData;
      await _storage.saveUserData(jsonEncode(_user!.toJson()));
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
