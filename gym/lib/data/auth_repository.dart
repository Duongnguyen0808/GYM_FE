import 'dart:convert';
import 'dart:io';
import 'package:gym/core/app_config.dart';
import 'package:gym/utils/password_utils.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models/jwt_auth_response.dart';
import 'models/signup_response.dart';

class AuthRepository {
  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 30);
  
  AuthRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<JwtAuthResponse> signIn({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final body = jsonEncode({
        'phoneNumber': phoneNumber.trim(),
        'password': maybeEncryptPassword(password),
      });
      final res = await _client
          .post(
            Uri.parse('${AppConfig.apiBaseUrl}/auth/signin'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final jwt = JwtAuthResponse.fromJson(data);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', jwt.token);
        return jwt;
      }
      throw Exception(_extractError(res));
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API.');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on FormatException {
      throw Exception('Dữ liệu phản hồi không hợp lệ.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu. Vui lòng kiểm tra server và thử lại.');
      }
      rethrow;
    }
  }

  Future<String> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      final body = jsonEncode({
        'phoneNumber': phoneNumber.trim(),
        'otp': otp.trim(),
      });
      final res = await _client
          .post(
            Uri.parse('${AppConfig.apiBaseUrl}/auth/verify-otp'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        try {
          final data = jsonDecode(res.body);
          if (data is Map<String, dynamic>) {
            return data['message']?.toString() ?? 'Xác thực thành công';
          }
          return data.toString();
        } catch (_) {
          return 'Xác thực thành công';
        }
      }
      throw Exception(_extractError(res));
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API.');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on FormatException {
      throw Exception('Dữ liệu phản hồi không hợp lệ.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu. Vui lòng kiểm tra server và thử lại.');
      }
      rethrow;
    }
  }

  Future<SignUpResponse> signup({
    required String fullName,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final body = jsonEncode({
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'password': maybeEncryptPassword(password),
      });
      final res = await _client
          .post(
            Uri.parse('${AppConfig.apiBaseUrl}/auth/signup'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return SignUpResponse.fromJson(data);
      }
      throw Exception(_extractError(res));
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API.');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on FormatException {
      throw Exception('Dữ liệu phản hồi không hợp lệ.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu. Vui lòng kiểm tra server và thử lại.');
      }
      rethrow;
    }
  }

  Future<SignUpResponse> memberSignup({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String birthDate,
    required String address,
  }) async {
    try {
      final body = jsonEncode({
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'password': maybeEncryptPassword(password),
        'birthDate': birthDate,
        'address': address.trim(),
      });
      final res = await _client
          .post(
            Uri.parse('${AppConfig.apiBaseUrl}/auth/member-signup'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return SignUpResponse.fromJson(data);
      }
      throw Exception(_extractError(res));
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API (${AppConfig.apiBaseUrl}).');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on FormatException {
      throw Exception('Dữ liệu phản hồi không hợp lệ.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu (quá 30 giây). Vui lòng kiểm tra server có đang chạy không và thử lại.');
      }
      rethrow;
    }
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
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
