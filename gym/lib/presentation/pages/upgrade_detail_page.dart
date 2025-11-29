import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/package_response.dart';
import '../../data/models/subscription_response.dart';
import '../../data/member_self_repository.dart';

class UpgradeDetailPage extends StatefulWidget {
  final SubscriptionResponse currentSubscription;
  final PackageResponse newPackage;

  const UpgradeDetailPage({
    super.key,
    required this.currentSubscription,
    required this.newPackage,
  });

  @override
  State<UpgradeDetailPage> createState() => _UpgradeDetailPageState();
}

class _UpgradeDetailPageState extends State<UpgradeDetailPage> {
  String? selectedPaymentMethod;
  bool _isLoading = true;
  double? _currentPackagePrice;
  double? _newPackagePrice;
  double? _refundValue;
  double? _amountToPay;
  String? _error;

  @override
  void initState() {
    super.initState();
    selectedPaymentMethod = 'CASH';
    _loadCalculation();
  }

  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<void> _loadCalculation() async {
    try {
      final repository = MemberSelfRepository();
      final calculation = await repository.calculateUpgradePrice(
        subscriptionId: widget.currentSubscription.subscriptionId,
        newPackageId: widget.newPackage.id,
      );
      
      setState(() {
        _currentPackagePrice = _parseDouble(calculation['currentPackagePrice']) ?? 0.0;
        _newPackagePrice = _parseDouble(calculation['newPackagePrice']) ?? 0.0;
        _refundValue = _parseDouble(calculation['refundValue']) ?? 0.0;
        _amountToPay = _parseDouble(calculation['amountToPay']) ?? 0.0;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final priceFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
    
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chi tiết nâng cấp'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chi tiết nâng cấp'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                const SizedBox(height: 16),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _error = null;
                    });
                    _loadCalculation();
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentPrice = _currentPackagePrice ?? widget.currentSubscription.price ?? 0.0;
    final finalNewPrice = _newPackagePrice ?? widget.newPackage.displayPrice;
    final refundValue = _refundValue ?? 0.0;
    final amountToPay = _amountToPay ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết nâng cấp'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thông tin gói hiện tại
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gói hiện tại',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.currentSubscription.packageName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      priceFormat.format(currentPrice),
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Thông tin gói mới
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gói nâng cấp',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.newPackage.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          priceFormat.format(finalNewPrice),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (widget.newPackage.hasDiscount && widget.newPackage.originalPrice != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            priceFormat.format(widget.newPackage.originalPrice!),
                            style: TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey.shade500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Tính toán chi phí
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tính toán chi phí',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Giá gói mới:'),
                        Text(
                          priceFormat.format(finalNewPrice),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Giá trị hoàn lại:'),
                        Text(
                          '- ${priceFormat.format(refundValue)}',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Phải trả thêm:',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          priceFormat.format(amountToPay),
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Chọn phương thức thanh toán
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hình thức thanh toán',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    RadioListTile<String>(
                      title: const Row(
                        children: [
                          Icon(Icons.money, size: 20),
                          SizedBox(width: 8),
                          Text('Tiền mặt'),
                        ],
                      ),
                      value: 'CASH',
                      groupValue: selectedPaymentMethod,
                      onChanged: (value) {
                        setState(() {
                          selectedPaymentMethod = value;
                        });
                      },
                    ),
                    RadioListTile<String>(
                      title: const Row(
                        children: [
                          Icon(Icons.credit_card, size: 20),
                          SizedBox(width: 8),
                          Text('VNPay (Online)'),
                        ],
                      ),
                      value: 'VN_PAY',
                      groupValue: selectedPaymentMethod,
                      onChanged: (value) {
                        setState(() {
                          selectedPaymentMethod = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Nút xác nhận
            ElevatedButton(
              onPressed: selectedPaymentMethod != null
                  ? () {
                      Navigator.of(context).pop({
                        'package': widget.newPackage,
                        'paymentMethod': selectedPaymentMethod,
                      });
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
              child: const Text(
                'Xác nhận nâng cấp',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

