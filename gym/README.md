# FRONTEND - GYM MOBILE APP

Flutter mobile application cho hệ thống quản lý phòng tập gym.

## 🚀 Quick Start

```bash
# 1. Cài đặt dependencies
flutter pub get

# 2. Cấu hình API URL (xem phần Cấu hình)

# 3. Chạy ứng dụng
flutter run
```

## 📋 Yêu cầu

- Flutter 3.9.2+
- Dart SDK tương ứng
- Android Studio / VS Code với Flutter extension

## ⚙️ Cấu hình API URL

### File: `lib/core/app_config.dart`

#### **Android Emulator:**
```dart
return 'http://10.0.2.2:8080/api';
```

#### **Thiết bị Android thật:**
1. Tìm IP máy tính:
   - Windows: `ipconfig`
   - Mac/Linux: `ifconfig`
   - Ví dụ: `192.168.1.10`

2. Sửa trong `app_config.dart`:
```dart
return 'http://192.168.1.10:8080/api'; // Thay IP của bạn
```

#### **iOS Simulator:**
```dart
return 'http://localhost:8080/api';
```

#### **Thiết bị iOS thật:**
```dart
return 'http://192.168.1.10:8080/api'; // Thay IP của bạn
```

## 📱 Các chức năng

- ✅ Xem danh sách gói tập, sản phẩm
- ✅ Đăng ký gói tập
- ✅ Thanh toán (VNPay, tiền mặt)
- ✅ Xem gói tập của tôi
- ✅ Check-in/Check-out bằng QR
- ✅ Lịch sử thanh toán, điểm danh
- ✅ Pull-to-refresh

## 🔧 Troubleshooting

### Lỗi kết nối:

1. **"Connection refused":**
   - Kiểm tra backend đã chạy chưa
   - Kiểm tra IP address trong `app_config.dart`
   - Đảm bảo backend bind to `0.0.0.0`

2. **Android Emulator:**
   - Dùng `10.0.2.2` thay vì `localhost`
   - Không dùng `127.0.0.1`

3. **Thiết bị thật:**
   - Đảm bảo cùng mạng WiFi với máy tính
   - Kiểm tra firewall
   - Thử ping IP từ điện thoại

## 📦 Build

```bash
# Build APK
flutter build apk

# Build iOS
flutter build ios
```

## 📝 Notes

- App sử dụng JWT authentication
- Token được lưu trong SharedPreferences
- Timeout cho API calls: 30 giây
- Pull-to-refresh đã được tích hợp
