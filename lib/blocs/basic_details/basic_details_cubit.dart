// lib/blocs/basic_details/basic_details_cubit.dart - SIMPLE WORKING VERSION

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../services/supabase_service.dart';
import 'basic_details_state.dart';

/// Basic Details Cubit - Simple Working Version
class BasicDetailsCubit extends Cubit<BasicDetailsState> {
  final SupabaseService _supabaseService = SupabaseService();

  BasicDetailsCubit() : super(BasicDetailsInitial());

  /// Initialize basic details form with client data
  Future<void> initialize({
    required String mobileNumber,
    required RelationshipType relationshipType,
    required String email,
    required String panNumber,
    required String fullName,
    required ClientLead clientLead,
  }) async {
    try {
      emit(BasicDetailsLoading());

      // Extract name parts from KARZA full name
      final nameParts = _extractNameParts(fullName);

      // Mock gender extraction from KARZA
      final gender = _extractGenderFromKarza(fullName);

      emit(BasicDetailsReady(
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
        email: email,
        panNumber: panNumber,
        fullName: fullName,
        clientLead: clientLead,
        // Pre-populated from KARZA (non-editable)
        firstName: nameParts['firstName']!,
        middleName: nameParts['middleName'],
        lastName: nameParts['lastName']!,
        gender: gender,
        // Default values
        politicalExposed: false, // Default to No
        isFormValid: false,
      ));
    } catch (e) {
      emit(BasicDetailsError(
          'Failed to initialize basic details: ${e.toString()}'));
    }
  }

  /// Extract name parts from full name
  Map<String, String?> _extractNameParts(String fullName) {
    final parts = fullName.trim().split(' ');

    if (parts.length == 1) {
      return {
        'firstName': parts[0],
        'middleName': null,
        'lastName': parts[0],
      };
    } else if (parts.length == 2) {
      return {
        'firstName': parts[0],
        'middleName': null,
        'lastName': parts[1],
      };
    } else {
      return {
        'firstName': parts[0],
        'middleName': parts.sublist(1, parts.length - 1).join(' '),
        'lastName': parts.last,
      };
    }
  }

  /// Extract gender from KARZA data (mock implementation)
  Gender _extractGenderFromKarza(String fullName) {
    final name = fullName.toLowerCase();

    if (name.contains('kumari') ||
        name.contains('devi') ||
        name.contains('rani') ||
        name.endsWith('a') && name.length > 3) {
      return Gender.female;
    }

    return Gender.male;
  }

  /// Update mother name
  void updateMotherName(String motherName) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      String? error;
      if (motherName.trim().isEmpty) {
        error = 'Mother name is required';
      } else if (!RegExp(r'^[a-zA-Z\s\.]+$').hasMatch(motherName.trim())) {
        error = 'Please enter only letters';
      }

      emit(currentState.copyWith(
        motherName: motherName.trim(),
        motherNameError: error,
      ));
    }
  }

  /// Update marital status
  void updateMaritalStatus(MaritalStatus maritalStatus) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      emit(currentState.copyWith(
        maritalStatus: maritalStatus,
        maritalStatusError: null,
      ));
    }
  }

  /// Update Aadhaar last 4 digits - ULTRA SIMPLE
  void updateAadhaarLast4(String aadhaarLast4) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      // ULTRA SIMPLE: Only show error if less than 4 digits AND user finished typing
      String? error;
      if (aadhaarLast4.length == 4) {
        // Exactly 4 digits: NO ERROR
        error = null;
      } else if (aadhaarLast4.isEmpty) {
        // Empty: Show error
        error = 'Aadhaar last 4 digits are required';
      } else {
        // 1-3 digits: No error yet (let user finish typing)
        error = null;
      }

      emit(currentState.copyWith(
        aadhaarLast4: aadhaarLast4,
        aadhaarLast4Error: error,
      ));
    }
  }

  /// Update political exposed status
  void updatePoliticalExposed(bool politicalExposed) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      emit(currentState.copyWith(
        politicalExposed: politicalExposed,
      ));
    }
  }

  /// Update trading experience
  void updateTradingExperience(TradingExperience tradingExperience) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      emit(currentState.copyWith(
        tradingExperience: tradingExperience,
        tradingExperienceError: null,
      ));
    }
  }

  /// Update annual income
  void updateAnnualIncome(AnnualIncome annualIncome) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      emit(currentState.copyWith(
        annualIncome: annualIncome,
        annualIncomeError: null,
      ));
    }
  }

  /// Update source of income
  void updateSourceOfIncome(SourceOfIncome sourceOfIncome) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      emit(currentState.copyWith(
        sourceOfIncome: sourceOfIncome,
        sourceOfIncomeError: null,
      ));
    }
  }

  /// Update education
  void updateEducation(Education education) {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      emit(currentState.copyWith(
        education: education,
        educationError: null,
      ));
    }
  }

  /// Submit basic details form
  Future<void> submitBasicDetails() async {
    final currentState = state;
    if (currentState is! BasicDetailsReady) return;

    try {
      emit(currentState.copyWith(isSubmitting: true));

      final updatedLead =
          await _supabaseService.updateClientLeadWithBasicDetails(
        currentState.clientLead.id,
        firstName: currentState.firstName,
        middleName: currentState.middleName,
        lastName: currentState.lastName,
        gender: currentState.gender!,
        motherName: currentState.motherName!,
        maritalStatus: currentState.maritalStatus!,
        aadhaarLast4: currentState.aadhaarLast4!,
        politicalExposed: currentState.politicalExposed,
        tradingExperience: currentState.tradingExperience!,
        annualIncome: currentState.annualIncome!,
        sourceOfIncome: currentState.sourceOfIncome!,
        education: currentState.education!,
      );

      emit(BasicDetailsSuccess(
        updatedLead: updatedLead,
        message: 'Basic details saved successfully! Proceeding to nomination.',
      ));
    } catch (e) {
      emit(BasicDetailsError('Failed to save basic details: ${e.toString()}'));
    }
  }

  /// Reset form validation errors
  void resetValidationErrors() {
    final currentState = state;
    if (currentState is BasicDetailsReady) {
      emit(currentState.copyWith(
        motherNameError: null,
        maritalStatusError: null,
        aadhaarLast4Error: null,
        tradingExperienceError: null,
        annualIncomeError: null,
        sourceOfIncomeError: null,
        educationError: null,
        submitError: null,
      ));
    }
  }
}
