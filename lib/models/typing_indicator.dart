/// Typing Indicator Model
/// 
/// Represents typing status of users in a chat
/// to show real-time typing indicators.
library;

class TypingIndicator {
  final String chatId;
  final String userId;
  final String userName;
  final bool isTyping;
  final DateTime timestamp;

  TypingIndicator({
    required this.chatId,
    required this.userId,
    required this.userName,
    required this.isTyping,
    required this.timestamp,
  });

  factory TypingIndicator.fromJson(Map<String, dynamic> json) {
    return TypingIndicator(
      chatId: json['chatId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      isTyping: json['isTyping'] ?? false,
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chatId': chatId,
      'userId': userId,
      'userName': userName,
      'isTyping': isTyping,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  TypingIndicator copyWith({
    String? chatId,
    String? userId,
    String? userName,
    bool? isTyping,
    DateTime? timestamp,
  }) {
    return TypingIndicator(
      chatId: chatId ?? this.chatId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      isTyping: isTyping ?? this.isTyping,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  bool get isExpired {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    return difference.inSeconds > 3; // Expire after 3 seconds
  }
}
