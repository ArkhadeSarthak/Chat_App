import 'package:dio/dio.dart';
import 'api_service.dart';
import '../constants/app_constants.dart';

/// Upload Service
/// 
/// Handles all file upload operations including
/// images, files, and voice messages.

class UploadService {
  final ApiService _apiService = ApiService();

  /// Upload image
  Future<String> uploadImage({
    required String filePath,
    String? fileName,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        AppConstants.uploadImageEndpoint,
        filePath,
        fileName: fileName,
        onSendProgress: onSendProgress,
      );

      if (response.statusCode == 200) {
        return response.data['url'] ?? response.data['fileUrl'];
      } else {
        throw Exception(response.data['message'] ?? AppConstants.fileUploadErrorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Upload file
  Future<String> uploadFile({
    required String filePath,
    String? fileName,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        AppConstants.uploadFileEndpoint,
        filePath,
        fileName: fileName,
        onSendProgress: onSendProgress,
      );

      if (response.statusCode == 200) {
        return response.data['url'] ?? response.data['fileUrl'];
      } else {
        throw Exception(response.data['message'] ?? AppConstants.fileUploadErrorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Upload voice message
  Future<String> uploadVoice({
    required String filePath,
    String? fileName,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        AppConstants.uploadVoiceEndpoint,
        filePath,
        fileName: fileName,
        onSendProgress: onSendProgress,
      );

      if (response.statusCode == 200) {
        return response.data['url'] ?? response.data['fileUrl'];
      } else {
        throw Exception(response.data['message'] ?? AppConstants.fileUploadErrorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Upload multiple files
  Future<List<String>> uploadMultipleFiles({
    required List<String> filePaths,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final List<String> urls = [];
      
      for (int i = 0; i < filePaths.length; i++) {
        final url = await uploadFile(
          filePath: filePaths[i],
          onSendProgress: onSendProgress,
        );
        urls.add(url);
      }

      return urls;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete file
  Future<void> deleteFile(String fileUrl) async {
    try {
      await _apiService.delete(
        AppConstants.uploadEndpoint,
        data: {'fileUrl': fileUrl},
      );
    } catch (e) {
      rethrow;
    }
  }
}
