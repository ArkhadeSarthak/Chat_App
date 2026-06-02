import 'api_service.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../constants/app_constants.dart';

/// Chat Service
/// 
/// Handles all chat-related API calls including
/// fetching chats, messages, and sending messages.

class ChatService {
  final ApiService _apiService = ApiService();

  /// Get all chats for current user
  Future<List<Chat>> getChats() async {
    try {
      final response = await _apiService.get(AppConstants.chatListEndpoint);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Chat.fromJson(json)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get chats');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Get chat by ID
  Future<Chat> getChatById(String chatId) async {
    try {
      final response = await _apiService.get('${AppConstants.chatsEndpoint}/$chatId');

      if (response.statusCode == 200) {
        return Chat.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get chat');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Create new chat
  Future<Chat> createChat({
    required String receiverId,
    ChatType type = ChatType.direct,
    String? name,
    List<String>? participants,
  }) async {
    try {
      final response = await _apiService.post(
        AppConstants.chatsEndpoint,
        data: {
          'receiverId': receiverId,
          'type': type.value,
          if (name != null) 'name': name,
          if (participants != null) 'participants': participants,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Chat.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to create chat');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Get messages for a chat
  Future<List<Message>> getMessages({
    required String chatId,
    int page = 1,
    int limit = AppConstants.defaultPageSize,
  }) async {
    try {
      final response = await _apiService.get(
        AppConstants.chatMessagesEndpoint,
        queryParameters: {
          'chatId': chatId,
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Message.fromJson(json)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get messages');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Send message
  Future<Message> sendMessage({
    required String chatId,
    required String content,
    MessageType type = MessageType.text,
    String? mediaUrl,
    String? fileName,
    int? fileSize,
    int? duration,
  }) async {
    try {
      final response = await _apiService.post(
        AppConstants.sendMessageEndpoint,
        data: {
          'chatId': chatId,
          'content': content,
          'type': type.value,
          if (mediaUrl != null) 'mediaUrl': mediaUrl,
          if (fileName != null) 'fileName': fileName,
          if (fileSize != null) 'fileSize': fileSize,
          if (duration != null) 'duration': duration,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Message.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to send message');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Mark messages as read
  Future<void> markAsRead({
    required String chatId,
    String? messageId,
  }) async {
    try {
      await _apiService.post(
        AppConstants.markAsReadEndpoint,
        data: {
          'chatId': chatId,
          if (messageId != null) 'messageId': messageId,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      final response = await _apiService.delete(
        '${AppConstants.chatsEndpoint}/messages/$messageId',
      );

      if (response.statusCode != 200) {
        throw Exception(response.data['message'] ?? 'Failed to delete message');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Create group chat
  Future<Chat> createGroupChat({
    required String name,
    required List<String> participantIds,
  }) async {
    try {
      final response = await _apiService.post(
        '${AppConstants.chatsEndpoint}/group',
        data: {
          'name': name,
          'participants': participantIds,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Chat.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to create group');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Add participants to group
  Future<void> addParticipants({
    required String chatId,
    required List<String> participantIds,
  }) async {
    try {
      await _apiService.post(
        '${AppConstants.chatsEndpoint}/$chatId/participants',
        data: {'participants': participantIds},
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Remove participants from group
  Future<void> removeParticipants({
    required String chatId,
    required List<String> participantIds,
  }) async {
    try {
      await _apiService.delete(
        '${AppConstants.chatsEndpoint}/$chatId/participants',
        data: {'participants': participantIds},
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Leave group
  Future<void> leaveGroup(String chatId) async {
    try {
      await _apiService.post('${AppConstants.chatsEndpoint}/$chatId/leave');
    } catch (e) {
      rethrow;
    }
  }

  /// Update group info
  Future<Chat> updateGroupInfo({
    required String chatId,
    String? name,
    String? profilePicture,
  }) async {
    try {
      final response = await _apiService.put(
        '${AppConstants.chatsEndpoint}/$chatId',
        data: {
          if (name != null) 'name': name,
          if (profilePicture != null) 'profilePicture': profilePicture,
        },
      );

      if (response.statusCode == 200) {
        return Chat.fromJson(response.data);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to update group');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Pin chat
  Future<void> pinChat(String chatId) async {
    try {
      await _apiService.post('${AppConstants.chatsEndpoint}/$chatId/pin');
    } catch (e) {
      rethrow;
    }
  }

  /// Unpin chat
  Future<void> unpinChat(String chatId) async {
    try {
      await _apiService.post('${AppConstants.chatsEndpoint}/$chatId/unpin');
    } catch (e) {
      rethrow;
    }
  }

  /// Mute chat
  Future<void> muteChat(String chatId) async {
    try {
      await _apiService.post('${AppConstants.chatsEndpoint}/$chatId/mute');
    } catch (e) {
      rethrow;
    }
  }

  /// Unmute chat
  Future<void> unmuteChat(String chatId) async {
    try {
      await _apiService.post('${AppConstants.chatsEndpoint}/$chatId/unmute');
    } catch (e) {
      rethrow;
    }
  }
}
