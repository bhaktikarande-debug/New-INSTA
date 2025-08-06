// lib/models/client_lead_model.dart - ENHANCED WITH BANK REGISTRATION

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

/// Client Lead Model with Stage Timestamps and Bank Registration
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
      relationshipManagerId: relationshipManagerId ?? this.relationshipManagerId,
      relationshipManagerName: relationshipManagerName ?? this.relationshipManagerName,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      leadCreatedAt: leadCreatedAt ?? this.leadCreatedAt,
      emailRegisteredAt: emailRegisteredAt ?? this.emailRegisteredAt,
      panRegisteredAt: panRegisteredAt ?? this.panRegisteredAt,
      bankRegisteredAt: bankRegisteredAt ?? this.bankRegisteredAt,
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
      updatedAt: now,
      emailRegisteredAt: newStatus == LeadStatus.emailVerified 
          ? (emailRegisteredAt ?? now) 
          : emailRegisteredAt,
      panRegisteredAt: (newStatus == LeadStatus.panVerified || newStatus == LeadStatus.bankRegistered || newStatus == LeadStatus.inProgress)
          ? (panRegisteredAt ?? now)
          : panRegisteredAt,
      bankRegisteredAt: (newStatus == LeadStatus.bankRegistered || newStatus == LeadStatus.inProgress)
          ? (bankRegisteredAt ?? now)
          : bankRegisteredAt,
      documentsUploadedAt: newStatus == LeadStatus.documentsUploaded
          ? (documentsUploadedAt ?? now)
          : documentsUploadedAt,
      esignCompletedAt: newStatus == LeadStatus.esignCompleted
          ? (esignCompletedAt ?? now)
          : esignCompletedAt,
      approvedAt: newStatus == LeadStatus.approved
          ? (approvedAt ?? now)
          : approvedAt,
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
    };
  }

  /// Create from JSON (database response)
  factory ClientLead.fromJson(Map<String, dynamic> json) {
    return ClientLead(
      id: json['id'] as String,
      mobileNumber: json['mobile_number'] as String,
      relationshipType: RelationshipType.fromString(json['relationship_type'] as String),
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
          ? SettlementFrequency.fromString(json['settlement_frequency'] as String)
          : null,
      pennyDropStatus: json['penny_drop_status'] != null 
          ? PennyDropStatus.fromString(json['penny_drop_status'] as String)
          : null,
      pennyDropAttempts: json['penny_drop_attempts'] as int?,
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
      final lastFour = bankAccountNumber!.substring(bankAccountNumber!.length - 4);
      final masked = 'X' * (bankAccountNumber!.length - 4);
      return '$masked$lastFour';
    }
    return bankAccountNumber!;
  }

  /// Check if lead is complete
  bool get isComplete {
    return leadStatus == LeadStatus.approved || leadStatus == LeadStatus.converted;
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
           leadStatus == LeadStatus.panVerified;
  }

  /// Get completion percentage based on completed stages
  double get completionPercentage {
    double percentage = 0.0;
    
    if (leadCreatedAt != null) percentage += 14.28;
    if (emailRegisteredAt != null) percentage += 14.28;
    if (panRegisteredAt != null) percentage += 14.28;
    if (bankRegisteredAt != null) percentage += 14.28;
    if (documentsUploadedAt != null) percentage += 14.28;
    if (esignCompletedAt != null) percentage += 14.28;
    if (convertedAt != null) percentage += 14.32;
    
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
      ];

  @override
  String toString() {
    return 'ClientLead{id: $id, mobile: $mobileNumber, status: ${leadStatus.displayName}, stage: $stageDescription, cvl: ${cvlKraMode?.shortDisplay ?? "N/A"}, bank: ${bankAccountNumber != null ? "Registered" : "Not Registered"}}';
  }
}