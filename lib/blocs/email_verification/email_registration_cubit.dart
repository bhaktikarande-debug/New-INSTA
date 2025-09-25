// lib/blocs/email_verification/email_registration_cubit.dart - FIXED WITH CORRECT SERVICE

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/validation_result.dart';
import '../../services/enhanced_supabase_service.dart'; // FIXED: Use correct service
import '../../services/email_validation_service.dart';
import 'email_registration_state.dart';

/// Email Registration Cubit - Manages email registration workflow with stage tracking
class EmailRegistrationCubit extends Cubit<EmailRegistrationState> {
  final String mobileNumber;
  final RelationshipType relationshipType;
  final ClientLead clientLead;
  final EnhancedSupabaseService _supabaseService =
      EnhancedSupabaseService(); // FIXED: Use correct service
  final EmailValidationService _emailValidationService =
      EmailValidationService();

  EmailRegistrationCubit({
    required this.mobileNumber,
    required this.relationshipType,
    required this.clientLead,
  }) : super(EmailRegistrationLoading());

  /// Load existing emails for this mobile number
  Future<void> loadExistingEmails() async {
    try {
      print(
          '📧 EmailRegistrationCubit: Loading existing emails for mobile: $mobileNumber');
      emit(EmailRegistrationLoading());

      final existingEmails =
          await _supabaseService.getEmailsForMobile(mobileNumber);
      print(
          '📧 EmailRegistrationCubit: Found ${existingEmails.length} existing emails');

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

      print('✅ EmailRegistrationCubit: Email options loaded successfully');
    } catch (e) {
      print('❌ EmailRegistrationCubit: Failed to load emails: ${e.toString()}');
      emit(EmailRegistrationError(
          message: 'Failed to load email options: ${e.toString()}'));
    }
  }

  /// Validate email in real-time
  void validateEmailRealTime(String email) {
    print('🔍 EmailRegistrationCubit: Validating email: $email');
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      final validation = _emailValidationService.validateEmail(email);
      print(
          '📧 EmailRegistrationCubit: Email validation result: ${validation.isValid}');

      emit(currentState.copyWith(
        validationResult: validation,
        selectedEmail: null,
        canContinue: validation.isValid,
      ));
    }
  }

  /// Select an existing email
  void selectExistingEmail(String email) {
    print('📧 EmailRegistrationCubit: Selecting existing email: $email');
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      emit(currentState.copyWith(
        selectedEmail: email,
        validationResult: ValidationResult.success(),
        canContinue: true,
      ));
      print('✅ EmailRegistrationCubit: Existing email selected');
    }
  }

  /// Clear validation
  void clearValidation() {
    print('🔄 EmailRegistrationCubit: Clearing validation');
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
      print('📧 EmailRegistrationCubit: Processing new email: $email');
      print('📧 EmailRegistrationCubit: Lead ID: ${clientLead.id}');

      emit(currentState.copyWith(isProcessing: true));

      // Validate email
      final validation = _emailValidationService.validateEmail(email);
      if (!validation.isValid) {
        print('❌ EmailRegistrationCubit: Email validation failed');
        emit(currentState.copyWith(
          isProcessing: false,
          validationResult: validation,
        ));
        return;
      }

      print(
          '✅ EmailRegistrationCubit: Email validation passed, updating lead...');

      // Update lead with email and set email registered timestamp
      final updatedLead = await _supabaseService.updateLeadWithEmail(
        clientLead.id,
        email.toLowerCase().trim(),
      );

      print('✅ EmailRegistrationCubit: Lead updated with email successfully');

      emit(EmailRegistrationSuccess(
        message: 'Email registered successfully!',
        email: email.toLowerCase().trim(),
        clientLead: updatedLead,
      ));
    } catch (e) {
      print(
          '❌ EmailRegistrationCubit: Failed to register new email: ${e.toString()}');
      emit(EmailRegistrationError(
          message: 'Failed to register email: ${e.toString()}'));
    }
  }

  /// Proceed with existing email - UPDATED WITH STAGE TRACKING
  Future<void> proceedWithExistingEmail(String email) async {
    final currentState = state;
    if (currentState is! EmailRegistrationLoaded) return;

    try {
      print('📧 EmailRegistrationCubit: Processing existing email: $email');
      print('📧 EmailRegistrationCubit: Lead ID: ${clientLead.id}');

      emit(currentState.copyWith(isProcessing: true));

      // Update lead with existing email and set email registered timestamp
      final updatedLead = await _supabaseService.updateLeadWithEmail(
        clientLead.id,
        email.toLowerCase().trim(),
      );

      print(
          '✅ EmailRegistrationCubit: Lead updated with existing email successfully');

      emit(EmailRegistrationSuccess(
        message: 'Email registered successfully!',
        email: email.toLowerCase().trim(),
        clientLead: updatedLead,
      ));
    } catch (e) {
      print(
          '❌ EmailRegistrationCubit: Failed to register existing email: ${e.toString()}');
      emit(EmailRegistrationError(
          message: 'Failed to register email: ${e.toString()}'));
    }
  }

  /// Reset to initial state
  void resetToInitial() {
    print('🔄 EmailRegistrationCubit: Resetting to initial state');
    loadExistingEmails();
  }
}
