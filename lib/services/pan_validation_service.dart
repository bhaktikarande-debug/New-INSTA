// lib/services/pan_validation_service.dart - FIXED TO MATCH EXISTING CUBIT EXPECTATIONS

import '../models/validation_result.dart';
import '../models/pan_model.dart';
import '../blocs/pan_verification/pan_verification_state.dart';

/// PAN Validation Service - Compatible with existing cubit structure
class PanValidationService {
  /// Validate PAN number with comprehensive checks (for new nominee registration)
  Future<ValidationResult> validatePan(String panNumber) async {
    try {
      print('🔍 PAN Validation Service: Starting validation for $panNumber...');

      // Step 1: Format Validation
      if (!_isValidPanFormat(panNumber)) {
        print('❌ Step 1 Failed: Invalid PAN format');
        return ValidationResult.panFormatFailure();
      }
      print('✅ Step 1 Passed: PAN format validation');

      // Step 2: Check for test/mock PANs and handle them
      final mockResult = _checkMockPans(panNumber);
      if (mockResult != null) {
        return mockResult;
      }

      // Step 3: Simulate Government Database Call
      await Future.delayed(const Duration(seconds: 2)); // Simulate API delay

      // Step 4: Generate mock data for valid PAN
      final mockData = _generateMockPanData(panNumber);

      print('✅ PAN Validation Complete: ${mockData['fullName']}');
      return ValidationResult.panSuccess(
        fullName: mockData['fullName'],
        dateOfBirth: mockData['dateOfBirth'],
        isMinor: mockData['isMinor'],
        message: 'PAN validation successful',
        additionalData: {
          'validationSteps': [
            'format',
            'dedupe',
            'regulatory',
            'government',
            'itd'
          ],
          'validationTimestamp': DateTime.now().toIso8601String(),
          'source': 'mock_karza_api',
          'panNumber': panNumber,
        },
      );
    } catch (e) {
      print('❌ PAN Validation Error: $e');
      return ValidationResult.panTechnicalError(
          details:
              'PAN validation failed due to technical error. Please try again.');
    }
  }

  /// EXISTING CUBIT METHOD: Complete PAN validation returning PanValidationSteps
  Future<PanValidationSteps> validatePanComplete(String panNumber) async {
    try {
      print('🔍 Complete PAN Validation for: $panNumber');

      // Step 1: Format validation
      await Future.delayed(const Duration(milliseconds: 300));
      if (!_isValidPanFormat(panNumber)) {
        return PanValidationSteps(
          formatValidationPassed: false,
          formatValidationMessage:
              'Invalid PAN format. Please enter PAN in AAAAA9999A format.',
        );
      }

      // Step 2: System dedupe check
      await Future.delayed(const Duration(milliseconds: 500));
      final dedupeResult = _checkSystemDedupeForSteps(panNumber);
      if (!dedupeResult['passed']) {
        return PanValidationSteps(
          formatValidationPassed: true,
          dedupeCheckPassed: false,
          dedupeCheckMessage: dedupeResult['message'],
          duplicateDetails: dedupeResult['details'] ?? [],
        );
      }

      // Step 3: Regulatory/Trakwizz check
      await Future.delayed(const Duration(milliseconds: 500));
      final trakwizzResult = _checkTrakwizzForSteps(panNumber);
      if (!trakwizzResult['passed']) {
        return PanValidationSteps(
          formatValidationPassed: true,
          dedupeCheckPassed: true,
          trakwizzCheckPassed: false,
          trakwizzCheckMessage: trakwizzResult['message'],
        );
      }

      // Step 4: Government database verification
      await Future.delayed(const Duration(milliseconds: 800));
      final govResult = _checkGovernmentForSteps(panNumber);
      if (!govResult['passed']) {
        return PanValidationSteps(
          formatValidationPassed: true,
          dedupeCheckPassed: true,
          trakwizzCheckPassed: true,
          governmentVerificationPassed: false,
          governmentVerificationMessage: govResult['message'],
          isMinor: govResult['isMinor'] ?? false,
        );
      }

      // All validations passed
      return PanValidationSteps(
        formatValidationPassed: true,
        dedupeCheckPassed: true,
        trakwizzCheckPassed: true,
        governmentVerificationPassed: true,
        extractedPanDetails: PanDetails(
          panNumber: panNumber,
          name: govResult['fullName'],
          dateOfBirth: govResult['dateOfBirth'],
        ),
        isMinor: govResult['isMinor'] ?? false,
      );
    } catch (e) {
      return PanValidationSteps(
        formatValidationPassed: false,
        formatValidationMessage: 'Technical error: ${e.toString()}',
      );
    }
  }

  /// EXISTING CUBIT METHOD: ITD NSDL verification returning ItdVerificationStatus
  Future<ItdVerificationStatus> verifyWithItdNsdl(
      String panNumber, PanDetails panDetails) async {
    try {
      print('🔍 ITD NSDL Verification for: $panNumber');

      // Simulate ITD verification delay
      await Future.delayed(const Duration(seconds: 1));

      // Check for specific test cases
      final testResult = _checkItdTestCasesForStatus(panNumber, panDetails);
      if (testResult != null) {
        return testResult;
      }

      // Default success for valid PANs
      return ItdVerificationStatus.verified(
        panVerified: true,
        nameVerified: true,
        dobVerified: true,
      );
    } catch (e) {
      return ItdVerificationStatus.failed(
          'ITD verification failed: ${e.toString()}');
    }
  }

  /// System dedupe check for PanValidationSteps
  Map<String, dynamic> _checkSystemDedupeForSteps(String panNumber) {
    final pan = panNumber.toUpperCase();

    if (pan == 'DUPPP1234D') {
      return {
        'passed': false,
        'message': 'PAN already exists in Orange/Bilnkx/Wealth/PMS systems',
        'details': ['Orange System', 'Bilnkx System', 'Wealth Management'],
      };
    }

    return {
      'passed': true,
      'message': 'No duplicate found in internal systems',
    };
  }

  /// Trakwizz/Regulatory check for PanValidationSteps
  Map<String, dynamic> _checkTrakwizzForSteps(String panNumber) {
    final pan = panNumber.toUpperCase();

    if (pan == 'DEBRP1234F') {
      return {
        'passed': false,
        'message':
            'PAN is debarred by regulatory authorities (Trakwizz database)',
      };
    }

    return {
      'passed': true,
      'message': 'No regulatory issues found',
    };
  }

  /// Government database check for PanValidationSteps
  Map<String, dynamic> _checkGovernmentForSteps(String panNumber) {
    final pan = panNumber.toUpperCase();

    if (pan == 'WRONG9999W') {
      return {
        'passed': false,
        'message': 'PAN not found in government database',
      };
    }

    if (pan == 'MINRP1234M') {
      return {
        'passed': false,
        'message': 'PAN holder is a minor (under 18 years)',
        'fullName': 'MOCK MINOR PERSON',
        'dateOfBirth': '15/03/2010',
        'isMinor': true,
      };
    }

    // Generate mock data for valid PANs
    final mockData = _generateMockPanDataForSteps(panNumber);
    return {
      'passed': true,
      'fullName': mockData['fullName'],
      'dateOfBirth': mockData['dateOfBirth'],
      'isMinor': mockData['isMinor'],
      'message': 'Government database verification complete',
    };
  }

  /// ITD test cases for ItdVerificationStatus
  ItdVerificationStatus? _checkItdTestCasesForStatus(
      String panNumber, PanDetails panDetails) {
    final pan = panNumber.toUpperCase();

    // You can add specific ITD failure test cases here if needed
    // For now, all PANs that reach ITD verification succeed

    return null; // Continue with normal verification
  }

  /// Generate mock data for PanValidationSteps (DD/MM/YYYY format)
  Map<String, dynamic> _generateMockPanDataForSteps(String panNumber) {
    final names = [
      'MOCK PERSON NAME',
      'DEMO CLIENT FULL NAME',
      'TEST USER EXAMPLE',
      'SAMPLE ACCOUNT HOLDER',
      'MOCK NOMINEE PERSON',
      'DEMO GUARDIAN NAME',
    ];

    final dates = [
      '15/06/1985',
      '22/03/1990',
      '08/11/1978',
      '12/09/1992',
      '30/01/1983',
      '04/07/1988',
    ];

    // Use PAN hash to get consistent data
    final hashCode = panNumber.hashCode.abs();
    final nameIndex = hashCode % names.length;
    final dateIndex = hashCode % dates.length;

    final selectedDate = dates[dateIndex];
    final age = _calculateAgeFromDDMMYYYY(selectedDate);

    return {
      'fullName': names[nameIndex],
      'dateOfBirth': selectedDate,
      'isMinor': age < 18,
      'age': age,
    };
  }

  /// Check PAN format (AAAAA9999A)
  bool _isValidPanFormat(String pan) {
    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
    return panRegex.hasMatch(pan.toUpperCase());
  }

  /// Check for specific mock/test PANs (for ValidationResult method)
  ValidationResult? _checkMockPans(String panNumber) {
    final pan = panNumber.toUpperCase();

    switch (pan) {
      case 'DUPPP1234D':
        return ValidationResult.panDuplicate(
          customMessage:
              'This PAN is already registered in Orange/Bilnkx/Wealth/PMS systems.',
          duplicateData: {
            'duplicateSystems': ['Orange', 'Bilnkx', 'Wealth'],
            'existingClientId': 'CLI123456',
            'panNumber': pan,
          },
        );

      case 'DEBRP1234F':
        return ValidationResult.panDebarred(
          customMessage:
              'This PAN is debarred by regulatory authorities (Trakwizz database).',
          debarredData: {
            'debarredBy': 'SEBI',
            'debarredDate': '2023-05-15',
            'reason': 'Regulatory non-compliance',
            'panNumber': pan,
          },
        );

      case 'MINRP1234M':
        return ValidationResult.panMinor(
          fullName: 'MOCK MINOR PERSON',
          dateOfBirth: '2010-03-15',
          customMessage: 'Minor detected: Client must be 18 years or older',
          minorData: {
            'age': 14,
            'guardianRequired': true,
            'panNumber': pan,
          },
        );

      case 'WRONG9999W':
        return ValidationResult.panNotFound();

      default:
        return null;
    }
  }

  /// Generate mock data for ValidationResult method (YYYY-MM-DD format)
  Map<String, dynamic> _generateMockPanData(String panNumber) {
    final names = [
      'MOCK PERSON NAME',
      'DEMO CLIENT FULL NAME',
      'TEST USER EXAMPLE',
      'SAMPLE ACCOUNT HOLDER',
      'MOCK NOMINEE PERSON',
      'DEMO GUARDIAN NAME',
    ];

    final dates = [
      '1985-06-15',
      '1990-03-22',
      '1978-11-08',
      '1992-09-12',
      '1983-01-30',
      '1988-07-04',
    ];

    // Use PAN hash to get consistent data
    final hashCode = panNumber.hashCode.abs();
    final nameIndex = hashCode % names.length;
    final dateIndex = hashCode % dates.length;

    final selectedDate = dates[dateIndex];
    final age = _calculateAge(selectedDate);

    return {
      'fullName': names[nameIndex],
      'dateOfBirth': selectedDate,
      'isMinor': age < 18,
      'age': age,
    };
  }

  /// Calculate age from DD/MM/YYYY format
  int _calculateAgeFromDDMMYYYY(String dateOfBirth) {
    try {
      final parts = dateOfBirth.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        final dob = DateTime(year, month, day);
        final now = DateTime.now();
        int age = now.year - dob.year;
        if (now.month < dob.month ||
            (now.month == dob.month && now.day < dob.day)) {
          age--;
        }
        return age;
      }
    } catch (e) {
      return 25;
    }
    return 25;
  }

  /// Calculate age from YYYY-MM-DD format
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
      return 25;
    }
  }

  /// EXISTING METHODS FOR BACKWARD COMPATIBILITY

  Future<ValidationResult> checkPanDuplicate(String panNumber) async {
    try {
      await Future.delayed(const Duration(seconds: 1));

      if (panNumber.toUpperCase() == 'DUPPP1234D') {
        return ValidationResult.panDuplicate(
            duplicateData: {'existingPanNumber': panNumber});
      }

      return ValidationResult.success(
          message: 'PAN is unique', data: {'panNumber': panNumber});
    } catch (e) {
      return ValidationResult.failure(
          'Failed to check PAN duplicate: ${e.toString()}');
    }
  }

  Future<ValidationResult> validatePanForNominee(String panNumber) async {
    final result = await validatePan(panNumber);

    if (result.isValid && result.extractedIsMinor == true) {
      return ValidationResult.failure(
        'Nominee cannot be a minor. Please provide an adult nominee or add guardian details.',
      );
    }

    return result;
  }

  Future<ValidationResult> validatePanForGuardian(String panNumber) async {
    final result = await validatePan(panNumber);

    if (result.isValid && result.extractedIsMinor == true) {
      return ValidationResult.failure(
        'Guardian must be an adult (18+ years). This PAN belongs to a minor.',
      );
    }

    return result;
  }

  List<String> getValidationSteps() {
    return [
      'Format Validation',
      'System Dedupe Check',
      'Regulatory Compliance',
      'Government Database',
      'ITD Verification',
    ];
  }

  bool isIndividualPan(String panNumber) {
    if (panNumber.length != 10) return false;
    return panNumber.toUpperCase()[3] == 'P';
  }

  String formatPanForDisplay(String panNumber) {
    if (panNumber.length == 10) {
      return '${panNumber.substring(0, 3)}**${panNumber.substring(5, 7)}**${panNumber.substring(9)}';
    }
    return panNumber;
  }

  bool isValidFormat(String panNumber) {
    return _isValidPanFormat(panNumber);
  }

  Future<String?> extractNameFromGovernment(String panNumber) async {
    final result = await validatePan(panNumber);
    return result.extractedFullName;
  }

  Future<String?> extractDobFromGovernment(String panNumber) async {
    final result = await validatePan(panNumber);
    return result.extractedDateOfBirth;
  }

  Future<bool> isMinorPan(String panNumber) async {
    final result = await validatePan(panNumber);
    return result.extractedIsMinor ?? false;
  }
}
