// lib/blocs/nominee_registration/nominee_registration_state.dart - ENHANCED: Added empowered nominee states

import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/nominee_model.dart';

/// Base nominee registration state
abstract class NomineeRegistrationState extends Equatable {
  const NomineeRegistrationState();
}

/// Initial state
class NomineeRegistrationInitial extends NomineeRegistrationState {
  @override
  List<Object?> get props => [];
}

/// Editing nominees
class NomineeRegistrationEditing extends NomineeRegistrationState {
  final ClientLead clientLead;
  final List<Nominee> nominees;
  final int currentNomineeIndex;
  final Map<String, String> validationErrors;
  final double totalSharePercentage;
  final bool isFormValid;

  const NomineeRegistrationEditing({
    required this.clientLead,
    required this.nominees,
    required this.currentNomineeIndex,
    required this.validationErrors,
    required this.totalSharePercentage,
    required this.isFormValid,
  });

  @override
  List<Object?> get props => [
        clientLead,
        nominees,
        currentNomineeIndex,
        validationErrors,
        totalSharePercentage,
        isFormValid,
      ];
}

/// Validating PAN number
class NomineeRegistrationPanValidating extends NomineeRegistrationState {
  final ClientLead clientLead;
  final List<Nominee> nominees;
  final int currentNomineeIndex;
  final bool isGuardianPan;

  const NomineeRegistrationPanValidating({
    required this.clientLead,
    required this.nominees,
    required this.currentNomineeIndex,
    required this.isGuardianPan,
  });

  @override
  List<Object?> get props => [
        clientLead,
        nominees,
        currentNomineeIndex,
        isGuardianPan,
      ];
}

/// PAN validation successful
class NomineeRegistrationPanValidated extends NomineeRegistrationState {
  final ClientLead clientLead;
  final List<Nominee> nominees;
  final int currentNomineeIndex;
  final String panNumber;
  final String fullName;
  final String dateOfBirth;
  final bool isMinor;
  final bool isGuardianPan;

  const NomineeRegistrationPanValidated({
    required this.clientLead,
    required this.nominees,
    required this.currentNomineeIndex,
    required this.panNumber,
    required this.fullName,
    required this.dateOfBirth,
    required this.isMinor,
    required this.isGuardianPan,
  });

  @override
  List<Object?> get props => [
        clientLead,
        nominees,
        currentNomineeIndex,
        panNumber,
        fullName,
        dateOfBirth,
        isMinor,
        isGuardianPan,
      ];
}

/// PAN validation failed
class NomineeRegistrationPanValidationError extends NomineeRegistrationState {
  final ClientLead clientLead;
  final List<Nominee> nominees;
  final int currentNomineeIndex;
  final String errorMessage;
  final bool isGuardianPan;

  const NomineeRegistrationPanValidationError({
    required this.clientLead,
    required this.nominees,
    required this.currentNomineeIndex,
    required this.errorMessage,
    required this.isGuardianPan,
  });

  @override
  List<Object?> get props => [
        clientLead,
        nominees,
        currentNomineeIndex,
        errorMessage,
        isGuardianPan,
      ];
}

/// NEW: Empowered nominee selection state
class NomineeRegistrationEmpoweredSelection extends NomineeRegistrationState {
  final ClientLead clientLead;
  final List<Nominee> nominees;
  final String? selectedEmpoweredNomineeId;
  final double empoweredPercentage;
  final double empoweredAmountRs;
  final Map<String, String> validationErrors;
  final bool isEmpoweredFormValid;

  const NomineeRegistrationEmpoweredSelection({
    required this.clientLead,
    required this.nominees,
    this.selectedEmpoweredNomineeId,
    required this.empoweredPercentage,
    required this.empoweredAmountRs,
    required this.validationErrors,
    required this.isEmpoweredFormValid,
  });

  @override
  List<Object?> get props => [
        clientLead,
        nominees,
        selectedEmpoweredNomineeId,
        empoweredPercentage,
        empoweredAmountRs,
        validationErrors,
        isEmpoweredFormValid,
      ];
}

/// Saving nominees
class NomineeRegistrationSaving extends NomineeRegistrationState {
  final ClientLead clientLead;
  final List<Nominee> nominees;

  const NomineeRegistrationSaving({
    required this.clientLead,
    required this.nominees,
  });

  @override
  List<Object?> get props => [clientLead, nominees];
}

/// Nominees saved successfully
class NomineeRegistrationCompleted extends NomineeRegistrationState {
  final String message;

  const NomineeRegistrationCompleted({
    required this.message,
  });

  @override
  List<Object?> get props => [message];
}

/// Error occurred
class NomineeRegistrationError extends NomineeRegistrationState {
  final String message;

  const NomineeRegistrationError({
    required this.message,
  });

  @override
  List<Object?> get props => [message];
}