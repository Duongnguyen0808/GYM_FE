import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../data/models/package_response.dart';
import '../../data/models/cart_item.dart';
import '../../logic/member_cart_cubit.dart';
import '../../logic/available_time_slots_cubit.dart';
import '../../data/catalog_repository.dart';
import '../../utils/package_type_translator.dart';
import '../../utils/weekday_translator.dart';

class PackageDetailPage extends StatefulWidget {
  final PackageResponse package;
  
  const PackageDetailPage({super.key, required this.package});

  @override
  State<PackageDetailPage> createState() => _PackageDetailPageState();
}

class _PackageDetailPageState extends State<PackageDetailPage> {
  String? selectedTimeSlot;

  @override
  Widget build(BuildContext context) {
    final hasDiscount = widget.package.hasDiscount;
    final displayPrice = widget.package.displayPrice;
    final originalPrice = widget.package.originalPrice ?? widget.package.price;
    
    final details = <Map<String, String?>>[];
    if (widget.package.durationDays != null) {
      details.add({'icon': 'calendar_today', 'label': 'Thời hạn', 'value': '${widget.package.durationDays} ngày'});
    }
    if (widget.package.numberOfSessions != null) {
      details.add({'icon': 'fitness_center', 'label': 'Số buổi', 'value': '${widget.package.numberOfSessions} buổi'});
    }
    if (widget.package.startTimeLimit != null && widget.package.endTimeLimit != null) {
      details.add({'icon': 'schedule', 'label': 'Giờ tập', 'value': '${widget.package.startTimeLimit} - ${widget.package.endTimeLimit}'});
    }
    // Thêm thông tin thứ trong tuần cho gói PT
    if (widget.package.packageType == 'PT_SESSION' && widget.package.allowedWeekdays != null && widget.package.allowedWeekdays!.isNotEmpty) {
      final weekdaysStr = WeekdayTranslator.translateWeekdaysToString(widget.package.allowedWeekdays);
      if (weekdaysStr.isNotEmpty) {
        details.add({'icon': 'event', 'label': 'Thứ tập', 'value': weekdaysStr});
      }
    }

    // Nếu là gói PT, cần có BlocProvider cho AvailableTimeSlotsCubit
    if (widget.package.packageType == 'PT_SESSION') {
      return BlocProvider(
        create: (context) => AvailableTimeSlotsCubit(CatalogRepository())..loadAvailableTimeSlots(widget.package.id),
        child: _buildContent(context, details, hasDiscount, displayPrice, originalPrice),
      );
    }

    return _buildContent(context, details, hasDiscount, displayPrice, originalPrice);
  }

  Widget _buildContent(BuildContext context, List<Map<String, String?>> details, bool hasDiscount, double displayPrice, double originalPrice) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết gói'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image section
            Container(
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    Colors.white,
                  ],
                ),
              ),
              child: widget.package.imageUrl != null && widget.package.imageUrl!.isNotEmpty
                  ? Image.network(
                      widget.package.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Icon(Icons.image_not_supported, size: 80, color: Colors.grey.shade400),
                      ),
                    )
                  : Center(
                      child: Icon(Icons.fitness_center, size: 80, color: Colors.grey.shade400),
                    ),
            ),
            
            // Content section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Package type badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      PackageTypeTranslator.translate(widget.package.packageType),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Package name
                  Text(
                    widget.package.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Price section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: hasDiscount 
                          ? Theme.of(context).colorScheme.error.withValues(alpha: 0.1)
                          : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasDiscount) ...[
                          Text(
                            'Giá gốc',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${NumberFormat('#,###').format(originalPrice.toInt())}\u00A0₫',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey.shade600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Giá khuyến mãi',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          '${NumberFormat('#,###').format(displayPrice.toInt())}\u00A0₫',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: hasDiscount 
                                    ? Theme.of(context).colorScheme.error
                                    : Theme.of(context).colorScheme.primary,
                                fontSize: 24,
                              ),
                        ),
                        if (hasDiscount) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.error,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Giảm ${((originalPrice - displayPrice) / originalPrice * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Description
                  if (widget.package.description != null && widget.package.description!.isNotEmpty) ...[
                    Text(
                      'Mô tả',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.package.description!,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey.shade700,
                            height: 1.6,
                          ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  
                  // Details
                  if (details.isNotEmpty) ...[
                    Text(
                      'Thông tin chi tiết',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ...details.map((detail) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _getIconData(detail['icon']!),
                              color: Theme.of(context).colorScheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail['label']!,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey.shade600,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  detail['value']!,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 24),
                  ],
                  
                  // Time slot selection for PT packages
                  if (widget.package.packageType == 'PT_SESSION') ...[
                    Text(
                      'Chọn khung giờ *',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    BlocBuilder<AvailableTimeSlotsCubit, AvailableTimeSlotsState>(
                      builder: (context, state) {
                        if (state.loading) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (state.error != null) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.error_outline, color: Colors.red.shade300),
                                const SizedBox(height: 8),
                                Text(
                                  state.error!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.red.shade700),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    context.read<AvailableTimeSlotsCubit>().loadAvailableTimeSlots(widget.package.id);
                                  },
                                  child: const Text('Thử lại'),
                                ),
                              ],
                            ),
                          );
                        }

                        // Lọc chỉ lấy các slot available
                        final availableSlots = state.slots.where((slot) => slot.available).toList();

                        if (availableSlots.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.event_busy, color: Colors.grey.shade400),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Hiện tại không có khung giờ trống',
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: availableSlots.map((slot) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: selectedTimeSlot == slot.timeSlot
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.grey.shade300,
                                width: selectedTimeSlot == slot.timeSlot ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              color: selectedTimeSlot == slot.timeSlot
                                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                                  : Colors.white,
                            ),
                            child: RadioListTile<String>(
                              title: Text(slot.displayName),
                              subtitle: Text('${slot.startTime} - ${slot.endTime}'),
                              value: slot.timeSlot,
                              groupValue: selectedTimeSlot,
                              onChanged: (value) {
                                setState(() {
                                  selectedTimeSlot = value;
                                });
                              },
                              activeColor: Theme.of(context).colorScheme.primary,
                            ),
                          )).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                  
                  // Add to cart button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Nếu là gói PT, cần chọn khung giờ trước
                        if (widget.package.packageType == 'PT_SESSION') {
                          if (selectedTimeSlot == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vui lòng chọn khung giờ'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          final cartItem = CartItem(
                            type: CartItemType.package,
                            package: widget.package,
                            quantity: 1,
                            timeSlot: selectedTimeSlot,
                          );
                          context.read<MemberCartCubit>().addPackage(cartItem);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Đã thêm "${widget.package.name}" vào giỏ hàng'),
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        } else {
                          // Gói thông thường, thêm trực tiếp vào giỏ hàng
                          final cartItem = CartItem(
                            type: CartItemType.package,
                            package: widget.package,
                            quantity: 1,
                          );
                          context.read<MemberCartCubit>().addPackage(cartItem);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Đã thêm "${widget.package.name}" vào giỏ hàng'),
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 24),
                      label: const Text(
                        'Thêm vào giỏ hàng',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'calendar_today':
        return Icons.calendar_today;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'schedule':
        return Icons.schedule;
      case 'event':
        return Icons.event;
      default:
        return Icons.info;
    }
  }
}

