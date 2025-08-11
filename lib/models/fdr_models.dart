import 'package:flutter/material.dart';

class FdrPlan {
  final int id;
  final String name;
  final double rate;
  final int periodDays;
  final int lockPeriodDays;
  final double minAmount;
  final double maxAmount;
  final String currency;
  final String? description;

  FdrPlan({
    required this.id,
    required this.name,
    required this.rate,
    required this.periodDays,
    required this.lockPeriodDays,
    required this.minAmount,
    required this.maxAmount,
    required this.currency,
    this.description,
  });

  factory FdrPlan.fromJson(Map<String, dynamic> json) {
    return FdrPlan(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      rate: double.tryParse(json['interest_rate']?.toString() ?? '0') ?? 0.0,
      periodDays: json['installment_interval'] ?? 0,
      lockPeriodDays: json['locked_days'] ?? 0,
      minAmount: double.tryParse(json['minimum_amount']?.toString() ?? '0') ?? 0.0,
      maxAmount: double.tryParse(json['maximum_amount']?.toString() ?? '0') ?? 0.0,
      currency: 'EUR', // Default to EUR as per API
      description: json['description'],
    );
  }

  String get periodText => '${(periodDays / 30).round()} Month${periodDays > 30 ? 's' : ''}';
  String get lockPeriodText => '${lockPeriodDays} Days';
  String get profitEveryText => '$periodDays Days';
  String get rateText => '${rate.toStringAsFixed(1)}%';
  String get minAmountText => '€${minAmount.toStringAsFixed(2)}';
  String get maxAmountText => '€${maxAmount.toStringAsFixed(2)}';
}

class FdrApplication {
  final String fdrId;
  final int planId;
  final double amount;
  final String authMode;
  final String? status;
  final DateTime? createdAt;

  FdrApplication({
    required this.fdrId,
    required this.planId,
    required this.amount,
    required this.authMode,
    this.status,
    this.createdAt,
  });

  factory FdrApplication.fromJson(Map<String, dynamic> json) {
    return FdrApplication(
      fdrId: json['fdr_id'] ?? json['id']?.toString() ?? '',
      planId: json['plan_id'] ?? 0,
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      authMode: json['auth_mode'] ?? 'email',
      status: json['status'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }
}

class FdrInvestment {
  final String id;
  final String fdrNo;
  final String accountNo;
  final String planName;
  final double rate;
  final double amount;
  final double installmentAmount;
  final String installmentPeriod;
  final DateTime? nextInstallment;
  final DateTime? lockInPeriod;
  final DateTime? maturityDate;
  final String status;
  final DateTime? openedAt;
  final double profit;
  final int totalInstallments;
  final int givenInstallments;
  final double withdrawableAmount;

  FdrInvestment({
    required this.id,
    required this.fdrNo,
    required this.accountNo,
    required this.planName,
    required this.rate,
    required this.amount,
    required this.installmentAmount,
    required this.installmentPeriod,
    this.nextInstallment,
    this.lockInPeriod,
    this.maturityDate,
    required this.status,
    this.openedAt,
    this.profit = 0.0,
    this.totalInstallments = 0,
    this.givenInstallments = 0,
    this.withdrawableAmount = 0.0,
  });

  factory FdrInvestment.fromJson(Map<String, dynamic> json) {
    return FdrInvestment(
      id: json['id']?.toString() ?? '',
      fdrNo: json['fdr_number'] ?? '',
      accountNo: json['bank_account_id']?.toString() ?? '',
      planName: json['plan']?['name'] ?? '',
      rate: double.tryParse(json['plan']?['interest_rate']?.toString() ?? 
            json['interest_rate']?.toString() ?? '0') ?? 0.0,
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      installmentAmount: double.tryParse(json['per_installment']?.toString() ?? '0') ?? 0.0,
      installmentPeriod: '${json['installment_interval'] ?? 0} Days',
      nextInstallment: json['next_installment_date'] != null ? DateTime.tryParse(json['next_installment_date']) : null,
      lockInPeriod: json['locked_date'] != null ? DateTime.tryParse(json['locked_date']) : null,
      maturityDate: json['maturity_date'] != null ? DateTime.tryParse(json['maturity_date']) : null,
      status: _getStatusFromCode(json['status']),
      openedAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      profit: double.tryParse(json['profit']?.toString() ?? '0') ?? 0.0,
      totalInstallments: json['total_installments'] ?? 0,
      givenInstallments: json['given_installments'] ?? 0,
      withdrawableAmount: double.tryParse(json['withdrawable_amount']?.toString() ?? '0') ?? 0.0,
    );
  }

  static String _getStatusFromCode(dynamic statusCode) {
    if (statusCode == null) return 'pending';
    switch (statusCode.toString()) {
      case '1':
        return 'running';
      case '2':
        return 'completed';
      case '0':
        return 'pending';
      case '3':
        return 'closed';
      default:
        return 'pending';
    }
  }

  String get statusText {
    switch (status.toLowerCase()) {
      case 'running':
        return 'Running';
      case 'completed':
        return 'Completed';
      case 'pending':
        return 'Pending';
      case 'closed':
        return 'Closed';
      default:
        return status;
    }
  }

  bool get isRunning => status.toLowerCase() == 'running';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isPending => status.toLowerCase() == 'pending';
  bool get isClosed => status.toLowerCase() == 'closed';

  // Formatted text getters
  String get amountText => '€${amount.toStringAsFixed(2)}';
  String get installmentAmountText => '€${installmentAmount.toStringAsFixed(2)}';
  String get perInstallmentText => '€${installmentAmount.toStringAsFixed(2)}';
  String get interestRateText => '${rate.toStringAsFixed(2)}%';
  String get profitText => '€${profit.toStringAsFixed(2)}';
  String get withdrawableAmountText => '€${withdrawableAmount.toStringAsFixed(2)}';
  
  String get openedAtText => openedAt != null
      ? '${openedAt!.day}/${openedAt!.month}/${openedAt!.year}'
      : 'N/A';
  
  String get nextInstallmentText => nextInstallment != null
      ? '${nextInstallment!.day}/${nextInstallment!.month}/${nextInstallment!.year}'
      : 'N/A';
  
  String get maturityDateText => maturityDate != null
      ? '${maturityDate!.day}/${maturityDate!.month}/${maturityDate!.year}'
      : 'N/A';

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'running':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'closed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class FdrPreview {
  final String fdrId;
  final FdrPlan plan;
  final double amount;
  final double totalReturn;
  final double interestAmount;
  final DateTime maturityDate;
  final DateTime lockInDate;
  final String authMode;

  FdrPreview({
    required this.fdrId,
    required this.plan,
    required this.amount,
    required this.totalReturn,
    required this.interestAmount,
    required this.maturityDate,
    required this.lockInDate,
    required this.authMode,
  });

  factory FdrPreview.fromJson(Map<String, dynamic> json) {
    return FdrPreview(
      fdrId: json['fdr_id'] ?? '',
      plan: FdrPlan.fromJson(json['plan'] ?? {}),
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      totalReturn: double.tryParse(json['total_return']?.toString() ?? '0') ?? 0.0,
      interestAmount: double.tryParse(json['interest_amount']?.toString() ?? '0') ?? 0.0,
      maturityDate: DateTime.tryParse(json['maturity_date'] ?? '') ?? DateTime.now(),
      lockInDate: DateTime.tryParse(json['lock_in_date'] ?? '') ?? DateTime.now(),
      authMode: json['auth_mode'] ?? 'email',
    );
  }
}

class FdrInstallment {
  final String id;
  final DateTime installmentDate;
  final double amount;
  final String status;
  final DateTime? paidAt;

  FdrInstallment({
    required this.id,
    required this.installmentDate,
    required this.amount,
    required this.status,
    this.paidAt,
  });

  factory FdrInstallment.fromJson(Map<String, dynamic> json) {
    return FdrInstallment(
      id: json['id']?.toString() ?? '',
      installmentDate: DateTime.tryParse(json['installment_date'] ?? '') ?? DateTime.now(),
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      status: json['status'] ?? 'pending',
      paidAt: json['paid_at'] != null ? DateTime.tryParse(json['paid_at']) : null,
    );
  }

  bool get isPaid => status.toLowerCase() == 'paid' || paidAt != null;
  bool get isPending => status.toLowerCase() == 'pending' || paidAt == null;

  String get amountText => '€${amount.toStringAsFixed(2)}';
  String get paidAtText => paidAt != null
      ? '${paidAt!.day}/${paidAt!.month}/${paidAt!.year}'
      : 'N/A';
  String get dueDateText => '${installmentDate.day}/${installmentDate.month}/${installmentDate.year}';
}

// Auth modes for FDR operations
enum FdrAuthMode {
  email,
  sms,
  google2fa;

  String get value {
    switch (this) {
      case FdrAuthMode.email:
        return 'email';
      case FdrAuthMode.sms:
        return 'sms';
      case FdrAuthMode.google2fa:
        return 'google2fa';
    }
  }

  String get displayName {
    switch (this) {
      case FdrAuthMode.email:
        return 'Email';
      case FdrAuthMode.sms:
        return 'SMS';
      case FdrAuthMode.google2fa:
        return 'Google 2FA';
    }
  }
}