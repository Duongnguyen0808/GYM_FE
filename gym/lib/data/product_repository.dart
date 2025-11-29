import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import 'models/product_response.dart';

class ProductRepository {
  final ApiClient _api;
  ProductRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<List<ProductResponse>> getActiveProducts() async {
    final res = await _api.get('/catalog/products');
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data.map((e) => ProductResponse.fromJson(e as Map<String, dynamic>)).toList();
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

