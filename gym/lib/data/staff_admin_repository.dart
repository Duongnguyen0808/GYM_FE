import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';

class StaffAdminRepository {
  final ApiClient _api;
  StaffAdminRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<String> createStaffOrPt({
    required String fullName,
    required String phoneNumber,
    String? email,
    required String password,
    required String role,
  }) async {
    final res = await _api.postJson('/staff', {
      'fullName': fullName.trim(),
      'phoneNumber': phoneNumber.trim(),
      'email': (email ?? '').trim(),
      'password': password,
      'role': role,
    });
    if (res.statusCode == 200) {
      try {
        final data = jsonDecode(res.body);
        if (data is String) return data;
      } catch (_) {}
      return 'Tạo tài khoản nhân viên thành công!';
    }
    throw Exception(_extractError(res));
  }

  String _extractError(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic>) {
        return body['message']?.toString() ?? 'Lỗi ${res.statusCode}';
      }
      return body.toString();
    } catch (_) {
      return 'Lỗi ${res.statusCode}: ${res.reasonPhrase}';
    }
  }
}