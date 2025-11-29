import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/profile_cubit.dart';
import '../../logic/auth_cubit.dart';
import '../../data/member_self_repository.dart';
import 'history_page.dart';
import 'study_schedule_page.dart';
import 'edit_phone_dialog.dart';
import 'settings_page.dart';

class MemberSelfPage extends StatelessWidget {
  const MemberSelfPage({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state.loading) return const LinearProgressIndicator();
        if (state.error != null) {
          final msg = state.error!;
          final forbidden =
              msg.toLowerCase().contains('forbidden') || msg.contains('403');
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  forbidden
                      ? 'Phiên đăng nhập hiện tại không hợp lệ để xem hồ sơ.'
                      : msg,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<AuthCubit>().logout();
                      Navigator.of(context).pushReplacementNamed('/login');
                    },
                    child: const Text('Đăng xuất'),
                  ),
                ),
              ],
            ),
          );
        }
        final u = state.user;
        if (u == null) {
          return const Center(child: Text('Không có thông tin tài khoản'));
        }
        final initials = u.fullName.isNotEmpty
            ? u.fullName.trim()[0].toUpperCase()
            : 'U';
        final roleLabel = () {
          final r = u.role.toUpperCase();
          if (r == 'MEMBER') return 'Hội viên';
          if (r == 'ADMIN') return 'Quản trị';
          if (r == 'STAFF') return 'Nhân viên';
          return u.role;
        }();
        return RefreshIndicator(
          onRefresh: () => context.read<ProfileCubit>().loadProfile(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          child: Text(
                            initials,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          u.fullName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          roleLabel,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chỉnh sửa hồ sơ',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('Số điện thoại'),
                          subtitle: Text(u.phoneNumber),
                          trailing: const Icon(Icons.edit_outlined),
                          onTap: () async {
                            final repository = MemberSelfRepository();
                            try {
                              final memberProfile = await repository
                                  .getMyMemberProfile();
                              if (!context.mounted) return;
                              final result = await showDialog<bool>(
                                context: context,
                                builder: (context) => EditPhoneDialog(
                                  currentPhone: u.phoneNumber,
                                  currentFullName: u.fullName,
                                  currentAddress: memberProfile.address,
                                  currentBirthDate: memberProfile.birthDate,
                                ),
                              );
                              if (result == true && context.mounted) {
                                // Refresh profile after successful update
                                context.read<ProfileCubit>().loadProfile();
                              }
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Lỗi: ${e.toString().replaceAll('Exception: ', '')}',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.lock_outline),
                          title: const Text('Mật khẩu'),
                          subtitle: const Text('******'),
                          trailing: const Icon(Icons.edit_outlined),
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed('/change-password'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.history),
                          title: const Text('Lịch sử'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const HistoryPage(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.calendar_today),
                          title: const Text('Lịch học'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const StudySchedulePage(),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: const Text('Đăng xuất'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            context.read<AuthCubit>().logout();
                            Navigator.of(
                              context,
                            ).pushReplacementNamed('/login');
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.settings_outlined),
                          title: const Text('Cài đặt'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const SettingsPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
