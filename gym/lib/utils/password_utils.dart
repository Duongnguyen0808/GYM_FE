import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../core/app_config.dart';

String maybeEncryptPassword(String raw) {
  if (AppConfig.useClientHashPassword) {
    final bytes = utf8.encode(raw);
    return sha256.convert(bytes).toString();
  }
  return raw;
}