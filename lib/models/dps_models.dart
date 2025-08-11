class DpsPlan {
  final int id;
  final String name;
  final double rate;
  final int periodDays;
  final double perInstallment;
  final int totalInstallments;
  final double totalDeposit;
  final double maturityAmount;
  final String currency;
  final String? description;

  DpsPlan({
    required this.id,
    required this.name,
    required this.rate,
    required this.periodDays,
    required this.perInstallment,
    required this.totalInstallments,
    required this.totalDeposit,
    required this.maturityAmount,
    this.currency = 'EUR',
    this.description,
  });

  factory DpsPlan.fromJson(Map<String, dynamic> json) {
    return DpsPlan(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      rate: double.tryParse(json['interest_rate']?.toString() ?? '0') ?? 0.0,
      periodDays: json['installment_interval'] ?? 0,
      perInstallment: double.tryParse(json['per_installment']?.toString() ?? '0') ?? 0.0,
      totalInstallments: json['total_installment'] ?? 0,
      totalDeposit: double.tryParse(json['total_deposit']?.toString() ?? '0') ?? 0.0,
      maturityAmount: double.tryParse(json['maturity_amount']?.toString() ?? '0') ?? 0.0,
      currency: json['currency'] ?? 'EUR',
      description: json['description'],
    );
  }

  String get rateText => '${rate.toStringAsFixed(1)}%';
  String get perInstallmentText => '€${perInstallment.toStringAsFixed(2)}';
  String get periodText => '$periodDays Days';
  String get totalInstallmentsText => totalInstallments.toString();
  String get totalDepositText => '€${totalDeposit.toStringAsFixed(2)}';
  String get maturityAmountText => '€${maturityAmount.toStringAsFixed(2)}';
}

class DpsInvestment {
  final String id;
  final String dpsNo;
  final String accountNo;
  final String planName;
  final double rate;
  final double perInstallment;
  final int totalInstallments;
  final int givenInstallments;
  final DateTime? nextInstallment;
  final double dpsAmount;
  final double maturityAmount;
  final String status;
  final DateTime? openedAt;

  DpsInvestment({
    required this.id,
    required this.dpsNo,
    required this.accountNo,
    required this.planName,
    required this.rate,
    required this.perInstallment,
    required this.totalInstallments,
    required this.givenInstallments,
    this.nextInstallment,
    required this.dpsAmount,
    required this.maturityAmount,
    required this.status,
    this.openedAt,
  });

  factory DpsInvestment.fromJson(Map<String, dynamic> json) {
    return DpsInvestment(
      id: json['id']?.toString() ?? '',
      dpsNo: json['dps_number'] ?? '',
      accountNo: json['bank_account_id']?.toString() ?? '',
      planName: json['plan']?['name'] ?? '',
      rate: double.tryParse(json['plan']?['interest_rate']?.toString() ?? '0') ?? 0.0,
      perInstallment: double.tryParse(json['per_installment']?.toString() ?? '0') ?? 0.0,
      totalInstallments: json['total_installment'] ?? 0,
      givenInstallments: json['given_installment'] ?? 0,
      nextInstallment: json['next_installment_date'] != null 
          ? DateTime.tryParse(json['next_installment_date']) 
          : null,
      dpsAmount: double.tryParse(json['dps_amount']?.toString() ?? '0') ?? 0.0,
      maturityAmount: double.tryParse(json['maturity_amount']?.toString() ?? '0') ?? 0.0,
      status: _getStatusFromCode(json['status']),
      openedAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
    );
  }

  static String _getStatusFromCode(dynamic status) {
    switch (status) {
      case 1:
      case '1':
        return 'Active';
      case 2:
      case '2':
        return 'Matured';
      case 0:
      case '0':
        return 'Closed';
      default:
        return 'Unknown';
    }
  }

  String get rateText => '${rate.toStringAsFixed(1)}%';
  String get perInstallmentText => '€${perInstallment.toStringAsFixed(2)}';
  String get dpsAmountText => '€${dpsAmount.toStringAsFixed(2)}';
  String get maturityAmountText => '€${maturityAmount.toStringAsFixed(2)}';
  String get nextInstallmentText => nextInstallment != null
      ? '${nextInstallment!.day}/${nextInstallment!.month}/${nextInstallment!.year}'
      : 'N/A';
  String get openedAtText => openedAt != null
      ? '${openedAt!.day}/${openedAt!.month}/${openedAt!.year}'
      : 'N/A';
}

class DpsApplication {
  final int planId;
  final String authMode;

  DpsApplication({
    required this.planId,
    required this.authMode,
  });

  Map<String, dynamic> toJson() {
    return {
      'auth_mode': authMode,
    };
  }
}

class DpsPreview {
  final String id;
  final String planName;
  final double perInstallment;
  final int totalInstallments;
  final double totalAmount;
  final double maturityAmount;
  final String status;

  DpsPreview({
    required this.id,
    required this.planName,
    required this.perInstallment,
    required this.totalInstallments,
    required this.totalAmount,
    required this.maturityAmount,
    required this.status,
  });

  factory DpsPreview.fromJson(Map<String, dynamic> json) {
    return DpsPreview(
      id: json['id']?.toString() ?? '',
      planName: json['plan']?['name'] ?? '',
      perInstallment: double.tryParse(json['per_installment']?.toString() ?? '0') ?? 0.0,
      totalInstallments: json['total_installment'] ?? 0,
      totalAmount: double.tryParse(json['dps_amount']?.toString() ?? '0') ?? 0.0,
      maturityAmount: double.tryParse(json['maturity_amount']?.toString() ?? '0') ?? 0.0,
      status: json['status']?.toString() ?? '',
    );
  }
}

class DpsInstallment {
  final String id;
  final String dpsId;
  final double amount;
  final DateTime? paidAt;
  final String status;
  final String? remarks;

  DpsInstallment({
    required this.id,
    required this.dpsId,
    required this.amount,
    this.paidAt,
    required this.status,
    this.remarks,
  });

  factory DpsInstallment.fromJson(Map<String, dynamic> json) {
    return DpsInstallment(
      id: json['id']?.toString() ?? '',
      dpsId: json['dps_id']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      paidAt: json['paid_at'] != null 
          ? DateTime.tryParse(json['paid_at']) 
          : null,
      status: json['status']?.toString() ?? '',
      remarks: json['remarks'],
    );
  }

  String get amountText => '€${amount.toStringAsFixed(2)}';
  String get paidAtText => paidAt != null
      ? '${paidAt!.day}/${paidAt!.month}/${paidAt!.year}'
      : 'N/A';
}

enum DpsAuthMode {
  email,
  sms,
  g2fa,
}

extension DpsAuthModeExtension on DpsAuthMode {
  String get value {
    switch (this) {
      case DpsAuthMode.email:
        return 'email';
      case DpsAuthMode.sms:
        return 'sms';
      case DpsAuthMode.g2fa:
        return 'g2fa';
    }
  }

  String get displayName {
    switch (this) {
      case DpsAuthMode.email:
        return 'Email';
      case DpsAuthMode.sms:
        return 'SMS';
      case DpsAuthMode.g2fa:
        return 'Google Authenticator';
    }
  }
}