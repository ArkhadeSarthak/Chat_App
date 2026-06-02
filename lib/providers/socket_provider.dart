import 'package:flutter/foundation.dart';
import '../socket/socket_service.dart';

/// Socket Provider
/// 
/// Manages socket connection state and provides socket service
/// to the application using Provider pattern.

class SocketProvider with ChangeNotifier {
  final SocketService _socketService = SocketService();

  bool _isConnected = false;
  String? _errorMessage;

  // Getters
  bool get isConnected => _isConnected;
  String? get errorMessage => _errorMessage;
  SocketService get socketService => _socketService;

  /// Initialize socket provider
  Future<void> init() async {
    await _socketService.init();
    
    // Listen to connection changes
    _socketService.onConnectionChange.listen((isConnected) {
      _isConnected = isConnected;
      notifyListeners();
    });

    // Listen to errors
    _socketService.onError.listen((error) {
      _errorMessage = error;
      notifyListeners();
    });
  }

  /// Connect to socket
  void connect() {
    _socketService.connect();
  }

  /// Disconnect from socket
  void disconnect() {
    _socketService.disconnect();
  }

  /// Join a room
  void joinRoom(String chatId) {
    _socketService.joinRoom(chatId);
  }

  /// Leave a room
  void leaveRoom(String chatId) {
    _socketService.leaveRoom(chatId);
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _socketService.dispose();
    super.dispose();
  }
}
