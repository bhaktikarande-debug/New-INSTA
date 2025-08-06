// lib/blocs/email_verification/email_registration_state.dart

import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/validation_result.dart';

/// Base state for email registration
abstract class EmailRegistrationState extends Equatable {
  const EmailRegistrationState();

  @override
  List<Object?> get props => [];
}

/// Loading state - initializing email registration
class EmailRegistrationLoading extends EmailRegistrationState {
  const EmailRegistrationLoading();
}

/// Error state - failed to initialize or process
class EmailRegistrationError extends EmailRegistrationState {
  final String message;

  const EmailRegistrationError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Ready state - ready for email input/selection
class EmailRegistrationLoaded extends EmailRegistrationState {
  final ClientLead clientLead;
  final String formattedMobileNumber;
  final RelationshipType relationshipType;
  final List<String> existingEmails;
  final ValidationResult? validationResult;
  final String? selectedEmail;
  final bool isProcessing;

  const EmailRegistrationLoaded({
    required this.clientLead,
    required this.formattedMobileNumber,
    required this.relationshipType,
    required this.existingEmails,
    required this.validationResult,
    required this.selectedEmail,
    required this.isProcessing,
  });

  @override
  List<Object?> get props => [
        clientLead,
        formattedMobileNumber,
        relationshipType,
        existingEmails,
        validationResult,
        selectedEmail,
        isProcessing,
      ];

  /// Can continue if valid email is selected or entered
  bool get canContinue => (validationResult?.isValid == true || selectedEmail != null) && !isProcessing;

  EmailRegistrationLoaded copyWith({
    ClientLead? clientLead,
    String? formattedMobileNumber,
    RelationshipType? relationshipType,
    List<String>? existingEmails,
    ValidationResult? validationResult,
    String? selectedEmail,
    bool? isProcessing,
  }) {
    return EmailRegistrationLoaded(
      clientLead: clientLead ?? this.clientLead,
      formattedMobileNumber: formattedMobileNumber ?? this.formattedMobileNumber,
      relationshipType: relationshipType ?? this.relationshipType,
      existingEmails: existingEmails ?? this.existingEmails,
      validationResult: validationResult,
      selectedEmail: selectedEmail,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// Success state - email verified, ready for next step
class EmailRegistrationSuccess extends EmailRegistrationState {
  final String email;
  final bool isNewEmail;
  final ClientLead clientLead;
  final String message;

  const EmailRegistrationSuccess({
    required this.email,
    required this.isNewEmail,
    required this.clientLead,
    required this.message,
  });

  @override
  List<Object?> get props => [email, isNewEmail, clientLead, message];
}