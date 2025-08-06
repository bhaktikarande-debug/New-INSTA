// lib/blocs/pan_verification/pan_verification_state.dart - UPDATED CVL KRA MODE NAMES

import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/pan_model.dart';

/// Validation Step Enumeration
enum ValidationStep {
  none,
  validating,
  formatValidation,
  dedupeCheck,
  trakwizzCheck,
  governmentVerification,
  allPassed,
  failed,
  officialVerifying,
  officialVerificationPassed,
  officialVerificationFailed,
}

/// Validation Step Status
enum ValidationStepStatus {
  pending,
  inProgress,
  passed,
  failed,
  allPassed;

  bool get isError => this == ValidationStepStatus.failed;
  bool get isInProgress => this == ValidationStepStatus.inProgress;
  bool get isPassed => this == ValidationStepStatus.passed;

  String get description {
    switch (this) {
      case ValidationStepStatus.pending:
        return 'Waiting to start validation';
      case ValidationStepStatus.inProgress:
        return 'Validation in progress...';
      case ValidationStepStatus.passed:
        return 'Validation completed successfully';
      case ValidationStepStatus.failed:
        return 'Validation failed';
      case ValidationStepStatus.allPassed:
        return 'All validations completed successfully';
    }
  }
}

/// CVL KRA Mode Enumeration - UPDATED WITH PROPER NAMES AND fromString METHOD
enum CvlKraMode {
  checking,
  cvlFound,
  nonCvl,
  failed;

  bool get isProcessing => this == CvlKraMode.checking;

  String get displayName {
    switch (this) {
      case CvlKraMode.checking:
        return 'Checking CVL KRA Process Mode';
      case CvlKraMode.cvlFound:
        return 'CVL KRA Process Mode';
      case CvlKraMode.nonCvl:
        return 'Non CVL KRA Process Mode';
      case CvlKraMode.failed:
        return 'CVL KRA Process Mode Failed';
    }
  }

  String get description {
    switch (this) {
      case CvlKraMode.checking:
        return 'Verifying CVL KRA status...';
      case CvlKraMode.cvlFound:
        return 'CVL KRA record found. AOF E-sign only required.';
      case CvlKraMode.nonCvl:
        return 'No existing CVL KRA record. Standard KYC process required.';
      case CvlKraMode.failed:
        return 'Failed to determine CVL KRA status.';
    }
  }

  /// Get short display for dashboard
  String get shortDisplay {
    switch (this) {
      case CvlKraMode.cvlFound:
        return 'CVL KRA';
      case CvlKraMode.nonCvl:
        return 'Non CVL KRA';
      case CvlKraMode.checking:
        return 'Checking...';
      case CvlKraMode.failed:
        return 'Failed';
    }
  }

  /// ADDED: Convert string to CvlKraMode enum
  static CvlKraMode fromString(String value) {
    switch (value.toLowerCase()) {
      case 'checking':
        return CvlKraMode.checking;
      case 'cvlfound':
        return CvlKraMode.cvlFound;
      case 'noncvl':
        return CvlKraMode.nonCvl;
      case 'failed':
        return CvlKraMode.failed;
      default:
        return CvlKraMode.failed; // Default fallback
    }
  }

  /// Get the string name for this enum value (used in toJson)
  String get name {
    switch (this) {
      case CvlKraMode.checking:
        return 'checking';
      case CvlKraMode.cvlFound:
        return 'cvlFound';
      case CvlKraMode.nonCvl:
        return 'nonCvl';
      case CvlKraMode.failed:
        return 'failed';
    }
  }
}

/// PAN Validation Steps Data Class
class PanValidationSteps extends Equatable {
  final bool formatValidationPassed;
  final bool isFormatValidating;
  final String? formatValidationMessage;

  final bool dedupeCheckPassed;
  final bool isDedupeChecking;
  final String? dedupeCheckMessage;
  final List<String> duplicateDetails;

  final bool trakwizzCheckPassed;
  final bool isTrakwizzChecking;
  final String? trakwizzCheckMessage;

  final bool governmentVerificationPassed;
  final bool isGovernmentVerifying;
  final String? governmentVerificationMessage;
  final PanDetails? extractedPanDetails;

  final bool isMinor;

  const PanValidationSteps({
    this.formatValidationPassed = false,
    this.isFormatValidating = false,
    this.formatValidationMessage,
    this.dedupeCheckPassed = false,
    this.isDedupeChecking = false,
    this.dedupeCheckMessage,
    this.duplicateDetails = const [],
    this.trakwizzCheckPassed = false,
    this.isTrakwizzChecking = false,
    this.trakwizzCheckMessage,
    this.governmentVerificationPassed = false,
    this.isGovernmentVerifying = false,
    this.governmentVerificationMessage,
    this.extractedPanDetails,
    this.isMinor = false,
  });

  /// Create initial empty state
  factory PanValidationSteps.initial() {
    return const PanValidationSteps();
  }

  /// Get current validation status
  ValidationStepStatus get currentStatus {
    if (isFormatValidating || isDedupeChecking || isTrakwizzChecking || isGovernmentVerifying) {
      return ValidationStepStatus.inProgress;
    }

    if (!formatValidationPassed || !dedupeCheckPassed || !trakwizzCheckPassed || !governmentVerificationPassed) {
      if (formatValidationMessage != null || dedupeCheckMessage != null || 
          trakwizzCheckMessage != null || governmentVerificationMessage != null) {
        return ValidationStepStatus.failed;
      }
      return ValidationStepStatus.pending;
    }

    return ValidationStepStatus.allPassed;
  }

  /// Copy with method
  PanValidationSteps copyWith({
    bool? formatValidationPassed,
    bool? isFormatValidating,
    String? formatValidationMessage,
    bool? dedupeCheckPassed,
    bool? isDedupeChecking,
    String? dedupeCheckMessage,
    List<String>? duplicateDetails,
    bool? trakwizzCheckPassed,
    bool? isTrakwizzChecking,
    String? trakwizzCheckMessage,
    bool? governmentVerificationPassed,
    bool? isGovernmentVerifying,
    String? governmentVerificationMessage,
    PanDetails? extractedPanDetails,
    bool? isMinor,
  }) {
    return PanValidationSteps(
      formatValidationPassed: formatValidationPassed ?? this.formatValidationPassed,
      isFormatValidating: isFormatValidating ?? this.isFormatValidating,
      formatValidationMessage: formatValidationMessage ?? this.formatValidationMessage,
      dedupeCheckPassed: dedupeCheckPassed ?? this.dedupeCheckPassed,
      isDedupeChecking: isDedupeChecking ?? this.isDedupeChecking,
      dedupeCheckMessage: dedupeCheckMessage ?? this.dedupeCheckMessage,
      duplicateDetails: duplicateDetails ?? this.duplicateDetails,
      trakwizzCheckPassed: trakwizzCheckPassed ?? this.trakwizzCheckPassed,
      isTrakwizzChecking: isTrakwizzChecking ?? this.isTrakwizzChecking,
      trakwizzCheckMessage: trakwizzCheckMessage ?? this.trakwizzCheckMessage,
      governmentVerificationPassed: governmentVerificationPassed ?? this.governmentVerificationPassed,
      isGovernmentVerifying: isGovernmentVerifying ?? this.isGovernmentVerifying,
      governmentVerificationMessage: governmentVerificationMessage ?? this.governmentVerificationMessage,
      extractedPanDetails: extractedPanDetails ?? this.extractedPanDetails,
      isMinor: isMinor ?? this.isMinor,
    );
  }

  @override
  List<Object?> get props => [
        formatValidationPassed,
        isFormatValidating,
        formatValidationMessage,
        dedupeCheckPassed,
        isDedupeChecking,
        dedupeCheckMessage,
        duplicateDetails,
        trakwizzCheckPassed,
        isTrakwizzChecking,
        trakwizzCheckMessage,
        governmentVerificationPassed,
        isGovernmentVerifying,
        governmentVerificationMessage,
        extractedPanDetails,
        isMinor,
      ];
}

/// ITD Verification Status
class ItdVerificationStatus extends Equatable {
  final bool isVerifying;
  final bool isVerified;
  final bool? panVerified;
  final bool? nameVerified;
  final bool? dobVerified;
  final String? errorMessage;

  const ItdVerificationStatus({
    this.isVerifying = false,
    this.isVerified = false,
    this.panVerified,
    this.nameVerified,
    this.dobVerified,
    this.errorMessage,
  });

  /// Create verifying state
  factory ItdVerificationStatus.verifying() {
    return const ItdVerificationStatus(isVerifying: true);
  }

  /// Create verified state
  factory ItdVerificationStatus.verified({
    required bool panVerified,
    required bool nameVerified,
    required bool dobVerified,
  }) {
    final allVerified = panVerified && nameVerified && dobVerified;
    return ItdVerificationStatus(
      isVerified: allVerified,
      panVerified: panVerified,
      nameVerified: nameVerified,
      dobVerified: dobVerified,
    );
  }

  /// Create failed state
  factory ItdVerificationStatus.failed(String errorMessage) {
    return ItdVerificationStatus(
      isVerified: false,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isVerifying,
        isVerified,
        panVerified,
        nameVerified,
        dobVerified,
        errorMessage,
      ];
}

/// Base PAN Verification State
abstract class PanVerificationState extends Equatable {
  const PanVerificationState();

  @override
  List<Object?> get props => [];
}

/// Loading State
class PanVerificationLoading extends PanVerificationState {}

/// Error State
class PanVerificationError extends PanVerificationState {
  final String message;

  const PanVerificationError({required this.message});

  @override
  List<Object> get props => [message];
}

/// Ready State with all data
class PanVerificationReady extends PanVerificationState {
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;
  final PanValidationSteps validationSteps;
  final PanDetails? panDetails;
  final ItdVerificationStatus? itdVerificationStatus;
  final CvlKraMode? cvlKraMode;
  final ValidationStep currentValidationStep;
  final bool canProceedToOfficialVerification;
  final bool canCompleteVerification;
  final bool? isProcessing;
  final ClientLead clientLead;

  const PanVerificationReady({
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
    required this.validationSteps,
    required this.currentValidationStep,
    required this.clientLead,
    this.panDetails,
    this.itdVerificationStatus,
    this.cvlKraMode,
    this.canProceedToOfficialVerification = false,
    this.canCompleteVerification = false,
    this.isProcessing,
  });

  /// Formatted mobile number for display
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Copy with method
  PanVerificationReady copyWith({
    String? mobileNumber,
    RelationshipType? relationshipType,
    String? email,
    PanValidationSteps? validationSteps,
    PanDetails? panDetails,
    ItdVerificationStatus? itdVerificationStatus,
    CvlKraMode? cvlKraMode,
    ValidationStep? currentValidationStep,
    bool? canProceedToOfficialVerification,
    bool? canCompleteVerification,
    bool? isProcessing,
    ClientLead? clientLead,
  }) {
    return PanVerificationReady(
      mobileNumber: mobileNumber ?? this.mobileNumber,
      relationshipType: relationshipType ?? this.relationshipType,
      email: email ?? this.email,
      validationSteps: validationSteps ?? this.validationSteps,
      panDetails: panDetails ?? this.panDetails,
      itdVerificationStatus: itdVerificationStatus ?? this.itdVerificationStatus,
      cvlKraMode: cvlKraMode ?? this.cvlKraMode,
      currentValidationStep: currentValidationStep ?? this.currentValidationStep,
      canProceedToOfficialVerification: canProceedToOfficialVerification ?? this.canProceedToOfficialVerification,
      canCompleteVerification: canCompleteVerification ?? this.canCompleteVerification,
      isProcessing: isProcessing ?? this.isProcessing,
      clientLead: clientLead ?? this.clientLead,
    );
  }

  @override
  List<Object?> get props => [
        mobileNumber,
        relationshipType,
        email,
        validationSteps,
        panDetails,
        itdVerificationStatus,
        cvlKraMode,
        currentValidationStep,
        canProceedToOfficialVerification,
        canCompleteVerification,
        isProcessing,
        clientLead,
      ];
}

/// Success State
class PanVerificationSuccess extends PanVerificationState {
  final String message;
  final String? panNumber;
  final PanDetails? panDetails;
  final CvlKraMode? cvlKraMode;
  final ClientLead? updatedLead;

  const PanVerificationSuccess({
    required this.message,
    this.panNumber,
    this.panDetails,
    this.cvlKraMode,
    this.updatedLead,
  });

  @override
  List<Object?> get props => [message, panNumber, panDetails, cvlKraMode, updatedLead];
}