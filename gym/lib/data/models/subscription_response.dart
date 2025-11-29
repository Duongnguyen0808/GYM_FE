class SubscriptionResponse {
  final int subscriptionId;
  final int memberId;
  final String memberFullName;
  final int packageId;
  final String packageName;
  final String? packageType;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final int? remainingSessions;
  final String? ptFullName;
  final String? timeSlot;
  final String? allowedWeekdays; // Các thứ trong tuần cho phép tập
  final int? packageTotalSessions;
  final int? packageDurationDays; // Tổng số ngày của gói
  final double? price; // Giá gói tập
  final String? imageUrl;
  SubscriptionResponse({
    required this.subscriptionId,
    required this.memberId,
    required this.memberFullName,
    required this.packageId,
    required this.packageName,
    this.packageType,
    this.startDate,
    this.endDate,
    required this.status,
    this.remainingSessions,
    this.ptFullName,
    this.timeSlot,
    this.allowedWeekdays,
    this.packageTotalSessions,
    this.packageDurationDays,
    this.price,
    this.imageUrl,
  });
  
  bool get isPtSession => packageType == 'PT_SESSION' || packageType == 'pt_session';
  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is String) {
        if (value.isEmpty) return null;
        try {
          return DateTime.parse(value);
        } catch (e) {
          return null;
        }
      }
      return null;
    }
    
    return SubscriptionResponse(
      subscriptionId: (json['subscriptionId'] as num).toInt(),
      memberId: (json['memberId'] as num).toInt(),
      memberFullName: json['memberFullName']?.toString() ?? '',
      packageId: (json['packageId'] as num).toInt(),
      packageName: json['packageName']?.toString() ?? '',
      packageType: json['packageType']?.toString(),
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      status: json['status']?.toString() ?? '',
      remainingSessions: (json['remainingSessions'] as num?)?.toInt(),
      ptFullName: json['ptFullName']?.toString(),
      timeSlot: json['timeSlot']?.toString(),
      allowedWeekdays: json['allowedWeekdays']?.toString(),
      packageTotalSessions: (json['packageTotalSessions'] as num?)?.toInt(),
      packageDurationDays: (json['packageDurationDays'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toDouble(),
      imageUrl: json['imageUrl']?.toString() ?? json['hinhAnh']?.toString(),
    );
  }
}