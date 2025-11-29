import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../logic/catalog_cubit.dart';
import '../../data/catalog_repository.dart';
import '../../data/models/package_response.dart';
import '../../utils/package_type_translator.dart';

class SelectPackagePage extends StatelessWidget {
  final String mode; // 'renew' or 'upgrade'
  final int? currentPackageId; // For upgrade, filter packages that are more expensive
  final Function(PackageResponse) onPackageSelected;

  const SelectPackagePage({
    super.key,
    required this.mode,
    this.currentPackageId,
    required this.onPackageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CatalogCubit(CatalogRepository())..load(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(mode == 'renew' ? 'Chọn gói để gia hạn' : 'Chọn gói để nâng cấp'),
        ),
        body: BlocBuilder<CatalogCubit, CatalogState>(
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
                          context.read<CatalogCubit>().load();
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Filter packages based on mode
            List<PackageResponse> packages = state.packages;
            if (mode == 'renew' && currentPackageId != null) {
              // Gia hạn: chỉ hiển thị cùng gói
              packages = packages.where((p) => p.id == currentPackageId).toList();
            } else if (mode == 'upgrade' && currentPackageId != null) {
              // Find current package to compare price
              final currentPackage = packages.firstWhere(
                (p) => p.id == currentPackageId,
                orElse: () => packages.first,
              );
              // Filter: only show packages that are more expensive
              packages = packages.where((p) => p.price.compareTo(currentPackage.price) > 0).toList();
            }

            if (packages.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        mode == 'upgrade'
                            ? 'Không có gói nào đắt hơn để nâng cấp'
                            : 'Chưa có gói để gia hạn',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<CatalogCubit>().load(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: packages.length,
                itemBuilder: (context, index) {
                  final package = packages[index];
                  final priceFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      elevation: 2,
                      shadowColor: Colors.black.withValues(alpha: 0.1),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pop(package);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      package.name,
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      PackageTypeTranslator.translate(package.packageType),
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (package.description != null && package.description!.isNotEmpty)
                                Text(
                                  package.description!,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Text(
                                    priceFormat.format(package.price),
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  if (package.hasDiscount && package.originalPrice != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      priceFormat.format(package.originalPrice!),
                                      style: TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        color: Colors.grey.shade500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (package.numberOfSessions != null || package.durationDays != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  [
                                    if (package.numberOfSessions != null) '${package.numberOfSessions} buổi',
                                    if (package.durationDays != null) '${package.durationDays} ngày',
                                  ].join(' • '),
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

