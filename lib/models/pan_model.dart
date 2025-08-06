// lib/models/pan_model.dart - COMPLETE PAN MODEL

import 'package:equatable/equatable.dart';

/// PAN Details Model - Represents extracted PAN information
class PanDetails extends Equatable {
  final String panNumber;
  final String name;
  final String dateOfBirth;
  final String? fatherName;
  final String? category;
  final String? assesseeStatus;

  const PanDetails({
    required this.panNumber,
    required this.name,
    required this.dateOfBirth,
    this.fatherName,
    this.category,
    this.assesseeStatus,
  });

  /// Create from API response
  factory PanDetails.fromApiResponse(Map<String, dynamic> json) {
    return PanDetails(
      panNumber: json['pan_number'] as String,
      name: json['name'] as String,
      dateOfBirth: json['date_of_birth'] as String,
      fatherName: json['father_name'] as String?,
      category: json['category'] as String?,
      assesseeStatus: json['assessee_status'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'pan_number': panNumber,
      'name': name,
      'date_of_birth': dateOfBirth,
      'father_name': fatherName,
      'category': category,
      'assessee_status': assesseeStatus,
    };
  }

  /// Formatted display name
  String get displayName {
    return name.split(' ').map((word) => 
        word.length > 1 
            ? '${word[0]}${word.substring(1).toLowerCase()}'
            : word
    ).join(' ');
  }

  /// Check if person is likely to be minor based on DOB
  bool get isLikelyMinor {
    try {
      final parts = dateOfBirth.split('/');
      if (parts.length != 3) return false;
      
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      
      final birthDate = DateTime(year, month, day);
      final now = DateTime.now();
      final age = now.difference(birthDate).inDays / 365.25;
      
      return age < 18;
    } catch (e) {
      return false;
    }
  }

  /// Get age based on DOB
  int get age {
    try {
      final parts = dateOfBirth.split('/');
      if (parts.length != 3) return 0;
      
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      
      final birthDate = DateTime(year, month, day);
      final now = DateTime.now();
      final age = now.difference(birthDate).inDays / 365.25;
      
      return age.floor();
    } catch (e) {
      return 0;
    }
  }

  @override
  List<Object?> get props => [
        panNumber,
        name,
        dateOfBirth,
        fatherName,
        category,
        assesseeStatus,
      ];

  @override
  String toString() {
    return 'PanDetails{panNumber: $panNumber, name: $name, dob: $dateOfBirth}';
  }
}

/// PAN Verification Result
class PanVerificationResult extends Equatable {
  final bool isValid;
  final String? errorMessage;
  final PanDetails? panDetails;
  final Map<String, dynamic>? additionalData;

  const PanVerificationResult({
    required this.isValid,
    this.errorMessage,
    this.panDetails,
    this.additionalData,
  });

  /// Create successful result
  factory PanVerificationResult.success({
    required PanDetails panDetails,
    Map<String, dynamic>? additionalData,
  }) {
    return PanVerificationResult(
      isValid: true,
      panDetails: panDetails,
      additionalData: additionalData,
    );
  }

  /// Create failed result
  factory PanVerificationResult.failure(String errorMessage) {
    return PanVerificationResult(
      isValid: false,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isValid, errorMessage, panDetails, additionalData];
}

/// PAN Status Enumeration
enum PanStatus {
  valid,
  invalid,
  debarred,
  minor,
  duplicate,
  notFound;

  String get displayName {
    switch (this) {
      case PanStatus.valid:
        return 'Valid';
      case PanStatus.invalid:
        return 'Invalid';
      case PanStatus.debarred:
        return 'Debarred';
      case PanStatus.minor:
        return 'Minor';
      case PanStatus.duplicate:
        return 'Duplicate';
      case PanStatus.notFound:
        return 'Not Found';
    }
  }

  bool get isValid => this == PanStatus.valid;
  bool get hasIssue => this != PanStatus.valid;
}