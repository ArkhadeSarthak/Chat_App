import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/app_constants.dart';
import '../storage/storage_service.dart';
import '../models/message.dart';
import '../models/typing_indicator.dart';

/// Socket Service
/// 
/// Handles real-time communication using Socket.IO
/// Manages connection, events, and reconnection logic.

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  SocketService._internal();

  IO.Socket? _socket;
  final StorageService _storage = StorageService();
  bool _isConnected = false;
  Timer? _typingTimer;
  String? _currentChatId;

  // Stream controllers for events
  final _messageController = StreamController<Message>.broadcast();
  final _typingController = StreamController<TypingIndicator>.broadcast();
  final _onlineController = StreamController<Map<String, dynamic>>.broadcast();
  final _offlineController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  // Getters for streams
  Stream<Message> get onMessage => _messageController.stream;
  Stream<TypingIndicator> get onTyping => _typingController.stream;
  Stream<Map<String, dynamic>> get onUserOnline => _onlineController.stream;
  Stream<Map<String, dynamic>> get onUserOffline => _offlineController.stream;
  Stream<bool> get onConnectionChange => _connectionController.stream;
  Stream<String> get onError => _errorController.stream;

  bool get isConnected => _isConnected;

  /// Initialize socket connection
  Future<void> init() async {
    if (_socket != null && _socket!.connected) {
      return;
    }

    final token = await _storage.getToken();
    if (token == null || token.isEmpty) {
      return;
    }

    try {
      _socket = IO.io(
        AppConstants.socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .setAuth({'token': token})
            .build(),
      );

      _setupSocketListeners();
    } catch (e) {
      _errorController.add('Socket initialization failed: $e');
    }
  }

  /// Setup socket event listeners
  void _setupSocketListeners() {
    if (_socket == null) return;

    _socket!.onConnect((_) {
      _isConnected = true;
      _connectionController.add(true);
      print('Socket connected');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      _connectionController.add(false);
      print('Socket disconnected');
    });

    _socket!.onError((error) {
      _errorController.add('Socket error: $error');
      print('Socket error: $error');
    });

    _socket!.onReconnect((_) {
      print('Socket reconnected');
    });

    _socket!.on(AppConstants.receiveMessage, (data) {
      try {
        final message = Message.fromJson(data);
        _messageController.add(message);
      } catch (e) {
        print('Error parsing message: $e');
      }
    });

    _socket!.on(AppConstants.typingStart, (data) {
      try {
        final typing = TypingIndicator.fromJson(data);
        _typingController.add(typing);
      } catch (e) {
        print('Error parsing typing indicator: $e');
      }
    });

    _socket!.on(AppConstants.typingStop, (data) {
      try {
        final typing = TypingIndicator.fromJson(data);
        _typingController.add(typing);
      } catch (e) {
        print('Error parsing typing indicator: $e');
      }
    });

    _socket!.on(AppConstants.userOnline, (data) {
      _onlineController.add(data);
    });

    _socket!.on(AppConstants.userOffline, (data) {
      _offlineController.add(data);
    });

    _socket!.on(AppConstants.messageRead, (data) {
      // Handle message read receipt
      print('Message read: $data');
    });
  }

  /// Connect to socket
  void connect() {
    if (_socket != null) {
      _socket!.connect();
    }
  }

  /// Disconnect from socket
  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _isConnected = false;
    }
  }

  /// Join a chat room
  void joinRoom(String chatId) {
    if (_socket != null && _isConnected) {
      _socket!.emit(AppConstants.joinRoom, {'chatId': chatId});
      _currentChatId = chatId;
    }
  }

  /// Leave a chat room
  void leaveRoom(String chatId) {
    if (_socket != null && _isConnected) {
      _socket!.emit(AppConstants.leaveRoom, {'chatId': chatId});
      if (_currentChatId == chatId) {
        _currentChatId = null;
      }
    }
  }

  /// Send message through socket
  void sendMessage(Message message) {
    if (_socket != null && _isConnected) {
      _socket!.emit(AppConstants.sendMessage, message.toJson());
    }
  }

  /// Start typing indicator
  void startTyping(String chatId, String userId, String userName) {
    if (_socket != null && _isConnected) {
      _socket!.emit(AppConstants.typingStart, {
        'chatId': chatId,
        'userId': userId,
        'userName': userName,
        'isTyping': true,
        'timestamp': DateTime.now().toIso8601String(),
      });

      // Auto-stop typing after delay
      _typingTimer?.cancel();
      _typingTimer = Timer(
        Duration(milliseconds: AppConstants.typingIndicatorDelay),
        () => stopTyping(chatId, userId, userName),
      );
    }
  }

  /// Stop typing indicator
  void stopTyping(String chatId, String userId, String userName) {
    if (_socket != null && _isConnected) {
      _socket!.emit(AppConstants.typingStop, {
        'chatId': chatId,
        'userId': userId,
        'userName': userName,
        'isTyping': false,
        'timestamp': DateTime.now().toIso8601String(),
      });
      _typingTimer?.cancel();
    }
  }

  /// Mark message as read
  void markAsRead(String chatId, String messageId) {
    if (_socket != null && _isConnected) {
      _socket!.emit(AppConstants.messageRead, {
        'chatId': chatId,
        'messageId': messageId,
      });
    }
  }

  /// Emit custom event
  void emitEvent(String event, dynamic data) {
    if (_socket != null && _isConnected) {
      _socket!.emit(event, data);
    }
  }

  /// Listen to custom event
  void onEvent(String event, Function(dynamic) callback) {
    if (_socket != null) {
      _socket!.on(event, callback);
    }
  }

  /// Remove event listener
  void offEvent(String event) {
    if (_socket != null) {
      _socket!.off(event);
    }
  }

  /// Dispose resources
  void dispose() {
    _typingTimer?.cancel();
    _messageController.close();
    _typingController.close();
    _onlineController.close();
    _offlineController.close();
    _connectionController.close();
    _errorController.close();
    disconnect();
  }
}
