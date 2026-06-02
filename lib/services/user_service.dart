import 'api_service.dart';
import '../models/user.dart';
import '../constants/app_constants.dart';

/// User Service
/// 
/// Handles all user-related API calls including
/// searching users, getting user profiles, etc.

class UserService {
  final ApiService _apiService = ApiService();

  /// Search users by name or email
  Future<List<User>> searchUsers({
    required String query,
    int page = 1,
    int limit = AppConstants.defaultPageSize,
  }) async {
    try {
      final response = await _apiService.get(
        AppConstants.searchUsersEndpoint,
        queryParameters: {
          'query': query,
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to search users');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Get user by ID
  Future<User> getUserById(String userId) async {
    try {
      final response = await _apiService.get(
        '${AppConstants.usersEndpoint}/$userId',
      );

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get user');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Get user profile
  Future<User> getUserProfile() async {
    try {
      final response = await _apiService.get(AppConstants.userProfileEndpoint);

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get profile');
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

  /// Update profile picture
  Future<User> updateProfilePicture(String imageUrl) async {
    try {
      final response = await _apiService.put(
        AppConstants.updateProfileEndpoint,
        data: {'profilePicture': imageUrl},
      );

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to update profile picture');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      final response = await _apiService.delete(
        '${AppConstants.usersEndpoint}/account',
      );

      if (response.statusCode != 200) {
        throw Exception(response.data['message'] ?? 'Failed to delete account');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Block user
  Future<void> blockUser(String userId) async {
    try {
      await _apiService.post('${AppConstants.usersEndpoint}/$userId/block');
    } catch (e) {
      rethrow;
    }
  }

  /// Unblock user
  Future<void> unblockUser(String userId) async {
    try {
      await _apiService.post('${AppConstants.usersEndpoint}/$userId/unblock');
    } catch (e) {
      rethrow;
    }
  }

  /// Get blocked users
  Future<List<User>> getBlockedUsers() async {
    try {
      final response = await _apiService.get('${AppConstants.usersEndpoint}/blocked');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get blocked users');
      }
    } catch (e) {
      rethrow;
    }
  }
}
