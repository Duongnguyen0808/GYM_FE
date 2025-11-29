import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym/utils/validators.dart';
import '../../logic/otp_cubit.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());
  String _phone = '';

  @override
  void initState() {
    super.initState();
    // Autofocus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nodes.first.requestFocus();
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        _phone = args['phone']?.toString() ?? '';
        final otp = args['otp']?.toString();
        if (otp != null && otp.length == 6) {
          for (int i = 0; i < 6; i++) {
            _controllers[i].text = otp[i];
          }
        }
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _nodes) f.dispose();
    super.dispose();
  }

  String _code() => _controllers.map((c) => c.text).join();

  void _onChanged(int index, String value) {
    if (value.isNotEmpty) {
      // Move to next
      if (index < 5) _nodes[index + 1].requestFocus();
    } else {
      // If backspace on empty, go previous
      if (index > 0) _nodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final masked = _phone.isNotEmpty
        ? _phone.replaceRange(3, _phone.length - 2, '******')
        : '';
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocConsumer<OtpCubit, OtpState>(
          listener: (context, state) {
            if (state.verified) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Xác thực thành công')),
              );
              // Quay về trang đăng nhập sau khi xác thực
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            } else if (state.error != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error!)));
            }
          },
          builder: (context, state) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Logo and name
                    Image.network(
                      AppBranding.logoUrl,
                      height: 72,
                      errorBuilder: (context, _, __) =>
                          const Icon(Icons.fitness_center, size: 48),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Xác thực OTP',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      masked.isNotEmpty
                          ? 'Mã xác thực sẽ được gửi tới số điện thoại $masked'
                          : 'Nhập mã xác thực OTP',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(
                        6,
                        (i) => _OtpBox(
                          controller: _controllers[i],
                          focusNode: _nodes[i],
                          onChanged: (v) => _onChanged(i, v),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state.loading
                            ? null
                            : () {
                                final code = _code();
                                if (code.length != 6) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Vui lòng nhập đủ 6 chữ số',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                context.read<OtpCubit>().verifyOtp(
                                  phoneNumber: _phone,
                                  otp: code,
                                );
                              },
                        child: state.loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Xác thực'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        decoration: const InputDecoration(
          hintText: '•',
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
