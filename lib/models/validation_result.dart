// lib/models/validation_result.dart - ENHANCED VALIDATION RESULT MODEL

import 'package:equatable/equatable.dart';

/// Validation Result - Represents the result of any validation operation
class ValidationResult extends Equatable {
  final bool isValid;
  final String? errorMessage;
  final String? successMessage;
  final Map<String, dynamic>? data;

  // ADDED: New properties for PAN validation (maintaining backward compatibility)
  final String? fullName;
  final String? dateOfBirth;
  final bool? isMinor;

  const ValidationResult({
    required this.isValid,
    this.errorMessage,
    this.successMessage,
    this.data,
    // ADDED: Optional parameters for new properties
    this.fullName,
    this.dateOfBirth,
    this.isMinor,
  });

  // EXISTING: All your original factory methods preserved exactly as they were

  /// Create a successful validation result
  factory ValidationResult.success(
      {String? message, Map<String, dynamic>? data}) {
    return ValidationResult(
      isValid: true,
      successMessage: message,
      data: data,
    );
  }

  /// Create a failed validation result
  factory ValidationResult.failure(String errorMessage) {
    return ValidationResult(
      isValid: false,
      errorMessage: errorMessage,
    );
  }

  /// Create an invalid email format result
  factory ValidationResult.invalidEmailFormat() {
    return const ValidationResult(
      isValid: false,
      errorMessage: 'Please enter a valid email address',
    );
  }

  /// Create a valid email format result
  factory ValidationResult.validEmailFormat() {
    return ValidationResult.success(message: 'Valid email format');
  }

  /// Create a domain validation failure result
  factory ValidationResult.domainValidationFailure() {
    return const ValidationResult(
      isValid: false,
      errorMessage: 'Email domain validation failed',
    );
  }

  /// Create a duplicate email result
  factory ValidationResult.duplicateEmail() {
    return const ValidationResult(
      isValid: false,
      errorMessage: 'Email already exists',
    );
  }

  // ADDED: New factory methods for PAN validation (extending your existing pattern)

  /// Create a successful PAN validation result with extracted data
  factory ValidationResult.panSuccess({
    required String fullName,
    required String dateOfBirth,
    required bool isMinor,
    String? message,
    Map<String, dynamic>? additionalData,
  }) {
    return ValidationResult(
      isValid: true,
      successMessage: message ?? 'PAN validation successful',
      fullName: fullName,
      dateOfBirth: dateOfBirth,
      isMinor: isMinor,
      data: additionalData,
    );
  }

  /// Create a PAN format validation failure result
  factory ValidationResult.panFormatFailure() {
    return const ValidationResult(
      isValid: false,
      errorMessage:
          'Invalid PAN format. Please enter PAN in AAAAA9999A format.',
    );
  }

  /// Create a duplicate PAN result
  factory ValidationResult.panDuplicate({
    String? customMessage,
    Map<String, dynamic>? duplicateData,
  }) {
    return ValidationResult(
      isValid: false,
      errorMessage:
          customMessage ?? 'This PAN is already registered in the system.',
      data: duplicateData,
    );
  }

  /// Create a debarred PAN result
  factory ValidationResult.panDebarred({
    String? customMessage,
    Map<String, dynamic>? debarredData,
  }) {
    return ValidationResult(
      isValid: false,
      errorMessage:
          customMessage ?? 'This PAN is debarred by regulatory authorities.',
      data: debarredData,
    );
  }

  /// Create a minor PAN result
  factory ValidationResult.panMinor({
    required String fullName,
    required String dateOfBirth,
    String? customMessage,
    Map<String, dynamic>? minorData,
  }) {
    return ValidationResult(
      isValid: false,
      errorMessage:
          customMessage ?? 'Minor detected: Client must be 18 years or older',
      fullName: fullName,
      dateOfBirth: dateOfBirth,
      isMinor: true,
      data: minorData,
    );
  }

  /// Create a PAN not found result
  factory ValidationResult.panNotFound() {
    return const ValidationResult(
      isValid: false,
      errorMessage: 'PAN number not found in government database.',
    );
  }

  /// Create a technical error result for PAN validation
  factory ValidationResult.panTechnicalError({String? details}) {
    return ValidationResult(
      isValid: false,
      errorMessage: details ??
          'PAN validation failed due to technical error. Please try again.',
    );
  }

  // ADDED: Convenience getters to access PAN data from the data map (for backward compatibility)

  /// Get full name from data map or direct property
  String? get extractedFullName => fullName ?? data?['fullName'];

  /// Get date of birth from data map or direct property
  String? get extractedDateOfBirth => dateOfBirth ?? data?['dateOfBirth'];

  /// Get minor status from data map or direct property
  bool? get extractedIsMinor => isMinor ?? data?['isMinor'];

  /// Check if this is a PAN validation result
  bool get isPanValidation =>
      fullName != null || dateOfBirth != null || isMinor != null;

  /// Check if validation result contains person data
  bool get hasPersonData =>
      extractedFullName != null && extractedDateOfBirth != null;

  /// Get age from date of birth (if available)
  int? get calculatedAge {
    final dob = extractedDateOfBirth;
    if (dob == null) return null;

    try {
      final dobDate = DateTime.parse(dob);
      final now = DateTime.now();
      int age = now.year - dobDate.year;
      if (now.month < dobDate.month ||
          (now.month == dobDate.month && now.day < dobDate.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
        isValid,
        errorMessage,
        successMessage,
        data,
        fullName, // ADDED
        dateOfBirth, // ADDED
        isMinor, // ADDED
      ];

  @override
  String toString() {
    if (isPanValidation) {
      return 'ValidationResult{isValid: $isValid, errorMessage: $errorMessage, successMessage: $successMessage, fullName: $fullName, dateOfBirth: $dateOfBirth, isMinor: $isMinor}';
    }
    return 'ValidationResult{isValid: $isValid, errorMessage: $errorMessage, successMessage: $successMessage}';
  }
}
