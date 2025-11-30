import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/member_packages_cubit.dart';

class PaymentResultPage extends StatelessWidget {
  final bool isSuccess;
  final String? message;
  final String? transactionId;

  const PaymentResultPage({
    super.key,
    required this.isSuccess,
    this.message,
    this.transactionId,
  });

  void _navigateToHomeAndRefresh(BuildContext context) {
    // Navigate back to home and clear navigation stack
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/home',
      (route) => false,
    ).then((_) {
      // After navigation, if payment was successful, refresh member packages
      // We need to wait a bit for the navigation to complete
      if (isSuccess) {
        Future.delayed(const Duration(milliseconds: 500), () {
          try {
            // Try to find MemberPackagesCubit in the widget tree and refresh
            final navigatorContext = Navigator.of(context, rootNavigator: true).context;
            if (navigatorContext.mounted) {
              try {
                navigatorContext.read<MemberPackagesCubit>().load();
              } catch (e) {
                // Cubit not found yet, that's okay - it will be created when the page loads
                // The page will refresh when user navigates to "Gói của tôi" tab
              }
            }
          } catch (e) {
            // Ignore errors - the page will refresh when it's opened
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: isSuccess
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess ? Icons.check_circle : Icons.error,
                  size: 80,
                  color: isSuccess
                      ? Colors.green.shade600
                      : Colors.red.shade600,
                ),
              ),
              const SizedBox(height: 32),
              
              // Title
              Text(
                isSuccess ? 'Thanh toán thành công!' : 'Thanh toán thất bại',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isSuccess
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              // Message
              if (message != null && message!.isNotEmpty)
                Text(
                  message!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                  textAlign: TextAlign.center,
                )
              else
                Text(
                  isSuccess
                      ? 'Giao dịch của bạn đã được xử lý thành công. Gói tập của bạn sẽ được kích hoạt ngay.'
                      : 'Giao dịch không thành công. Vui lòng thử lại.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 8),
              
              // Transaction ID
              if (transactionId != null && transactionId!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Mã giao dịch: $transactionId',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 48),
              
              // Action buttons
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => _navigateToHomeAndRefresh(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'Về trang chủ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!isSuccess)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Thử lại',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
