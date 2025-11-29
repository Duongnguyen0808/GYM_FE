import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/auth_repository.dart';
import 'logic/auth_cubit.dart';
import 'logic/signup_cubit.dart';
import 'logic/otp_cubit.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/signup_page.dart';
import 'presentation/pages/otp_page.dart';
import 'presentation/pages/main_shell_page.dart';
import 'presentation/pages/change_password_page.dart';
import 'presentation/pages/staff_create_page.dart';
import 'presentation/theme.dart';

void main() {
  runApp(const CityGymApp());
}

class CityGymApp extends StatelessWidget {
  const CityGymApp({super.key});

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
        },
      ),
    );
  }
}
