class ProductResponse {
  final int id;
  final String name;
  final double price;
  final double? originalPrice; // Giá gốc (nếu có giảm giá)
  final double? discountedPrice; // Giá đã giảm
  final int stockQuantity;
  final bool isActive;
  final String? imageUrl;
  
  ProductResponse({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    this.discountedPrice,
    required this.stockQuantity,
    required this.isActive,
    this.imageUrl,
  });
  
  // Getter để kiểm tra có giảm giá không
  bool get hasDiscount => originalPrice != null && discountedPrice != null && originalPrice! > discountedPrice!;
  
  // Getter để lấy giá hiển thị (giá đã giảm nếu có, không thì giá gốc)
  double get displayPrice => discountedPrice ?? price;
  
  factory ProductResponse.fromJson(Map<String, dynamic> json) {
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
    
    return ProductResponse(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      price: p,
      originalPrice: originalPrice,
      discountedPrice: discountedPrice,
      stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
      isActive: json['active'] as bool? ?? json['isActive'] as bool? ?? true,
      imageUrl: json['imageUrl']?.toString() ?? json['hinhAnh']?.toString() ?? json['hinh_anh']?.toString(),
    );
  }
}

