// lib/blocs/email_verification/email_registration_state.dart - UPDATED STATE CLASSES

import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/validation_result.dart';

/// Base Email Registration State
abstract class EmailRegistrationState extends Equatable {
  const EmailRegistrationState();

  @override
  List<Object?> get props => [];
}

/// Loading State
class EmailRegistrationLoading extends EmailRegistrationState {}

/// Error State
class EmailRegistrationError extends EmailRegistrationState {
  final String message;

  const EmailRegistrationError({required this.message});

  @override
  List<Object> get props => [message];
}

/// Loaded State with all data
class EmailRegistrationLoaded extends EmailRegistrationState {
  final String mobileNumber;
  final RelationshipType relationshipType;
  final List<String> existingEmails;
  final ValidationResult? validationResult;
  final String? selectedEmail;
  final bool canContinue;
  final bool isProcessing;
  final ClientLead clientLead;

  const EmailRegistrationLoaded({
    required this.mobileNumber,
    required this.relationshipType,
    required this.existingEmails,
    required this.clientLead,
    this.validationResult,
    this.selectedEmail,
    this.canContinue = false,
    this.isProcessing = false,
  });

  /// Formatted mobile number for display
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Copy with method for state updates
  EmailRegistrationLoaded copyWith({
    String? mobileNumber,
    RelationshipType? relationshipType,
    List<String>? existingEmails,
    ValidationResult? validationResult,
    String? selectedEmail,
    bool? canContinue,
    bool? isProcessing,
    ClientLead? clientLead,
  }) {
    return EmailRegistrationLoaded(
      mobileNumber: mobileNumber ?? this.mobileNumber,
      relationshipType: relationshipType ?? this.relationshipType,
      existingEmails: existingEmails ?? this.existingEmails,
      validationResult: validationResult ?? this.validationResult,
      selectedEmail: selectedEmail ?? this.selectedEmail,
      canContinue: canContinue ?? this.canContinue,
      isProcessing: isProcessing ?? this.isProcessing,
      clientLead: clientLead ?? this.clientLead,
    );
  }

  @override
  List<Object?> get props => [
        mobileNumber,
        relationshipType,
        existingEmails,
        validationResult,
        selectedEmail,
        canContinue,
        isProcessing,
        clientLead,
      ];
}

/// Success State
class EmailRegistrationSuccess extends EmailRegistrationState {
  final String message;
  final String email;
  final ClientLead clientLead;

  const EmailRegistrationSuccess({
    required this.message,
    required this.email,
    required this.clientLead,
  });

  @override
  List<Object> get props => [message, email, clientLead];
}