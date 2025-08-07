// lib/blocs/basic_details/basic_details_state.dart - Basic Details State Definitions

import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';

/// Base state class for Basic Details
abstract class BasicDetailsState extends Equatable {
  const BasicDetailsState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class BasicDetailsInitial extends BasicDetailsState {}

/// Loading state
class BasicDetailsLoading extends BasicDetailsState {}

/// Ready state with form data
class BasicDetailsReady extends BasicDetailsState {
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;
  final String panNumber;
  final String fullName;
  final ClientLead clientLead;

  // Pre-populated fields from KARZA (non-editable)
  final String firstName;
  final String? middleName;
  final String lastName;
  final Gender gender;

  // Mandatory user input fields
  final String? motherName;
  final MaritalStatus? maritalStatus;
  final String? aadhaarLast4;
  final bool politicalExposed;
  final TradingExperience? tradingExperience;
  final AnnualIncome? annualIncome;
  final SourceOfIncome? sourceOfIncome;
  final Education? education;

  // Form validation
  final String? motherNameError;
  final String? maritalStatusError;
  final String? aadhaarLast4Error;
  final String? tradingExperienceError;
  final String? annualIncomeError;
  final String? sourceOfIncomeError;
  final String? educationError;
  final String? submitError;
  final bool isFormValid;
  final bool isSubmitting;

  const BasicDetailsReady({
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
    required this.panNumber,
    required this.fullName,
    required this.clientLead,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.gender,
    this.motherName,
    this.maritalStatus,
    this.aadhaarLast4,
    this.politicalExposed = false,
    this.tradingExperience,
    this.annualIncome,
    this.sourceOfIncome,
    this.education,
    this.motherNameError,
    this.maritalStatusError,
    this.aadhaarLast4Error,
    this.tradingExperienceError,
    this.annualIncomeError,
    this.sourceOfIncomeError,
    this.educationError,
    this.submitError,
    this.isFormValid = false,
    this.isSubmitting = false,
  });

  /// Formatted mobile number for display
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Check if all mandatory fields are filled
  bool get canSubmit {
    return motherName != null &&
        motherName!.trim().isNotEmpty &&
        maritalStatus != null &&
        aadhaarLast4 != null &&
        aadhaarLast4!.length == 4 &&
        tradingExperience != null &&
        annualIncome != null &&
        sourceOfIncome != null &&
        education != null &&
        !isSubmitting &&
        motherNameError == null &&
        aadhaarLast4Error == null;
  }

  /// Copy with method for state updates
  BasicDetailsReady copyWith({
    String? mobileNumber,
    RelationshipType? relationshipType,
    String? email,
    String? panNumber,
    String? fullName,
    ClientLead? clientLead,
    String? firstName,
    String? middleName,
    String? lastName,
    Gender? gender,
    String? motherName,
    MaritalStatus? maritalStatus,
    String? aadhaarLast4,
    bool? politicalExposed,
    TradingExperience? tradingExperience,
    AnnualIncome? annualIncome,
    SourceOfIncome? sourceOfIncome,
    Education? education,
    String? motherNameError,
    String? maritalStatusError,
    String? aadhaarLast4Error,
    String? tradingExperienceError,
    String? annualIncomeError,
    String? sourceOfIncomeError,
    String? educationError,
    String? submitError,
    bool? isFormValid,
    bool? isSubmitting,
  }) {
    return BasicDetailsReady(
      mobileNumber: mobileNumber ?? this.mobileNumber,
      relationshipType: relationshipType ?? this.relationshipType,
      email: email ?? this.email,
      panNumber: panNumber ?? this.panNumber,
      fullName: fullName ?? this.fullName,
      clientLead: clientLead ?? this.clientLead,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      motherName: motherName ?? this.motherName,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      aadhaarLast4: aadhaarLast4 ?? this.aadhaarLast4,
      politicalExposed: politicalExposed ?? this.politicalExposed,
      tradingExperience: tradingExperience ?? this.tradingExperience,
      annualIncome: annualIncome ?? this.annualIncome,
      sourceOfIncome: sourceOfIncome ?? this.sourceOfIncome,
      education: education ?? this.education,
      motherNameError: motherNameError ?? this.motherNameError,
      maritalStatusError: maritalStatusError ?? this.maritalStatusError,
      aadhaarLast4Error: aadhaarLast4Error ?? this.aadhaarLast4Error,
      tradingExperienceError:
          tradingExperienceError ?? this.tradingExperienceError,
      annualIncomeError: annualIncomeError ?? this.annualIncomeError,
      sourceOfIncomeError: sourceOfIncomeError ?? this.sourceOfIncomeError,
      educationError: educationError ?? this.educationError,
      submitError: submitError ?? this.submitError,
      isFormValid: isFormValid ?? this.isFormValid,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
        mobileNumber,
        relationshipType,
        email,
        panNumber,
        fullName,
        clientLead,
        firstName,
        middleName,
        lastName,
        gender,
        motherName,
        maritalStatus,
        aadhaarLast4,
        politicalExposed,
        tradingExperience,
        annualIncome,
        sourceOfIncome,
        education,
        motherNameError,
        maritalStatusError,
        aadhaarLast4Error,
        tradingExperienceError,
        annualIncomeError,
        sourceOfIncomeError,
        educationError,
        submitError,
        isFormValid,
        isSubmitting,
      ];
}

/// Error state
class BasicDetailsError extends BasicDetailsState {
  final String message;

  const BasicDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Success state
class BasicDetailsSuccess extends BasicDetailsState {
  final ClientLead updatedLead;
  final String message;

  const BasicDetailsSuccess({
    required this.updatedLead,
    required this.message,
  });

  @override
  List<Object?> get props => [updatedLead, message];
}
