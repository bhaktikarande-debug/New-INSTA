// lib/services/bank_validation_service.dart - Bank Validation and Penny Drop Service

import 'dart:async';
import 'dart:math';
import '../models/bank_details_model.dart';

/// Validation Result Model
class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  const ValidationResult({
    required this.isValid,
    this.errorMessage,
  });

  factory ValidationResult.valid() {
    return const ValidationResult(isValid: true);
  }

  factory ValidationResult.invalid(String message) {
    return ValidationResult(isValid: false, errorMessage: message);
  }
}

/// Penny Drop Result Model
class PennyDropResult {
  final bool isSuccess;
  final String? message;
  final String? transactionId;

  const PennyDropResult({
    required this.isSuccess,
    this.message,
    this.transactionId,
  });

  factory PennyDropResult.success({String? message, String? transactionId}) {
    return PennyDropResult(
      isSuccess: true,
      message: message ?? 'Account verification successful',
      transactionId: transactionId,
    );
  }

  factory PennyDropResult.failure(String message) {
    return PennyDropResult(
      isSuccess: false,
      message: message,
    );
  }
}

/// Bank Validation Service
class BankValidationService {
  // Mock IFSC database for demonstration
  static final Map<String, Map<String, String>> _mockIfscDatabase = {
    'SBIN0000001': {
      'bank': 'State Bank of India',
      'branch': 'Mumbai Main Branch',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
    'HDFC0000001': {
      'bank': 'HDFC Bank',
      'branch': 'Bandra Kurla Complex',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
    'ICIC0000001': {
      'bank': 'ICICI Bank',
      'branch': 'Corporate Office',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
    'AXIS0000001': {
      'bank': 'Axis Bank',
      'branch': 'Worli Branch',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
    'PUNB0000001': {
      'bank': 'Punjab National Bank',
      'branch': 'Fort Branch',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
    'CNRB0000001': {
      'bank': 'Canara Bank',
      'branch': 'Nariman Point',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
    'BARB0000001': {
      'bank': 'Bank of Baroda',
      'branch': 'Colaba Branch',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
    'UBIN0000001': {
      'bank': 'Union Bank of India',
      'branch': 'Churchgate Branch',
      'city': 'Mumbai',
      'state': 'Maharashtra',
    },
  };

  /// Validate account number format
  ValidationResult validateAccountNumber(String accountNumber) {
    // Remove spaces and special characters
    final cleanAccount = accountNumber.replaceAll(RegExp(r'[^0-9]'), '');

    // Check if empty
    if (cleanAccount.isEmpty) {
      return ValidationResult.invalid('Account number is required');
    }

    // Check length (typically 9-18 digits)
    if (cleanAccount.length < 9) {
      return ValidationResult.invalid(
          'Account number must be at least 9 digits');
    }

    if (cleanAccount.length > 18) {
      return ValidationResult.invalid('Account number cannot exceed 18 digits');
    }

    // Check if all numeric
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanAccount)) {
      return ValidationResult.invalid(
          'Account number must contain only numbers');
    }

    return ValidationResult.valid();
  }

  /// Validate IFSC code format
  ValidationResult validateIfscCode(String ifscCode) {
    // Remove spaces and convert to uppercase
    final cleanIfsc = ifscCode.replaceAll(' ', '').toUpperCase();

    // Check if empty
    if (cleanIfsc.isEmpty) {
      return ValidationResult.invalid('IFSC code is required');
    }

    // Check length (must be exactly 11 characters)
    if (cleanIfsc.length != 11) {
      return ValidationResult.invalid(
          'IFSC code must be exactly 11 characters');
    }

    // Check format: First 4 letters, 5th character is 0, last 6 are alphanumeric
    final ifscPattern = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
    if (!ifscPattern.hasMatch(cleanIfsc)) {
      return ValidationResult.invalid('Invalid IFSC code format');
    }

    return ValidationResult.valid();
  }

  /// Get IFSC details from database
  Future<IfscDetails> getIfscDetails(String ifscCode) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1500));

    final cleanIfsc = ifscCode.replaceAll(' ', '').toUpperCase();

    // Check in mock database
    if (_mockIfscDatabase.containsKey(cleanIfsc)) {
      final details = _mockIfscDatabase[cleanIfsc]!;
      return IfscDetails(
        ifscCode: cleanIfsc,
        bankName: details['bank']!,
        branchName: details['branch']!,
        city: details['city'],
        state: details['state'],
        isValid: true,
      );
    }

    // Check if it's a valid format but not in our database
    final validation = validateIfscCode(cleanIfsc);
    if (validation.isValid) {
      // Generate mock bank details for valid IFSC format
      return _generateMockIfscDetails(cleanIfsc);
    }

    // Invalid IFSC
    return IfscDetails.invalid(errorMessage: cleanIfsc, ifscCode: '');
  }

  /// Generate mock IFSC details for valid codes not in database
  IfscDetails _generateMockIfscDetails(String ifscCode) {
    final bankCode = ifscCode.substring(0, 4);
    final Map<String, String> bankNames = {
      'SBIN': 'State Bank of India',
      'HDFC': 'HDFC Bank',
      'ICIC': 'ICICI Bank',
      'AXIS': 'Axis Bank',
      'PUNB': 'Punjab National Bank',
      'CNRB': 'Canara Bank',
      'BARB': 'Bank of Baroda',
      'UBIN': 'Union Bank of India',
      'IDIB': 'Indian Bank',
      'IOBA': 'Indian Overseas Bank',
    };

    final bankName = bankNames[bankCode] ?? 'Unknown Bank';
    return IfscDetails(
      ifscCode: ifscCode,
      bankName: bankName,
      branchName: 'Branch for $ifscCode',
      city: 'Mumbai',
      state: 'Maharashtra',
      isValid: true,
    );
  }

  /// Perform penny drop validation
  Future<PennyDropResult> performPennyDrop({
    required String accountNumber,
    required String ifscCode,
    required int attemptNumber,
  }) async {
    // Simulate network delay for penny drop process
    await Future.delayed(const Duration(seconds: 3));

    // Mock penny drop logic
    final random = Random();

    // For demonstration purposes:
    // - 70% success rate on first attempt
    // - 80% success rate on second attempt
    // - 90% success rate on third attempt
    final successRate = 0.7 + (attemptNumber - 1) * 0.1;
    final isSuccess = random.nextDouble() < successRate;

    if (isSuccess) {
      final transactionId = 'PD${DateTime.now().millisecondsSinceEpoch}';
      return PennyDropResult.success(
        message: 'Account verification successful. ₹1 credited and debited.',
        transactionId: transactionId,
      );
    } else {
      // Mock failure reasons
      final failureReasons = [
        'Account number does not exist',
        'Account is dormant or inactive',
        'Bank server temporarily unavailable',
        'Account holder name mismatch',
        'Account is frozen or blocked',
      ];

      final reason = failureReasons[random.nextInt(failureReasons.length)];
      return PennyDropResult.failure(
        'Penny drop failed: $reason (Attempt $attemptNumber/3)',
      );
    }
  }

  /// Search IFSC codes by bank name
  Future<List<IfscDetails>> searchIfscByBankName(String bankName) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    final results = <IfscDetails>[];
    final searchTerm = bankName.toLowerCase();

    for (final entry in _mockIfscDatabase.entries) {
      final details = entry.value;
      if (details['bank']!.toLowerCase().contains(searchTerm)) {
        results.add(IfscDetails(
          ifscCode: entry.key,
          bankName: details['bank']!,
          branchName: details['branch']!,
          city: details['city'],
          state: details['state'],
          isValid: true,
        ));
      }
    }

    return results;
  }

  /// Validate bank account combination
  Future<ValidationResult> validateBankAccountCombination({
    required String accountNumber,
    required String ifscCode,
  }) async {
    // Validate individual components first
    final accountValidation = validateAccountNumber(accountNumber);
    if (!accountValidation.isValid) {
      return accountValidation;
    }

    final ifscValidation = validateIfscCode(ifscCode);
    if (!ifscValidation.isValid) {
      return ifscValidation;
    }

    // Check if IFSC exists
    final ifscDetails = await getIfscDetails(ifscCode);
    if (!ifscDetails.isValid) {
      return ValidationResult.invalid('IFSC code not found in bank database');
    }

    // Additional validation rules can be added here
    // For example, checking account number format against specific bank rules

    return ValidationResult.valid();
  }

  /// Get settlement frequency options
  List<Map<String, String>> getSettlementFrequencyOptions() {
    return [
      {
        'value': 'quarterly',
        'label': 'Quarterly',
        'description': 'Settlement every 3 months (Recommended)',
      },
      {
        'value': 'monthly',
        'label': 'Monthly',
        'description': 'Settlement every month',
      },
      {
        'value': 'billToBill',
        'label': 'Bill to Bill',
        'description': 'Settlement on each transaction',
      },
    ];
  }
}
