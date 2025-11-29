import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/cart_item.dart';
import '../data/member_self_repository.dart';

class MemberCartState extends Equatable {
  final List<CartItem> items;
  final bool loading;
  final String paymentMethod;
  final String? error;
  final bool success;
  final String? vnpayUrl; // URL để mở VNPay
  const MemberCartState({
    this.items = const [],
    this.loading = false,
    this.paymentMethod = 'VN_PAY', // Mặc định là VNPay
    this.error,
    this.success = false,
    this.vnpayUrl,
  });
  
  MemberCartState copyWith({
    List<CartItem>? items,
    bool? loading,
    String? paymentMethod,
    String? error,
    bool? success,
    String? vnpayUrl,
  }) =>
      MemberCartState(
        items: items ?? this.items,
        loading: loading ?? this.loading,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        error: error,
        success: success ?? this.success,
        vnpayUrl: vnpayUrl,
      );
  
  double get totalPrice {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
  
  @override
  List<Object?> get props => [items, loading, paymentMethod, error, success, vnpayUrl];
}

class MemberCartCubit extends Cubit<MemberCartState> {
  final MemberSelfRepository repo;
  MemberCartCubit(this.repo) : super(const MemberCartState());

  void addPackage(CartItem item) {
    // Kiểm tra xem đã có package này chưa
    final existingIndex = state.items.indexWhere(
      (i) => i.type == CartItemType.package && i.package!.id == item.package!.id,
    );
    
    if (existingIndex >= 0) {
      // Nếu đã có, tăng quantity
      final updatedItems = List<CartItem>.from(state.items);
      final existing = updatedItems[existingIndex];
      updatedItems[existingIndex] = CartItem(
        type: existing.type,
        package: existing.package,
        quantity: existing.quantity + 1,
        timeSlot: existing.timeSlot,
      );
      emit(state.copyWith(items: updatedItems));
    } else {
      // Nếu chưa có, thêm mới
      final next = List<CartItem>.from(state.items)..add(item);
      emit(state.copyWith(items: next));
    }
  }

  void addProduct(CartItem item) {
    // Kiểm tra xem đã có product này chưa
    final existingIndex = state.items.indexWhere(
      (i) => i.type == CartItemType.product && i.product!.id == item.product!.id,
    );
    
    if (existingIndex >= 0) {
      // Nếu đã có, tăng quantity
      final updatedItems = List<CartItem>.from(state.items);
      final existing = updatedItems[existingIndex];
      updatedItems[existingIndex] = CartItem(
        type: existing.type,
        product: existing.product,
        quantity: existing.quantity + item.quantity,
      );
      emit(state.copyWith(items: updatedItems));
    } else {
      // Nếu chưa có, thêm mới
      final next = List<CartItem>.from(state.items)..add(item);
      emit(state.copyWith(items: next));
    }
  }

  void removeAt(int index) {
    final next = List<CartItem>.from(state.items)..removeAt(index);
    emit(state.copyWith(items: next));
  }

  void updateQuantity(int index, int quantity) {
    if (quantity <= 0) {
      removeAt(index);
      return;
    }
    final updatedItems = List<CartItem>.from(state.items);
    final item = updatedItems[index];
      updatedItems[index] = CartItem(
        type: item.type,
        package: item.package,
        product: item.product,
        quantity: quantity,
        timeSlot: item.timeSlot,
      );
    emit(state.copyWith(items: updatedItems));
  }

  void setPaymentMethod(String method) {
    emit(state.copyWith(paymentMethod: method));
  }

  Future<void> checkout() async {
    if (state.items.isEmpty) return;
    emit(state.copyWith(loading: true, error: null, success: false, vnpayUrl: null));
    try {
      if (state.paymentMethod == 'VN_PAY') {
        // Tạo checkout với VNPay
        final vnpayUrl = await repo.createCheckoutWithVNPay(state.items);
        emit(state.copyWith(loading: false, vnpayUrl: vnpayUrl));
      } else {
        // Thanh toán trực tiếp (CASH, BANK_TRANSFER, etc.)
        // Kiểm tra xem có gói PT không
        final ptPackages = state.items.where((i) => 
          i.type == CartItemType.package && 
          i.package?.packageType == 'PT_SESSION'
        ).toList();
        
        if (ptPackages.isNotEmpty) {
          // Có gói PT, cần xử lý riêng vì cần thông tin PT và timeSlot
          final packages = state.items.where((i) => i.type == CartItemType.package).toList();
          final products = state.items.where((i) => i.type == CartItemType.product).toList();
          
          // Xử lý packages
          for (final item in packages) {
            final pkg = item.package!;
            
            // Kiểm tra nếu là gói PT_SESSION
            if (pkg.packageType == 'PT_SESSION') {
              // Gói PT_SESSION cần assignedPtId và timeSlot
              if (pkg.assignedPtId == null) {
                throw Exception('Gói PT "${pkg.name}" chưa có PT được gán. Vui lòng mua gói này từ trang chi tiết để chọn PT và khung giờ.');
              }
              
              if (item.timeSlot == null) {
                throw Exception('Gói PT "${pkg.name}" cần chọn khung giờ. Vui lòng chọn khung giờ trước khi thanh toán.');
              }
              
              await repo.createMySubscription(
                packageId: pkg.id,
                paymentMethod: state.paymentMethod,
                assignedPtId: pkg.assignedPtId,
                timeSlot: item.timeSlot,
                allowedWeekdays: pkg.allowedWeekdays,
              );
            } else {
              // Gói thông thường (GYM_ACCESS, PER_VISIT)
              await repo.createMySubscription(
                packageId: pkg.id,
                paymentMethod: state.paymentMethod,
              );
            }
          }
          
          // Xử lý products - sử dụng API checkout cho products
          if (products.isNotEmpty) {
            // Tạo checkout chỉ với products
            await repo.createCheckout(products, state.paymentMethod);
          }
        } else {
          // Không có gói PT, dùng API checkout cho tất cả
          await repo.createCheckout(state.items, state.paymentMethod);
        }
        
        emit(state.copyWith(loading: false, success: true, items: []));
      }
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
  
  void clearVnpayUrl() {
    emit(state.copyWith(vnpayUrl: null));
  }
}