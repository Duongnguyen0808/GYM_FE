class MemberResponse {
  final int id;
  final int? userAccountId;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final DateTime? birthDate;
  final String? address;
  final String? barcode;
  final DateTime? createdAt;

  MemberResponse({
    required this.id,
    this.userAccountId,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    this.birthDate,
    this.address,
    this.barcode,
    this.createdAt,
  });

  factory MemberResponse.fromJson(Map<String, dynamic> json) => MemberResponse(
        id: (json['id'] as num).toInt(),
        userAccountId: json['userAccountId'] != null ? (json['userAccountId'] as num).toInt() : null,
        fullName: json['fullName'] as String,
        phoneNumber: json['phoneNumber'] as String,
        email: json['email'] as String?,
        birthDate: json['birthDate'] != null ? DateTime.parse(json['birthDate'] as String) : null,
        address: json['address'] as String?,
        barcode: json['barcode'] as String?,
        createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      );
}