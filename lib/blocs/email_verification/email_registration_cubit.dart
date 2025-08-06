// lib/blocs/email_verification/email_registration_cubit.dart - UPDATED WITH STAGE TRACKING

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/validation_result.dart';
import '../../services/supabase_service.dart';
import '../../services/email_validation_service.dart';
import 'email_registration_state.dart';

/// Email Registration Cubit - Manages email registration workflow with stage tracking
class EmailRegistrationCubit extends Cubit<EmailRegistrationState> {
  final String mobileNumber;
  final RelationshipType relationshipType;
  final ClientLead clientLead;
  final SupabaseService _supabaseService = SupabaseService();
  final EmailValidationService _emailValidationService = EmailValidationService();

  EmailRegistrationCubit({
    required this.mobileNumber,
    required this.relationshipType,
    required this.clientLead,
  }) : super(EmailRegistrationLoading());

  /// Load existing emails for this mobile number
  Future<void> loadExistingEmails() async {
    try {
      emit(EmailRegistrationLoading());

      final existingEmails = await _supabaseService.getEmailsForMobile(mobileNumber);

      emit(EmailRegistrationLoaded(
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
        existingEmails: existingEmails,
        validationResult: null,
        selectedEmail: null,
        canContinue: false,
        isProcessing: false,
        clientLead: clientLead,
      ));
    } catch (e) {
      emit(EmailRegistrationError(message: 'Failed to load email options: ${e.toString()}'));
    }
  }

  /// Validate email in real-time
  void validateEmailRealTime(String email) {
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      final validation = _emailValidationService.validateEmail(email);

      emit(currentState.copyWith(
        validationResult: validation,
        selectedEmail: null,
        canContinue: validation.isValid,
      ));
    }
  }

  /// Select an existing email
  void selectExistingEmail(String email) {
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      emit(currentState.copyWith(
        selectedEmail: email,
        validationResult: ValidationResult.success(),
        canContinue: true,
      ));
    }
  }

  /// Clear validation
  void clearValidation() {
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      emit(currentState.copyWith(
        validationResult: null,
        selectedEmail: null,
        canContinue: currentState.selectedEmail != null,
      ));
    }
  }

  /// Proceed with new email - UPDATED WITH STAGE TRACKING
  Future<void> proceedWithNewEmail(String email) async {
    final currentState = state;
    if (currentState is! EmailRegistrationLoaded) return;

    try {
      emit(currentState.copyWith(isProcessing: true));

      // Validate email
      final validation = _emailValidationService.validateEmail(email);
      if (!validation.isValid) {
        emit(currentState.copyWith(
          isProcessing: false,
          validationResult: validation,
        ));
        return;
      }

      // Update lead with email and set email registered timestamp
      final updatedLead = await _supabaseService.updateLeadWithEmail(
        clientLead.id,
        email.toLowerCase().trim(),
      );

      emit(EmailRegistrationSuccess(
        message: 'Email registered successfully!',
        email: email.toLowerCase().trim(),
        clientLead: updatedLead,
      ));
    } catch (e) {
      emit(EmailRegistrationError(message: 'Failed to register email: ${e.toString()}'));
    }
  }

  /// Proceed with existing email - UPDATED WITH STAGE TRACKING
  Future<void> proceedWithExistingEmail(String email) async {
    final currentState = state;
    if (currentState is! EmailRegistrationLoaded) return;

    try {
      emit(currentState.copyWith(isProcessing: true));

      // Update lead with existing email and set email registered timestamp
      final updatedLead = await _supabaseService.updateLeadWithEmail(
        clientLead.id,
        email.toLowerCase().trim(),
      );

      emit(EmailRegistrationSuccess(
        message: 'Email registered successfully!',
        email: email.toLowerCase().trim(),
        clientLead: updatedLead,
      ));
    } catch (e) {
      emit(EmailRegistrationError(message: 'Failed to register email: ${e.toString()}'));
    }
  }

  /// Reset to initial state
  void resetToInitial() {
    loadExistingEmails();
  }
}