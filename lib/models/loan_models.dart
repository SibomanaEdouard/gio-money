class LoanPlan {
  final int id;
  final String name;
  final double interestRate;
  final double minAmount;
  final double maxAmount;
  final int termMonths;
  final double processingFee;
  final List<String> features;
  final String? description;

  LoanPlan({
    required this.id,
    required this.name,
    required this.interestRate,
    required this.minAmount,
    required this.maxAmount,
    required this.termMonths,
    required this.processingFee,
    required this.features,
    this.description,
  });

  factory LoanPlan.fromJson(Map<String, dynamic> json) {
    return LoanPlan(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      interestRate: double.tryParse(json['interest_rate']?.toString() ?? '0') ?? 0.0,
      minAmount: double.tryParse(json['minimum_amount']?.toString() ?? '0') ?? 0.0,
      maxAmount: double.tryParse(json['maximum_amount']?.toString() ?? '0') ?? 0.0,
      termMonths: json['term_months'] ?? 0,
      processingFee: double.tryParse(json['processing_fee']?.toString() ?? '0') ?? 0.0,
      features: json['features'] != null 
          ? List<String>.from(json['features'])
          : [],
      description: json['description'],
    );
  }

  String get interestRateText => '${interestRate.toStringAsFixed(1)}%';
  String get minAmountText => '€${minAmount.toStringAsFixed(0)}';
  String get maxAmountText => '€${maxAmount.toStringAsFixed(0)}';
  String get termMonthsText => '$termMonths months';
  String get processingFeeText => '${processingFee.toStringAsFixed(1)}%';
}

class LoanApplication {
  final String id;
  final String loanNo;
  final String accountNo;
  final String planName;
  final double amount;
  final double interestRate;
  final double monthlyInstallment;
  final int totalInstallments;
  final int givenInstallments;
  final DateTime? nextInstallment;
  final double totalAmount;
  final double remainingAmount;
  final String status;
  final DateTime? appliedAt;
  final DateTime? approvedAt;

  LoanApplication({
    required this.id,
    required this.loanNo,
    required this.accountNo,
    required this.planName,
    required this.amount,
    required this.interestRate,
    required this.monthlyInstallment,
    required this.totalInstallments,
    required this.givenInstallments,
    this.nextInstallment,
    required this.totalAmount,
    required this.remainingAmount,
    required this.status,
    this.appliedAt,
    this.approvedAt,
  });

  factory LoanApplication.fromJson(Map<String, dynamic> json) {
    return LoanApplication(
      id: json['id']?.toString() ?? '',
      loanNo: json['loan_number'] ?? '',
      accountNo: json['bank_account_id']?.toString() ?? '',
      planName: json['plan']?['name'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      interestRate: double.tryParse(json['plan']?['interest_rate']?.toString() ?? '0') ?? 0.0,
      monthlyInstallment: double.tryParse(json['per_installment']?.toString() ?? '0') ?? 0.0,
      totalInstallments: json['total_installment'] ?? 0,
      givenInstallments: json['given_installment'] ?? 0,
      nextInstallment: json['next_installment_date'] != null 
          ? DateTime.tryParse(json['next_installment_date']) 
          : null,
      totalAmount: double.tryParse(json['total_payable_amount']?.toString() ?? '0') ?? 0.0,
      remainingAmount: double.tryParse(json['remaining_amount']?.toString() ?? '0') ?? 0.0,
      status: _getStatusFromCode(json['status']),
      appliedAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) 
          : null,
      approvedAt: json['approved_at'] != null 
          ? DateTime.tryParse(json['approved_at']) 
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
        return 'Approved';
      case 3:
      case '3':
        return 'Pending';
      case 4:
      case '4':
        return 'Rejected';
      case 0:
      case '0':
        return 'Closed';
      default:
        return 'Unknown';
    }
  }

  String get amountText => '€${amount.toStringAsFixed(2)}';
  String get interestRateText => '${interestRate.toStringAsFixed(1)}%';
  String get monthlyInstallmentText => '€${monthlyInstallment.toStringAsFixed(2)}';
  String get totalAmountText => '€${totalAmount.toStringAsFixed(2)}';
  String get remainingAmountText => '€${remainingAmount.toStringAsFixed(2)}';
  String get nextInstallmentText => nextInstallment != null
      ? '${nextInstallment!.day}/${nextInstallment!.month}/${nextInstallment!.year}'
      : 'N/A';
  String get appliedAtText => appliedAt != null
      ? '${appliedAt!.day}/${appliedAt!.month}/${appliedAt!.year}'
      : 'N/A';
  String get approvedAtText => approvedAt != null
      ? '${approvedAt!.day}/${approvedAt!.month}/${approvedAt!.year}'
      : 'N/A';
}

class LoanApplicationRequest {
  final int planId;
  final double amount;
  final String? purpose;
  final String? employmentStatus;
  final double? monthlyIncome;

  LoanApplicationRequest({
    required this.planId,
    required this.amount,
    this.purpose,
    this.employmentStatus,
    this.monthlyIncome,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      if (purpose != null) 'purpose': purpose,
      if (employmentStatus != null) 'employment_status': employmentStatus,
      if (monthlyIncome != null) 'monthly_income': monthlyIncome,
    };
  }
}

class LoanConfirmation {
  final int planId;
  final double amount;
  final Map<String, dynamic> loanFormData;

  LoanConfirmation({
    required this.planId,
    required this.amount,
    required this.loanFormData,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'loan_form_data': loanFormData,
    };
  }
}

class LoanInstallment {
  final String id;
  final String loanId;
  final double amount;
  final DateTime? dueDate;
  final DateTime? paidAt;
  final String status;
  final double? penalty;
  final String? remarks;

  LoanInstallment({
    required this.id,
    required this.loanId,
    required this.amount,
    this.dueDate,
    this.paidAt,
    required this.status,
    this.penalty,
    this.remarks,
  });

  factory LoanInstallment.fromJson(Map<String, dynamic> json) {
    return LoanInstallment(
      id: json['id']?.toString() ?? '',
      loanId: json['loan_id']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      dueDate: json['due_date'] != null 
          ? DateTime.tryParse(json['due_date']) 
          : null,
      paidAt: json['paid_at'] != null 
          ? DateTime.tryParse(json['paid_at']) 
          : null,
      status: json['status']?.toString() ?? '',
      penalty: json['penalty'] != null 
          ? double.tryParse(json['penalty'].toString()) 
          : null,
      remarks: json['remarks'],
    );
  }

  String get amountText => '€${amount.toStringAsFixed(2)}';
  String get penaltyText => penalty != null 
      ? '€${penalty!.toStringAsFixed(2)}' 
      : 'N/A';
  String get dueDateText => dueDate != null
      ? '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}'
      : 'N/A';
  String get paidAtText => paidAt != null
      ? '${paidAt!.day}/${paidAt!.month}/${paidAt!.year}'
      : 'Not Paid';
}

enum LoanStatus {
  active,
  approved,
  pending,
  rejected,
  closed,
}

extension LoanStatusExtension on LoanStatus {
  String get displayName {
    switch (this) {
      case LoanStatus.active:
        return 'Active';
      case LoanStatus.approved:
        return 'Approved';
      case LoanStatus.pending:
        return 'Pending';
      case LoanStatus.rejected:
        return 'Rejected';
      case LoanStatus.closed:
        return 'Closed';
    }
  }
}