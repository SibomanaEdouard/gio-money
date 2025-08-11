import 'package:flutter/material.dart';

class PaymentMethod {
  final int id;
  final String name;
  final String currency;
  final String symbol;
  final int methodCode;
  final String gatewayAlias;
  final double minAmount;
  final double maxAmount;
  final double fixedCharge;
  final double percentCharge;
  final double rate;
  final String image;
  final bool isCrypto;
  final Map<String, String> supportedCurrencies;
  final String? description;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.currency,
    required this.symbol,
    required this.methodCode,
    required this.gatewayAlias,
    required this.minAmount,
    required this.maxAmount,
    required this.fixedCharge,
    required this.percentCharge,
    required this.rate,
    required this.image,
    required this.isCrypto,
    required this.supportedCurrencies,
    this.description,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    final methodData = json['method'] ?? {};
    
    return PaymentMethod(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      currency: json['currency'] ?? '',
      symbol: json['symbol'] ?? '',
      methodCode: json['method_code'] ?? 0,
      gatewayAlias: json['gateway_alias'] ?? '',
      minAmount: double.tryParse(json['min_amount']?.toString() ?? '0') ?? 0.0,
      maxAmount: double.tryParse(json['max_amount']?.toString() ?? '0') ?? 0.0,
      fixedCharge: double.tryParse(json['fixed_charge']?.toString() ?? '0') ?? 0.0,
      percentCharge: double.tryParse(json['percent_charge']?.toString() ?? '0') ?? 0.0,
      rate: double.tryParse(json['rate']?.toString() ?? '1') ?? 1.0,
      image: methodData['image'] ?? '',
      isCrypto: (methodData['crypto'] ?? 0) == 1,
      supportedCurrencies: Map<String, String>.from(methodData['supported_currencies'] ?? {}),
      description: methodData['description'],
    );
  }
}

class DepositRequest {
  final double amount;
  final String methodCode;
  final String currency;

  DepositRequest({
    required this.amount,
    required this.methodCode,
    required this.currency,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'method_code': methodCode,
      'currency': currency,
    };
  }
}

class DepositResponse {
  final bool success;
  final String? message;
  final String? trackId;
  final String? paymentUrl;
  final double? totalAmount;
  final double? charge;
  final Map<String, dynamic>? data;

  DepositResponse({
    required this.success,
    this.message,
    this.trackId,
    this.paymentUrl,
    this.totalAmount,
    this.charge,
    this.data,
  });

  factory DepositResponse.fromJson(Map<String, dynamic> json) {
    return DepositResponse(
      success: json['status'] == 'success',
      message: json['message']?.toString(),
      trackId: json['data']?['track'],
      paymentUrl: json['data']?['payment_url'],
      totalAmount: double.tryParse(json['data']?['total_amount']?.toString() ?? '0'),
      charge: double.tryParse(json['data']?['charge']?.toString() ?? '0'),
      data: json['data'],
    );
  }
}

class DepositHistory {
  final int id;
  final String accountNumber;
  final String trxId;
  final double amount;
  final double charge;
  final double afterCharge;
  final String method;
  final String status;
  final String initiatedAt;
  final String? details;

  DepositHistory({
    required this.id,
    required this.accountNumber,
    required this.trxId,
    required this.amount,
    required this.charge,
    required this.afterCharge,
    required this.method,
    required this.status,
    required this.initiatedAt,
    this.details,
  });

  factory DepositHistory.fromJson(Map<String, dynamic> json) {
    return DepositHistory(
      id: json['id'] ?? 0,
      accountNumber: json['account_number'] ?? '',
      trxId: json['trx'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      charge: double.tryParse(json['charge']?.toString() ?? '0') ?? 0.0,
      afterCharge: double.tryParse(json['after_charge']?.toString() ?? '0') ?? 0.0,
      method: json['method']?['name'] ?? json['method'] ?? '',
      status: json['status']?.toString() ?? '',
      initiatedAt: json['created_at'] ?? '',
      details: json['details'],
    );
  }

  String get statusText {
    switch (status.toLowerCase()) {
      case '1':
      case 'completed':
      case 'success':
        return 'Completed';
      case '0':
      case 'pending':
        return 'Pending';
      case '2':
      case 'cancelled':
      case 'rejected':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case '1':
      case 'completed':
      case 'success':
        return Colors.green;
      case '0':
      case 'pending':
        return Colors.orange;
      case '2':
      case 'cancelled':
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class PaymentConfirmation {
  final String trackId;
  final String status;

  PaymentConfirmation({
    required this.trackId,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'track': trackId,
      'status': status,
    };
  }
}