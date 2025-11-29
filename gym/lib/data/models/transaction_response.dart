class TransactionResponse {
  final int id;
  final DateTime transactionDate;
  final double amount;
  final String paymentMethod;
  final String status;
  final String? createdByStaffName;
  final String transactionType;
  final String description;
  final String? buyerName;

  TransactionResponse({
    required this.id,
    required this.transactionDate,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    this.createdByStaffName,
    required this.transactionType,
    required this.description,
    this.buyerName,
  });

  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return DateTime.now();
        }
      }
      return DateTime.now();
    }

    double parseAmount(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        try {
          return double.parse(value);
        } catch (e) {
          return 0.0;
        }
      }
      return 0.0;
    }

    return TransactionResponse(
      id: (json['id'] as num).toInt(),
      transactionDate: parseDate(json['transactionDate']),
      amount: parseAmount(json['amount']),
      paymentMethod: json['paymentMethod']?.toString() ?? 'UNKNOWN',
      status: json['status']?.toString() ?? 'UNKNOWN',
      createdByStaffName: json['createdByStaffName']?.toString(),
      transactionType: json['transactionType']?.toString() ?? 'Không xác định',
      description: json['description']?.toString() ?? 'N/A',
      buyerName: json['buyerName']?.toString(),
    );
  }
}

