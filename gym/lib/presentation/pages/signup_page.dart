import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym/logic/signup_cubit.dart';
import 'package:gym/presentation/widgets/loading_overlay.dart';
import 'package:gym/utils/validators.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _birthDate = TextEditingController();
  final _address = TextEditingController();
  bool _obscure = true;

  void _pickDate() async {
    final now = DateTime.now();
    DateTime initial = DateTime(now.year - 18, now.month, now.day);
    // Nếu đã có giá trị trước đó, dùng làm initial
    try {
      if (_birthDate.text.isNotEmpty) {
        final parts = _birthDate.text.split('-');
        if (parts.length == 3) {
          initial = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
        }
      }
    } catch (_) {}

    DateTime selected = initial;
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Chọn ngày sinh',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                CalendarDatePicker(
                  initialDate: initial,
                  firstDate: DateTime(1900),
                  lastDate: now,
                  onDateChanged: (d) => selected = d,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, selected),
                        child: const Text('Xác nhận'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) {
      _birthDate.text =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final cubit = context.read<SignupCubit>();
      cubit.memberSignup(
        fullName: _fullName.text,
        phoneNumber: _phone.text,
        password: _password.text,
        birthDate: _birthDate.text,
        address: _address.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<SignupCubit, SignupState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error!)));
          }
          if (state.message != null) {
            // Điều hướng tới trang nhập OTP kèm theo số điện thoại và OTP demo (nếu có)
            Navigator.of(context).pushNamed(
              '/otp',
              arguments: {'phone': _phone.text, 'otp': state.otpForDemo},
            );
          }
        },
        builder: (context, state) {
          return LoadingOverlay(
            loading: state.loading,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 12),
                              Image.network(
                                AppBranding.logoUrl,
                                height: 90,
                                errorBuilder: (context, _, __) =>
                                    const Icon(Icons.fitness_center, size: 64),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppBranding.appName,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Chào mừng bạn đến tới MouseGym',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 12),
                              const SizedBox(height: 4),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _fullName,
                                decoration: const InputDecoration(
                                  hintText: 'Họ và tên',
                                ),
                                validator: (v) =>
                                    validateNotEmpty(v, 'Họ và tên'),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _phone,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  hintText: 'Số điện thoại',
                                ),
                                validator: validatePhone,
                              ),
                              const SizedBox(height: 10),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _birthDate,
                                readOnly: true,
                                decoration: const InputDecoration(
                                  hintText: 'Ngày sinh',
                                ),
                                onTap: _pickDate,
                                validator: (v) =>
                                    validateNotEmpty(v, 'Ngày sinh'),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _address,
                                decoration: const InputDecoration(
                                  hintText: 'Địa chỉ',
                                ),
                                validator: (v) =>
                                    validateNotEmpty(v, 'Địa chỉ'),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _password,
                                obscureText: _obscure,
                                decoration: InputDecoration(
                                  hintText: 'Mật khẩu',
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () => setState(() {
                                      _obscure = !_obscure;
                                    }),
                                  ),
                                ),
                                validator: validatePassword,
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _submit,
                                  child: const Text('Đăng ký'),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => Navigator.of(
                                  context,
                                ).pushReplacementNamed('/login'),
                                child: const Text('Đã có tài khoản? Đăng nhập'),
                              ),
                            ],
                          ),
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
