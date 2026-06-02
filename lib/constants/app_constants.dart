/// Application-wide constants
/// 
/// This file contains all the constant values used throughout the application
/// including API endpoints, storage keys, and configuration values.
library;

class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // API Configuration
  static const String baseUrl = 'http://10.0.2.2:5000';
  static const String socketUrl = 'http://10.0.2.2:5000';
  static const String apiVersion = '/api/v1';
  
  // API Endpoints
  static const String authEndpoint = '/auth';
  static const String loginEndpoint = '$authEndpoint/login';
  static const String registerEndpoint = '$authEndpoint/register';
  static const String logoutEndpoint = '$authEndpoint/logout';
  static const String refreshTokenEndpoint = '$authEndpoint/refresh';
  
  static const String usersEndpoint = '/users';
  static const String userProfileEndpoint = '$usersEndpoint/profile';
  static const String updateProfileEndpoint = '$usersEndpoint/update';
  static const String searchUsersEndpoint = '$usersEndpoint/search';
  
  static const String chatsEndpoint = '/chats';
  static const String chatListEndpoint = '$chatsEndpoint/list';
  static const String chatMessagesEndpoint = '$chatsEndpoint/messages';
  static const String sendMessageEndpoint = '$chatsEndpoint/send';
  static const String markAsReadEndpoint = '$chatsEndpoint/read';
  
  static const String uploadEndpoint = '/upload';
  static const String uploadImageEndpoint = '$uploadEndpoint/image';
  static const String uploadFileEndpoint = '$uploadEndpoint/file';
  static const String uploadVoiceEndpoint = '$uploadEndpoint/voice';
  
  // Socket Events
  static const String socketConnect = 'connect';
  static const String socketDisconnect = 'disconnect';
  static const String socketError = 'error';
  static const String socketReconnect = 'reconnect';
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'MMM dd, yyyy HH:mm';
  
  // Date Labels
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  
  static const String joinRoom = 'join_room';
  static const String leaveRoom = 'leave_room';
  static const String sendMessage = 'send_message';
  static const String receiveMessage = 'receive_message';
  static const String typingStart = 'typing_start';
  static const String typingStop = 'typing_stop';
  static const String messageRead = 'message_read';
  static const String userOnline = 'user_online';
  static const String userOffline = 'user_offline';
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String notificationKey = 'notifications_enabled';
  
  // Time Constants
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int socketReconnectDelay = 5000; // 5 seconds
  static const int typingIndicatorDelay = 3000; // 3 seconds
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;
  
  // File Size Limits (in bytes)
  static const int maxImageSize = 10 * 1024 * 1024; // 10MB
  static const int maxFileSize = 50 * 1024 * 1024; // 50MB
  static const int maxVoiceDuration = 60; // 60 seconds
  
  // UI Constants
  static const double borderRadius = 12.0;
  static const double smallBorderRadius = 8.0;
  static const double largeBorderRadius = 16.0;
  static const double messageBorderRadius = 18.0;
  
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  
  static const double defaultSpacing = 16.0;
  static const double smallSpacing = 8.0;
  static const double largeSpacing = 24.0;
  
  // Animation Durations
  static const int fastAnimation = 200; // milliseconds
  static const int normalAnimation = 300; // milliseconds
  static const int slowAnimation = 500; // milliseconds
  
  // Message Types
  static const String messageTypeText = 'text';
  static const String messageTypeImage = 'image';
  static const String messageTypeFile = 'file';
  static const String messageTypeVoice = 'voice';
  static const String messageTypeVideo = 'video';
  
  // Chat Types
  static const String chatTypeDirect = 'direct';
  static const String chatTypeGroup = 'group';
  
  // Error Messages
  static const String networkErrorMessage = 'Network error. Please check your connection.';
  static const String serverErrorMessage = 'Server error. Please try again later.';
  static const String authenticationErrorMessage = 'Authentication failed. Please login again.';
  static const String validationErrorMessage = 'Invalid input. Please check your data.';
  static const String fileUploadErrorMessage = 'Failed to upload file. Please try again.';
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  
  // Success Messages
  static const String loginSuccessMessage = 'Login successful';
  static const String registrationSuccessMessage = 'Registration successful';
  static const String logoutSuccessMessage = 'Logged out successfully';
  static const String profileUpdateSuccessMessage = 'Profile updated successfully';
  static const String messageSentSuccessMessage = 'Message sent';
  static const String fileUploadSuccessMessage = 'File uploaded successfully';
}
