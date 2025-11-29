import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'packages_catalog_page.dart';
import 'products_catalog_page.dart';
import 'member_packages_page.dart';
import 'cart_page.dart';
import 'member_self_page.dart';
import '../../logic/profile_cubit.dart';
import '../../data/profile_repository.dart';
import '../../logic/member_cart_cubit.dart';
import '../../data/member_self_repository.dart';
import '../../logic/product_cubit.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});
  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProfileCubit(ProfileRepository())..loadProfile()),
        BlocProvider(create: (_) => MemberCartCubit(MemberSelfRepository())),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('MouseGym')),
        body: SafeArea(
          child: IndexedStack(
            index: _index,
            children: const [
              PackagesCatalogPage(),
              ProductsCatalogPage(),
              MemberPackagesPage(),
              CartPage(),
              MemberSelfPage(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) {
            setState(() => _index = i);
            // Refresh products khi chuyển sang tab sản phẩm
            if (i == 1) {
              // Tìm ProductCubit trong context và refresh
              try {
                final productCubit = context.read<ProductCubit>();
                productCubit.load();
              } catch (_) {
                // ProductCubit chưa được tạo, sẽ được tạo khi ProductsCatalogPage build
              }
            }
          },
          height: 70,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.local_offer),
              selectedIcon: Icon(Icons.local_offer),
              label: 'Gói đang bán',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_bag),
              selectedIcon: Icon(Icons.shopping_bag),
              label: 'Sản phẩm',
            ),
            NavigationDestination(
              icon: Icon(Icons.card_membership),
              selectedIcon: Icon(Icons.card_membership),
              label: 'Gói của tôi',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_cart),
              selectedIcon: Icon(Icons.shopping_cart),
              label: 'Giỏ hàng',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_circle),
              selectedIcon: Icon(Icons.account_circle),
              label: 'Hồ sơ',
            ),
          ],
        ),
      ),
    );
  }
}