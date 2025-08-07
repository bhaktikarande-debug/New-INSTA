// lib/models/client_lead_model.dart - ENHANCED WITH BASIC DETAILS

import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'relationship_type.dart';
import '../blocs/pan_verification/pan_verification_state.dart' show CvlKraMode;

/// Lead Status Enumeration with Display Names
enum LeadStatus {
  pending('pending', 'Lead Created'),
  emailVerified('emailVerified', 'Email Registered'),
  panVerified('panVerified', 'Pan Registered'),
  bankRegistered('bankRegistered', 'Bank Registered'),
  basicDetailsCompleted('basicDetailsCompleted', 'Basic Details Completed'),
  inProgress('inProgress', 'Documents in Progress'),
  documentsUploaded('documentsUploaded', 'Documents Uploaded'),
  esignCompleted('esignCompleted', 'E-sign Completed'),
  approved('approved', 'Approved'),
  converted('converted', 'Converted'),
  rejected('rejected', 'Rejected'),
  deleted('deleted', 'Deleted');

  const LeadStatus(this.name, this.displayName);

  final String name;
  final String displayName;

  static LeadStatus fromString(String name) {
    return LeadStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => LeadStatus.pending,
    );
  }
}

/// Settlement Frequency Enumeration
enum SettlementFrequency {
  quarterly('quarterly', 'Quarterly'),
  monthly('monthly', 'Monthly'),
  billToBill('billToBill', 'Bill to Bill');

  const SettlementFrequency(this.name, this.displayName);

  final String name;
  final String displayName;

  static SettlementFrequency fromString(String name) {
    return SettlementFrequency.values.firstWhere(
      (frequency) => frequency.name == name,
      orElse: () => SettlementFrequency.quarterly,
    );
  }
}

/// Penny Drop Status Enumeration
enum PennyDropStatus {
  pending('pending', 'Pending'),
  inProgress('inProgress', 'In Progress'),
  success('success', 'Success'),
  failed('failed', 'Failed'),
  maxAttemptsReached('maxAttemptsReached', 'Max Attempts Reached');

  const PennyDropStatus(this.name, this.displayName);

  final String name;
  final String displayName;

  static PennyDropStatus fromString(String name) {
    return PennyDropStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => PennyDropStatus.pending,
    );
  }
}

/// Gender Enumeration
enum Gender {
  male('male', 'Male'),
  female('female', 'Female'),
  other('other', 'Other');

  const Gender(this.name, this.displayName);

  final String name;
  final String displayName;

  static Gender fromString(String name) {
    return Gender.values.firstWhere(
      (gender) => gender.name == name,
      orElse: () => Gender.male,
    );
  }
}

/// Marital Status Enumeration
enum MaritalStatus {
  single('single', 'Single'),
  married('married', 'Married'),
  divorced('divorced', 'Divorced'),
  widowed('widowed', 'Widowed');

  const MaritalStatus(this.name, this.displayName);

  final String name;
  final String displayName;

  static MaritalStatus fromString(String name) {
    return MaritalStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => MaritalStatus.single,
    );
  }
}

/// Trading Experience Enumeration
enum TradingExperience {
  none('none', 'No Experience'),
  beginner('beginner', '< 1 Year'),
  intermediate('intermediate', '1-3 Years'),
  experienced('experienced', '3-5 Years'),
  expert('expert', '> 5 Years');

  const TradingExperience(this.name, this.displayName);

  final String name;
  final String displayName;

  static TradingExperience fromString(String name) {
    return TradingExperience.values.firstWhere(
      (experience) => experience.name == name,
      orElse: () => TradingExperience.none,
    );
  }
}

/// Annual Income Enumeration
enum AnnualIncome {
  below1lakh('below1lakh', '< ₹1 Lakh'),
  oneToThree('oneToThree', '₹1-3 Lakhs'),
  threeToFive('threeToFive', '₹3-5 Lakhs'),
  fiveToTen('fiveToTen', '₹5-10 Lakhs'),
  tenToTwenty('tenToTwenty', '₹10-20 Lakhs'),
  twentyToFifty('twentyToFifty', '₹20-50 Lakhs'),
  aboveFifty('aboveFifty', '> ₹50 Lakhs');

  const AnnualIncome(this.name, this.displayName);

  final String name;
  final String displayName;

  static AnnualIncome fromString(String name) {
    return AnnualIncome.values.firstWhere(
      (income) => income.name == name,
      orElse: () => AnnualIncome.below1lakh,
    );
  }
}

/// Source of Income Enumeration
enum SourceOfIncome {
  salaried('salaried', 'Salaried'),
  business('business', 'Business'),
  professional('professional', 'Professional'),
  agriculture('agriculture', 'Agriculture'),
  housewife('housewife', 'Housewife'),
  student('student', 'Student'),
  retired('retired', 'Retired'),
  other('other', 'Other');

  const SourceOfIncome(this.name, this.displayName);

  final String name;
  final String displayName;

  static SourceOfIncome fromString(String name) {
    return SourceOfIncome.values.firstWhere(
      (source) => source.name == name,
      orElse: () => SourceOfIncome.salaried,
    );
  }
}

/// Education Enumeration
enum Education {
  highSchool('highSchool', 'High School'),
  graduate('graduate', 'Graduate'),
  postGraduate('postGraduate', 'Post Graduate'),
  professional('professional', 'Professional'),
  doctorate('doctorate', 'Doctorate'),
  other('other', 'Other');

  const Education(this.name, this.displayName);

  final String name;
  final String displayName;

  static Education fromString(String name) {
    return Education.values.firstWhere(
      (education) => education.name == name,
      orElse: () => Education.graduate,
    );
  }
}

/// Client Lead Model with Basic Details
class ClientLead extends Equatable {
  final String id;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String? emailAddress;
  final String? fullName;
  final String? panNumber;
  final String? dateOfBirth;
  final LeadStatus leadStatus;
  final String? relationshipManagerId;
  final String? relationshipManagerName;
  final String? notes;

  // Core timestamps
  final DateTime createdAt;
  final DateTime updatedAt;

  // Stage-specific timestamps
  final DateTime? leadCreatedAt;
  final DateTime? emailRegisteredAt;
  final DateTime? panRegisteredAt;
  final DateTime? bankRegisteredAt;
  final DateTime? basicDetailsCompletedAt;
  final DateTime? documentsUploadedAt;
  final DateTime? esignCompletedAt;
  final DateTime? approvedAt;
  final DateTime? convertedAt;

  // CVL KRA Mode
  final CvlKraMode? cvlKraMode;

  // Bank Registration Fields
  final String? bankAccountNumber;
  final String? ifscCode;
  final String? bankName;
  final SettlementFrequency? settlementFrequency;
  final PennyDropStatus? pennyDropStatus;
  final int? pennyDropAttempts;

  // Basic Details Fields - NEW
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final Gender? gender;
  final String? motherName;
  final MaritalStatus? maritalStatus;
  final String? aadhaarLast4;
  final bool? politicalExposed;
  final TradingExperience? tradingExperience;
  final AnnualIncome? annualIncome;
  final SourceOfIncome? sourceOfIncome;
  final Education? education;

  const ClientLead({
    required this.id,
    required this.mobileNumber,
    required this.relationshipType,
    this.emailAddress,
    this.fullName,
    this.panNumber,
    this.dateOfBirth,
    required this.leadStatus,
    this.relationshipManagerId,
    this.relationshipManagerName,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.leadCreatedAt,
    this.emailRegisteredAt,
    this.panRegisteredAt,
    this.bankRegisteredAt,
    this.basicDetailsCompletedAt,
    this.documentsUploadedAt,
    this.esignCompletedAt,
    this.approvedAt,
    this.convertedAt,
    this.cvlKraMode,
    this.bankAccountNumber,
    this.ifscCode,
    this.bankName,
    this.settlementFrequency,
    this.pennyDropStatus,
    this.pennyDropAttempts,
    this.firstName,
    this.middleName,
    this.lastName,
    this.gender,
    this.motherName,
    this.maritalStatus,
    this.aadhaarLast4,
    this.politicalExposed,
    this.tradingExperience,
    this.annualIncome,
    this.sourceOfIncome,
    this.education,
  });

  /// Create new client lead with automatic timestamps
  factory ClientLead.createNew({
    required String mobileNumber,
    required RelationshipType relationshipType,
    String? relationshipManagerId,
    String? relationshipManagerName,
    String? notes,
  }) {
    final now = DateTime.now();
    return ClientLead(
      id: const Uuid().v4(),
      mobileNumber: mobileNumber,
      relationshipType: relationshipType,
      leadStatus: LeadStatus.pending,
      relationshipManagerId: relationshipManagerId,
      relationshipManagerName: relationshipManagerName,
      notes: notes,
      createdAt: now,
      updatedAt: now,
      leadCreatedAt: now,
    );
  }

  /// Get the most recent stage timestamp for display
  DateTime get mostRecentStageTimestamp {
    final timestamps = [
      convertedAt,
      approvedAt,
      esignCompletedAt,
      documentsUploadedAt,
      basicDetailsCompletedAt,
      bankRegisteredAt,
      panRegisteredAt,
      emailRegisteredAt,
      leadCreatedAt,
    ].where((timestamp) => timestamp != null).cast<DateTime>();

    if (timestamps.isNotEmpty) {
      return timestamps.reduce((a, b) => a.isAfter(b) ? a : b);
    }
    return updatedAt;
  }

  /// Get stage description for the most recent timestamp
  String get stageDescription {
    final mostRecent = mostRecentStageTimestamp;
    if (convertedAt == mostRecent) return 'Converted';
    if (approvedAt == mostRecent) return 'Approved';
    if (esignCompletedAt == mostRecent) return 'E-sign Completed';
    if (documentsUploadedAt == mostRecent) return 'Documents Uploaded';
    if (basicDetailsCompletedAt == mostRecent) return 'Basic Details Completed';
    if (bankRegisteredAt == mostRecent) return 'Bank Registered';
    if (panRegisteredAt == mostRecent) return 'PAN Registered';
    if (emailRegisteredAt == mostRecent) return 'Email Registered';
    if (leadCreatedAt == mostRecent) return 'Lead Created';
    return 'Updated';
  }

  /// Copy with method for updating lead
  ClientLead copyWith({
    String? id,
    String? mobileNumber,
    RelationshipType? relationshipType,
    String? emailAddress,
    String? fullName,
    String? panNumber,
    String? dateOfBirth,
    LeadStatus? leadStatus,
    String? relationshipManagerId,
    String? relationshipManagerName,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? leadCreatedAt,
    DateTime? emailRegisteredAt,
    DateTime? panRegisteredAt,
    DateTime? bankRegisteredAt,
    DateTime? basicDetailsCompletedAt,
    DateTime? documentsUploadedAt,
    DateTime? esignCompletedAt,
    DateTime? approvedAt,
    DateTime? convertedAt,
    CvlKraMode? cvlKraMode,
    String? bankAccountNumber,
    String? ifscCode,
    String? bankName,
    SettlementFrequency? settlementFrequency,
    PennyDropStatus? pennyDropStatus,
    int? pennyDropAttempts,
    String? firstName,
    String? middleName,
    String? lastName,
    Gender? gender,
    String? motherName,
    MaritalStatus? maritalStatus,
    String? aadhaarLast4,
    bool? politicalExposed,
    TradingExperience? tradingExperience,
    AnnualIncome? annualIncome,
    SourceOfIncome? sourceOfIncome,
    Education? education,
  }) {
    return ClientLead(
      id: id ?? this.id,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      relationshipType: relationshipType ?? this.relationshipType,
      emailAddress: emailAddress ?? this.emailAddress,
      fullName: fullName ?? this.fullName,
      panNumber: panNumber ?? this.panNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      leadStatus: leadStatus ?? this.leadStatus,
      relationshipManagerId:
          relationshipManagerId ?? this.relationshipManagerId,
      relationshipManagerName:
          relationshipManagerName ?? this.relationshipManagerName,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      leadCreatedAt: leadCreatedAt ?? this.leadCreatedAt,
      emailRegisteredAt: emailRegisteredAt ?? this.emailRegisteredAt,
      panRegisteredAt: panRegisteredAt ?? this.panRegisteredAt,
      bankRegisteredAt: bankRegisteredAt ?? this.bankRegisteredAt,
      basicDetailsCompletedAt:
          basicDetailsCompletedAt ?? this.basicDetailsCompletedAt,
      documentsUploadedAt: documentsUploadedAt ?? this.documentsUploadedAt,
      esignCompletedAt: esignCompletedAt ?? this.esignCompletedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      convertedAt: convertedAt ?? this.convertedAt,
      cvlKraMode: cvlKraMode ?? this.cvlKraMode,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      settlementFrequency: settlementFrequency ?? this.settlementFrequency,
      pennyDropStatus: pennyDropStatus ?? this.pennyDropStatus,
      pennyDropAttempts: pennyDropAttempts ?? this.pennyDropAttempts,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      motherName: motherName ?? this.motherName,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      aadhaarLast4: aadhaarLast4 ?? this.aadhaarLast4,
      politicalExposed: politicalExposed ?? this.politicalExposed,
      tradingExperience: tradingExperience ?? this.tradingExperience,
      annualIncome: annualIncome ?? this.annualIncome,
      sourceOfIncome: sourceOfIncome ?? this.sourceOfIncome,
      education: education ?? this.education,
    );
  }

  /// Copy with stage timestamp update
  ClientLead copyWithStageUpdate({
    required LeadStatus newStatus,
    String? emailAddress,
    String? fullName,
    String? panNumber,
    String? dateOfBirth,
    String? notes,
    CvlKraMode? cvlKraMode,
    String? bankAccountNumber,
    String? ifscCode,
    String? bankName,
    SettlementFrequency? settlementFrequency,
    PennyDropStatus? pennyDropStatus,
    int? pennyDropAttempts,
    String? firstName,
    String? middleName,
    String? lastName,
    Gender? gender,
    String? motherName,
    MaritalStatus? maritalStatus,
    String? aadhaarLast4,
    bool? politicalExposed,
    TradingExperience? tradingExperience,
    AnnualIncome? annualIncome,
    SourceOfIncome? sourceOfIncome,
    Education? education,
  }) {
    final now = DateTime.now();

    return copyWith(
      leadStatus: newStatus,
      emailAddress: emailAddress ?? this.emailAddress,
      fullName: fullName ?? this.fullName,
      panNumber: panNumber ?? this.panNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      notes: notes ?? this.notes,
      cvlKraMode: cvlKraMode ?? this.cvlKraMode,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      settlementFrequency: settlementFrequency ?? this.settlementFrequency,
      pennyDropStatus: pennyDropStatus ?? this.pennyDropStatus,
      pennyDropAttempts: pennyDropAttempts ?? this.pennyDropAttempts,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      motherName: motherName ?? this.motherName,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      aadhaarLast4: aadhaarLast4 ?? this.aadhaarLast4,
      politicalExposed: politicalExposed ?? this.politicalExposed,
      tradingExperience: tradingExperience ?? this.tradingExperience,
      annualIncome: annualIncome ?? this.annualIncome,
      sourceOfIncome: sourceOfIncome ?? this.sourceOfIncome,
      education: education ?? this.education,
      updatedAt: now,
      emailRegisteredAt: newStatus == LeadStatus.emailVerified
          ? (emailRegisteredAt ?? now)
          : emailRegisteredAt,
      panRegisteredAt: (newStatus == LeadStatus.panVerified ||
              newStatus == LeadStatus.bankRegistered ||
              newStatus == LeadStatus.basicDetailsCompleted ||
              newStatus == LeadStatus.inProgress)
          ? (panRegisteredAt ?? now)
          : panRegisteredAt,
      bankRegisteredAt: (newStatus == LeadStatus.bankRegistered ||
              newStatus == LeadStatus.basicDetailsCompleted ||
              newStatus == LeadStatus.inProgress)
          ? (bankRegisteredAt ?? now)
          : bankRegisteredAt,
      basicDetailsCompletedAt: (newStatus == LeadStatus.basicDetailsCompleted ||
              newStatus == LeadStatus.inProgress)
          ? (basicDetailsCompletedAt ?? now)
          : basicDetailsCompletedAt,
      documentsUploadedAt: newStatus == LeadStatus.documentsUploaded
          ? (documentsUploadedAt ?? now)
          : documentsUploadedAt,
      esignCompletedAt: newStatus == LeadStatus.esignCompleted
          ? (esignCompletedAt ?? now)
          : esignCompletedAt,
      approvedAt:
          newStatus == LeadStatus.approved ? (approvedAt ?? now) : approvedAt,
      convertedAt: newStatus == LeadStatus.converted
          ? (convertedAt ?? now)
          : convertedAt,
    );
  }

  /// Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'relationship_type': relationshipType.name,
      'email_address': emailAddress,
      'full_name': fullName,
      'pan_number': panNumber,
      'date_of_birth': dateOfBirth,
      'lead_status': leadStatus.name,
      'relationship_manager_id': relationshipManagerId,
      'relationship_manager_name': relationshipManagerName,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'lead_created_at': leadCreatedAt?.toIso8601String(),
      'email_registered_at': emailRegisteredAt?.toIso8601String(),
      'pan_registered_at': panRegisteredAt?.toIso8601String(),
      'bank_registered_at': bankRegisteredAt?.toIso8601String(),
      'basic_details_completed_at': basicDetailsCompletedAt?.toIso8601String(),
      'documents_uploaded_at': documentsUploadedAt?.toIso8601String(),
      'esign_completed_at': esignCompletedAt?.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
      'converted_at': convertedAt?.toIso8601String(),
      'cvl_kra_mode': cvlKraMode?.name,
      'bank_account_number': bankAccountNumber,
      'ifsc_code': ifscCode,
      'bank_name': bankName,
      'settlement_frequency': settlementFrequency?.name,
      'penny_drop_status': pennyDropStatus?.name,
      'penny_drop_attempts': pennyDropAttempts,
      // Basic Details JSON
      'first_name': firstName,
      'middle_name': middleName,
      'last_name': lastName,
      'gender': gender?.name,
      'mother_name': motherName,
      'marital_status': maritalStatus?.name,
      'aadhaar_last_4': aadhaarLast4,
      'political_exposed': politicalExposed,
      'trading_experience': tradingExperience?.name,
      'annual_income': annualIncome?.name,
      'source_of_income': sourceOfIncome?.name,
      'education': education?.name,
    };
  }

  /// Create from JSON (database response)
  factory ClientLead.fromJson(Map<String, dynamic> json) {
    return ClientLead(
      id: json['id'] as String,
      mobileNumber: json['mobile_number'] as String,
      relationshipType:
          RelationshipType.fromString(json['relationship_type'] as String),
      emailAddress: json['email_address'] as String?,
      fullName: json['full_name'] as String?,
      panNumber: json['pan_number'] as String?,
      dateOfBirth: json['date_of_birth'] as String?,
      leadStatus: LeadStatus.fromString(json['lead_status'] as String),
      relationshipManagerId: json['relationship_manager_id'] as String?,
      relationshipManagerName: json['relationship_manager_name'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      leadCreatedAt: json['lead_created_at'] != null
          ? DateTime.parse(json['lead_created_at'] as String)
          : null,
      emailRegisteredAt: json['email_registered_at'] != null
          ? DateTime.parse(json['email_registered_at'] as String)
          : null,
      panRegisteredAt: json['pan_registered_at'] != null
          ? DateTime.parse(json['pan_registered_at'] as String)
          : null,
      bankRegisteredAt: json['bank_registered_at'] != null
          ? DateTime.parse(json['bank_registered_at'] as String)
          : null,
      basicDetailsCompletedAt: json['basic_details_completed_at'] != null
          ? DateTime.parse(json['basic_details_completed_at'] as String)
          : null,
      documentsUploadedAt: json['documents_uploaded_at'] != null
          ? DateTime.parse(json['documents_uploaded_at'] as String)
          : null,
      esignCompletedAt: json['esign_completed_at'] != null
          ? DateTime.parse(json['esign_completed_at'] as String)
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      convertedAt: json['converted_at'] != null
          ? DateTime.parse(json['converted_at'] as String)
          : null,
      cvlKraMode: json['cvl_kra_mode'] != null
          ? CvlKraMode.fromString(json['cvl_kra_mode'] as String)
          : null,
      bankAccountNumber: json['bank_account_number'] as String?,
      ifscCode: json['ifsc_code'] as String?,
      bankName: json['bank_name'] as String?,
      settlementFrequency: json['settlement_frequency'] != null
          ? SettlementFrequency.fromString(
              json['settlement_frequency'] as String)
          : null,
      pennyDropStatus: json['penny_drop_status'] != null
          ? PennyDropStatus.fromString(json['penny_drop_status'] as String)
          : null,
      pennyDropAttempts: json['penny_drop_attempts'] as int?,
      // Basic Details from JSON
      firstName: json['first_name'] as String?,
      middleName: json['middle_name'] as String?,
      lastName: json['last_name'] as String?,
      gender: json['gender'] != null
          ? Gender.fromString(json['gender'] as String)
          : null,
      motherName: json['mother_name'] as String?,
      maritalStatus: json['marital_status'] != null
          ? MaritalStatus.fromString(json['marital_status'] as String)
          : null,
      aadhaarLast4: json['aadhaar_last_4'] as String?,
      politicalExposed: json['political_exposed'] as bool?,
      tradingExperience: json['trading_experience'] != null
          ? TradingExperience.fromString(json['trading_experience'].toString())
          : null,
      annualIncome: json['annual_income'] != null
          ? AnnualIncome.fromString(json['annual_income'].toString())
          : null,
      sourceOfIncome: json['source_of_income'] != null
          ? SourceOfIncome.fromString(json['source_of_income'].toString())
          : null,
      education: json['education'] != null
          ? Education.fromString(json['education'].toString())
          : null,
    );
  }

  /// Formatted mobile number with +91 prefix
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Formatted bank account number for display
  String get formattedBankAccount {
    if (bankAccountNumber == null || bankAccountNumber!.isEmpty) {
      return 'Not provided';
    }
    if (bankAccountNumber!.length > 4) {
      final lastFour =
          bankAccountNumber!.substring(bankAccountNumber!.length - 4);
      final masked = 'X' * (bankAccountNumber!.length - 4);
      return '$masked$lastFour';
    }
    return bankAccountNumber!;
  }

  /// Get full name from individual name components
  String get constructedFullName {
    final nameParts = <String>[];
    if (firstName != null && firstName!.isNotEmpty) nameParts.add(firstName!);
    if (middleName != null && middleName!.isNotEmpty)
      nameParts.add(middleName!);
    if (lastName != null && lastName!.isNotEmpty) nameParts.add(lastName!);
    return nameParts.join(' ');
  }

  /// Check if lead is complete
  bool get isComplete {
    return leadStatus == LeadStatus.approved ||
        leadStatus == LeadStatus.converted;
  }

  /// Check if lead is in progress
  bool get isInProgress {
    return leadStatus == LeadStatus.inProgress ||
        leadStatus == LeadStatus.documentsUploaded ||
        leadStatus == LeadStatus.esignCompleted;
  }

  /// Check if lead needs action
  bool get needsAction {
    return leadStatus == LeadStatus.pending ||
        leadStatus == LeadStatus.emailVerified ||
        leadStatus == LeadStatus.panVerified ||
        leadStatus == LeadStatus.bankRegistered;
  }

  /// Get completion percentage based on completed stages
  double get completionPercentage {
    double percentage = 0.0;

    if (leadCreatedAt != null) percentage += 12.5;
    if (emailRegisteredAt != null) percentage += 12.5;
    if (panRegisteredAt != null) percentage += 12.5;
    if (bankRegisteredAt != null) percentage += 12.5;
    if (basicDetailsCompletedAt != null) percentage += 12.5;
    if (documentsUploadedAt != null) percentage += 12.5;
    if (esignCompletedAt != null) percentage += 12.5;
    if (convertedAt != null) percentage += 12.5;

    return percentage;
  }

  @override
  List<Object?> get props => [
        id,
        mobileNumber,
        relationshipType,
        emailAddress,
        fullName,
        panNumber,
        dateOfBirth,
        leadStatus,
        relationshipManagerId,
        relationshipManagerName,
        notes,
        createdAt,
        updatedAt,
        leadCreatedAt,
        emailRegisteredAt,
        panRegisteredAt,
        bankRegisteredAt,
        basicDetailsCompletedAt,
        documentsUploadedAt,
        esignCompletedAt,
        approvedAt,
        convertedAt,
        cvlKraMode,
        bankAccountNumber,
        ifscCode,
        bankName,
        settlementFrequency,
        pennyDropStatus,
        pennyDropAttempts,
        firstName,
        middleName,
        lastName,
        gender,
        motherName,
        maritalStatus,
        aadhaarLast4,
        politicalExposed,
        tradingExperience,
        annualIncome,
        sourceOfIncome,
        education,
      ];

  @override
  String toString() {
    return 'ClientLead{id: $id, mobile: $mobileNumber, status: ${leadStatus.displayName}, stage: $stageDescription, cvl: ${cvlKraMode?.shortDisplay ?? "N/A"}, bank: ${bankAccountNumber != null ? "Registered" : "Not Registered"}, basicDetails: ${basicDetailsCompletedAt != null ? "Completed" : "Pending"}}';
  }
}
