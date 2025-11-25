import 'user_model.dart';

class AuthResponse {
  final int statusCode;
  final String message;
  final String accessToken;
  final String tokenType;
  final User user;

  AuthResponse({
    required this.statusCode,
    required this.message,
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      statusCode: json['status_code'] ?? 0,
      message: json['message'] ?? "",
      accessToken: json['access_token'] ?? "",
      tokenType: json['token_type'] ?? "",
      user: User.fromJson(json['user']),
    );
  }

  Map<String, dynamic> toJson() => {
    "status_code": statusCode,
    "message": message,
    "access_token": accessToken,
    "token_type": tokenType,
    "user": user.toJson(),
  };
}
