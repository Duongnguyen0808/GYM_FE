import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'data/auth_repository.dart';
import 'logic/auth_cubit.dart';
import 'logic/signup_cubit.dart';
import 'logic/otp_cubit.dart';
import 'logic/member_packages_cubit.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/signup_page.dart';
import 'presentation/pages/otp_page.dart';
import 'presentation/pages/main_shell_page.dart';
import 'presentation/pages/change_password_page.dart';
import 'presentation/pages/staff_create_page.dart';
import 'presentation/pages/payment_result_page.dart';
import 'presentation/theme.dart';

void main() {
  runApp(const CityGymApp());
}

class CityGymApp extends StatefulWidget {
  const CityGymApp({super.key});

  @override
  State<CityGymApp> createState() => _CityGymAppState();
}

class _CityGymAppState extends State<CityGymApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static const MethodChannel _channel = MethodChannel('gymapp.deeplink');
  StreamSubscription<dynamic>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    // Handle initial link (when app is opened from a deep link)
    _handleInitialLink();

    // Listen for incoming links while app is running
    _linkSubscription = const EventChannel('gymapp.deeplink.stream')
        .receiveBroadcastStream()
        .listen((dynamic link) {
      if (link is String) {
        _handleDeepLink(link);
      }
    }, onError: (err) {
      // Handle error silently
    });
  }

  Future<void> _handleInitialLink() async {
    try {
      final String? initialLink = await _channel.invokeMethod('getInitialLink');
      if (initialLink != null && mounted) {
        // Delay to ensure navigator is ready
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleDeepLink(initialLink);
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  void _handleDeepLink(String link) {
    if (!mounted) return;

    try {
      final uri = Uri.parse(link);
      if (uri.scheme == 'gymapp' && uri.host == 'payment-result') {
        final status = uri.queryParameters['status'];
        final transactionId = uri.queryParameters['transactionId'];
        final message = uri.queryParameters['message'];

        final isSuccess = status == 'success';
        
        // Navigate to payment result page
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => PaymentResultPage(
              isSuccess: isSuccess,
              transactionId: transactionId,
              message: message,
            ),
          ),
        ).then((_) {
          // After payment result page is closed, refresh member packages if payment was successful
          if (isSuccess) {
            Future.delayed(const Duration(milliseconds: 500), () {
              try {
                final context = navigatorKey.currentContext;
                if (context != null && context.mounted) {
                  try {
                    context.read<MemberPackagesCubit>().load();
                  } catch (e) {
                    // Cubit not found, that's okay
                  }
                }
              } catch (e) {
                // Ignore errors
              }
            });
          }
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = AuthRepository();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(repo)),
        BlocProvider(create: (_) => SignupCubit(repo)),
        BlocProvider(create: (_) => OtpCubit(repo)),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Mouse Gym',
        theme: cityGymTheme(),
        debugShowCheckedModeBanner: false,
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginPage(),
          '/signup': (_) => const SignupPage(),
          '/otp': (_) => const OtpPage(),
          '/home': (_) => const MainShellPage(),
          '/change-password': (_) => const ChangePasswordPage(),
          '/admin/create-staff': (_) => const StaffCreatePage(),
          '/payment-result': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
            return PaymentResultPage(
              isSuccess: args?['isSuccess'] ?? false,
              transactionId: args?['transactionId'],
              message: args?['message'],
            );
          },
        },
      ),
    );
  }
}
