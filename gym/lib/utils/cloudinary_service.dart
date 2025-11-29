import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class CloudinaryService {
  final String cloudName;
  final String? uploadPreset;
  CloudinaryService({required this.cloudName, this.uploadPreset});

  Future<String> uploadBytes({
    required Uint8List bytes,
    String fileName = 'upload.jpg',
    String? mimeType,
    String? preset,
    String? apiKey,
    String? timestamp,
    String? signature,
  }) async {
    final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    final req = http.MultipartRequest('POST', uri);
    req.files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName, contentType: mimeType != null ? MediaType.parse(mimeType) : null));
    final usedPreset = preset ?? uploadPreset;
    if (usedPreset != null && usedPreset.isNotEmpty) req.fields['upload_preset'] = usedPreset;
    if (apiKey != null) req.fields['api_key'] = apiKey;
    if (timestamp != null) req.fields['timestamp'] = timestamp;
    if (signature != null) req.fields['signature'] = signature;
    final res = await req.send();
    final body = await res.stream.bytesToString();
    if (res.statusCode == 200) {
      final data = _parse(body);
      return (data['secure_url'] ?? data['url'] ?? '').toString();
    }
    throw Exception('Tải ảnh thất bại (${res.statusCode}): $body');
  }

  Map<String, dynamic> _parse(String body) {
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      return {'message': body};
    }
  }
}