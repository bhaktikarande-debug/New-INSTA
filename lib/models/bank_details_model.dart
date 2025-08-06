// lib/models/bank_details_model.dart - Bank Registration Data Model

import 'package:equatable/equatable.dart';
import 'client_lead_model.dart';

/// Bank Details Model for Bank Registration
class BankDetails extends Equatable {
  final String accountNumber;
  final String ifscCode;
  final String? bankName;
  final String? branchName;
  final SettlementFrequency settlementFrequency;
  final PennyDropStatus pennyDropStatus;
  final int pennyDropAttempts;
  final String? pennyDropMessage;

  const BankDetails({
    required this.accountNumber,
    required this.ifscCode,
    this.bankName,
    this.branchName,
    required this.settlementFrequency,
    this.pennyDropStatus = PennyDropStatus.pending,
    this.pennyDropAttempts = 0,
    this.pennyDropMessage,
  });

  /// Create initial bank details
  factory BankDetails.initial({
    required String accountNumber,
    required String ifscCode,
  }) {
    return BankDetails(
      accountNumber: accountNumber,
      ifscCode: ifscCode,
      settlementFrequency: SettlementFrequency.quarterly, // Default
    );
  }

  /// Copy with method
  BankDetails copyWith({
    String? accountNumber,
    String? ifscCode,
    String? bankName,
    String? branchName,
    SettlementFrequency? settlementFrequency,
    PennyDropStatus? pennyDropStatus,
    int? pennyDropAttempts,
    String? pennyDropMessage,
  }) {
    return BankDetails(
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      branchName: branchName ?? this.branchName,
      settlementFrequency: settlementFrequency ?? this.settlementFrequency,
      pennyDropStatus: pennyDropStatus ?? this.pennyDropStatus,
      pennyDropAttempts: pennyDropAttempts ?? this.pennyDropAttempts,
      pennyDropMessage: pennyDropMessage ?? this.pennyDropMessage,
    );
  }

  /// Get formatted account number for display (masked)
  String get formattedAccountNumber {
    if (accountNumber.length > 4) {
      final lastFour = accountNumber.substring(accountNumber.length - 4);
      final masked = 'X' * (accountNumber.length - 4);
      return '$masked$lastFour';
    }
    return accountNumber;
  }

  /// Get full bank display name
  String get fullBankName {
    if (bankName != null && branchName != null) {
      return '$bankName - $branchName';
    } else if (bankName != null) {
      return bankName!;
    } else {
      return 'Bank details for $ifscCode';
    }
  }

  /// Check if penny drop is successful
  bool get isPennyDropSuccessful {
    return pennyDropStatus == PennyDropStatus.success;
  }

  /// Check if penny drop has failed
  bool get isPennyDropFailed {
    return pennyDropStatus == PennyDropStatus.failed || 
           pennyDropStatus == PennyDropStatus.maxAttemptsReached;
  }

  /// Check if penny drop is in progress
  bool get isPennyDropInProgress {
    return pennyDropStatus == PennyDropStatus.inProgress;
  }

  /// Check if can retry penny drop
  bool get canRetryPennyDrop {
    return pennyDropAttempts < 3 && 
           pennyDropStatus != PennyDropStatus.success &&
           pennyDropStatus != PennyDropStatus.maxAttemptsReached;
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'account_number': accountNumber,
      'ifsc_code': ifscCode,
      'bank_name': bankName,
      'branch_name': branchName,
      'settlement_frequency': settlementFrequency.name,
      'penny_drop_status': pennyDropStatus.name,
      'penny_drop_attempts': pennyDropAttempts,
      'penny_drop_message': pennyDropMessage,
    };
  }

  /// Create from JSON
  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      accountNumber: json['account_number'] as String,
      ifscCode: json['ifsc_code'] as String,
      bankName: json['bank_name'] as String?,
      branchName: json['branch_name'] as String?,
      settlementFrequency: SettlementFrequency.fromString(
        json['settlement_frequency'] as String? ?? 'quarterly',
      ),
      pennyDropStatus: PennyDropStatus.fromString(
        json['penny_drop_status'] as String? ?? 'pending',
      ),
      pennyDropAttempts: json['penny_drop_attempts'] as int? ?? 0,
      pennyDropMessage: json['penny_drop_message'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        accountNumber,
        ifscCode,
        bankName,
        branchName,
        settlementFrequency,
        pennyDropStatus,
        pennyDropAttempts,
        pennyDropMessage,
      ];

  @override
  String toString() {
    return 'BankDetails{account: ${formattedAccountNumber}, ifsc: $ifscCode, bank: $bankName, status: ${pennyDropStatus.displayName}}';
  }
}

/// IFSC Details Model for Bank Search
class IfscDetails extends Equatable {
  final String ifsc;
  final String bankName;
  final String branchName;
  final String? city;
  final String? state;
  final bool isValid;

  const IfscDetails({
    required this.ifsc,
    required this.bankName,
    required this.branchName,
    this.city,
    this.state,
    this.isValid = true,
  });

  /// Create invalid IFSC
  factory IfscDetails.invalid(String ifsc) {
    return IfscDetails(
      ifsc: ifsc,
      bankName: 'Invalid IFSC',
      branchName: 'Please check IFSC code',
      isValid: false,
    );
  }

  /// Get full display name
  String get fullDisplayName {
    if (city != null) {
      return '$bankName - $branchName, $city';
    } else {
      return '$bankName - $branchName';
    }
  }

  @override
  List<Object?> get props => [
        ifsc,
        bankName,
        branchName,
        city,
        state,
        isValid,
      ];

  @override
  String toString() {
    return 'IfscDetails{ifsc: $ifsc, bank: $bankName, branch: $branchName, valid: $isValid}';
  }
}