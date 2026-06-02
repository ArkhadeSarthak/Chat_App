import 'api_service.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
import '../constants/app_constants.dart';

/// Authentication Service
/// 
/// Handles all authentication-related API calls including
/// login, register, logout, and token management.

class AuthService {
  final ApiService _apiService = ApiService();

  /// Login user
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        AppConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return AuthResponse.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? AppConstants.authenticationErrorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Register new user
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final response = await _apiService.post(
        AppConstants.registerEndpoint,
        data: {
          'name': name,
          'email': email,
          'password': password,
          if (phone != null) 'phone': phone,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return AuthResponse.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? AppConstants.authenticationErrorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _apiService.post(AppConstants.logoutEndpoint);
    } catch (e) {
      // Even if API call fails, clear local storage
      rethrow;
    }
  }

  /// Get current user profile
  Future<User> getCurrentUser() async {
    try {
      final response = await _apiService.get(AppConstants.userProfileEndpoint);

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get user profile');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Update user profile
  Future<User> updateProfile({
    String? name,
    String? phone,
    String? about,
    String? status,
  }) async {
    try {
      final response = await _apiService.put(
        AppConstants.updateProfileEndpoint,
        data: {
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (about != null) 'about': about,
          if (status != null) 'status': status,
        },
      );

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _apiService.post(
        '${AppConstants.authEndpoint}/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(response.data['message'] ?? 'Failed to change password');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Request password reset
  Future<void> forgotPassword(String email) async {
    try {
      final response = await _apiService.post(
        '${AppConstants.authEndpoint}/forgot-password',
        data: {'email': email},
      );

      if (response.statusCode != 200) {
        throw Exception(response.data['message'] ?? 'Failed to request password reset');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Reset password with token
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await _apiService.post(
        '${AppConstants.authEndpoint}/reset-password',
        data: {
          'token': token,
          'newPassword': newPassword,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(response.data['message'] ?? 'Failed to reset password');
      }
    } catch (e) {
      rethrow;
    }
  }
}
