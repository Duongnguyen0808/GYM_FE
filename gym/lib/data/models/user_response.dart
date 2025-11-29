class UserResponse {
  final int id;
  final String fullName;
  final String? email;
  final String phoneNumber;
  final String role;
  final bool enabled;
  final bool locked;
  final DateTime? createdAt;

  UserResponse({
    required this.id,
    required this.fullName,
    this.email,
    required this.phoneNumber,
    required this.role,
    required this.enabled,
    required this.locked,
    this.createdAt,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
        id: (json['id'] as num).toInt(),
        fullName: json['fullName'] as String,
        email: json['email'] as String?,
        phoneNumber: json['phoneNumber'] as String,
        role: json['role']?.toString() ?? '',
        enabled: json['enabled'] as bool? ?? false,
        locked: json['locked'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}