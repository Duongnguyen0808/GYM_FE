import 'package:flutter/material.dart';

class StatusTranslator {
  static String translateStatus(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return 'Hoạt động';
      case 'EXPIRED':
        return 'Hết hạn';
      case 'CANCELLED':
        return 'Đã hủy';
      case 'FROZEN':
        return 'Đóng băng';
      case 'PENDING':
        return 'Đang chờ';
      default:
        return status;
    }
  }

  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return Colors.green.shade700;
      case 'EXPIRED':
        return Colors.grey.shade700;
      case 'CANCELLED':
        return Colors.red.shade700;
      case 'FROZEN':
        return Colors.blue.shade700;
      case 'PENDING':
        return Colors.orange.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  static Color getStatusLightColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return Colors.green.shade100;
      case 'EXPIRED':
        return Colors.grey.shade100;
      case 'CANCELLED':
        return Colors.red.shade100;
      case 'FROZEN':
        return Colors.blue.shade100;
      case 'PENDING':
        return Colors.orange.shade100;
      default:
        return Colors.grey.shade100;
    }
  }
}
