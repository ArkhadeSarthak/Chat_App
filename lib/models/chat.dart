import 'user.dart';
import 'message.dart';

/// Chat Model
/// 
/// Represents a chat conversation between users or a group chat
/// with support for both direct and group conversations.

class Chat {
  final String id;
  final ChatType type;
  final String? name; // For group chats
  final String? profilePicture; // For group chats
  final List<String> participants; // User IDs
  final String? adminId; // For group chats
  final Message? lastMessage;
  final int unreadCount;
  final bool isMuted;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final User? otherUser; // For direct chats, populated with user details

  Chat({
    required this.id,
    required this.type,
    this.name,
    this.profilePicture,
    required this.participants,
    this.adminId,
    this.lastMessage,
    this.unreadCount = 0,
    this.isMuted = false,
    this.isPinned = false,
    required this.createdAt,
    this.updatedAt,
    this.otherUser,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['_id'] ?? json['id'] ?? '',
      type: ChatType.fromString(json['type'] ?? 'direct'),
      name: json['name'],
      profilePicture: json['profilePicture'],
      participants: List<String>.from(json['participants'] ?? []),
      adminId: json['adminId'],
      lastMessage: json['lastMessage'] != null 
          ? Message.fromJson(json['lastMessage']) 
          : null,
      unreadCount: json['unreadCount'] ?? 0,
      isMuted: json['isMuted'] ?? false,
      isPinned: json['isPinned'] ?? false,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
      otherUser: json['otherUser'] != null 
          ? User.fromJson(json['otherUser']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.value,
      'name': name,
      'profilePicture': profilePicture,
      'participants': participants,
      'adminId': adminId,
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
      'isMuted': isMuted,
      'isPinned': isPinned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'otherUser': otherUser?.toJson(),
    };
  }

  Chat copyWith({
    String? id,
    ChatType? type,
    String? name,
    String? profilePicture,
    List<String>? participants,
    String? adminId,
    Message? lastMessage,
    int? unreadCount,
    bool? isMuted,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
    User? otherUser,
  }) {
    return Chat(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      participants: participants ?? this.participants,
      adminId: adminId ?? this.adminId,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      isMuted: isMuted ?? this.isMuted,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      otherUser: otherUser ?? this.otherUser,
    );
  }

  String get displayName {
    if (type == ChatType.group) {
      return name ?? 'Group';
    }
    return otherUser?.name ?? 'Unknown';
  }

  String get displayPicture {
    if (type == ChatType.group) {
      return profilePicture ?? '';
    }
    return otherUser?.profilePicture ?? '';
  }

  bool get isGroup => type == ChatType.group;
  bool get isDirect => type == ChatType.direct;
  bool get hasUnreadMessages => unreadCount > 0;
}

enum ChatType {
  direct,
  group;

  String get value {
    switch (this) {
      case ChatType.direct:
        return 'direct';
      case ChatType.group:
        return 'group';
    }
  }

  static ChatType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'direct':
        return ChatType.direct;
      case 'group':
        return ChatType.group;
      default:
        return ChatType.direct;
    }
  }
}
