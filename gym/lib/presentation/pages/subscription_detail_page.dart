import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../data/models/subscription_response.dart';
import '../../data/models/check_in_log_response.dart';
import '../../data/member_self_repository.dart';
import '../../utils/status_translator.dart';
import '../../utils/time_slot_translator.dart';
import 'qr_scanner_page.dart';
import 'select_package_page.dart';
import 'upgrade_detail_page.dart';
import '../../data/models/package_response.dart';

class SubscriptionDetailPage extends StatefulWidget {
  final SubscriptionResponse subscription;
  
  const SubscriptionDetailPage({super.key, required this.subscription});

  @override
  State<SubscriptionDetailPage> createState() => _SubscriptionDetailPageState();
}

class _SubscriptionDetailPageState extends State<SubscriptionDetailPage> {
  SubscriptionResponse? _currentSubscription;
  bool _isCheckedIn = false;
  DateTime? _checkInTime;
  final MemberSelfRepository _repository = MemberSelfRepository();
  CheckInLogResponse? _activeCheckIn;
  bool _isProcessingAction = false; // Prevent double-click on action buttons

  Timer? _workoutTimer;
  
  @override
  void initState() {
    super.initState();
    _currentSubscription = widget.subscription;
    _loadActiveCheckIn();
    // Start timer to update workout duration in real-time
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_activeCheckIn != null && _activeCheckIn!.checkInTime != null && _activeCheckIn!.checkOutTime == null) {
        setState(() {
          // Trigger rebuild to update workout duration
        });
      }
    });
  }

  @override
  void dispose() {
    _workoutTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadActiveCheckIn() async {
    try {
      final activeCheckIn = await _repository.getMyActiveCheckIn();
      setState(() {
        _activeCheckIn = activeCheckIn;
        if (activeCheckIn != null && activeCheckIn.checkInTime != null) {
          _isCheckedIn = true;
          _checkInTime = activeCheckIn.checkInTime;
        } else {
          _isCheckedIn = false;
          _checkInTime = null;
        }
      });
    } catch (e) {
      // Ignore errors
    }
  }

  Future<void> _refreshSubscription() async {
    // Refresh subscription data from API
    try {
      final packages = await _repository.getMyPackages();
      final updated = packages.firstWhere(
        (p) => p.subscriptionId == widget.subscription.subscriptionId,
        orElse: () => widget.subscription,
      );
      setState(() {
        _currentSubscription = updated;
      });
      // Also refresh active check-in
      await _loadActiveCheckIn();
    } catch (e) {
      // Ignore errors, keep current subscription
    }
  }

  String _formatWorkoutDuration(DateTime? checkInTime) {
    if (checkInTime == null) return '';
    final now = DateTime.now();
    final duration = now.difference(checkInTime);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '$hours giờ $minutes phút';
    } else if (minutes > 0) {
      return '$minutes phút $seconds giây';
    } else {
      return '$seconds giây';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _currentSubscription ?? widget.subscription;
    final startDateStr = s.startDate != null 
        ? DateFormat('dd/MM/yyyy').format(s.startDate!)
        : 'N/A';
    final endDateStr = s.endDate != null 
        ? DateFormat('dd/MM/yyyy').format(s.endDate!)
        : 'N/A';
    final statusText = StatusTranslator.translateStatus(s.status);
    final statusColor = StatusTranslator.getStatusColor(s.status);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(s.packageName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Avatar/Image
            if (s.imageUrl != null && s.imageUrl!.isNotEmpty)
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey.shade100,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    s.imageUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey.shade200,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / 
                                  loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: Icon(Icons.fitness_center, size: 60, color: Colors.grey.shade400),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            
            // Package Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.packageName,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Từ ngày:', startDateStr),
                    _buildInfoRow('Đến ngày:', endDateStr),
                    if (s.isPtSession || s.remainingSessions != null)
                      _buildInfoRow(
                        'Số buổi còn lại:', 
                        '${s.remainingSessions ?? 0} buổi',
                      ),
                    if (s.ptFullName != null)
                      _buildInfoRow('PT phụ trách:', s.ptFullName!),
                    if (s.timeSlot != null)
                      _buildInfoRow('Khung giờ:', TimeSlotTranslator.translateTimeSlot(s.timeSlot)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Trạng thái: '),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: StatusTranslator.getStatusLightColor(s.status),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Check-in status indicator with real-time workout duration
                    if (_isCheckedIn && s.status == 'ACTIVE' && _checkInTime != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.fitness_center, color: Colors.blue.shade700, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Đang tập',
                                      style: TextStyle(
                                        color: Colors.blue.shade700,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      'Bắt đầu: ${DateFormat('HH:mm').format(_checkInTime!)}',
                                      style: TextStyle(
                                        color: Colors.blue.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Thời gian tập: ${_formatWorkoutDuration(_checkInTime)}',
                                      style: TextStyle(
                                        color: Colors.blue.shade700,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // QR Code Scanner Section
            if (s.status == 'ACTIVE')
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Check-in/Check-out',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Quét QR code tại phòng gym để check-in hoặc check-out',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => QrScannerPage(
                                  subscriptionId: s.subscriptionId,
                                  onScanSuccess: (result) async {
                                    // Refresh subscription data immediately to update session count
                                    await _refreshSubscription();
                                    
                                    // Update check-in status based on result
                                    // Check-in messages: "Đã vào phòng tập", "Đang tập PT", "Đang tập — Còn lại", "Bắt đầu tập"
                                    // Check-out messages: "Đã ra về", "Check-out", "Tổng thời gian tập"
                                    if (result.contains('Đã vào phòng tập') || 
                                        result.contains('Bắt đầu tập') || 
                                        result.contains('Đang tập PT') ||
                                        result.contains('Đang tập — Còn lại')) {
                                      // Load active check-in to get exact check-in time
                                      await _loadActiveCheckIn();
                                    } else if (result.contains('Đã ra về') || 
                                               result.contains('Check-out') || 
                                               result.contains('Tổng thời gian tập')) {
                                      setState(() {
                                        _isCheckedIn = false;
                                        _checkInTime = null;
                                        _activeCheckIn = null;
                                      });
                                    }
                                    
                                    // Show message after refresh
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(result),
                                          backgroundColor: Colors.green,
                                          duration: const Duration(seconds: 4),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.qr_code_scanner, size: 28),
                          label: const Text(
                            'Mở camera quét QR code',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            
            // Action Buttons
            if (s.status == 'ACTIVE')
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isProcessingAction ? null : () => _handleRenew(context, s),
                          icon: _isProcessingAction 
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.refresh),
                          label: const Text('Gia hạn'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isProcessingAction ? null : () => _handleUpgrade(context, s),
                          icon: _isProcessingAction
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.arrow_upward),
                          label: const Text('Nâng cấp'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isProcessingAction ? null : () => _handleCancel(context, s),
                      icon: _isProcessingAction
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cancel_outlined),
                      label: const Text('Hủy gói'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRenew(BuildContext context, SubscriptionResponse subscription) async {
    if (_isProcessingAction) return;
    setState(() => _isProcessingAction = true);
    try {
      // Gia hạn chỉ cho phép chọn cùng gói
      final selectedPackage = await Navigator.of(context).push<PackageResponse>(
        MaterialPageRoute(
          builder: (context) => SelectPackagePage(
            mode: 'renew',
            currentPackageId: subscription.packageId, // Chỉ hiển thị cùng gói
            onPackageSelected: (_) {},
          ),
        ),
      );

      if (selectedPackage == null) return;
      
      // Kiểm tra phải cùng gói
      if (selectedPackage.id != subscription.packageId) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gia hạn chỉ được áp dụng cho cùng gói tập'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Show payment method dialog
      final paymentMethod = await _showPaymentMethodDialog(context);
      if (paymentMethod == null) return;

      // Show loading
      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        await _repository.renewSubscription(
          packageId: selectedPackage.id,
          paymentMethod: paymentMethod,
          assignedPtId: null, // Backend will keep current PT if not provided
        );

        if (!context.mounted) return;
        Navigator.of(context).pop(); // Close loading
        Navigator.of(context).pop(); // Close select package page if still open

        // Refresh subscription
        await _refreshSubscription();

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gia hạn gói tập thành công!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!context.mounted) return;
        Navigator.of(context).pop(); // Close loading
        final errorMessage = _extractErrorMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi gia hạn: $errorMessage'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      final errorMessage = _extractErrorMessage(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi gia hạn: $errorMessage'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessingAction = false);
      }
    }
  }

  Future<void> _handleUpgrade(BuildContext context, SubscriptionResponse subscription) async {
    if (_isProcessingAction) return;
    setState(() => _isProcessingAction = true);
    try {
      final selectedPackage = await Navigator.of(context).push<PackageResponse>(
        MaterialPageRoute(
          builder: (context) => SelectPackagePage(
            mode: 'upgrade',
            currentPackageId: subscription.packageId,
            onPackageSelected: (_) {},
          ),
        ),
      );

      if (selectedPackage == null) return;

      // Hiển thị trang chi tiết nâng cấp với tính toán giá
      final result = await Navigator.of(context).push<Map<String, dynamic>>(
        MaterialPageRoute(
          builder: (context) => UpgradeDetailPage(
            currentSubscription: subscription,
            newPackage: selectedPackage,
          ),
        ),
      );

      if (result == null) {
        if (mounted) setState(() => _isProcessingAction = false);
        return;
      }

      final paymentMethod = result['paymentMethod']?.toString() ?? 'CASH';

      // Show loading
      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        await _repository.upgradeSubscription(
          subscriptionId: subscription.subscriptionId,
          newPackageId: selectedPackage.id,
          paymentMethod: paymentMethod,
        );

        if (!context.mounted) return;
        Navigator.of(context).pop(); // Close loading
        Navigator.of(context).pop(); // Close select package page if still open

        // Refresh subscription
        await _refreshSubscription();

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nâng cấp gói tập thành công!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!context.mounted) return;
        Navigator.of(context).pop(); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleCancel(BuildContext context, SubscriptionResponse subscription) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận hủy gói'),
        content: const Text(
          'Bạn có chắc chắn muốn hủy gói tập này?\n\n'
          'Sau khi hủy, gói sẽ được đánh dấu là "Đã hủy". '
          'Để được hoàn tiền, vui lòng liên hệ chi nhánh gần nhất.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Không'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hủy gói'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Show loading
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await _repository.cancelSubscription(subscription.subscriptionId);

      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close loading

      // Refresh subscription
      await _refreshSubscription();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã hủy gói tập. Liên hệ chi nhánh gần nhất để được hoàn tiền.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close loading
      final errorMessage = _extractErrorMessage(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi hủy gói: $errorMessage'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessingAction = false);
      }
    }
  }

  Future<String?> _showPaymentMethodDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn hình thức thanh toán'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.money),
              title: const Text('Tiền mặt'),
              onTap: () => Navigator.of(context).pop('CASH'),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('VNPay (Online)'),
              onTap: () => Navigator.of(context).pop('VN_PAY'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  String _extractErrorMessage(dynamic error) {
    final errorStr = error.toString();
    // Extract meaningful error message
    if (errorStr.contains('Exception: ')) {
      return errorStr.split('Exception: ').last;
    }
    if (errorStr.contains('Số điện thoại đã được đăng ký')) {
      return 'Số điện thoại đã được đăng ký bởi người khác';
    }
    if (errorStr.contains('Forbidden') || errorStr.contains('403')) {
      return 'Bạn không có quyền thực hiện thao tác này';
    }
    if (errorStr.contains('Not Found') || errorStr.contains('404')) {
      return 'Không tìm thấy tài nguyên';
    }
    if (errorStr.contains('timeout') || errorStr.contains('Timeout')) {
      return 'Kết nối quá lâu. Vui lòng thử lại';
    }
    if (errorStr.contains('Network') || errorStr.contains('SocketException')) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra kết nối internet';
    }
    return errorStr.replaceAll('Exception: ', '');
  }
}

