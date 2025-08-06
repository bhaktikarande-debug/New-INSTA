// lib/services/email_validation_service.dart - CLEAN EMAIL VALIDATION SERVICE

import '../models/validation_result.dart';

/// Email Validation Service - Validates email addresses according to RFC standards
class EmailValidationService {
  
  /// Validate email address with RFC standard compliance
  ValidationResult validateEmail(String email) {
    if (email.isEmpty) {
      return ValidationResult.failure('Email address is required');
    }

    // Remove whitespace
    email = email.trim().toLowerCase();

    // Basic email validation - simplified but effective
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

    if (!emailRegex.hasMatch(email)) {
      return ValidationResult.invalidEmailFormat();
    }

    // Additional validation checks
    if (email.length > 254) {
      return ValidationResult.failure('Email address is too long');
    }

    // Check for valid domain
    final parts = email.split('@');
    if (parts.length != 2) {
      return ValidationResult.invalidEmailFormat();
    }

    final localPart = parts[0];
    final domain = parts[1];

    // Local part validation
    if (localPart.isEmpty || localPart.length > 64) {
      return ValidationResult.failure('Invalid email local part');
    }

    // Domain validation
    if (domain.isEmpty || domain.length > 253) {
      return ValidationResult.failure('Invalid email domain');
    }

    // Check for valid domain format
    if (!_isValidDomain(domain)) {
      return ValidationResult.failure('Invalid domain format');
    }

    return ValidationResult.validEmailFormat();
  }

  /// Validate email format only (quick check)
  bool isValidEmailFormat(String email) {
    return validateEmail(email).isValid;
  }

  /// Mock domain verification (simulate checking if domain exists)
  Future<ValidationResult> verifyDomain(String email) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final domain = email.split('@')[1].toLowerCase();

    // Mock some invalid domains
    final invalidDomains = ['fake.com', 'invalid.net', 'test.org'];
    
    if (invalidDomains.contains(domain)) {
      return ValidationResult.domainValidationFailure();
    }

    return ValidationResult.success(message: 'Domain verified');
  }

  /// Check if email domain is commonly used
  bool isCommonEmailProvider(String email) {
    final domain = email.split('@')[1].toLowerCase();
    
    final commonProviders = [
      'gmail.com', 'yahoo.com', 'hotmail.com', 'outlook.com',
      'icloud.com', 'protonmail.com', 'aol.com', 'live.com',
      'msn.com', 'yandex.com', 'mail.com'
    ];

    return commonProviders.contains(domain);
  }

  /// Get email provider name
  String getEmailProvider(String email) {
    final domain = email.split('@')[1].toLowerCase();
    
    switch (domain) {
      case 'gmail.com':
        return 'Gmail';
      case 'yahoo.com':
        return 'Yahoo';
      case 'hotmail.com':
      case 'outlook.com':
      case 'live.com':
        return 'Microsoft';
      case 'icloud.com':
        return 'iCloud';
      case 'protonmail.com':
        return 'ProtonMail';
      default:
        return domain;
    }
  }

  /// Private method to validate domain format
  bool _isValidDomain(String domain) {
    // Domain can't start or end with hyphen
    if (domain.startsWith('-') || domain.endsWith('-')) {
      return false;
    }

    // Domain must contain at least one dot
    if (!domain.contains('.')) {
      return false;
    }

    // Check each part of the domain
    final parts = domain.split('.');
    for (final part in parts) {
      if (part.isEmpty || part.length > 63) {
        return false;
      }
      
      // Each part must start and end with alphanumeric
      if (!RegExp(r'^[a-zA-Z0-9]').hasMatch(part) ||
          !RegExp(r'[a-zA-Z0-9]$').hasMatch(part)) {
        return false;
      }
    }

    return true;
  }

  /// Validate email with detailed feedback
  ValidationResult validateEmailDetailed(String email) {
    final basicValidation = validateEmail(email);
    if (!basicValidation.isValid) {
      return basicValidation;
    }

    final domain = email.split('@')[1].toLowerCase();
    final isCommon = isCommonEmailProvider(email);
    final provider = getEmailProvider(email);

    return ValidationResult.success(
      message: isCommon 
          ? 'Valid $provider email address'
          : 'Valid email address',
      data: {
        'domain': domain,
        'provider': provider,
        'isCommonProvider': isCommon,
      },
    );
  }
}