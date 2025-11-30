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
import '../../logic/member_packages_cubit.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});
  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> with WidgetsBindingObserver {
  int _index = 0;
  final Map<int, GlobalKey> _pageKeys = {
    0: GlobalKey(),
    1: GlobalKey(),
    2: GlobalKey(),
    3: GlobalKey(),
    4: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Refresh packages when app comes to foreground (e.g., after payment)
    if (state == AppLifecycleState.resumed && _index == 2) {
      _refreshMemberPackages();
    }
  }

  void _refreshMemberPackages() {
    try {
      // Try to find and refresh MemberPackagesCubit
      final contextForRefresh = _pageKeys[2]?.currentContext;
      if (contextForRefresh != null) {
        contextForRefresh.read<MemberPackagesCubit>().load();
      }
    } catch (e) {
      // Ignore if cubit not found
    }
  }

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
            children: [
              KeyedSubtree(
                key: _pageKeys[0],
                child: const PackagesCatalogPage(),
              ),
              KeyedSubtree(
                key: _pageKeys[1],
                child: const ProductsCatalogPage(),
              ),
              KeyedSubtree(
                key: _pageKeys[2],
                child: const MemberPackagesPage(),
              ),
              KeyedSubtree(
                key: _pageKeys[3],
                child: const CartPage(),
              ),
              KeyedSubtree(
                key: _pageKeys[4],
                child: const MemberSelfPage(),
              ),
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
            // Refresh member packages khi chuyển sang tab "Gói của tôi"
            if (i == 2) {
              _refreshMemberPackages();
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