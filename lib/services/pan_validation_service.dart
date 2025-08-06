// lib/services/pan_validation_service.dart - COMPLETE PAN VALIDATION SERVICE

import '../models/pan_model.dart';
import '../blocs/pan_verification/pan_verification_state.dart';

/// PAN Validation Service - Handles all PAN validation operations
class PanValidationService {

  /// Validate PAN format (AAAAA9999A pattern)
  bool isValidPanFormat(String pan) {
    if (pan.length != 10) return false;
    
    // PAN format: 5 letters + 4 digits + 1 letter
    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
    return panRegex.hasMatch(pan.toUpperCase());
  }

  /// Check if PAN is individual (4th character should be 'P')
  bool isIndividualPan(String pan) {
    if (pan.length < 4) return false;
    return pan[3].toUpperCase() == 'P';
  }

  /// Complete PAN validation workflow
  Future<PanValidationSteps> validatePanComplete(String pan) async {
    var steps = PanValidationSteps.initial();

    try {
      // Step 1: Format Validation
      steps = steps.copyWith(isFormatValidating: true);
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (!isValidPanFormat(pan)) {
        return steps.copyWith(
          isFormatValidating: false,
          formatValidationPassed: false,
          formatValidationMessage: 'Invalid PAN format. Expected: AAAAA9999A',
        );
      }

      if (!isIndividualPan(pan)) {
        return steps.copyWith(
          isFormatValidating: false,
          formatValidationPassed: false,
          formatValidationMessage: 'Only individual PANs are accepted',
        );
      }

      steps = steps.copyWith(
        isFormatValidating: false,
        formatValidationPassed: true,
        formatValidationMessage: 'Valid PAN format',
      );

      // Step 2: Dedupe Check
      steps = steps.copyWith(isDedupeChecking: true);
      await Future.delayed(const Duration(milliseconds: 800));
      
      final dedupeResult = await _checkDuplicate(pan);
      steps = steps.copyWith(
        isDedupeChecking: false,
        dedupeCheckPassed: dedupeResult['passed'] as bool,
        dedupeCheckMessage: dedupeResult['message'] as String?,
        duplicateDetails: List<String>.from(dedupeResult['details'] ?? []),
      );

      if (!steps.dedupeCheckPassed) return steps;

      // Step 3: Trakwizz Regulatory Check
      steps = steps.copyWith(isTrakwizzChecking: true);
      await Future.delayed(const Duration(milliseconds: 600));
      
      final trakwizzResult = await _checkTrakwizz(pan);
      steps = steps.copyWith(
        isTrakwizzChecking: false,
        trakwizzCheckPassed: trakwizzResult['passed'] as bool,
        trakwizzCheckMessage: trakwizzResult['message'] as String?,
      );

      if (!steps.trakwizzCheckPassed) return steps;

      // Step 4: Government Database Verification
      steps = steps.copyWith(isGovernmentVerifying: true);
      await Future.delayed(const Duration(milliseconds: 1000));
      
      final govResult = await _checkGovernmentDatabase(pan);
      steps = steps.copyWith(
        isGovernmentVerifying: false,
        governmentVerificationPassed: govResult['passed'] as bool,
        governmentVerificationMessage: govResult['message'] as String?,
        extractedPanDetails: govResult['panDetails'] as PanDetails?,
        isMinor: govResult['isMinor'] as bool? ?? false,
      );

      return steps;
    } catch (e) {
      return steps.copyWith(
        isFormatValidating: false,
        isDedupeChecking: false,
        isTrakwizzChecking: false,
        isGovernmentVerifying: false,
        formatValidationMessage: 'Validation failed: ${e.toString()}',
      );
    }
  }

  /// Verify with ITD NSDL (updated signature)
  Future<ItdVerificationStatus> verifyWithItdNsdl(String pan, PanDetails panDetails) async {
    try {
      // Simulate ITD verification process
      await Future.delayed(const Duration(milliseconds: 1500));

      // Test different scenarios based on PAN
      if (pan.startsWith('INVALID')) {
        return ItdVerificationStatus.failed('Invalid PAN details');
      }

      if (pan.startsWith('PARTIAL')) {
        return ItdVerificationStatus.verified(
          panVerified: true,
          nameVerified: false,
          dobVerified: true,
        );
      }

      // Default success scenario
      return ItdVerificationStatus.verified(
        panVerified: true,
        nameVerified: true,
        dobVerified: true,
      );
    } catch (e) {
      return ItdVerificationStatus.failed('ITD verification failed: ${e.toString()}');
    }
  }

  /// Check CVL KRA mode
  Future<CvlKraMode> checkCvlKraMode(String pan, PanDetails panDetails) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      // Mock CVL KRA logic based on PAN pattern
      if (pan.startsWith('CVL') || pan.startsWith('ABCPD')) {
        return CvlKraMode.cvlFound;
      }

      if (pan.startsWith('FAIL')) {
        return CvlKraMode.failed;
      }

      return CvlKraMode.nonCvl;
    } catch (e) {
      return CvlKraMode.failed;
    }
  }

  /// Private method: Check for duplicate PAN
  Future<Map<String, dynamic>> _checkDuplicate(String pan) async {
    // Mock duplicate check logic
    final duplicatePans = {
      'DUPPP1234D': [
        'Orange Portfolio System',
        'Wealth Management Platform',
        'PMS System'
      ],
    };

    if (duplicatePans.containsKey(pan)) {
      return {
        'passed': false,
        'message': 'PAN already exists in system',
        'details': duplicatePans[pan],
      };
    }

    return {
      'passed': true,
      'message': 'No duplicates found',
      'details': <String>[],
    };
  }

  /// Private method: Check Trakwizz regulatory status
  Future<Map<String, dynamic>> _checkTrakwizz(String pan) async {
    // Mock regulatory check logic
    final debarredPans = ['DEBRP1234F', 'BLOCK1234B'];

    if (debarredPans.contains(pan)) {
      return {
        'passed': false,
        'message': 'PAN is in debarred category',
      };
    }

    return {
      'passed': true,
      'message': 'Regulatory check passed',
    };
  }

  /// Private method: Check government database
  Future<Map<String, dynamic>> _checkGovernmentDatabase(String pan) async {
    // Mock government database logic
    if (pan == 'MINRP1234M') {
      return {
        'passed': false,
        'message': 'PAN holder is minor',
        'isMinor': true,
      };
    }

    // Mock PAN details extraction
    final panDetails = PanDetails(
      panNumber: pan,
      name: _getMockName(pan),
      dateOfBirth: _getMockDob(pan),
      fatherName: _getMockFatherName(pan),
    );

    return {
      'passed': true,
      'message': 'Government verification successful',
      'panDetails': panDetails,
      'isMinor': false,
    };
  }

  /// Get mock name based on PAN
  String _getMockName(String pan) {
    final nameMap = {
      'ABCPD1234F': 'RAJESH KUMAR SHARMA',
      'CVLKR1234A': 'PRIYA DEVI SINGH',
      'TESTM1234T': 'AMIT KUMAR GUPTA',
    };

    return nameMap[pan] ?? 'MOCK NAME ${pan.substring(0, 5)}';
  }

  /// Get mock date of birth based on PAN
  String _getMockDob(String pan) {
    final dobMap = {
      'ABCPD1234F': '15/08/1985',
      'CVLKR1234A': '22/03/1990',
      'TESTM1234T': '10/12/1988',
    };

    return dobMap[pan] ?? '01/01/1990';
  }

  /// Get mock father name based on PAN
  String _getMockFatherName(String pan) {
    final fatherNameMap = {
      'ABCPD1234F': 'SURESH KUMAR SHARMA',
      'CVLKR1234A': 'RAMESH SINGH',
      'TESTM1234T': 'MOHAN LAL GUPTA',
    };

    return fatherNameMap[pan] ?? 'MOCK FATHER NAME';
  }

  /// Validate PAN and return basic info
  Future<Map<String, dynamic>> validatePanBasic(String pan) async {
    final isValid = isValidPanFormat(pan);
    final isIndividual = isIndividualPan(pan);

    return {
      'isValid': isValid && isIndividual,
      'isIndividual': isIndividual,
      'formatValid': isValid,
      'message': isValid && isIndividual 
          ? 'Valid individual PAN'
          : !isValid 
              ? 'Invalid PAN format'
              : 'Only individual PANs accepted',
    };
  }

  /// Extract state code from PAN
  String getStateFromPan(String pan) {
    if (pan.length < 4) return 'Unknown';
    
    final stateCodeMap = {
      'A': 'Andhra Pradesh',
      'B': 'Karnataka',
      'C': 'Kolkata',
      'D': 'Delhi',
      'E': 'Mumbai',
      'F': 'Goa',
      'G': 'Gujarat',
      'H': 'Haryana',
      'J': 'Jammu & Kashmir',
      'K': 'Kerala',
      'L': 'Lucknow',
      'M': 'Maharashtra',
      'N': 'Nagpur',
      'P': 'Punjab',
      'R': 'Rajasthan',
      'S': 'Assam',
      'T': 'Tamil Nadu',
      'U': 'Uttar Pradesh',
      'W': 'West Bengal',
    };

    final stateCode = pan[3].toUpperCase();
    return stateCodeMap[stateCode] ?? 'Unknown State';
  }
}