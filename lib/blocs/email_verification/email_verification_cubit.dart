// lib/blocs/email_verification/email_registration_cubit.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'email_registration_state.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/validation_result.dart';
import '../../services/email_validation_service.dart';
import '../../services/supabase_service.dart';

/// Email Registration Cubit - Handles email selection and validation
class EmailRegistrationCubit extends Cubit<EmailRegistrationState> {
  final String mobileNumber;
  final RelationshipType relationshipType;
  final ClientLead clientLead;
  final EmailValidationService _emailValidationService;
  final SupabaseService _supabaseService;
  final SupabaseClient _supabase = Supabase.instance.client;

  // Debounce timer for real-time validation
  Timer? _debounceTimer;
  static const Duration _debounceDuration = Duration(milliseconds: 500);

  EmailRegistrationCubit({
    required this.mobileNumber,
    required this.relationshipType,
    required this.clientLead,
    EmailValidationService? emailValidationService,
    SupabaseService? supabaseService,
  })  : _emailValidationService =
            emailValidationService ?? EmailValidationService(),
        _supabaseService = supabaseService ?? SupabaseService(),
        super(const EmailRegistrationLoading());

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }

  /// Initialize email registration - load existing emails
  Future<void> loadExistingEmails() async {
    try {
      emit(const EmailRegistrationLoading());

      // Get existing emails for this mobile number
      final existingEmails =
          await _supabaseService.getEmailsForMobile(mobileNumber);

      emit(EmailRegistrationLoaded(
        clientLead: clientLead,
        formattedMobileNumber: _formatMobileNumber(mobileNumber),
        relationshipType: relationshipType,
        existingEmails: existingEmails,
        validationResult: null,
        selectedEmail: null,
        isProcessing: false,
      ));
    } catch (e) {
      emit(EmailRegistrationError(
        message: 'Failed to load existing emails: ${e.toString()}',
      ));
    }
  }

  /// Real-time email validation with debounce
  void validateEmailRealTime(String email) {
    _debounceTimer?.cancel();

    if (email.isEmpty) {
      _clearValidation();
      return;
    }

    // Show validating state immediately for better UX
    _updateValidationResult(const ValidationResult.valid('Validating...'));

    // Debounce the validation
    _debounceTimer = Timer(_debounceDuration, () {
      _performEmailValidation(email);
    });
  }

  /// Clear validation result
  void clearValidation() {
    _clearValidation();
  }

  void _clearValidation() {
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      emit(currentState.copyWith(
        validationResult: null,
        selectedEmail: null,
      ));
    }
  }

  /// Update validation result in current state
  void _updateValidationResult(ValidationResult result) {
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      emit(currentState.copyWith(
        validationResult: result,
      ));
    }
  }

  /// Perform email validation
  Future<void> _performEmailValidation(String email) async {
    try {
      // Step 1: Format validation using the existing service
      final formatResult = _emailValidationService.validateEmailFormat(email);

      if (!formatResult.isValid) {
        _updateValidationResult(formatResult);
        return;
      }

      // Step 2: Domain verification (mock for now)
      final domain = email.split('@')[1];
      final isDomainValid = await _emailValidationService.verifyDomain(domain);

      if (!isDomainValid) {
        _updateValidationResult(
          const ValidationResult.invalid('Domain verification failed'),
        );
        return;
      }

      // Step 3: Check if email already exists for this mobile
      final emailExists =
          await _supabaseService.emailExistsForMobile(email, mobileNumber);

      if (emailExists) {
        _updateValidationResult(
          const ValidationResult.invalid(
              'Email already registered for this mobile number'),
        );
        return;
      }

      // All checks passed
      _updateValidationResult(
        const ValidationResult.valid('Email validation successful'),
      );
    } catch (e) {
      _updateValidationResult(
        ValidationResult.invalid('Validation error: ${e.toString()}'),
      );
    }
  }

  /// Select existing email
  void selectExistingEmail(String email) {
    final currentState = state;
    if (currentState is EmailRegistrationLoaded) {
      emit(currentState.copyWith(
        selectedEmail: email,
        validationResult: const ValidationResult.valid('Email selected'),
      ));
    }
  }

  /// Proceed with new email
  Future<void> proceedWithNewEmail(String email) async {
    final currentState = state;
    if (currentState is! EmailRegistrationLoaded) return;

    try {
      emit(currentState.copyWith(isProcessing: true));

      // Update client lead with email directly in database
      await _supabase.from('client_leads').update({
        'email_address': email.toLowerCase(),
        'email_verified_at': DateTime.now().toIso8601String(),
        'current_stage': 'EMAIL_VERIFIED',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', clientLead.id);

      emit(EmailRegistrationSuccess(
        email: email,
        isNewEmail: true,
        clientLead: clientLead,
        message: 'Email registered successfully',
      ));
    } catch (e) {
      emit(EmailRegistrationError(
        message: 'Failed to register email: ${e.toString()}',
      ));
    }
  }

  /// Proceed with existing email
  Future<void> proceedWithExistingEmail(String email) async {
    final currentState = state;
    if (currentState is! EmailRegistrationLoaded) return;

    try {
      emit(currentState.copyWith(isProcessing: true));

      // Update client lead with selected email
      await _supabase.from('client_leads').update({
        'email_address': email.toLowerCase(),
        'email_verified_at': DateTime.now().toIso8601String(),
        'current_stage': 'EMAIL_VERIFIED',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', clientLead.id);

      emit(EmailRegistrationSuccess(
        email: email,
        isNewEmail: false,
        clientLead: clientLead,
        message: 'Email selected successfully',
      ));
    } catch (e) {
      emit(EmailRegistrationError(
        message: 'Failed to update email: ${e.toString()}',
      ));
    }
  }

  /// Format mobile number for display
  String _formatMobileNumber(String mobile) {
    if (mobile.length == 10) {
      return '+91 ${mobile.substring(0, 5)} ${mobile.substring(5)}';
    }
    return mobile;
  }
}
