// lib/models/validation_result.dart - COMPLETE VALIDATION RESULT MODEL

import 'package:equatable/equatable.dart';

/// Validation Result - Represents the result of any validation operation
class ValidationResult extends Equatable {
  final bool isValid;
  final String? errorMessage;
  final String? successMessage;
  final Map<String, dynamic>? data;

  const ValidationResult({
    required this.isValid,
    this.errorMessage,
    this.successMessage,
    this.data,
  });

  /// Create a successful validation result
  factory ValidationResult.success({String? message, Map<String, dynamic>? data}) {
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

  @override
  List<Object?> get props => [isValid, errorMessage, successMessage, data];

  @override
  String toString() {
    return 'ValidationResult{isValid: $isValid, errorMessage: $errorMessage, successMessage: $successMessage}';
  }
}