import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/member_self_repository.dart';
import '../../data/models/transaction_response.dart';
import '../../data/models/check_in_log_response.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MemberSelfRepository _repository = MemberSelfRepository();

  List<TransactionResponse>? _transactions;
  List<CheckInLogResponse>? _checkInLogs;
  bool _loadingTransactions = true;
  bool _loadingCheckInLogs = true;
  String? _errorTransactions;
  String? _errorCheckInLogs;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    _loadTransactions();
    _loadCheckInLogs();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _loadingTransactions = true;
      _errorTransactions = null;
    });
    try {
      final transactions = await _repository.getMyTransactions();
      setState(() {
        _transactions = transactions;
        _loadingTransactions = false;
      });
    } catch (e) {
      setState(() {
        _errorTransactions = e.toString();
        _loadingTransactions = false;
      });
    }
  }

  Future<void> _loadCheckInLogs() async {
    setState(() {
      _loadingCheckInLogs = true;
      _errorCheckInLogs = null;
    });
    try {
      final logs = await _repository.getMyCheckInLogs();
      setState(() {
        _checkInLogs = logs;
        _loadingCheckInLogs = false;
      });
    } catch (e) {
      setState(() {
        _errorCheckInLogs = e.toString();
        _loadingCheckInLogs = false;
      });
    }
  }

  String _formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) return '--';
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) {
      return '$hours giờ $minutes phút';
    }
    return '$minutes phút';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử')),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Lịch sử thanh toán'),
              Tab(text: 'Lịch sử điểm danh'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Lịch sử thanh toán
                _buildTransactionsTab(),
                // Tab 2: Lịch sử điểm danh
                _buildCheckInLogsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab() {
    if (_loadingTransactions) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorTransactions != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Lỗi: $_errorTransactions',
              style: TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadTransactions,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }
    final transactions = _transactions ?? [];
    if (transactions.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadTransactions,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: const Center(child: Text('Chưa có giao dịch nào')),
          ),
        ),
      );
    }
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final amountFormat = NumberFormat('#,###');
    return RefreshIndicator(
      onRefresh: _loadTransactions,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final tx = transactions[index];
          final isCompleted = tx.status == 'COMPLETED';
          final isRefund = tx.amount < 0;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? (isRefund
                            ? Colors.orange.withOpacity(0.1)
                            : Colors.green.withOpacity(0.1))
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isRefund
                      ? Icons.arrow_back
                      : (isCompleted ? Icons.check_circle : Icons.pending),
                  color: isRefund
                      ? Colors.orange
                      : (isCompleted ? Colors.green : Colors.grey),
                  size: 24,
                ),
              ),
              title: Text(
                tx.transactionType,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(tx.description),
                  const SizedBox(height: 4),
                  Text(
                    dateFormat.format(tx.transactionDate),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${amountFormat.format(tx.amount.toInt().abs())}\u00A0₫',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isRefund
                          ? Colors.orange
                          : (isCompleted
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey),
                      fontSize: 16,
                    ),
                  ),
                  if (isRefund)
                    const Text(
                      'Hoàn tiền',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? Colors.green.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isCompleted ? 'Đã thanh toán' : tx.status,
                        style: TextStyle(
                          fontSize: 10,
                          color: isCompleted
                              ? Colors.green.shade700
                              : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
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

  Widget _buildCheckInLogsTab() {
    if (_loadingCheckInLogs) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorCheckInLogs != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Lỗi: $_errorCheckInLogs',
              style: TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCheckInLogs,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }
    final logs = _checkInLogs ?? [];
    if (logs.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadCheckInLogs,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: const Center(child: Text('Chưa có lịch sử điểm danh nào')),
          ),
        ),
      );
    }
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    return RefreshIndicator(
      onRefresh: _loadCheckInLogs,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: logs.length,
        itemBuilder: (context, index) {
          final log = logs[index];
          final isActive = !log.isCheckedOut;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isActive ? Colors.blue.shade50 : null,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isActive ? Icons.fitness_center : Icons.check_circle,
                      color: isActive ? Colors.orange : Colors.blue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.packageName ?? 'Gói tập',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (log.checkInTime != null) ...[
                          Row(
                            children: [
                              const Icon(
                                Icons.login,
                                size: 14,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Vào: ${dateFormat.format(log.checkInTime!)}',
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                        if (log.checkOutTime != null) ...[
                          Row(
                            children: [
                              const Icon(
                                Icons.logout,
                                size: 14,
                                color: Colors.red,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Ra: ${dateFormat.format(log.checkOutTime!)}',
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                        if (log.checkOutTime == null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Đang tập',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        if (log.sessionDurationSeconds != null &&
                            log.sessionDurationSeconds! > 0) ...[
                          Text(
                            'Thời gian tập: ${_formatDuration(log.sessionDurationSeconds)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        if (log.remainingSessionsAtCheckIn != null &&
                            (log.packageType == 'PT_SESSION' ||
                                log.packageType == 'PER_VISIT')) ...[
                          Text(
                            'Còn lại: ${log.remainingSessionsAtCheckIn} buổi',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isActive ? 'Đang tập' : 'Hoàn thành',
                      style: TextStyle(
                        fontSize: 10,
                        color: isActive
                            ? Colors.orange.shade700
                            : Colors.green.shade700,
                        fontWeight: FontWeight.w600,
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
