import 'package:flutter/material.dart';

// Branding chung �? c�c m�n h?nh d�ng l?i
class AppBranding {
  static const String appName = 'Mouse Gym';
  static const String logoUrl =
      'https://tse4.mm.bing.net/th/id/OIP.vl4L9kr5uOrrUqiCzHCp6gHaHa?rs=1&pid=ImgDetMain&o=7&rm=3';
}

// C�c validator d?ng h�m �?c l?p (gi? �? t��ng th�ch)
String? validatePhone(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Vui l?ng nh?p s? �i?n tho?i';
  if (!RegExp(r'^\d{9,12}$').hasMatch(v)) return 'S�T kh�ng h?p l?';
  return null;
}

String? validateEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Vui l?ng nh?p email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v))
    return 'Email kh�ng h?p l?';
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.length < 6) return 'M?t kh?u t?i thi?u 6 k? t?';
  return null;
}

String? validateNotEmpty(String? value, String fieldLabel) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Vui l?ng nh?p ';
  return null;
}

// Class ti?n d?ng �? import theo d?ng Validators.phone/email...
class Validators {
  static FormFieldValidator<String> get phone => validatePhone;
  static FormFieldValidator<String> get email => validateEmail;
  static FormFieldValidator<String> get password => validatePassword;
  static FormFieldValidator<String> notEmpty(String fieldLabel) =>
      (value) => validateNotEmpty(value, fieldLabel);
}
