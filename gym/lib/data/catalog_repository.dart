import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import 'models/package_response.dart';
import 'models/available_time_slot.dart';

class CatalogRepository {
  final ApiClient _api;
  CatalogRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<List<PackageResponse>> getActivePackages() async {
    final res = await _api.get('/catalog/packages');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data.map((e) => PackageResponse.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception(_extractError(res));
  }

  Future<List<AvailableTimeSlot>> getAvailableTimeSlots(int packageId) async {
    final res = await _api.get('/member/subscriptions/packages/$packageId/available-time-slots');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data.map((e) => AvailableTimeSlot.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception(_extractError(res));
  }

  String _extractError(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map<String, dynamic>) {
        return body['message']?.toString() ?? body['error']?.toString() ?? 'Lỗi ${res.statusCode}';
      }
      return body.toString();
    } catch (_) {
      return 'Lỗi ${res.statusCode}: ${res.reasonPhrase}';
    }
  }
}