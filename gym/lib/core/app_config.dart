import 'package:flutter/foundation.dart';

class AppConfig {
  /// API Base URL configuration
  /// 
  /// For Android Emulator:
  /// - Use 'http://10.0.2.2:8080/api' to connect to localhost on your host machine
  /// - Or use your computer's local IP (e.g., 'http://192.168.1.10:8080/api')
  ///   To find your IP: Windows (ipconfig), Mac/Linux (ifconfig)
  /// 
  /// For Physical Android Device:
  /// - Use your computer's local IP address (e.g., 'http://192.168.1.10:8080/api')
  ///   Make sure both devices are on the same network
  static String get apiBaseUrl {
    if (kIsWeb) return 'http://localhost:8080/api';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // For Android Emulator, use 10.0.2.2 to access host machine's localhost
        // For physical device, use your computer's local IP (e.g., 192.168.1.10)
        return 'http://10.0.2.2:8080/api'; // Emulator default
        // return 'http://192.168.1.10:8080/api'; // Uncomment and change IP for physical device or if emulator doesn't work
      default:
        return 'http://localhost:8080/api';
    }
  }

  static const bool useClientHashPassword = false;
}
