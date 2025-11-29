import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_config.dart';

class ApiClient {
  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 30);
  
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, String>> _headers({Map<String, String>? extra}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final h = <String, String>{'Accept': 'application/json'};
    if (token != null && token.isNotEmpty) h['Authorization'] = 'Bearer $token';
    if (extra != null) h.addAll(extra);
    return h;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = AppConfig.apiBaseUrl;
    final u = Uri.parse('$base$path');
    if (query == null || query.isEmpty) return u;
    return u.replace(queryParameters: {
      ...u.queryParameters,
      ...query.map((k, v) => MapEntry(k, v.toString())),
    });
  }

  Future<http.Response> get(String path, {Map<String, dynamic>? query}) async {
    try {
      final headers = await _headers();
      return await _client
          .get(_uri(path, query), headers: headers)
          .timeout(_timeout);
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API (${AppConfig.apiBaseUrl}).');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu (quá 30 giây). Vui lòng kiểm tra server có đang chạy không và thử lại.');
      }
      rethrow;
    }
  }

  Future<http.Response> postJson(String path, Map<String, dynamic> body) async {
    try {
      final headers = await _headers(extra: {'Content-Type': 'application/json'});
      return await _client
          .post(_uri(path), headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API (${AppConfig.apiBaseUrl}).');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu (quá 30 giây). Vui lòng kiểm tra server có đang chạy không và thử lại.');
      }
      rethrow;
    }
  }

  Future<http.Response> putJson(String path, Map<String, dynamic> body) async {
    try {
      final headers = await _headers(extra: {'Content-Type': 'application/json'});
      return await _client
          .put(_uri(path), headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API (${AppConfig.apiBaseUrl}).');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu (quá 30 giây). Vui lòng kiểm tra server có đang chạy không và thử lại.');
      }
      rethrow;
    }
  }

  Future<http.Response> patch(String path, Map<String, dynamic>? body) async {
    try {
      final headers = await _headers(extra: {'Content-Type': 'application/json'});
      if (body != null) {
        return await _client
            .patch(_uri(path), headers: headers, body: jsonEncode(body))
            .timeout(_timeout);
      } else {
        return await _client
            .patch(_uri(path), headers: headers)
            .timeout(_timeout);
      }
    } on SocketException {
      throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng và địa chỉ API (${AppConfig.apiBaseUrl}).');
    } on HttpException {
      throw Exception('Lỗi kết nối HTTP. Vui lòng thử lại.');
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('timeout')) {
        throw Exception('Kết nối quá lâu (quá 30 giây). Vui lòng kiểm tra server có đang chạy không và thử lại.');
      }
      rethrow;
    }
  }

  Future<http.Response> patchJson(String path, Map<String, dynamic> body) async {
    return patch(path, body);
  }
}