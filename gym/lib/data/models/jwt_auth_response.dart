class JwtAuthResponse {
  final String token;
  JwtAuthResponse({required this.token});
  factory JwtAuthResponse.fromJson(Map<String, dynamic> json) =>
      JwtAuthResponse(token: json['token'] as String);
}