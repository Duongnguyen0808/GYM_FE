import 'package_response.dart';
import 'product_response.dart';

enum CartItemType { package, product }

class CartItem {
  final CartItemType type;
  final PackageResponse? package;
  final ProductResponse? product;
  final int quantity;
  final String? timeSlot; // Khung giờ cho gói PT

  CartItem({
    required this.type,
    this.package,
    this.product,
    this.quantity = 1,
    this.timeSlot,
  }) : assert(
          (type == CartItemType.package && package != null && product == null) ||
          (type == CartItemType.product && product != null && package == null),
          'CartItem must have either package or product based on type',
        );

  String get name => type == CartItemType.package ? package!.name : product!.name;
  double get price => type == CartItemType.package ? package!.displayPrice : product!.displayPrice;
  double? get originalPrice => type == CartItemType.package ? package!.originalPrice : product!.originalPrice;
  bool get hasDiscount => type == CartItemType.package ? package!.hasDiscount : product!.hasDiscount;
  String? get imageUrl => type == CartItemType.package ? package!.imageUrl : product!.imageUrl;
  
  double get totalPrice => price * quantity;
  
  int get id => type == CartItemType.package ? package!.id : product!.id;
}

