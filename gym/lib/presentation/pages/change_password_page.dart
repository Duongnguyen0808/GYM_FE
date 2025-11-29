import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/change_password_cubit.dart';
import '../../data/profile_actions_repository.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _o1 = true;
  bool _o2 = true;
  bool _o3 = true;
  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChangePasswordCubit(ProfileActionsRepository()),
      child: BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
          }
          if (state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message!)));
            _current.clear();
            _new.clear();
            _confirm.clear();
          }
        },
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Đổi mật khẩu', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: _current,
                  obscureText: _o1,
                  decoration: InputDecoration(
                    hintText: 'Mật khẩu hiện tại',
                    suffixIcon: IconButton(
                      icon: Icon(_o1 ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _o1 = !_o1),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _new,
                  obscureText: _o2,
                  decoration: InputDecoration(
                    hintText: 'Mật khẩu mới',
                    suffixIcon: IconButton(
                      icon: Icon(_o2 ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _o2 = !_o2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirm,
                  obscureText: _o3,
                  decoration: InputDecoration(
                    hintText: 'Xác nhận mật khẩu mới',
                    suffixIcon: IconButton(
                      icon: Icon(_o3 ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _o3 = !_o3),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.loading
                        ? null
                        : () {
                            context.read<ChangePasswordCubit>().submit(
                                  currentPassword: _current.text,
                                  newPassword: _new.text,
                                  confirmationPassword: _confirm.text,
                                );
                          },
                    child: state.loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Đổi mật khẩu'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}