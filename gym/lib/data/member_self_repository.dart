import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import 'models/member_response.dart';
import 'models/subscription_response.dart';
import 'models/cart_item.dart';
import 'models/transaction_response.dart';
import 'models/check_in_log_response.dart';

class MemberSelfRepository {
  final ApiClient _api;
  MemberSelfRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<MemberResponse> getMyMemberProfile() async {
    final res = await _api.get('/member/profile');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return MemberResponse.fromJson(data);
    }
    throw Exception(_extractError(res));
  }

  Future<List<SubscriptionResponse>> getMyPackages() async {
    final res = await _api.get('/member/packages');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data
          .map((e) => SubscriptionResponse.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(_extractError(res));
  }

  Future<List<TransactionResponse>> getMyTransactions() async {
    final res = await _api.get('/member/transactions');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data
          .map((e) => TransactionResponse.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(_extractError(res));
  }

  Future<List<CheckInLogResponse>> getMyCheckInLogs() async {
    final res = await _api.get('/member/check-in-logs');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data
          .map((e) => CheckInLogResponse.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(_extractError(res));
  }

  Future<CheckInLogResponse?> getMyActiveCheckIn() async {
    final res = await _api.get('/member/active-check-in');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data == null) return null;
      return CheckInLogResponse.fromJson(data as Map<String, dynamic>);
    }
    return null;
  }

  Future<SubscriptionResponse> createMySubscription({
    required int packageId,
    required String paymentMethod,
    int? assignedPtId,
    String? timeSlot,
    String? allowedWeekdays,
  }) async {
    // Lấy memberId từ profile trước khi gửi request
    final memberProfile = await getMyMemberProfile();
    final memberId = memberProfile.id;
    
    final body = {
      'memberId': memberId,
      'packageId': packageId,
      'paymentMethod': paymentMethod,
      if (assignedPtId != null) 'assignedPtId': assignedPtId,
      if (timeSlot != null) 'timeSlot': timeSlot,
      if (allowedWeekdays != null && allowedWeekdays.isNotEmpty) 'allowedWeekdays': allowedWeekdays,
    };
    final res = await _api.postJson('/member/subscriptions', body);
    if (res.statusCode == 201 || res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return SubscriptionResponse.fromJson(data);
    }
    throw Exception(_extractError(res));
  }

  Future<String> createCheckoutWithVNPay(List<CartItem> items) async {
    final packages = items.where((i) => i.type == CartItemType.package).map((i) => {
      'packageId': i.package!.id,
      'quantity': i.quantity,
    }).toList();
    
    final products = items.where((i) => i.type == CartItemType.product).map((i) => {
      'productId': i.product!.id,
      'quantity': i.quantity,
    }).toList();
    
    final body = {
      'packages': packages,
      'products': products,
      'paymentMethod': 'VN_PAY',
    };
    
    final res = await _api.postJson('/member/checkout', body);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['paymentUrl']?.toString() ?? '';
    }
    throw Exception(_extractError(res));
  }

  Future<void> createCheckout(List<CartItem> items, String paymentMethod) async {
    final packages = items.where((i) => i.type == CartItemType.package).map((i) => {
      'packageId': i.package!.id,
      'quantity': i.quantity,
    }).toList();
    
    final products = items.where((i) => i.type == CartItemType.product).map((i) => {
      'productId': i.product!.id,
      'quantity': i.quantity,
    }).toList();
    
    final body = {
      'packages': packages,
      'products': products,
      'paymentMethod': paymentMethod,
    };
    
    final res = await _api.postJson('/member/checkout', body);
    if (res.statusCode != 200) {
      throw Exception(_extractError(res));
    }
  }

  Future<void> createMySale(List<CartItem> products, String paymentMethod) async {
    final items = products.map((i) => {
      'productId': i.product!.id,
      'quantity': i.quantity,
    }).toList();
    
    final body = {
      'items': items,
      'paymentMethod': paymentMethod,
    };
    
    final res = await _api.postJson('/member/sales', body);
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception(_extractError(res));
    }
  }

  Future<SubscriptionResponse> renewSubscription({
    required int packageId,
    required String paymentMethod,
    int? assignedPtId,
  }) async {
    final memberProfile = await getMyMemberProfile();
    final memberId = memberProfile.id;
    
    final body = {
      'memberId': memberId,
      'packageId': packageId,
      'paymentMethod': paymentMethod,
      if (assignedPtId != null) 'assignedPtId': assignedPtId,
    };
    final res = await _api.postJson('/member/subscriptions/renew', body);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return SubscriptionResponse.fromJson(data);
    }
    throw Exception(_extractError(res));
  }

  Future<SubscriptionResponse> upgradeSubscription({
    required int subscriptionId,
    required int newPackageId,
    required String paymentMethod,
  }) async {
    final body = {
      'newPackageId': newPackageId,
      'paymentMethod': paymentMethod,
    };
    final res = await _api.patchJson('/member/subscriptions/$subscriptionId/upgrade', body);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return SubscriptionResponse.fromJson(data);
    }
    throw Exception(_extractError(res));
  }

  Future<void> cancelSubscription(int subscriptionId) async {
    final res = await _api.patch('/member/subscriptions/$subscriptionId/cancel', null);
    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception(_extractError(res));
    }
  }

  Future<Map<String, dynamic>> calculateUpgradePrice({
    required int subscriptionId,
    required int newPackageId,
  }) async {
    final res = await _api.get('/member/subscriptions/$subscriptionId/upgrade/calculate', 
        query: {'newPackageId': newPackageId.toString()});
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception(_extractError(res));
  }

  Future<MemberResponse> updateMyProfile({
    required String fullName,
    required String phoneNumber,
    String? address,
    DateTime? birthDate,
  }) async {
    final body = {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      if (address != null) 'address': address,
      if (birthDate != null) 'birthDate': birthDate.toIso8601String().split('T')[0],
    };
    final res = await _api.putJson('/member/profile', body);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return MemberResponse.fromJson(data);
    }
    throw Exception(_extractError(res));
  }

  String _extractError(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic>) {
        // Xử lý lỗi validation từ Spring Boot
        if (body.containsKey('errors') && body['errors'] is List) {
          final errors = body['errors'] as List;
          if (errors.isNotEmpty) {
            return errors.map((e) => e.toString()).join(', ');
          }
        }
        // Xử lý lỗi validation dạng khác
        if (body.containsKey('message')) {
          String message = body['message'].toString();
          // Làm đẹp message validation
          if (message.contains('Validation failed')) {
            message = 'Dữ liệu không hợp lệ. Vui lòng kiểm tra lại thông tin.';
          }
          return message;
        }
        return 'Lỗi ${res.statusCode}';
      }
      return body.toString();
    } catch (_) {
      return 'Lỗi ${res.statusCode}: ${res.reasonPhrase ?? 'Không xác định'}';
    }
  }
}