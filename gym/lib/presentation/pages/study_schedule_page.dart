import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/member_packages_cubit.dart';
import '../../data/member_self_repository.dart';
import '../../data/models/subscription_response.dart';

class StudySchedulePage extends StatefulWidget {
  const StudySchedulePage({super.key});

  @override
  State<StudySchedulePage> createState() => _StudySchedulePageState();
}

class _StudySchedulePageState extends State<StudySchedulePage> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MemberPackagesCubit(MemberSelfRepository())..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lịch học'),
          elevation: 0,
        ),
        body: BlocBuilder<MemberPackagesCubit, MemberPackagesState>(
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
                          context.read<MemberPackagesCubit>().load();
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Lọc chỉ lấy các gói PT đang hoạt động
            final ptPackages = state.packages.where((p) => 
              p.packageType == 'PT_SESSION' && 
              p.status == 'ACTIVE'
            ).toList();

            if (ptPackages.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<MemberPackagesCubit>().load(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'Chưa có lịch học',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bạn chưa đăng ký gói PT nào',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey.shade500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            // Tính toán các ngày học
            final studyDays = _calculateStudyDays(ptPackages);

            return RefreshIndicator(
              onRefresh: () => context.read<MemberPackagesCubit>().load(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Month selector
                    _buildMonthSelector(context),
                    const SizedBox(height: 16),
                    // Calendar
                    _buildCalendar(context, _selectedMonth, studyDays),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Tính toán các ngày học dựa trên các gói PT
  Set<DateTime> _calculateStudyDays(List<SubscriptionResponse> ptPackages) {
    final studyDays = <DateTime>{};
    
    for (final subscription in ptPackages) {
      if (subscription.startDate == null || subscription.endDate == null) continue;
      if (subscription.allowedWeekdays == null || subscription.allowedWeekdays!.isEmpty) continue;
      
      final startDate = DateTime(
        subscription.startDate!.year,
        subscription.startDate!.month,
        subscription.startDate!.day,
      );
      final endDate = DateTime(
        subscription.endDate!.year,
        subscription.endDate!.month,
        subscription.endDate!.day,
      );
      
      // Parse allowedWeekdays (ví dụ: "MON,WED,FRI")
      final weekdays = subscription.allowedWeekdays!
          .split(',')
          .map((w) => w.trim().toUpperCase())
          .toList();
      
      // Map weekday names to numbers (1 = Monday, 7 = Sunday)
      final weekdayMap = {
        'MON': 1,
        'TUE': 2,
        'WED': 3,
        'THU': 4,
        'FRI': 5,
        'SAT': 6,
        'SUN': 7,
      };
      
      final allowedWeekdayNumbers = weekdays
          .where((w) => weekdayMap.containsKey(w))
          .map((w) => weekdayMap[w]!)
          .toSet();
      
      // Tính toán tất cả các ngày trong khoảng thời gian
      var currentDate = startDate;
      while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
        // weekday: 1 = Monday, 7 = Sunday
        final weekday = currentDate.weekday;
        if (allowedWeekdayNumbers.contains(weekday)) {
          studyDays.add(DateTime(currentDate.year, currentDate.month, currentDate.day));
        }
        currentDate = currentDate.add(const Duration(days: 1));
      }
    }
    
    return studyDays;
  }

  Widget _buildMonthSelector(BuildContext context) {
    // Format tháng bằng tiếng Việt không cần locale data
    final monthNames = [
      'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
    ];
    final monthYear = '${monthNames[_selectedMonth.month - 1]} ${_selectedMonth.year}';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
              });
            },
          ),
          Text(
            monthYear,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context, DateTime month, Set<DateTime> studyDays) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);
    
    // Tìm ngày đầu tiên của tuần (thứ 2)
    var startDate = firstDayOfMonth;
    while (startDate.weekday != 1) {
      startDate = startDate.subtract(const Duration(days: 1));
    }
    
    // Tìm ngày cuối cùng của tuần (chủ nhật)
    var endDate = lastDayOfMonth;
    while (endDate.weekday != 7) {
      endDate = endDate.add(const Duration(days: 1));
    }
    
    final weeks = <List<DateTime>>[];
    var currentDate = startDate;
    while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
      final week = <DateTime>[];
      for (int i = 0; i < 7; i++) {
        week.add(DateTime(currentDate.year, currentDate.month, currentDate.day));
        currentDate = currentDate.add(const Duration(days: 1));
      }
      weeks.add(week);
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Weekday headers
            Row(
              children: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'].map((day) {
                return Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            // Calendar days
            ...weeks.map((week) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: week.map((date) {
                  final isCurrentMonth = date.month == month.month;
                  final isStudyDay = studyDays.contains(DateTime(date.year, date.month, date.day));
                  final isToday = date.year == DateTime.now().year &&
                      date.month == DateTime.now().month &&
                      date.day == DateTime.now().day;
                  
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Có thể thêm chi tiết ngày học ở đây
                      },
                      child: Container(
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isStudyDay
                              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: isToday
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 2,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            '${date.day}',
                            style: TextStyle(
                              color: isCurrentMonth
                                  ? (isStudyDay
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.black87)
                                  : Colors.grey.shade400,
                              fontWeight: isStudyDay ? FontWeight.bold : FontWeight.normal,
                              fontSize: isToday ? 16 : 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

