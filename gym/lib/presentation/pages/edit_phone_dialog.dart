import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/member_self_repository.dart';

class EditPhoneDialog extends StatefulWidget {
  final String currentPhone;
  final String currentFullName;
  final String? currentAddress;
  final DateTime? currentBirthDate;

  const EditPhoneDialog({
    super.key,
    required this.currentPhone,
    required this.currentFullName,
    this.currentAddress,
    this.currentBirthDate,
  });

  @override
  State<EditPhoneDialog> createState() => _EditPhoneDialogState();
}

class _EditPhoneDialogState extends State<EditPhoneDialog> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.currentPhone;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repository = MemberSelfRepository();
      await repository.updateMyProfile(
        fullName: widget.currentFullName,
        phoneNumber: _phoneController.text.trim(),
        address: widget.currentAddress,
        birthDate: widget.currentBirthDate,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true); // Return true to indicate success
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đổi số điện thoại thành công!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Đổi số điện thoại'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại mới',
                hintText: 'Nhập số điện thoại 10 chữ số',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập số điện thoại';
                }
                if (value.length != 10) {
                  return 'Số điện thoại phải có 10 chữ số';
                }
                if (value == widget.currentPhone) {
                  return 'Số điện thoại mới phải khác số hiện tại';
                }
                return null;
              },
              enabled: !_isLoading,
            ),
            const SizedBox(height: 8),
            Text(
              'Số điện thoại hiện tại: ${widget.currentPhone}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleSave,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Lưu'),
        ),
      ],
    );
  }
}

