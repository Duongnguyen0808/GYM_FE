import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../logic/product_cubit.dart';
import '../../data/product_repository.dart';
import '../../data/models/product_response.dart';
import '../../data/models/cart_item.dart';
import '../../logic/member_cart_cubit.dart';
import 'product_detail_page.dart';

class ProductsCatalogPage extends StatelessWidget {
  const ProductsCatalogPage({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductCubit(ProductRepository())..load(),
      child: BlocListener<MemberCartCubit, MemberCartState>(
        listener: (context, cartState) {
          // Khi checkout thành công, refresh lại danh sách sản phẩm để cập nhật tồn kho
          if (cartState.success) {
            context.read<ProductCubit>().load();
          }
        },
        child: BlocBuilder<ProductCubit, ProductState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null) {
              final msg = state.error!;
              final forbidden =
                  msg.toLowerCase().contains('forbidden') ||
                  msg.contains('403');
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    forbidden
                        ? 'Bạn đang đăng nhập không phải HỘI VIÊN. Vui lòng dùng tài khoản hội viên để xem sản phẩm.'
                        : msg,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              );
            }
            final products = state.products;
            if (products.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<ProductCubit>().load(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Chưa có sản phẩm đang bán',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<ProductCubit>().load(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: products.length,
                itemBuilder: (context, i) {
                  final ProductResponse p = products[i];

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
                          // Lấy MemberCartCubit từ context hiện tại (từ MainShellPage)
                          final cartCubit = context.read<MemberCartCubit>();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (newContext) => BlocProvider.value(
                                value: cartCubit,
                                child: ProductDetailPage(product: p),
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
                                  child:
                                      p.imageUrl != null &&
                                          p.imageUrl!.isNotEmpty
                                      ? Image.network(
                                          p.imageUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                                color: Colors.grey.shade200,
                                                child: Icon(
                                                  Icons.image_not_supported,
                                                  color: Colors.grey.shade400,
                                                ),
                                              ),
                                        )
                                      : Container(
                                          color: Colors.grey.shade200,
                                          child: Icon(
                                            Icons.shopping_bag,
                                            color: Colors.grey.shade400,
                                            size: 40,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Product name
                                    Text(
                                      p.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    // Stock badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.stockQuantity > 0
                                            ? Colors.green.withValues(
                                                alpha: 0.1,
                                              )
                                            : Colors.red.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        p.stockQuantity > 0
                                            ? 'Còn ${p.stockQuantity} sản phẩm'
                                            : 'Hết hàng',
                                        style: TextStyle(
                                          color: p.stockQuantity > 0
                                              ? Colors.green.shade700
                                              : Colors.red.shade700,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // Price and add to cart
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Price section
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (hasDiscount)
                                                Text(
                                                  '${NumberFormat('#,###').format(originalPrice.toInt())}\u00A0₫',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough,
                                                        color: Colors
                                                            .grey
                                                            .shade500,
                                                        fontSize: 13,
                                                      ),
                                                ),
                                              if (hasDiscount)
                                                const SizedBox(height: 4),
                                              Text(
                                                '${NumberFormat('#,###').format(displayPrice.toInt())}\u00A0₫',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: hasDiscount
                                                          ? Theme.of(
                                                              context,
                                                            ).colorScheme.error
                                                          : Theme.of(context)
                                                                .colorScheme
                                                                .primary,
                                                      fontSize: 16,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Add to cart button
                                        Container(
                                          decoration: BoxDecoration(
                                            color: p.stockQuantity > 0
                                                ? Theme.of(
                                                    context,
                                                  ).colorScheme.primary
                                                : Colors.grey,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: IconButton(
                                            icon: const Icon(
                                              Icons.add_shopping_cart,
                                              color: Colors.white,
                                            ),
                                            onPressed: p.stockQuantity > 0
                                                ? () {
                                                    final cartItem = CartItem(
                                                      type:
                                                          CartItemType.product,
                                                      product: p,
                                                      quantity: 1,
                                                    );
                                                    context
                                                        .read<MemberCartCubit>()
                                                        .addProduct(cartItem);
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Đã thêm "${p.name}" vào giỏ hàng',
                                                        ),
                                                        backgroundColor:
                                                            Theme.of(context)
                                                                .colorScheme
                                                                .primary,
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                : null,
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
      ),
    );
  }
}
