class PackageResponse {
  final int id;
  final String name;
  final String? description;
  final double price;
  final double? originalPrice; // Giá gốc (nếu có giảm giá)
  final double? discountedPrice; // Giá đã giảm
  final String packageType;
  final int? durationDays;
  final int? numberOfSessions;
  final String? startTimeLimit; // HH:mm
  final String? endTimeLimit;   // HH:mm
  final bool isActive;
  final String? imageUrl;
  final int? assignedPtId; // ID của PT được gán (chỉ dùng cho PT_SESSION)
  final String? allowedWeekdays; // Các thứ trong tuần cho phép tập
  PackageResponse({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.originalPrice,
    this.discountedPrice,
    required this.packageType,
    this.durationDays,
    this.numberOfSessions,
    this.startTimeLimit,
    this.endTimeLimit,
    required this.isActive,
    this.imageUrl,
    this.assignedPtId,
    this.allowedWeekdays,
  });
  
  // Getter để kiểm tra có giảm giá không
  bool get hasDiscount => originalPrice != null && discountedPrice != null && originalPrice! > discountedPrice!;
  
  // Getter để lấy giá hiển thị (giá đã giảm nếu có, không thì giá gốc)
  double get displayPrice => discountedPrice ?? price;
  
  factory PackageResponse.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    double p;
    if (rawPrice is num) p = rawPrice.toDouble(); else p = double.tryParse(rawPrice.toString()) ?? 0.0;
    
    // Xử lý giá gốc và giá giảm
    double? originalPrice;
    double? discountedPrice;
    
    if (json['originalPrice'] != null) {
      final rawOriginal = json['originalPrice'];
      if (rawOriginal is num) originalPrice = rawOriginal.toDouble();
      else originalPrice = double.tryParse(rawOriginal.toString());
    }
    
    if (json['discountedPrice'] != null) {
      final rawDiscounted = json['discountedPrice'];
      if (rawDiscounted is num) discountedPrice = rawDiscounted.toDouble();
      else discountedPrice = double.tryParse(rawDiscounted.toString());
    }
    
    // Nếu có originalPrice nhưng không có discountedPrice, thì price là giá đã giảm
    if (originalPrice != null && discountedPrice == null && originalPrice > p) {
      discountedPrice = p;
    }
    
    return PackageResponse(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      description: json['description'] as String?,
      price: p,
      originalPrice: originalPrice,
      discountedPrice: discountedPrice,
      packageType: json['packageType']?.toString() ?? '',
      durationDays: (json['durationDays'] as num?)?.toInt(),
      numberOfSessions: (json['numberOfSessions'] as num?)?.toInt(),
      startTimeLimit: json['startTimeLimit']?.toString(),
      endTimeLimit: json['endTimeLimit']?.toString(),
      isActive: json['active'] as bool? ?? json['isActive'] as bool? ?? true,
      imageUrl: json['imageUrl']?.toString() ?? json['image']?.toString() ?? json['hinhAnh']?.toString() ?? json['hinh_anh']?.toString(),
      assignedPtId: (json['assignedPtId'] as num?)?.toInt(),
      allowedWeekdays: json['allowedWeekdays']?.toString(),
    );
  }
}