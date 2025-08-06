// lib/blocs/bank_registration/bank_registration_state.dart - Bank Registration States - FIXED IMPORTS & CONST

import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/bank_details_model.dart';

/// Bank Registration State Base Class
abstract class BankRegistrationState extends Equatable {
  const BankRegistrationState();

  @override
  List<Object?> get props => [];
}

/// Initial State
class BankRegistrationInitial extends BankRegistrationState {}

/// Loading State
class BankRegistrationLoading extends BankRegistrationState {}

/// Error State
class BankRegistrationError extends BankRegistrationState {
  final String message;

  const BankRegistrationError({required this.message});

  @override
  List<Object> get props => [message];
}

/// Ready State - Main state with form data
class BankRegistrationReady extends BankRegistrationState {
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;
  final String panNumber;
  final String fullName;
  final ClientLead clientLead;

  // Form validation states
  final bool isAccountNumberValid;
  final bool isIfscValid;
  final String? accountNumberError;
  final String? ifscError;

  // Store validated values for retry functionality
  final String? validatedAccountNumber;
  final String? validatedIfscCode;

  // IFSC lookup
  final IfscDetails? ifscDetails;
  final bool isIfscLoading;

  // Bank details
  final BankDetails? bankDetails;

  // Settlement frequency
  final SettlementFrequency selectedSettlementFrequency;

  // Penny drop states
  final bool isPennyDropInProgress;
  final PennyDropStatus pennyDropStatus;
  final int pennyDropAttempts;
  final String? pennyDropMessage;

  // Form submission
  final bool canSubmit;
  final bool isSubmitting;

  const BankRegistrationReady({
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
    required this.panNumber,
    required this.fullName,
    required this.clientLead,
    this.isAccountNumberValid = false,
    this.isIfscValid = false,
    this.accountNumberError,
    this.ifscError,
    this.validatedAccountNumber,
    this.validatedIfscCode,
    this.ifscDetails,
    this.isIfscLoading = false,
    this.bankDetails,
    // FIXED: Use const enum values for default parameters
    this.selectedSettlementFrequency = SettlementFrequency.quarterly,
    this.isPennyDropInProgress = false,
    this.pennyDropStatus = PennyDropStatus.pending,
    this.pennyDropAttempts = 0,
    this.pennyDropMessage,
    this.canSubmit = false,
    this.isSubmitting = false,
  });

  /// Formatted mobile number for display
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Check if penny drop is successful
  bool get isPennyDropSuccessful {
    return pennyDropStatus == PennyDropStatus.success;
  }

  /// Check if penny drop failed
  bool get isPennyDropFailed {
    return pennyDropStatus == PennyDropStatus.failed ||
        pennyDropStatus == PennyDropStatus.maxAttemptsReached;
  }

  /// Check if can retry penny drop
  bool get canRetryPennyDrop {
    return pennyDropAttempts < 3 &&
        pennyDropStatus == PennyDropStatus.failed &&
        validatedAccountNumber != null &&
        validatedIfscCode != null;
  }

  /// Check if form is ready for submission
  bool get isFormReady {
    return isAccountNumberValid &&
        isIfscValid &&
        ifscDetails != null &&
        ifscDetails!.isValid &&
        validatedAccountNumber != null &&
        validatedIfscCode != null &&
        (isPennyDropSuccessful || isPennyDropFailed);
  }

  /// Copy with method
  BankRegistrationReady copyWith({
    String? mobileNumber,
    RelationshipType? relationshipType,
    String? email,
    String? panNumber,
    String? fullName,
    ClientLead? clientLead,
    bool? isAccountNumberValid,
    bool? isIfscValid,
    String? accountNumberError,
    String? ifscError,
    String? validatedAccountNumber,
    String? validatedIfscCode,
    IfscDetails? ifscDetails,
    bool? isIfscLoading,
    BankDetails? bankDetails,
    SettlementFrequency? selectedSettlementFrequency,
    bool? isPennyDropInProgress,
    PennyDropStatus? pennyDropStatus,
    int? pennyDropAttempts,
    String? pennyDropMessage,
    bool? canSubmit,
    bool? isSubmitting,
  }) {
    return BankRegistrationReady(
      mobileNumber: mobileNumber ?? this.mobileNumber,
      relationshipType: relationshipType ?? this.relationshipType,
      email: email ?? this.email,
      panNumber: panNumber ?? this.panNumber,
      fullName: fullName ?? this.fullName,
      clientLead: clientLead ?? this.clientLead,
      isAccountNumberValid: isAccountNumberValid ?? this.isAccountNumberValid,
      isIfscValid: isIfscValid ?? this.isIfscValid,
      accountNumberError: accountNumberError ?? this.accountNumberError,
      ifscError: ifscError ?? this.ifscError,
      validatedAccountNumber:
          validatedAccountNumber ?? this.validatedAccountNumber,
      validatedIfscCode: validatedIfscCode ?? this.validatedIfscCode,
      ifscDetails: ifscDetails ?? this.ifscDetails,
      isIfscLoading: isIfscLoading ?? this.isIfscLoading,
      bankDetails: bankDetails ?? this.bankDetails,
      selectedSettlementFrequency:
          selectedSettlementFrequency ?? this.selectedSettlementFrequency,
      isPennyDropInProgress:
          isPennyDropInProgress ?? this.isPennyDropInProgress,
      pennyDropStatus: pennyDropStatus ?? this.pennyDropStatus,
      pennyDropAttempts: pennyDropAttempts ?? this.pennyDropAttempts,
      pennyDropMessage: pennyDropMessage ?? this.pennyDropMessage,
      canSubmit: canSubmit ?? this.canSubmit,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  /// Clear account number error
  BankRegistrationReady clearAccountNumberError() {
    return copyWith(accountNumberError: null);
  }

  /// Clear IFSC error
  BankRegistrationReady clearIfscError() {
    return copyWith(ifscError: null);
  }

  /// Clear penny drop message
  BankRegistrationReady clearPennyDropMessage() {
    return copyWith(pennyDropMessage: null);
  }

  @override
  List<Object?> get props => [
        mobileNumber,
        relationshipType,
        email,
        panNumber,
        fullName,
        clientLead,
        isAccountNumberValid,
        isIfscValid,
        accountNumberError,
        ifscError,
        validatedAccountNumber,
        validatedIfscCode,
        ifscDetails,
        isIfscLoading,
        bankDetails,
        selectedSettlementFrequency,
        isPennyDropInProgress,
        pennyDropStatus,
        pennyDropAttempts,
        pennyDropMessage,
        canSubmit,
        isSubmitting,
      ];
}

/// Penny Drop In Progress State
class BankRegistrationPennyDropInProgress extends BankRegistrationState {
  final String accountNumber;
  final String ifscCode;
  final int attemptNumber;

  const BankRegistrationPennyDropInProgress({
    required this.accountNumber,
    required this.ifscCode,
    required this.attemptNumber,
  });

  @override
  List<Object> get props => [accountNumber, ifscCode, attemptNumber];
}

/// Penny Drop Success State
class BankRegistrationPennyDropSuccess extends BankRegistrationState {
  final String message;
  final BankDetails bankDetails;

  const BankRegistrationPennyDropSuccess({
    required this.message,
    required this.bankDetails,
  });

  @override
  List<Object> get props => [message, bankDetails];
}

/// Penny Drop Failed State
class BankRegistrationPennyDropFailed extends BankRegistrationState {
  final String message;
  final int attemptNumber;
  final bool canRetry;

  const BankRegistrationPennyDropFailed({
    required this.message,
    required this.attemptNumber,
    required this.canRetry,
  });

  @override
  List<Object> get props => [message, attemptNumber, canRetry];
}

/// Success State - Bank registration completed
class BankRegistrationSuccess extends BankRegistrationState {
  final String message;
  final BankDetails bankDetails;
  final ClientLead updatedLead;

  const BankRegistrationSuccess({
    required this.message,
    required this.bankDetails,
    required this.updatedLead,
  });

  @override
  List<Object> get props => [message, bankDetails, updatedLead];
}
