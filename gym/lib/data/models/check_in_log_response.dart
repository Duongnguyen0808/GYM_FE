class CheckInLogResponse {
  final int id;
  final int? memberId;
  final String? memberFullName;
  final String? memberPhone;
  final int? packageId;
  final String? packageName;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final int? sessionDurationSeconds;
  final String status;
  final String? message;
  final bool isCheckedOut;
  final int? remainingSessionsAtCheckIn;
  final String? packageType;

  CheckInLogResponse({
    required this.id,
    this.memberId,
    this.memberFullName,
    this.memberPhone,
    this.packageId,
    this.packageName,
    this.checkInTime,
    this.checkOutTime,
    this.sessionDurationSeconds,
    required this.status,
    this.message,
    required this.isCheckedOut,
    this.remainingSessionsAtCheckIn,
    this.packageType,
  });

  static DateTime? parseDate(dynamic dateStr) {
    if (dateStr == null) return null;
    try {
      if (dateStr is String) {
        return DateTime.parse(dateStr);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  factory CheckInLogResponse.fromJson(Map<String, dynamic> json) {
    return CheckInLogResponse(
      id: json['id'] as int,
      memberId: json['memberId'] as int?,
      memberFullName: json['memberFullName']?.toString(),
      memberPhone: json['memberPhone']?.toString(),
      packageId: json['packageId'] as int?,
      packageName: json['packageName']?.toString(),
      checkInTime: parseDate(json['checkInTime']),
      checkOutTime: parseDate(json['checkOutTime']),
      sessionDurationSeconds: json['sessionDurationSeconds'] as int?,
      status: json['status']?.toString() ?? 'UNKNOWN',
      message: json['message']?.toString(),
      isCheckedOut: json['isCheckedOut'] as bool? ?? false,
      remainingSessionsAtCheckIn: json['remainingSessionsAtCheckIn'] as int?,
      packageType: json['packageType']?.toString(),
    );
  }
}

