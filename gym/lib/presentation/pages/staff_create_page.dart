import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/staff_create_cubit.dart';
import '../../data/staff_admin_repository.dart';
import '../../utils/validators.dart';
import '../widgets/loading_overlay.dart';

class StaffCreatePage extends StatefulWidget {
  const StaffCreatePage({super.key});
  @override
  State<StaffCreatePage> createState() => _StaffCreatePageState();
}

class _StaffCreatePageState extends State<StaffCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'STAFF';
  bool _obscure = true;

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<StaffCreateCubit>().create(
            fullName: _fullName.text,
            phoneNumber: _phone.text,
            email: _email.text.isEmpty ? null : _email.text,
            password: _password.text,
            role: _role,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StaffCreateCubit(StaffAdminRepository()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Tạo nhân viên/PT')),
        body: BlocConsumer<StaffCreateCubit, StaffCreateState>(
          listener: (context, state) {
            if (state.error != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.error!)),
              );
            }
            if (state.message != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message!)),
              );
              _formKey.currentState?.reset();
              _fullName.clear();
              _phone.clear();
              _email.clear();
              _password.clear();
              setState(() => _role = 'STAFF');
            }
          },
          builder: (context, state) {
            return LoadingOverlay(
              loading: state.loading,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _fullName,
                        decoration: const InputDecoration(hintText: 'Họ và tên'),
                        validator: (v) => validateNotEmpty(v, 'Họ và tên'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(hintText: 'Số điện thoại'),
                        validator: validatePhone,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(hintText: 'Email (tùy chọn)'),
                        validator: (v) => v != null && v.isNotEmpty ? validateEmail(v) : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _role,
                        decoration: const InputDecoration(hintText: 'Vai trò'),
                        items: const [
                          DropdownMenuItem(value: 'STAFF', child: Text('STAFF')),
                          DropdownMenuItem(value: 'PT', child: Text('PT')),
                          DropdownMenuItem(value: 'ADMIN', child: Text('ADMIN')),
                        ],
                        onChanged: (v) => setState(() => _role = v ?? 'STAFF'),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          hintText: 'Mật khẩu',
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: validatePassword,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submit,
                          child: const Text('Tạo'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}