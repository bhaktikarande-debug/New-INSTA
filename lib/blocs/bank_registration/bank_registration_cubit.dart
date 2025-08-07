// lib/blocs/bank_registration/bank_registration_cubit.dart - FIXED SAVE FUNCTIONALITY

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/bank_details_model.dart';
import '../../services/bank_validation_service.dart';
import '../../services/supabase_service.dart';
import 'bank_registration_state.dart';

/// Bank Registration Cubit
class BankRegistrationCubit extends Cubit<BankRegistrationState> {
  final BankValidationService _bankValidationService;
  final SupabaseService _supabaseService;

  BankRegistrationCubit({
    BankValidationService? bankValidationService,
    SupabaseService? supabaseService,
  })  : _bankValidationService =
            bankValidationService ?? BankValidationService(),
        _supabaseService = supabaseService ?? SupabaseService(),
        super(BankRegistrationInitial());

  /// Initialize bank registration with lead data
  void initialize({
    required String mobileNumber,
    required RelationshipType relationshipType,
    required String email,
    required String panNumber,
    required String fullName,
    required ClientLead clientLead,
  }) {
    emit(BankRegistrationReady(
      mobileNumber: mobileNumber,
      relationshipType: relationshipType,
      email: email,
      panNumber: panNumber,
      fullName: fullName,
      clientLead: clientLead,
    ));
  }

  /// Validate account number
  void validateAccountNumber(String accountNumber) {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;

    // Clear previous error
    emit(currentState.clearAccountNumberError());

    // Validate account number format
    final validation =
        _bankValidationService.validateAccountNumber(accountNumber);

    if (validation.isValid) {
      emit(currentState.copyWith(
        isAccountNumberValid: true,
        accountNumberError: null,
        validatedAccountNumber: accountNumber,
        canSubmit: _canSubmit(currentState.copyWith(
          isAccountNumberValid: true,
          accountNumberError: null,
          validatedAccountNumber: accountNumber,
        )),
      ));
    } else {
      emit(currentState.copyWith(
        isAccountNumberValid: false,
        accountNumberError: validation.errorMessage,
        validatedAccountNumber: null,
        canSubmit: false,
      ));
    }
  }

  /// Validate and lookup IFSC code
  void validateIfscCode(String ifscCode) async {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;

    // Clear previous error and show loading
    emit(currentState.copyWith(
      isIfscLoading: true,
      ifscError: null,
      ifscDetails: null,
    ));

    try {
      // Validate IFSC format first
      final formatValidation =
          _bankValidationService.validateIfscCode(ifscCode);

      if (!formatValidation.isValid) {
        emit(currentState.copyWith(
          isIfscLoading: false,
          isIfscValid: false,
          ifscError: formatValidation.errorMessage,
          validatedIfscCode: null,
          canSubmit: false,
        ));
        return;
      }

      // Lookup IFSC details
      final ifscDetails = await _bankValidationService.getIfscDetails(ifscCode);

      if (ifscDetails.isValid) {
        emit(currentState.copyWith(
          isIfscLoading: false,
          isIfscValid: true,
          ifscError: null,
          ifscDetails: ifscDetails,
          validatedIfscCode: ifscCode,
          canSubmit: _canSubmit(currentState.copyWith(
            isIfscValid: true,
            ifscError: null,
            ifscDetails: ifscDetails,
            validatedIfscCode: ifscCode,
          )),
        ));
      } else {
        emit(currentState.copyWith(
          isIfscLoading: false,
          isIfscValid: false,
          ifscError: 'Invalid IFSC code. Please check and try again.',
          ifscDetails: ifscDetails,
          validatedIfscCode: null,
          canSubmit: false,
        ));
      }
    } catch (e) {
      emit(currentState.copyWith(
        isIfscLoading: false,
        isIfscValid: false,
        ifscError: 'Failed to validate IFSC code. Please try again.',
        validatedIfscCode: null,
        canSubmit: false,
      ));
    }
  }

  /// Perform penny drop validation
  void performPennyDrop(String accountNumber, String ifscCode) async {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;
    final attemptNumber = currentState.pennyDropAttempts + 1;

    // Show penny drop in progress
    emit(BankRegistrationPennyDropInProgress(
      accountNumber: accountNumber,
      ifscCode: ifscCode,
      attemptNumber: attemptNumber,
    ));

    try {
      // Add a delay to simulate network call
      await Future.delayed(const Duration(seconds: 2));

      // Perform penny drop
      final result = await _bankValidationService.performPennyDrop(
        accountNumber: accountNumber,
        ifscCode: ifscCode,
        attemptNumber: attemptNumber,
      );

      if (result.isSuccess) {
        // Penny drop successful
        final bankDetails = BankDetails(
          accountNumber: accountNumber,
          ifscCode: ifscCode,
          bankName: currentState.ifscDetails?.bankName,
          branchName: currentState.ifscDetails?.branchName,
          settlementFrequency: currentState.selectedSettlementFrequency,
          pennyDropStatus: PennyDropStatus.success,
          pennyDropAttempts: attemptNumber,
          pennyDropMessage: result.message,
        );

        emit(BankRegistrationPennyDropSuccess(
          message: 'Account verification successful, ₹1 credited.',
          bankDetails: bankDetails,
        ));

        // Return to ready state with updated status
        emit(currentState.copyWith(
          bankDetails: bankDetails,
          pennyDropStatus: PennyDropStatus.success,
          pennyDropAttempts: attemptNumber,
          pennyDropMessage: result.message,
          isPennyDropInProgress: false,
          canSubmit: _canSubmit(currentState.copyWith(
            pennyDropStatus: PennyDropStatus.success,
          )),
        ));
      } else {
        // Penny drop failed
        final canRetry = attemptNumber < 3;
        final status = canRetry
            ? PennyDropStatus.failed
            : PennyDropStatus.maxAttemptsReached;

        emit(BankRegistrationPennyDropFailed(
          message: result.message ?? 'Penny drop verification failed',
          attemptNumber: attemptNumber,
          canRetry: canRetry,
        ));

        // Return to ready state with failed status and preserved data
        emit(currentState.copyWith(
          pennyDropStatus: status,
          pennyDropAttempts: attemptNumber,
          pennyDropMessage: result.message,
          isPennyDropInProgress: false,
          validatedAccountNumber: accountNumber,
          validatedIfscCode: ifscCode,
          canSubmit: _canSubmit(currentState.copyWith(
            pennyDropStatus: status,
          )),
        ));
      }
    } catch (e) {
      final canRetry = attemptNumber < 3;
      final status = canRetry
          ? PennyDropStatus.failed
          : PennyDropStatus.maxAttemptsReached;

      emit(BankRegistrationPennyDropFailed(
        message: 'Network error during penny drop verification',
        attemptNumber: attemptNumber,
        canRetry: canRetry,
      ));

      // Return to ready state with error and preserved data
      emit(currentState.copyWith(
        pennyDropStatus: status,
        pennyDropAttempts: attemptNumber,
        pennyDropMessage: 'Network error during penny drop verification',
        isPennyDropInProgress: false,
        validatedAccountNumber: accountNumber,
        validatedIfscCode: ifscCode,
        canSubmit: false,
      ));
    }
  }

  /// Retry penny drop with proper data retrieval
  void retryPennyDrop() {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;

    // Check if we have validated account number and IFSC code
    if (currentState.canRetryPennyDrop &&
        currentState.validatedAccountNumber != null &&
        currentState.validatedIfscCode != null) {
      performPennyDrop(
        currentState.validatedAccountNumber!,
        currentState.validatedIfscCode!,
      );
    } else {
      emit(BankRegistrationError(
        message: 'Unable to retry. Please re-enter account details.',
      ));
    }
  }

  /// Update settlement frequency
  void updateSettlementFrequency(SettlementFrequency frequency) {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;

    emit(currentState.copyWith(
      selectedSettlementFrequency: frequency,
      canSubmit: _canSubmit(currentState.copyWith(
        selectedSettlementFrequency: frequency,
      )),
    ));
  }

  /// Submit bank registration - FIXED VERSION
  void submitBankRegistration() async {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;

    if (!currentState.isFormReady) {
      emit(BankRegistrationError(
        message:
            'Please complete all required fields and penny drop verification',
      ));
      return;
    }

    emit(currentState.copyWith(isSubmitting: true));

    try {
      // Create bank registration data for database update
      final now = DateTime.now();
      final bankUpdateData = {
        'lead_status': LeadStatus.bankRegistered.name,
        'bank_account_number': currentState.validatedAccountNumber!,
        'ifsc_code': currentState.validatedIfscCode!,
        'bank_name': currentState.ifscDetails!.bankName,
        'settlement_frequency':
            currentState.selectedSettlementFrequency?.name ??
                SettlementFrequency.quarterly.name,
        'penny_drop_status':
            currentState.pennyDropStatus?.name ?? PennyDropStatus.success.name,
        'penny_drop_attempts': currentState.pennyDropAttempts,
        'bank_registered_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      // Print debug info to help troubleshoot
      print('Bank Registration Debug Info:');
      print('Lead ID: ${currentState.clientLead.id}');
      print('Update data: $bankUpdateData');

      // Update the client lead in database
      await _supabaseService.updateClientLead(
        currentState.clientLead.id,
        bankUpdateData,
      );

      // Create final bank details object
      final bankDetails = BankDetails(
        accountNumber: currentState.validatedAccountNumber!,
        ifscCode: currentState.validatedIfscCode!,
        bankName: currentState.ifscDetails!.bankName,
        branchName: currentState.ifscDetails!.branchName,
        settlementFrequency: currentState.selectedSettlementFrequency ??
            SettlementFrequency.quarterly,
        pennyDropStatus:
            currentState.pennyDropStatus ?? PennyDropStatus.success,
        pennyDropAttempts: currentState.pennyDropAttempts,
        pennyDropMessage: currentState.pennyDropMessage,
      );

      // Create the updated lead object using copyWithStageUpdate
      final updatedLead = currentState.clientLead.copyWithStageUpdate(
        newStatus: LeadStatus.bankRegistered,
        bankAccountNumber: currentState.validatedAccountNumber!,
        ifscCode: currentState.validatedIfscCode!,
        bankName: currentState.ifscDetails!.bankName,
        settlementFrequency: currentState.selectedSettlementFrequency ??
            SettlementFrequency.quarterly,
        pennyDropStatus:
            currentState.pennyDropStatus ?? PennyDropStatus.success,
        pennyDropAttempts: currentState.pennyDropAttempts,
      );

      print('Bank registration successful for lead: ${updatedLead.id}');

      emit(BankRegistrationSuccess(
        message: 'Bank registration completed successfully!',
        bankDetails: bankDetails,
        updatedLead: updatedLead,
      ));
    } catch (e, stackTrace) {
      // Enhanced error logging
      print('Bank registration error: $e');
      print('Stack trace: $stackTrace');

      // Provide more specific error message based on the error type
      String errorMessage =
          'Failed to save bank registration. Please try again.';

      if (e.toString().contains('network') ||
          e.toString().contains('connection')) {
        errorMessage =
            'Network error. Please check your connection and try again.';
      } else if (e.toString().contains('validation') ||
          e.toString().contains('constraint')) {
        errorMessage =
            'Data validation error. Please check your inputs and try again.';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'Request timeout. Please try again.';
      }

      emit(BankRegistrationError(
        message: errorMessage,
      ));

      // Return to ready state with error cleared
      emit(currentState.copyWith(
        isSubmitting: false,
      ));
    }
  }

  /// Helper method to determine if form can be submitted
  bool _canSubmit(BankRegistrationReady state) {
    return state.isAccountNumberValid &&
        state.isIfscValid &&
        state.ifscDetails != null &&
        state.ifscDetails!.isValid &&
        state.validatedAccountNumber != null &&
        state.validatedIfscCode != null &&
        (state.isPennyDropSuccessful || state.isPennyDropFailed) &&
        !state.isSubmitting;
  }

  /// Clear error messages
  void clearErrors() {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;

    emit(currentState.copyWith(
      accountNumberError: null,
      ifscError: null,
      pennyDropMessage: null,
    ));
  }

  /// Reset form
  void resetForm() {
    if (state is! BankRegistrationReady) return;

    final currentState = state as BankRegistrationReady;

    emit(BankRegistrationReady(
      mobileNumber: currentState.mobileNumber,
      relationshipType: currentState.relationshipType,
      email: currentState.email,
      panNumber: currentState.panNumber,
      fullName: currentState.fullName,
      clientLead: currentState.clientLead,
    ));
  }
}
