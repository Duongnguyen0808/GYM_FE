import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/member_packages_cubit.dart';
import '../../data/member_self_repository.dart';
import '../../data/models/subscription_response.dart';
import '../../utils/status_translator.dart';
import 'subscription_detail_page.dart';

class MemberPackagesPage extends StatefulWidget {
  const MemberPackagesPage({super.key});

  @override
  State<MemberPackagesPage> createState() => _MemberPackagesPageState();
}

class _MemberPackagesPageState extends State<MemberPackagesPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MemberPackagesCubit(MemberSelfRepository())..load(),
      child: BlocBuilder<MemberPackagesCubit, MemberPackagesState>(
        builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          if (state.error != null) {
            final msg = state.error!;
            final forbidden = msg.toLowerCase().contains('forbidden') || msg.contains('403');
            return Center(
              child: Text(
                forbidden
                    ? 'Bạn chưa phải HỘI VIÊN hoặc chưa mua gói nào. Hãy vào "Gói đang bán" để chọn và thanh toán.'
                    : msg,
                textAlign: TextAlign.center,
              ),
            );
          }
          if (state.packages.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => context.read<MemberPackagesCubit>().load(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: const Center(child: Text('Chưa có gói tập')),
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<MemberPackagesCubit>().load(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: state.packages.length,
            itemBuilder: (context, i) {
              final SubscriptionResponse s = state.packages[i];
              final startDateStr = s.startDate != null 
                  ? '${s.startDate!.day}/${s.startDate!.month}/${s.startDate!.year}'
                  : 'N/A';
              final endDateStr = s.endDate != null 
                  ? '${s.endDate!.day}/${s.endDate!.month}/${s.endDate!.year}'
                  : 'N/A';
              final statusText = StatusTranslator.translateStatus(s.status);
              final statusColor = StatusTranslator.getStatusColor(s.status);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: InkWell(
                  onTap: () async {
                    // Navigate to detail page and refresh when returning
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => SubscriptionDetailPage(subscription: s),
                      ),
                    );
                    // Refresh packages list when returning from detail page
                    if (mounted) {
                      context.read<MemberPackagesCubit>().load();
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Avatar/Image
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey.shade100,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: s.imageUrl != null && s.imageUrl!.isNotEmpty
                                ? Image.network(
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
                                      child: Icon(Icons.fitness_center, color: Colors.grey.shade400, size: 30),
                                    ),
                                  )
                                : Container(
                                    color: Colors.grey.shade200,
                                    child: Icon(Icons.fitness_center, color: Colors.grey.shade400, size: 30),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.packageName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (s.startDate != null || s.endDate != null)
                                Text(
                                  'Từ: $startDateStr - Đến: $endDateStr',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              if (s.remainingSessions != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Còn lại: ${s.remainingSessions} buổi',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: StatusTranslator.getStatusLightColor(s.status),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  statusText,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              );
            },
            ),
          );
        },
      ),
    );
  }
}