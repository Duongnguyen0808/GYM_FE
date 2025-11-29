import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../logic/catalog_cubit.dart';
import '../../data/catalog_repository.dart';
import '../../data/models/package_response.dart';
import '../../data/models/cart_item.dart';
import '../../logic/member_cart_cubit.dart';
import '../../utils/package_type_translator.dart';
import 'package_detail_page.dart';

class PackagesCatalogPage extends StatelessWidget {
  const PackagesCatalogPage({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CatalogCubit(CatalogRepository())..load()),
        BlocProvider.value(value: context.read<MemberCartCubit>()),
      ],
      child: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (state.error != null) {
            final msg = state.error!;
            final forbidden = msg.toLowerCase().contains('forbidden') || msg.contains('403');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  forbidden
                      ? 'Bạn đang đăng nhập không phải HỘI VIÊN. Vui lòng dùng tài khoản hội viên để xem gói đang bán.'
                      : msg,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            );
          }
          final pkgs = state.packages;
          if (pkgs.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => context.read<CatalogCubit>().load(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có gói đang bán',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<CatalogCubit>().load(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: pkgs.length,
            itemBuilder: (context, i) {
              final PackageResponse p = pkgs[i];
              final details = <String>[
                if (p.durationDays != null) '${p.durationDays} ngày',
                if (p.numberOfSessions != null) '${p.numberOfSessions} buổi',
                if (p.startTimeLimit != null && p.endTimeLimit != null) '${p.startTimeLimit} - ${p.endTimeLimit}',
              ].join(' • ');
              
              final hasDiscount = p.hasDiscount;
              final displayPrice = p.displayPrice;
              final originalPrice = p.originalPrice ?? p.price;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.1),
                    child: InkWell(
                    onTap: () {
                      final cartCubit = context.read<MemberCartCubit>();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => BlocProvider.value(
                            value: cartCubit,
                            child: PackageDetailPage(package: p),
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Image
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.grey.shade100,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                                  ? Image.network(
                                      p.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey.shade200,
                                        child: Icon(Icons.image_not_supported, color: Colors.grey.shade400),
                                      ),
                                    )
                                  : Container(
                                      color: Colors.grey.shade200,
                                      child: Icon(Icons.fitness_center, color: Colors.grey.shade400, size: 40),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Package name
                                Text(
                                  p.name,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                // Package type badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    PackageTypeTranslator.translate(p.packageType),
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Description
                                if (p.description != null && p.description!.isNotEmpty)
                                  Text(
                                    p.description!,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: Colors.grey.shade700,
                                        ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                if (p.description != null && p.description!.isNotEmpty)
                                  const SizedBox(height: 6),
                                // Details
                                if (details.isNotEmpty)
                                  Row(
                                    children: [
                                      Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                                      const SizedBox(width: 4),
                                      Text(
                                        details,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: Colors.grey.shade600,
                                            ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 12),
                                // Price and add to cart
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Price section
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (hasDiscount)
                                            Text(
                                              '${NumberFormat('#,###').format(originalPrice.toInt())}\u00A0₫',
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                    decoration: TextDecoration.lineThrough,
                                                    color: Colors.grey.shade500,
                                                    fontSize: 13,
                                                  ),
                                            ),
                                          if (hasDiscount) const SizedBox(height: 4),
                                          Text(
                                            '${NumberFormat('#,###').format(displayPrice.toInt())}\u00A0₫',
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: hasDiscount ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
                                                  fontSize: 16,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Add to cart button
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                                        onPressed: () {
                                          // Nếu là gói PT, navigate đến trang chi tiết để chọn timeSlot
                                          if (p.packageType == 'PT_SESSION') {
                                            final cartCubit = context.read<MemberCartCubit>();
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => BlocProvider.value(
                                                  value: cartCubit,
                                                  child: PackageDetailPage(package: p),
                                                ),
                                              ),
                                            );
                                          } else {
                                            // Gói thông thường, thêm trực tiếp vào giỏ hàng
                                            final cartItem = CartItem(
                                              type: CartItemType.package,
                                              package: p,
                                              quantity: 1,
                                            );
                                            context.read<MemberCartCubit>().addPackage(cartItem);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Đã thêm "${p.name}" vào giỏ hàng'),
                                                backgroundColor: Theme.of(context).colorScheme.primary,
                                                behavior: SnackBarBehavior.floating,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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
    );
  }
}