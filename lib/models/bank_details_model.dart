// lib/models/bank_details_model.dart - Bank Registration Data Models

// Import the main model to use shared enums (SettlementFrequency, PennyDropStatus)
import 'client_lead_model.dart';

/// IFSC Details Model
class IfscDetails {
  final String ifscCode;
  final String bankName;
  final String branchName;
  final String? city;
  final String? state;
  final bool isValid;
  final String? errorMessage;

  const IfscDetails({
    required this.ifscCode,
    required this.bankName,
    required this.branchName,
    this.city,
    this.state,
    required this.isValid,
    this.errorMessage,
  });

  factory IfscDetails.invalid({
    required String ifscCode,
    String? errorMessage,
  }) {
    return IfscDetails(
      ifscCode: ifscCode,
      bankName: '',
      branchName: '',
      isValid: false,
      errorMessage: errorMessage ?? 'Invalid IFSC code',
    );
  }

  factory IfscDetails.fromJson(Map<String, dynamic> json) {
    return IfscDetails(
      ifscCode: json['ifsc_code'] as String,
      bankName: json['bank_name'] as String,
      branchName: json['branch_name'] as String,
      city: json['city'] as String?,
      state: json['state'] as String?,
      isValid: json['is_valid'] as bool? ?? true,
      errorMessage: json['error_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ifsc_code': ifscCode,
      'bank_name': bankName,
      'branch_name': branchName,
      'city': city,
      'state': state,
      'is_valid': isValid,
      'error_message': errorMessage,
    };
  }
}

/// Bank Details Model
class BankDetails {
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
    required this.pennyDropStatus,
    required this.pennyDropAttempts,
    this.pennyDropMessage,
  });

  /// Get masked account number for display
  String get maskedAccountNumber {
    if (accountNumber.length > 4) {
      final lastFour = accountNumber.substring(accountNumber.length - 4);
      final masked = 'X' * (accountNumber.length - 4);
      return '$masked$lastFour';
    }
    return accountNumber;
  }

  /// Check if penny drop was successful
  bool get isPennyDropSuccessful => pennyDropStatus == PennyDropStatus.success;

  /// Check if can retry penny drop
  bool get canRetryPennyDrop =>
      pennyDropStatus == PennyDropStatus.failed && pennyDropAttempts < 3;

  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      accountNumber: json['account_number'] as String,
      ifscCode: json['ifsc_code'] as String,
      bankName: json['bank_name'] as String?,
      branchName: json['branch_name'] as String?,
      settlementFrequency: SettlementFrequency.fromString(
          json['settlement_frequency'] as String? ?? 'quarterly'),
      pennyDropStatus: PennyDropStatus.fromString(
          json['penny_drop_status'] as String? ?? 'pending'),
      pennyDropAttempts: json['penny_drop_attempts'] as int? ?? 0,
      pennyDropMessage: json['penny_drop_message'] as String?,
    );
  }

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
}

/// Penny Drop Result Model
class PennyDropResult {
  final bool isSuccess;
  final String? message;
  final String? transactionId;
  final String? errorCode;

  const PennyDropResult({
    required this.isSuccess,
    this.message,
    this.transactionId,
    this.errorCode,
  });

  factory PennyDropResult.success({
    String? message,
    String? transactionId,
  }) {
    return PennyDropResult(
      isSuccess: true,
      message: message ?? 'Bank account verification successful',
      transactionId: transactionId,
    );
  }

  factory PennyDropResult.failure({
    String? message,
    String? errorCode,
  }) {
    return PennyDropResult(
      isSuccess: false,
      message: message ?? 'Bank account verification failed',
      errorCode: errorCode,
    );
  }
}

/// Account Number Validation Result
class AccountValidationResult {
  final bool isValid;
  final String? errorMessage;
  final String? normalizedAccountNumber;

  const AccountValidationResult({
    required this.isValid,
    this.errorMessage,
    this.normalizedAccountNumber,
  });

  factory AccountValidationResult.valid(String accountNumber) {
    return AccountValidationResult(
      isValid: true,
      normalizedAccountNumber: accountNumber,
    );
  }

  factory AccountValidationResult.invalid(String errorMessage) {
    return AccountValidationResult(
      isValid: false,
      errorMessage: errorMessage,
    );
  }
}

/// IFSC Validation Result
class IfscValidationResult {
  final bool isValid;
  final String? errorMessage;
  final String? normalizedIfscCode;

  const IfscValidationResult({
    required this.isValid,
    this.errorMessage,
    this.normalizedIfscCode,
  });

  factory IfscValidationResult.valid(String ifscCode) {
    return IfscValidationResult(
      isValid: true,
      normalizedIfscCode: ifscCode.toUpperCase(),
    );
  }

  factory IfscValidationResult.invalid(String errorMessage) {
    return IfscValidationResult(
      isValid: false,
      errorMessage: errorMessage,
    );
  }
}
