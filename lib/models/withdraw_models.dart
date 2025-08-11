import 'package:flutter/material.dart';

class WithdrawMethod {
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

  WithdrawMethod({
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

  factory WithdrawMethod.fromJson(Map<String, dynamic> json) {
    final methodData = json['method'] ?? {};
    
    return WithdrawMethod(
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

class WithdrawRequest {
  final int methodCode;
  final double amount;
  final String authMode;

  WithdrawRequest({
    required this.methodCode,
    required this.amount,
    required this.authMode,
  });

  Map<String, dynamic> toJson() {
    return {
      'method_code': methodCode,
      'amount': amount,
      'auth_mode': authMode,
    };
  }
}

class WithdrawResponse {
  final bool success;
  final String? message;
  final String? trackId;
  final double? totalAmount;
  final double? charge;
  final double? receivableAmount;
  final String? authMode;
  final Map<String, dynamic>? data;

  WithdrawResponse({
    required this.success,
    this.message,
    this.trackId,
    this.totalAmount,
    this.charge,
    this.receivableAmount,
    this.authMode,
    this.data,
  });

  factory WithdrawResponse.fromJson(Map<String, dynamic> json) {
    return WithdrawResponse(
      success: json['status'] == 'success',
      message: json['message']?.toString(),
      trackId: json['data']?['track'] ?? json['data']?['trx'],
      totalAmount: double.tryParse(json['data']?['total_amount']?.toString() ?? '0'),
      charge: double.tryParse(json['data']?['charge']?.toString() ?? '0'),
      receivableAmount: double.tryParse(json['data']?['receivable']?.toString() ?? '0'),
      authMode: json['data']?['auth_mode'],
      data: json['data'],
    );
  }
}

class WithdrawHistory {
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
  final String? remarks;
  final String? currency;
  final double? rate;
  final double? finalAmount;
  final String? updatedAt;
  final Map<String, dynamic>? withdrawInformation;

  WithdrawHistory({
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
    this.remarks,
    this.currency,
    this.rate,
    this.finalAmount,
    this.updatedAt,
    this.withdrawInformation,
  });

  factory WithdrawHistory.fromJson(Map<String, dynamic> json) {
    return WithdrawHistory(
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
      remarks: json['admin_feedback'],
      currency: json['currency'],
      rate: double.tryParse(json['rate']?.toString() ?? '1') ?? 1.0,
      finalAmount: double.tryParse(json['final_amount']?.toString() ?? '0') ?? 0.0,
      updatedAt: json['updated_at'],
      withdrawInformation: json['withdraw_information'] is Map ? 
        Map<String, dynamic>.from(json['withdraw_information']) : null,
    );
  }

  String get statusText {
    switch (status.toLowerCase()) {
      case '1':
      case 'completed':
      case 'success':
      case 'approved':
        return 'Approved';
      case '0':
      case 'pending':
        return 'Pending';
      case '2':
      case 'cancelled':
      case 'rejected':
        return 'Rejected';
      default:
        return 'Unknown';
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case '1':
      case 'completed':
      case 'success':
      case 'approved':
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

class WithdrawPreview {
  final String trxId;
  final double amount;
  final double charge;
  final double receivableAmount;
  final String method;
  final String currency;
  final String conversionRate;
  final String authMode;
  final Map<String, dynamic>? additionalData;

  WithdrawPreview({
    required this.trxId,
    required this.amount,
    required this.charge,
    required this.receivableAmount,
    required this.method,
    required this.currency,
    required this.conversionRate,
    required this.authMode,
    this.additionalData,
  });

  factory WithdrawPreview.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    
    return WithdrawPreview(
      trxId: data['trx'] ?? '',
      amount: double.tryParse(data['amount']?.toString() ?? '0') ?? 0.0,
      charge: double.tryParse(data['charge']?.toString() ?? '0') ?? 0.0,
      receivableAmount: double.tryParse(data['receivable']?.toString() ?? '0') ?? 0.0,
      method: data['method']?['name'] ?? data['method'] ?? '',
      currency: data['currency'] ?? '',
      conversionRate: data['conversion_rate'] ?? '1 EUR = 1.00 Euro',
      authMode: data['auth_mode'] ?? '',
      additionalData: data,
    );
  }
}

class WithdrawConfirmation {
  final String otp;

  WithdrawConfirmation({
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'otp': otp,
    };
  }
}

enum AuthMode {
  email,
  sms,
  google2fa;

  String get displayName {
    switch (this) {
      case AuthMode.email:
        return 'Email';
      case AuthMode.sms:
        return 'SMS';
      case AuthMode.google2fa:
        return 'Google 2FA';
    }
  }

  String get value {
    switch (this) {
      case AuthMode.email:
        return 'email';
      case AuthMode.sms:
        return 'sms';
      case AuthMode.google2fa:
        return 'google2fa';
    }
  }
}