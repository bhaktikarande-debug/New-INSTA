// lib/blocs/nominee_registration/nominee_registration_cubit.dart - FIXED: Mandatory empowered nominee logic

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/client_lead_model.dart';
import '../../models/nominee_model.dart';
import '../../services/supabase_service.dart';
import '../../services/pan_validation_service.dart';
import 'nominee_registration_state.dart';

/// Nominee Registration Cubit
class NomineeRegistrationCubit extends Cubit<NomineeRegistrationState> {
  final SupabaseService _supabaseService;
  final PanValidationService _panValidationService;
  final ClientLead _clientLead;

  NomineeRegistrationCubit({
    required SupabaseService supabaseService,
    required PanValidationService panValidationService,
    required ClientLead clientLead,
  })  : _supabaseService = supabaseService,
        _panValidationService = panValidationService,
        _clientLead = clientLead,
        super(NomineeRegistrationInitial());

  /// Start editing with initial nominee
  void startEditing() {
    final initialNominee = Nominee.createNew(
      clientLeadId: _clientLead.id,
      nomineeOrder: 1,
    );

    emit(NomineeRegistrationEditing(
      clientLead: _clientLead,
      nominees: [initialNominee],
      currentNomineeIndex: 0,
      validationErrors: {},
      totalSharePercentage: 0.0,
      isFormValid: false,
    ));
  }

  /// Get current client lead
  ClientLead getCurrentClientLead() {
    return _clientLead;
  }

  /// Add new nominee
  void addNominee() {
    final currentState = state;
    if (currentState is! NomineeRegistrationEditing) return;

    if (currentState.nominees.length >= 3) return; // Max 3 nominees

    final newNominee = Nominee.createNew(
      clientLeadId: _clientLead.id,
      nomineeOrder: currentState.nominees.length + 1,
    );

    final updatedNominees = [...currentState.nominees, newNominee];

    emit(NomineeRegistrationEditing(
      clientLead: _clientLead,
      nominees: updatedNominees,
      currentNomineeIndex: updatedNominees.length - 1,
      validationErrors: currentState.validationErrors,
      totalSharePercentage: _calculateTotalShare(updatedNominees),
      isFormValid: _validateAllNominees(updatedNominees),
    ));
  }

  /// Remove nominee
  void removeNominee(int index) {
    final currentState = state;
    if (currentState is! NomineeRegistrationEditing) return;

    if (currentState.nominees.length <= 1) return; // Must have at least 1

    final updatedNominees = [...currentState.nominees];
    updatedNominees.removeAt(index);

    // Update nominee orders
    for (int i = 0; i < updatedNominees.length; i++) {
      updatedNominees[i] = updatedNominees[i].copyWith(nomineeOrder: i + 1);
    }

    final newCurrentIndex =
        index >= updatedNominees.length ? updatedNominees.length - 1 : index;

    emit(NomineeRegistrationEditing(
      clientLead: _clientLead,
      nominees: updatedNominees,
      currentNomineeIndex: newCurrentIndex,
      validationErrors: currentState.validationErrors,
      totalSharePercentage: _calculateTotalShare(updatedNominees),
      isFormValid: _validateAllNominees(updatedNominees),
    ));
  }

  /// Switch to different nominee
  void switchToNominee(int index) {
    final currentState = state;
    if (currentState is! NomineeRegistrationEditing) return;

    emit(NomineeRegistrationEditing(
      clientLead: _clientLead,
      nominees: currentState.nominees,
      currentNomineeIndex: index,
      validationErrors: currentState.validationErrors,
      totalSharePercentage: currentState.totalSharePercentage,
      isFormValid: currentState.isFormValid,
    ));
  }

  /// Update nominee field
  void updateNomineeField(int nomineeIndex, String field, dynamic value) {
    final currentState = state;
    if (currentState is! NomineeRegistrationEditing) return;

    final updatedNominees = [...currentState.nominees];
    final nominee = updatedNominees[nomineeIndex];

    Nominee updatedNominee;
    switch (field) {
      case 'mobileNumber':
        updatedNominee = nominee.copyWith(mobileNumber: value as String);
        break;
      case 'emailAddress':
        updatedNominee = nominee.copyWith(emailAddress: value as String);
        break;
      case 'address':
        updatedNominee = nominee.copyWith(address: value as NomineeAddress);
        break;
      case 'isSameAddressAsApplicant':
        updatedNominee =
            nominee.copyWith(isSameAddressAsApplicant: value as bool);
        break;
      case 'relationshipWithApplicant':
        updatedNominee = nominee.copyWith(
            relationshipWithApplicant: value as NomineeRelationship);
        break;
      case 'sharePercentage':
        updatedNominee = nominee.copyWith(sharePercentage: value as double);
        break;
      case 'isEmpoweredNominee':
        updatedNominee = nominee.copyWith(isEmpoweredNominee: value as bool);
        break;
      case 'guardianDetails':
        updatedNominee =
            nominee.copyWith(guardianDetails: value as GuardianDetails);
        break;
      default:
        return;
    }

    updatedNominees[nomineeIndex] = updatedNominee;

    final validationErrors = _validateNominees(updatedNominees);
    final totalShare = _calculateTotalShare(updatedNominees);
    final isFormValid = _validateAllNominees(updatedNominees);

    emit(NomineeRegistrationEditing(
      clientLead: _clientLead,
      nominees: updatedNominees,
      currentNomineeIndex: currentState.currentNomineeIndex,
      validationErrors: validationErrors,
      totalSharePercentage: totalShare,
      isFormValid: isFormValid,
    ));
  }

  /// Validate PAN number
  Future<void> validatePan(String panNumber, {required bool isGuardian}) async {
    final currentState = state;
    if (currentState is! NomineeRegistrationEditing) return;

    final currentNomineeIndex = currentState.currentNomineeIndex;

    emit(NomineeRegistrationPanValidating(
      clientLead: _clientLead,
      nominees: currentState.nominees,
      currentNomineeIndex: currentNomineeIndex,
      isGuardianPan: isGuardian,
    ));

    try {
      final validationResult =
          await _panValidationService.validatePan(panNumber);

      if (validationResult.isValid) {
        emit(NomineeRegistrationPanValidated(
          clientLead: _clientLead,
          nominees: currentState.nominees,
          currentNomineeIndex: currentNomineeIndex,
          panNumber: panNumber,
          fullName: validationResult.extractedFullName ?? '',
          dateOfBirth: validationResult.extractedDateOfBirth ?? '',
          isMinor: validationResult.extractedIsMinor ?? false,
          isGuardianPan: isGuardian,
        ));
      } else {
        emit(NomineeRegistrationPanValidationError(
          clientLead: _clientLead,
          nominees: currentState.nominees,
          currentNomineeIndex: currentNomineeIndex,
          errorMessage:
              validationResult.errorMessage ?? 'PAN validation failed',
          isGuardianPan: isGuardian,
        ));
      }
    } catch (e) {
      emit(NomineeRegistrationPanValidationError(
        clientLead: _clientLead,
        nominees: currentState.nominees,
        currentNomineeIndex: currentNomineeIndex,
        errorMessage: 'PAN validation failed: ${e.toString()}',
        isGuardianPan: isGuardian,
      ));
    }
  }

  /// Update nominee from PAN validation
  void updateNomineeFromPanValidation({
    required String panNumber,
    required String fullName,
    required String dateOfBirth,
    required bool isMinor,
    required bool isGuardian,
  }) {
    final currentState = state;
    if (currentState is! NomineeRegistrationPanValidated) return;

    final updatedNominees = [...currentState.nominees];
    final nomineeIndex = currentState.currentNomineeIndex;
    final nominee = updatedNominees[nomineeIndex];

    if (isGuardian) {
      // Update guardian details
      final currentGuardian = nominee.guardianDetails ??
          GuardianDetails(
            guardianName: '',
            guardianPan: '',
            guardianMobile: '',
            guardianEmail: '',
            guardianAddress: const NomineeAddress(
              addressLine1: '',
              city: '',
              state: '',
              pincode: '',
            ),
            relationshipWithNominee: NomineeRelationship.father,
          );

      final updatedGuardian = GuardianDetails(
        guardianName: fullName,
        guardianPan: panNumber,
        guardianMobile: currentGuardian.guardianMobile,
        guardianEmail: currentGuardian.guardianEmail,
        guardianAddress: currentGuardian.guardianAddress,
        relationshipWithNominee: currentGuardian.relationshipWithNominee,
      );

      updatedNominees[nomineeIndex] = nominee.copyWith(
        guardianDetails: updatedGuardian,
      );
    } else {
      // Update nominee details
      final age = _calculateAge(dateOfBirth);
      updatedNominees[nomineeIndex] = nominee.copyWith(
        panNumber: panNumber,
        fullName: fullName,
        dateOfBirth: dateOfBirth,
        age: age,
        isMinor: isMinor,
      );
    }

    final validationErrors = _validateNominees(updatedNominees);
    final totalShare = _calculateTotalShare(updatedNominees);
    final isFormValid = _validateAllNominees(updatedNominees);

    emit(NomineeRegistrationEditing(
      clientLead: _clientLead,
      nominees: updatedNominees,
      currentNomineeIndex: nomineeIndex,
      validationErrors: validationErrors,
      totalSharePercentage: totalShare,
      isFormValid: isFormValid,
    ));
  }

  /// Reset to editing state
  void resetToEditing() {
    final currentState = state;
    if (currentState is NomineeRegistrationPanValidationError) {
      emit(NomineeRegistrationEditing(
        clientLead: _clientLead,
        nominees: currentState.nominees,
        currentNomineeIndex: currentState.currentNomineeIndex,
        validationErrors: {},
        totalSharePercentage: _calculateTotalShare(currentState.nominees),
        isFormValid: _validateAllNominees(currentState.nominees),
      ));
    }
  }

  /// FIXED: Proceed to empowered nominee selection with business rules
  void proceedToEmpoweredSelection() {
    final currentState = state;
    if (currentState is! NomineeRegistrationEditing) return;

    if (!currentState.isFormValid) return;

    // Get eligible nominees (major nominees only)
    final eligibleNominees = currentState.nominees
        .where((nominee) => nominee.canBeEmpowered)
        .toList();

    // CASE 1: If no major nominees (only minors), skip empowered selection and save directly
    if (eligibleNominees.isEmpty) {
      _saveNomineesWithEmpoweredData(currentState.nominees);
      return;
    }

    // CASE 2: If only one major nominee, auto-select as empowered nominee
    String? autoSelectedNomineeId;
    if (eligibleNominees.length == 1) {
      autoSelectedNomineeId = eligibleNominees.first.id;
    }

    emit(NomineeRegistrationEmpoweredSelection(
      clientLead: _clientLead,
      nominees: currentState.nominees,
      selectedEmpoweredNomineeId:
          autoSelectedNomineeId, // Auto-select if only one
      empoweredPercentage: 0.0,
      empoweredAmountRs: 0.0,
      validationErrors: {},
      isEmpoweredFormValid: false,
    ));
  }

  /// Select empowered nominee
  void selectEmpoweredNominee(String nomineeId) {
    final currentState = state;
    if (currentState is! NomineeRegistrationEmpoweredSelection) return;

    final validationErrors = _validateEmpoweredNominee(nomineeId,
        currentState.empoweredPercentage, currentState.empoweredAmountRs);
    final isFormValid = validationErrors.isEmpty &&
        (currentState.empoweredPercentage > 0 ||
            currentState.empoweredAmountRs > 0); // Either percentage OR amount

    emit(NomineeRegistrationEmpoweredSelection(
      clientLead: _clientLead,
      nominees: currentState.nominees,
      selectedEmpoweredNomineeId: nomineeId,
      empoweredPercentage: currentState.empoweredPercentage,
      empoweredAmountRs: currentState.empoweredAmountRs,
      validationErrors: validationErrors,
      isEmpoweredFormValid: isFormValid,
    ));
  }

  /// Update empowered nominee percentage
  void updateEmpoweredPercentage(double percentage) {
    final currentState = state;
    if (currentState is! NomineeRegistrationEmpoweredSelection) return;

    final validationErrors = _validateEmpoweredNominee(
        currentState.selectedEmpoweredNomineeId,
        percentage,
        currentState.empoweredAmountRs);
    final isFormValid = validationErrors.isEmpty &&
        currentState.selectedEmpoweredNomineeId != null &&
        (percentage > 0 ||
            currentState.empoweredAmountRs > 0); // Either percentage OR amount

    emit(NomineeRegistrationEmpoweredSelection(
      clientLead: _clientLead,
      nominees: currentState.nominees,
      selectedEmpoweredNomineeId: currentState.selectedEmpoweredNomineeId,
      empoweredPercentage: percentage,
      empoweredAmountRs: currentState.empoweredAmountRs,
      validationErrors: validationErrors,
      isEmpoweredFormValid: isFormValid,
    ));
  }

  /// Update empowered nominee amount
  void updateEmpoweredAmount(double amount) {
    final currentState = state;
    if (currentState is! NomineeRegistrationEmpoweredSelection) return;

    final validationErrors = _validateEmpoweredNominee(
        currentState.selectedEmpoweredNomineeId,
        currentState.empoweredPercentage,
        amount);
    final isFormValid = validationErrors.isEmpty &&
        currentState.selectedEmpoweredNomineeId != null &&
        (currentState.empoweredPercentage > 0 ||
            amount > 0); // Either percentage OR amount

    emit(NomineeRegistrationEmpoweredSelection(
      clientLead: _clientLead,
      nominees: currentState.nominees,
      selectedEmpoweredNomineeId: currentState.selectedEmpoweredNomineeId,
      empoweredPercentage: currentState.empoweredPercentage,
      empoweredAmountRs: amount,
      validationErrors: validationErrors,
      isEmpoweredFormValid: isFormValid,
    ));
  }

  /// Save nominees (from editing state)
  Future<void> saveNominees() async {
    final currentState = state;
    if (currentState is NomineeRegistrationEditing) {
      if (!currentState.isFormValid) return;

      // Check if we need empowered nominee selection
      final eligibleNominees = currentState.nominees
          .where((nominee) => nominee.canBeEmpowered)
          .toList();
      if (eligibleNominees.isNotEmpty) {
        // Proceed to empowered selection first
        proceedToEmpoweredSelection();
      } else {
        // No major nominees, save directly
        _saveNomineesWithEmpoweredData(currentState.nominees);
      }
    } else if (currentState is NomineeRegistrationEmpoweredSelection) {
      if (!currentState.isEmpoweredFormValid) return;

      // Update the selected nominee with empowered data
      final updatedNominees = currentState.nominees.map((nominee) {
        if (nominee.id == currentState.selectedEmpoweredNomineeId) {
          return nominee.copyWith(
            isEmpoweredNominee: true,
            empoweredNomineePercentage: currentState.empoweredPercentage,
            empoweredNomineeAmountRs: currentState.empoweredAmountRs,
          );
        } else {
          return nominee.copyWith(
            isEmpoweredNominee: false,
            empoweredNomineePercentage: 0.0,
            empoweredNomineeAmountRs: 0.0,
          );
        }
      }).toList();

      _saveNomineesWithEmpoweredData(updatedNominees);
    }
  }

  /// Private method to save nominees with empowered data
  Future<void> _saveNomineesWithEmpoweredData(List<Nominee> nominees) async {
    emit(NomineeRegistrationSaving(
      clientLead: _clientLead,
      nominees: nominees,
    ));

    try {
      // Save nominees to database
      await _supabaseService.saveNominees(_clientLead.id, nominees);

      // Update client lead status
      await _supabaseService.markNomineesRegistered(_clientLead.id, nominees);

      final empoweredNominee =
          nominees.where((n) => n.isEmpoweredNominee).firstOrNull;
      final empoweredText = empoweredNominee != null
          ? ' with ${empoweredNominee.fullName} as empowered nominee'
          : '';

      emit(NomineeRegistrationCompleted(
        message:
            'Successfully registered ${nominees.length} nominee${nominees.length > 1 ? 's' : ''}$empoweredText!',
      ));
    } catch (e) {
      emit(NomineeRegistrationError(
        message: 'Failed to save nominees: ${e.toString()}',
      ));
    }
  }

  /// Calculate total share percentage
  double _calculateTotalShare(List<Nominee> nominees) {
    return nominees.fold(0.0, (sum, nominee) => sum + nominee.sharePercentage);
  }

  /// Calculate age from date of birth
  int _calculateAge(String dateOfBirth) {
    try {
      final dob = DateTime.parse(dateOfBirth);
      final now = DateTime.now();
      int age = now.year - dob.year;
      if (now.month < dob.month ||
          (now.month == dob.month && now.day < dob.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0;
    }
  }

  /// Validate all nominees
  bool _validateAllNominees(List<Nominee> nominees) {
    if (nominees.isEmpty) return false;

    final totalShare = _calculateTotalShare(nominees);
    if (totalShare <= 0 || totalShare > 100) return false;

    for (final nominee in nominees) {
      if (!nominee.isComplete) return false;
    }

    return true;
  }

  /// FIXED: Validate empowered nominee selection - either percentage OR amount required
  Map<String, String> _validateEmpoweredNominee(
      String? nomineeId, double percentage, double amount) {
    final errors = <String, String>{};

    if (nomineeId == null) {
      errors['nominee_selection'] = 'Please select an empowered nominee';
    }

    // FIXED: Either percentage OR amount must be provided (not both required)
    if (percentage <= 0 && amount <= 0) {
      errors['empowered_fields'] = 'Please enter either percentage or amount';
    }

    if (percentage > 100) {
      errors['empowered_percentage'] = 'Percentage cannot exceed 100%';
    }

    return errors;
  }

  /// Validate nominees and return errors
  Map<String, String> _validateNominees(List<Nominee> nominees) {
    final errors = <String, String>{};

    for (int i = 0; i < nominees.length; i++) {
      final nominee = nominees[i];

      // Mobile validation
      if (nominee.mobileNumber.isEmpty) {
        errors['nominee_${i}_mobile'] = 'Mobile number is required';
      } else if (nominee.mobileNumber.length != 10) {
        errors['nominee_${i}_mobile'] = 'Mobile number must be 10 digits';
      }

      // Email validation
      if (nominee.emailAddress.isEmpty) {
        errors['nominee_${i}_email'] = 'Email address is required';
      } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
          .hasMatch(nominee.emailAddress)) {
        errors['nominee_${i}_email'] = 'Invalid email format';
      }

      // Address validation (if not same as applicant)
      if (!nominee.isSameAddressAsApplicant) {
        if (nominee.address.addressLine1.isEmpty) {
          errors['nominee_${i}_address1'] = 'Address line 1 is required';
        }
        if (nominee.address.city.isEmpty) {
          errors['nominee_${i}_city'] = 'City is required';
        }
        if (nominee.address.state.isEmpty) {
          errors['nominee_${i}_state'] = 'State is required';
        }
        if (nominee.address.pincode.isEmpty) {
          errors['nominee_${i}_pincode'] = 'Pincode is required';
        } else if (nominee.address.pincode.length != 6) {
          errors['nominee_${i}_pincode'] = 'Pincode must be 6 digits';
        }
      }

      // Share percentage validation
      if (nominee.sharePercentage <= 0) {
        errors['nominee_${i}_share'] =
            'Share percentage must be greater than 0';
      } else if (nominee.sharePercentage > 100) {
        errors['nominee_${i}_share'] = 'Share percentage cannot exceed 100%';
      }

      // Guardian validation (if minor)
      if (nominee.isMinor) {
        if (nominee.guardianDetails == null) {
          errors['nominee_${i}_guardian_pan'] =
              'Guardian details are required for minor';
        } else {
          final guardian = nominee.guardianDetails!;
          if (guardian.guardianName.isEmpty) {
            errors['nominee_${i}_guardian_name'] = 'Guardian name is required';
          }
          if (guardian.guardianPan.isEmpty) {
            errors['nominee_${i}_guardian_pan'] = 'Guardian PAN is required';
          }
          if (guardian.guardianMobile.isEmpty) {
            errors['nominee_${i}_guardian_mobile'] =
                'Guardian mobile is required';
          } else if (guardian.guardianMobile.length != 10) {
            errors['nominee_${i}_guardian_mobile'] =
                'Guardian mobile must be 10 digits';
          }
          if (guardian.guardianEmail.isEmpty) {
            errors['nominee_${i}_guardian_email'] =
                'Guardian email is required';
          }
        }
      }
    }

    return errors;
  }
}
