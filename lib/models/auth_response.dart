import 'user.dart';

/// Authentication Response Model
/// 
/// Represents the response from authentication endpoints
/// including user data and JWT tokens.

class AuthResponse {
  final User user;
  final String token;
  final String refreshToken;
  final String? message;

  AuthResponse({
    required this.user,
    required this.token,
    required this.refreshToken,
    this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user'] ?? {}),
      token: json['token'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'token': token,
      'refreshToken': refreshToken,
      'message': message,
    };
  }

  AuthResponse copyWith({
    User? user,
    String? token,
    String? refreshToken,
    String? message,
  }) {
    return AuthResponse(
      user: user ?? this.user,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      message: message ?? this.message,
    );
  }
}
