import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import 'models/user_response.dart';

class ProfileRepository {
  final ApiClient _api;
  ProfileRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<UserResponse> getMyProfile() async {
    final res = await _api.get('/profile/me');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return UserResponse.fromJson(data);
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