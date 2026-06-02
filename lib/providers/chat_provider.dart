import 'package:flutter/foundation.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../models/typing_indicator.dart';
import '../services/chat_service.dart';
import '../socket/socket_service.dart';

/// Chat Provider
/// 
/// Manages chat state including chat list, messages, typing indicators,
/// and real-time updates using Provider pattern.

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();
  final SocketService _socketService = SocketService();

  List<Chat> _chats = [];
  List<Message> _messages = [];
  final Map<String, TypingIndicator> _typingIndicators = {};
  Chat? _currentChat;
  bool _isLoading = false;
  bool _isLoadingMessages = false;
  String? _errorMessage;

  // Getters
  List<Chat> get chats => _chats;
  List<Message> get messages => _messages;
  Map<String, TypingIndicator> get typingIndicators => _typingIndicators;
  Chat? get currentChat => _currentChat;
  bool get isLoading => _isLoading;
  bool get isLoadingMessages => _isLoadingMessages;
  String? get errorMessage => _errorMessage;

  /// Initialize chat provider
  Future<void> init() async {
    await _socketService.init();
    _setupSocketListeners();
  }

  /// Setup socket listeners for real-time updates
  void _setupSocketListeners() {
    _socketService.onMessage.listen((message) {
      _handleIncomingMessage(message);
    });

    _socketService.onTyping.listen((typing) {
      _handleTypingIndicator(typing);
    });

    _socketService.onConnectionChange.listen((isConnected) {
      if (isConnected && _currentChat != null) {
        _socketService.joinRoom(_currentChat!.id);
      }
    });
  }

  /// Load all chats
  Future<void> loadChats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _chats = await _chatService.getChats();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Load messages for a specific chat
  Future<void> loadMessages(String chatId, {int page = 1}) async {
    _isLoadingMessages = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newMessages = await _chatService.getMessages(
        chatId: chatId,
        page: page,
      );
      
      if (page == 1) {
        _messages = newMessages;
      } else {
        _messages = [...newMessages, ..._messages];
      }
      
      _isLoadingMessages = false;
      notifyListeners();
    } catch (e) {
      _isLoadingMessages = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Select a chat and join its room
  Future<void> selectChat(Chat chat) async {
    // Leave previous room if any
    if (_currentChat != null) {
      _socketService.leaveRoom(_currentChat!.id);
    }

    _currentChat = chat;
    notifyListeners();

    // Join new room
    if (_socketService.isConnected) {
      _socketService.joinRoom(chat.id);
    }

    // Load messages
    await loadMessages(chat.id);
  }

  /// Send a message
  Future<bool> sendMessage({
    required String content,
    MessageType type = MessageType.text,
    String? mediaUrl,
    String? fileName,
    int? fileSize,
    int? duration,
  }) async {
    if (_currentChat == null) return false;

    try {
      // Create optimistic message
      final optimisticMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chatId: _currentChat!.id,
        senderId: '', // Will be filled by auth provider
        receiverId: '',
        type: type,
        content: content,
        mediaUrl: mediaUrl,
        fileName: fileName,
        fileSize: fileSize,
        duration: duration,
        createdAt: DateTime.now(),
        status: MessageStatus.sending,
      );

      // Add to messages list optimistically
      _messages.add(optimisticMessage);
      notifyListeners();

      // Send through socket
      _socketService.sendMessage(optimisticMessage);

      // Also send through API for persistence
      final sentMessage = await _chatService.sendMessage(
        chatId: _currentChat!.id,
        content: content,
        type: type,
        mediaUrl: mediaUrl,
        fileName: fileName,
        fileSize: fileSize,
        duration: duration,
      );

      // Update message with server response
      final index = _messages.indexWhere((m) => m.id == optimisticMessage.id);
      if (index != -1) {
        _messages[index] = sentMessage;
        notifyListeners();
      }

      // Update last message in chat list
      _updateChatLastMessage(sentMessage);

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Handle incoming message from socket
  void _handleIncomingMessage(Message message) {
    // Add to messages if it's for current chat
    if (_currentChat != null && message.chatId == _currentChat!.id) {
      _messages.add(message);
      notifyListeners();
    }

    // Update chat list
    _updateChatLastMessage(message);
  }

  /// Update chat's last message
  void _updateChatLastMessage(Message message) {
    final chatIndex = _chats.indexWhere((c) => c.id == message.chatId);
    if (chatIndex != -1) {
      final chat = _chats[chatIndex];
      _chats.removeAt(chatIndex);
      _chats.insert(0, chat.copyWith(lastMessage: message));
      notifyListeners();
    }
  }

  /// Mark messages as read
  Future<void> markAsRead({String? messageId}) async {
    if (_currentChat == null) return;

    try {
      await _chatService.markAsRead(
        chatId: _currentChat!.id,
        messageId: messageId,
      );
      
      if (messageId != null) {
        final index = _messages.indexWhere((m) => m.id == messageId);
        if (index != -1) {
          _messages[index] = _messages[index].copyWith(isRead: true);
          notifyListeners();
        }
      } else {
        // Mark all as read
        _messages = _messages.map((m) => m.copyWith(isRead: true)).toList();
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Handle typing indicator
  void _handleTypingIndicator(TypingIndicator typing) {
    if (typing.isTyping) {
      _typingIndicators[typing.userId] = typing;
    } else {
      _typingIndicators.remove(typing.userId);
    }
    notifyListeners();

    // Remove expired typing indicators
    _typingIndicators.removeWhere((key, value) => value.isExpired);
  }

  /// Start typing
  void startTyping(String userId, String userName) {
    if (_currentChat == null) return;
    _socketService.startTyping(_currentChat!.id, userId, userName);
  }

  /// Stop typing
  void stopTyping(String userId, String userName) {
    if (_currentChat == null) return;
    _socketService.stopTyping(_currentChat!.id, userId, userName);
  }

  /// Create new chat
  Future<Chat?> createChat(String receiverId) async {
    try {
      final chat = await _chatService.createChat(receiverId: receiverId);
      _chats.insert(0, chat);
      notifyListeners();
      return chat;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Create group chat
  Future<Chat?> createGroupChat({
    required String name,
    required List<String> participantIds,
  }) async {
    try {
      final chat = await _chatService.createGroupChat(
        name: name,
        participantIds: participantIds,
      );
      _chats.insert(0, chat);
      notifyListeners();
      return chat;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _chatService.deleteMessage(messageId);
      _messages.removeWhere((m) => m.id == messageId);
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

  @override
  void dispose() {
    _socketService.dispose();
    super.dispose();
  }
}
