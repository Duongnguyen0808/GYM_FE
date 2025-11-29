class SignUpResponse {
  final String message;
  final String? otpForDemo;
  SignUpResponse({required this.message, this.otpForDemo});

  factory SignUpResponse.fromJson(Map<String, dynamic> json) => SignUpResponse(
        message: json['message'] as String,
        otpForDemo: json['otpForDemo'] as String?,
      );
}