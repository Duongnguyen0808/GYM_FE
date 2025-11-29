import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import '../../data/api_client.dart';

class QrScannerPage extends StatefulWidget {
  final int subscriptionId;
  final Function(String)? onScanSuccess;
  
  const QrScannerPage({
    super.key,
    required this.subscriptionId,
    this.onScanSuccess,
  });

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final MobileScannerController controller = MobileScannerController();
  final ApiClient _apiClient = ApiClient();
  bool _isProcessing = false;
  String? _lastProcessedQr;
  DateTime? _lastProcessTime;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _processQrCode(String? rawValue) async {
    if (rawValue == null || _isProcessing) return;
    
    // Debounce: Prevent processing the same QR code multiple times
    final now = DateTime.now();
    if (_lastProcessedQr == rawValue && 
        _lastProcessTime != null && 
        now.difference(_lastProcessTime!) < const Duration(seconds: 3)) {
      return; // Ignore duplicate scans within 3 seconds
    }
    
    // Stop camera to prevent multiple scans
    await controller.stop();
    
    setState(() {
      _isProcessing = true;
      _lastProcessedQr = rawValue;
      _lastProcessTime = now;
    });
    
    try {
      String? token;
      
      // Try to parse as URL first (format: http://.../scan?token=...)
      if (rawValue.startsWith('http://') || rawValue.startsWith('https://')) {
        try {
          final uri = Uri.parse(rawValue);
          // Try to get token from query parameters
          token = uri.queryParameters['token'];
          
          // If not found in query params, try to extract from URL string directly
          if (token == null) {
            final tokenMatch = RegExp(r'[?&]token=([^&]+)').firstMatch(rawValue);
            if (tokenMatch != null) {
              token = Uri.decodeComponent(tokenMatch.group(1)!);
            }
          }
        } catch (e) {
          // If URL parsing fails, try other formats
        }
      }
      
      // If not URL or token not found, try JSON format
      if (token == null) {
        try {
          final qrData = jsonDecode(rawValue) as Map<String, dynamic>;
          token = qrData['token']?.toString();
        } catch (e) {
          // If JSON parsing also fails, try to extract token directly
          // Token format: GQRD:20251123:420652:552d10192cbe4de...
          if (rawValue.contains('GQRD:') || rawValue.contains('GQR:')) {
            // Token might be the raw value itself
            token = rawValue;
          } else {
            throw Exception('Không thể đọc QR code. Vui lòng thử lại.');
          }
        }
      }
      
      if (token == null || token.isEmpty) {
        throw Exception('QR code không hợp lệ');
      }
      
      // Verify token format (should start with GQRD: for gym QR)
      if (!token.startsWith('GQRD:')) {
        // Clean up token (remove any whitespace or special characters)
        token = token.trim();
        if (!token.startsWith('GQRD:')) {
          throw Exception('QR code không đúng định dạng. Vui lòng quét QR code của phòng gym.\nĐịnh dạng phải: GQRD:...');
        }
      }
      
      // First, try check-in to see if there's an active session
      // Backend will verify the token validity
      var checkInRes = await _apiClient.postJson('/check-in/mobile/subscription', {
        'token': token,
        'subscriptionId': widget.subscriptionId.toString(),
        'action': 'IN',
      });
      
      if (checkInRes.statusCode != 200) {
        try {
          final error = jsonDecode(checkInRes.body) as Map<String, dynamic>;
          final errorMsg = error['message']?.toString() ?? 'Lỗi khi thực hiện check-in/check-out';
          throw Exception(errorMsg);
        } catch (_) {
          throw Exception('Lỗi khi thực hiện check-in/check-out');
        }
      }
      
      final checkInResult = jsonDecode(checkInRes.body) as Map<String, dynamic>;
      final checkInMessage = checkInResult['message']?.toString() ?? '';
      final checkInStatus = checkInResult['status']?.toString() ?? '';
      
      String finalMessage;
      Color messageColor = Colors.green;
      
      // If message is exactly "Đang tập" (without additional info), it means already checked in, so perform check-out
      // Messages like "Đã vào phòng tập", "Đang tập PT — Còn lại X buổi", "Đang tập — Còn lại X lượt" mean new check-in
      // Only perform check-out if message is exactly "Đang tập" (indicating existing session)
      if (checkInMessage.trim() == 'Đang tập' && checkInStatus == 'SUCCESS') {
        // Already checked in, perform check-out
        final checkOutRes = await _apiClient.postJson('/check-in/mobile/subscription', {
          'token': token,
          'subscriptionId': widget.subscriptionId.toString(),
          'action': 'OUT',
        });
        
        if (checkOutRes.statusCode == 200) {
          final checkOutResult = jsonDecode(checkOutRes.body) as Map<String, dynamic>;
          final checkOutMessage = checkOutResult['message']?.toString() ?? 'Check-out thành công';
          final sessionDurationSeconds = checkOutResult['sessionDurationSeconds'] as int?;
          
          // Format duration
          String durationText = '';
          if (sessionDurationSeconds != null && sessionDurationSeconds > 0) {
            final hours = sessionDurationSeconds ~/ 3600;
            final minutes = (sessionDurationSeconds % 3600) ~/ 60;
            final seconds = sessionDurationSeconds % 60;
            
            if (hours > 0) {
              durationText = '${hours} giờ ${minutes} phút';
            } else if (minutes > 0) {
              durationText = '${minutes} phút ${seconds} giây';
            } else {
              durationText = '${seconds} giây';
            }
          }
          
          finalMessage = checkOutMessage + (durationText.isNotEmpty ? '\nTổng thời gian tập: $durationText' : '');
        } else {
          // Check-out failed, show error
          try {
            final error = jsonDecode(checkOutRes.body) as Map<String, dynamic>;
            final errorMsg = error['message']?.toString() ?? 'Lỗi khi thực hiện check-out';
            throw Exception(errorMsg);
          } catch (e) {
            throw Exception('Lỗi khi thực hiện check-out');
          }
        }
      } else {
        // New check-in successful
        final now = DateTime.now();
        final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        
        // Format message based on check-in type
        if (checkInMessage.contains('Còn lại')) {
          // For PT or PER_VISIT packages, message already includes remaining sessions
          finalMessage = checkInMessage + '\nBắt đầu tập lúc: $timeStr';
        } else {
          // For GYM_ACCESS packages
          finalMessage = checkInMessage + '\nBắt đầu tập lúc: $timeStr';
        }
      }
      
      // Call success callback with message and flag to refresh
      if (widget.onScanSuccess != null) {
        widget.onScanSuccess!(finalMessage);
        // Close scanner after callback
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(finalMessage),
              backgroundColor: messageColor,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        // Restart camera on error so user can try again
        controller.start();
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét QR Code'),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _processQrCode(barcode.rawValue);
                  break; // Chỉ xử lý QR code đầu tiên
                }
              }
            },
          ),
          // Overlay
          Container(
            decoration: ShapeDecoration(
              shape: QrScannerOverlayShape(
                borderColor: Theme.of(context).colorScheme.primary,
                borderRadius: 16,
                borderLength: 30,
                borderWidth: 6,
                cutOutSize: 250,
              ),
            ),
          ),
          // Instructions
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 32),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Đưa camera vào QR code để quét',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Loading indicator
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderWidth = 3.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    Path _getLeftTopPath(Rect rect) {
      return Path()
        ..moveTo(rect.left, rect.bottom)
        ..lineTo(rect.left, rect.top + borderRadius)
        ..quadraticBezierTo(rect.left, rect.top, rect.left + borderRadius, rect.top)
        ..lineTo(rect.right, rect.top);
    }

    return _getLeftTopPath(rect)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final height = rect.height;
    final borderOffset = borderWidth / 2;
    final _cutOutSize = cutOutSize < width || cutOutSize < height
        ? (width < height ? width * 0.8 : height * 0.8)
        : cutOutSize;
    final _cutOutSizeAdjusted = _cutOutSize < width || _cutOutSize < height
        ? (width < height ? width * 0.8 : height * 0.8)
        : _cutOutSize;

    final _cutOutLeft = (width - _cutOutSizeAdjusted) / 2;
    final _cutOutTop = (height - _cutOutSizeAdjusted) / 2;
    final _cutOutRight = _cutOutLeft + _cutOutSizeAdjusted;
    final _cutOutBottom = _cutOutTop + _cutOutSizeAdjusted;

    final _cutOutRect = Rect.fromLTRB(
      _cutOutLeft,
      _cutOutTop,
      _cutOutRight,
      _cutOutBottom,
    );

    final _backgroundPaint = Paint()
      ..color = overlayColor;

    final _borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final _cutOutRectPaint = Paint()
      ..color = Colors.transparent
      ..blendMode = BlendMode.clear;

    final _boxPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    canvas
      ..saveLayer(
        rect,
        _backgroundPaint,
      )
      ..drawRect(
        rect,
        _backgroundPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          _cutOutRect,
          Radius.circular(borderRadius),
        ),
        _cutOutRectPaint,
      )
      ..restore()
      ..drawRRect(
        RRect.fromRectAndRadius(
          _cutOutRect,
          Radius.circular(borderRadius),
        ),
        _boxPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.left - borderOffset,
            _cutOutRect.top - borderOffset,
            _cutOutRect.left + borderLength,
            _cutOutRect.top - borderOffset + borderWidth,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.left - borderOffset,
            _cutOutRect.top - borderOffset,
            _cutOutRect.left - borderOffset + borderWidth,
            _cutOutRect.top + borderLength,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.right - borderLength,
            _cutOutRect.top - borderOffset,
            _cutOutRect.right + borderOffset,
            _cutOutRect.top - borderOffset + borderWidth,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.right + borderOffset - borderWidth,
            _cutOutRect.top - borderOffset,
            _cutOutRect.right + borderOffset,
            _cutOutRect.top + borderLength,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.left - borderOffset,
            _cutOutRect.bottom - borderOffset - borderWidth + borderWidth,
            _cutOutRect.left + borderLength,
            _cutOutRect.bottom + borderOffset - borderWidth + borderWidth,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.left - borderOffset,
            _cutOutRect.bottom - borderLength,
            _cutOutRect.left - borderOffset + borderWidth,
            _cutOutRect.bottom + borderOffset,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.right - borderLength,
            _cutOutRect.bottom - borderOffset - borderWidth + borderWidth,
            _cutOutRect.right + borderOffset,
            _cutOutRect.bottom + borderOffset - borderWidth + borderWidth,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            _cutOutRect.right + borderOffset - borderWidth,
            _cutOutRect.bottom - borderLength,
            _cutOutRect.right + borderOffset,
            _cutOutRect.bottom + borderOffset,
          ),
          Radius.circular(borderRadius),
        ),
        _borderPaint,
      );
  }

  @override
  ShapeBorder scale(double t) {
    return QrScannerOverlayShape(
      borderColor: borderColor,
      borderWidth: borderWidth,
      overlayColor: overlayColor,
    );
  }
}

