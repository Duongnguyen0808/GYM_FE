import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/package_response.dart';
import '../../data/models/cart_item.dart';
import '../../logic/member_cart_cubit.dart';
import '../../logic/available_time_slots_cubit.dart';
import '../../utils/weekday_translator.dart';

class PtTimeSlotSelectionPage extends StatefulWidget {
  final PackageResponse package;
  
  const PtTimeSlotSelectionPage({super.key, required this.package});

  @override
  State<PtTimeSlotSelectionPage> createState() => _PtTimeSlotSelectionPageState();
}

class _PtTimeSlotSelectionPageState extends State<PtTimeSlotSelectionPage> {
  String? selectedTimeSlot;
  bool _hasLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load available time slots khi trang được mở (chỉ load 1 lần)
    if (!_hasLoaded) {
      _hasLoaded = true;
      context.read<AvailableTimeSlotsCubit>().loadAvailableTimeSlots(widget.package.id);
    }
  }

  void _addToCart() {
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
    
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn khung giờ'),
        elevation: 0,
      ),
      body: BlocBuilder<AvailableTimeSlotsCubit, AvailableTimeSlotsState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      Text(
                        state.error!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          context.read<AvailableTimeSlotsCubit>().loadAvailableTimeSlots(widget.package.id);
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Lọc chỉ lấy các slot available
            final availableSlots = state.slots.where((slot) => slot.available).toList();

            if (availableSlots.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'Hiện tại không có khung giờ trống',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Vui lòng thử lại sau',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade500,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Package info
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.package.name,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            if (widget.package.numberOfSessions != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${widget.package.numberOfSessions} buổi',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                              ),
                            ],
                            if (widget.package.allowedWeekdays != null && widget.package.allowedWeekdays!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.event, size: 16, color: Colors.grey.shade600),
                                  const SizedBox(width: 4),
                                  Text(
                                    WeekdayTranslator.translateWeekdaysToString(widget.package.allowedWeekdays),
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: Colors.grey.shade600,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Time slot selection
                    Text(
                      'Chọn khung giờ *',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    
                    ...availableSlots.map((slot) => Container(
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
                    )),
                    
                    const SizedBox(height: 24),
                    
                    // Add to cart button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _addToCart,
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
                  ],
                ),
              ),
            );
          },
        ),
    );
  }
}

