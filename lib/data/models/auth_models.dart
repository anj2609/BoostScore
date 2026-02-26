class OtpRequest {
  final String identifier;

  const OtpRequest({required this.identifier});

  Map<String, dynamic> toJson() => {'identifier': identifier};
}

class OtpResponse {
  final bool success;
  final String message;

  const OtpResponse({required this.success, required this.message});

  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    return OtpResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
    );
  }
}

class TokenResponse {
  final String token;

  const TokenResponse({required this.token});

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(token: json['token'] as String);
  }
}
