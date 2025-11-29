import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';

class ProfileActionsRepository {
  final ApiClient _api;
  ProfileActionsRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<String> changePassword({required String currentPassword, required String newPassword, required String confirmationPassword}) async {
    final res = await _api.putJson('/profile/change-password', {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'confirmationPassword': confirmationPassword,
    });
    if (res.statusCode == 200) {
      try {
        final data = jsonDecode(res.body);
        if (data is String) return data;
      } catch (_) {}
      return 'Đổi mật khẩu thành công.';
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