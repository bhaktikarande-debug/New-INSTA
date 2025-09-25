// lib/models/client_lead_model.dart - ENHANCED WITH USER CONTEXT + CLIENT PREVIEW STAGE + ADDRESS & CONTRACT NOTE + ROLE MAPPING

import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'relationship_type.dart';
import '../blocs/pan_verification/pan_verification_state.dart' show CvlKraMode;

/// Lead Status Enumeration with Display Names - UPDATED WITH CLIENT PREVIEW
enum LeadStatus {
  pending('pending', 'Lead Created'),
  emailVerified('emailVerified', 'Email Registered'),
  panVerified('panVerified', 'Pan Registered'),
  bankRegistered('bankRegistered', 'Bank Registered'),
  basicDetailsCompleted('basicDetailsCompleted', 'Basic Details Completed'),
  nominationCompleted('nominationCompleted', 'Nomination Completed'),
  nomineesRegistered('nomineesRegistered', 'Nominees Registered'),
  segmentSelected('segmentSelected', 'Segment Selected'),
  previewCompleted('previewCompleted', 'Preview Completed'),
  inProgress('inProgress', 'Documents in Progress'),
  documentsUploaded('documentsUploaded', 'Documents Uploaded'),
  clientPreview('clientPreview', 'Client Preview'), // NEW STAGE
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

/// DP Type Enumeration
enum DpType {
  cdsl('cdsl', 'CDSL (Default)'),
  nsdl('nsdl', 'NSDL');

  const DpType(this.name, this.displayName);

  final String name;
  final String displayName;

  static DpType fromString(String name) {
    return DpType.values.firstWhere(
      (type) => type.name == name,
      orElse: () => DpType.cdsl,
    );
  }
}

/// Trading Segment Enumeration - UPDATED WITH SEBI MTF
enum TradingSegment {
  cash('cash', 'Cash'),
  mutualFunds('mutualFunds', 'Mutual Funds'),
  slm('slm', 'SLM'),
  ddpi('ddpi', 'DDPI'),
  commodity('commodity', 'Commodity'),
  currency('currency', 'Currency'),
  equityFno('equityFno', 'Equity F&O'),
  sebiMtf('sebiMtf', 'SEBI MTF'); // NEW

  const TradingSegment(this.name, this.displayName);

  final String name;
  final String displayName;

  static TradingSegment fromString(String name) {
    return TradingSegment.values.firstWhere(
      (segment) => segment.name == name,
      orElse: () => TradingSegment.cash,
    );
  }

  static List<TradingSegment> get defaultSegments => [
        TradingSegment.cash,
        TradingSegment.mutualFunds,
        TradingSegment.slm,
        TradingSegment.ddpi,
      ];

  static List<TradingSegment> get derivativeSegments => [
        TradingSegment.commodity,
        TradingSegment.currency,
        TradingSegment.equityFno,
      ];

  static List<TradingSegment> get mtfSegments => [
        TradingSegment.sebiMtf, // NEW
      ];
}

/// Brokerage Plan Enumeration
enum BrokeragePlan {
  premium('premium', 'Premium Plan'),
  standard('standard', 'Standard Plan'),
  basic('basic', 'Basic Plan');

  const BrokeragePlan(this.name, this.displayName);

  final String name;
  final String displayName;

  static BrokeragePlan fromString(String name) {
    return BrokeragePlan.values.firstWhere(
      (plan) => plan.name == name,
      orElse: () => BrokeragePlan.standard,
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
  married('married', 'Married');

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

/// Nomination Status Enumeration
enum NominationStatus {
  optedOut('optedOut', 'Opted Out'),
  optedIn('optedIn', 'Opted In');

  const NominationStatus(this.name, this.displayName);

  final String name;
  final String displayName;

  static NominationStatus fromString(String name) {
    return NominationStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => NominationStatus.optedOut,
    );
  }
}

/// DP Statement Display Option Enumeration
enum DpStatementDisplay {
  showNames('showNames', 'Show Nominee Names'),
  showOptInOnly('showOptInOnly', 'Show "Nominee Opt In - Yes"');

  const DpStatementDisplay(this.name, this.displayName);

  final String name;
  final String displayName;

  static DpStatementDisplay fromString(String name) {
    return DpStatementDisplay.values.firstWhere(
      (option) => option.name == name,
      orElse: () => DpStatementDisplay.showOptInOnly,
    );
  }
}

/// Contract Note Mode Enumeration - NEW
enum ContractNoteMode {
  electronic('electronic', 'Electronic'),
  physical('physical', 'Physical');

  const ContractNoteMode(this.name, this.displayName);

  final String name;
  final String displayName;

  static ContractNoteMode fromString(String name) {
    return ContractNoteMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ContractNoteMode.electronic,
    );
  }
}

/// Client Lead Model with User Context + Client Preview Support + Address & Contract Note + Role Mapping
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

  // User Context Fields (Lead Creator)
  final String? userId;
  final String? employeeCode;
  final String? rmName;
  final String? rmRole;
  final String? businessType;
  final String? branchLocation;
  final String? vertical;

  // ⭐ NEW: Role Mapping Fields - Lead Team Assignment
  final String? mappedDealerId;
  final String? mappedDealerName;
  final String? mappedDealerEmployeeCode;
  final String? mappedSalesPersonId;
  final String? mappedSalesPersonName;
  final String? mappedSalesPersonEmployeeCode;
  final String? mappedBranchCode;
  final String? mappedBranchName;
  final String? mappingReason;

  // Core timestamps
  final DateTime createdAt;
  final DateTime updatedAt;

  // Stage-specific timestamps - UPDATED WITH CLIENT PREVIEW
  final DateTime? leadCreatedAt;
  final DateTime? emailRegisteredAt;
  final DateTime? panRegisteredAt;
  final DateTime? bankRegisteredAt;
  final DateTime? basicDetailsCompletedAt;
  final DateTime? nominationCompletedAt;
  final DateTime? nomineesRegisteredAt;
  final DateTime? segmentSelectedAt;
  final DateTime? previewCompletedAt;
  final DateTime? documentsUploadedAt;
  final DateTime? clientPreviewAt; // NEW TIMESTAMP
  final DateTime? esignCompletedAt;
  final DateTime? approvedAt;
  final DateTime? convertedAt;

  // CVL KRA Mode
  final CvlKraMode? cvlKraMode;

  // Address Fields
  final String? cvlKraAddress; // CVL KRA address
  final String? digilockerAddress; // DIGILOCKER address

  // Bank Registration Fields
  final String? bankAccountNumber;
  final String? ifscCode;
  final String? bankName;
  final SettlementFrequency? settlementFrequency;
  final PennyDropStatus? pennyDropStatus;
  final int? pennyDropAttempts;

  // Basic Details Fields
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final Gender? gender;
  final String? motherName;
  final MaritalStatus? maritalStatus;
  final bool? politicalExposed;
  final TradingExperience? tradingExperience;
  final AnnualIncome? annualIncome;
  final SourceOfIncome? sourceOfIncome;
  final Education? education;

  // Contract Note Field
  final String? contractNoteMode; // Electronic/Physical

  // Nomination Fields
  final NominationStatus? nominationStatus;
  final DpStatementDisplay? dpStatementDisplay;
  final int? totalNominees;
  final double? totalNominationPercentage;

  // Segment Selection Fields - UPDATED WITH DP TARIFF AND SEBI MTF
  final DpType? dpType;
  final String? dpTariff; // NEW
  final List<String>? selectedSegments;
  final bool? derivativeSegmentsSelected;
  final bool? sebiMtfSelected; // NEW
  final double? sebiMtfRate; // NEW
  final String? aiRecommendedBrokerage;
  final String? selectedBrokerage;
  final bool? incomeProofRequired;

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
    // User Context Fields
    this.userId,
    this.employeeCode,
    this.rmName,
    this.rmRole,
    this.businessType,
    this.branchLocation,
    this.vertical,
    // ⭐ NEW: Role Mapping Fields
    this.mappedDealerId,
    this.mappedDealerName,
    this.mappedDealerEmployeeCode,
    this.mappedSalesPersonId,
    this.mappedSalesPersonName,
    this.mappedSalesPersonEmployeeCode,
    this.mappedBranchCode,
    this.mappedBranchName,
    this.mappingReason,
    required this.createdAt,
    required this.updatedAt,
    this.leadCreatedAt,
    this.emailRegisteredAt,
    this.panRegisteredAt,
    this.bankRegisteredAt,
    this.basicDetailsCompletedAt,
    this.nominationCompletedAt,
    this.nomineesRegisteredAt,
    this.segmentSelectedAt,
    this.previewCompletedAt,
    this.documentsUploadedAt,
    this.clientPreviewAt, // NEW FIELD
    this.esignCompletedAt,
    this.approvedAt,
    this.convertedAt,
    this.cvlKraMode,
    this.cvlKraAddress, // NEW FIELD
    this.digilockerAddress, // NEW FIELD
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
    this.politicalExposed,
    this.tradingExperience,
    this.annualIncome,
    this.sourceOfIncome,
    this.education,
    this.contractNoteMode, // NEW FIELD
    this.nominationStatus,
    this.dpStatementDisplay,
    this.totalNominees,
    this.totalNominationPercentage,
    this.dpType,
    this.dpTariff,
    this.selectedSegments,
    this.derivativeSegmentsSelected,
    this.sebiMtfSelected,
    this.sebiMtfRate,
    this.aiRecommendedBrokerage,
    this.selectedBrokerage,
    this.incomeProofRequired,
  });

  /// Create new client lead with automatic timestamps and user context + role mapping
  factory ClientLead.createNewWithUserAndRoleMapping({
    required String mobileNumber,
    required RelationshipType relationshipType,
    String? relationshipManagerId,
    String? relationshipManagerName,
    String? notes,
    // User Context Parameters
    String? userId,
    String? employeeCode,
    String? rmName,
    String? rmRole,
    String? businessType,
    String? branchLocation,
    String? vertical,
    // ⭐ NEW: Role Mapping Parameters
    String? mappedDealerId,
    String? mappedDealerName,
    String? mappedDealerEmployeeCode,
    String? mappedSalesPersonId,
    String? mappedSalesPersonName,
    String? mappedSalesPersonEmployeeCode,
    String? mappedBranchCode,
    String? mappedBranchName,
    String? mappingReason,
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
      // User Context
      userId: userId,
      employeeCode: employeeCode,
      rmName: rmName,
      rmRole: rmRole,
      businessType: businessType,
      branchLocation: branchLocation,
      vertical: vertical,
      // ⭐ NEW: Role Mapping
      mappedDealerId: mappedDealerId,
      mappedDealerName: mappedDealerName,
      mappedDealerEmployeeCode: mappedDealerEmployeeCode,
      mappedSalesPersonId: mappedSalesPersonId,
      mappedSalesPersonName: mappedSalesPersonName,
      mappedSalesPersonEmployeeCode: mappedSalesPersonEmployeeCode,
      mappedBranchCode: mappedBranchCode,
      mappedBranchName: mappedBranchName,
      mappingReason: mappingReason,
      createdAt: now,
      updatedAt: now,
      leadCreatedAt: now,
      contractNoteMode: 'Electronic', // Default to Electronic
    );
  }

  /// Create new client lead with automatic timestamps and user context (backward compatibility)
  factory ClientLead.createNewWithUser({
    required String mobileNumber,
    required RelationshipType relationshipType,
    String? relationshipManagerId,
    String? relationshipManagerName,
    String? notes,
    // User Context Parameters
    String? userId,
    String? employeeCode,
    String? rmName,
    String? rmRole,
    String? businessType,
    String? branchLocation,
    String? vertical,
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
      // User Context
      userId: userId,
      employeeCode: employeeCode,
      rmName: rmName,
      rmRole: rmRole,
      businessType: businessType,
      branchLocation: branchLocation,
      vertical: vertical,
      createdAt: now,
      updatedAt: now,
      leadCreatedAt: now,
      contractNoteMode: 'Electronic', // Default to Electronic
    );
  }

  /// Create new client lead (legacy method for backward compatibility)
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
      contractNoteMode: 'Electronic', // Default to Electronic
    );
  }

  /// Get the most recent stage timestamp for display - UPDATED WITH CLIENT PREVIEW
  DateTime get mostRecentStageTimestamp {
    final timestamps = [
      convertedAt,
      approvedAt,
      esignCompletedAt,
      clientPreviewAt, // NEW TIMESTAMP
      documentsUploadedAt,
      previewCompletedAt,
      segmentSelectedAt,
      nomineesRegisteredAt,
      nominationCompletedAt,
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

  /// Get stage description for the most recent timestamp - UPDATED WITH CLIENT PREVIEW
  String get stageDescription {
    final mostRecent = mostRecentStageTimestamp;
    if (convertedAt == mostRecent) return 'Converted';
    if (approvedAt == mostRecent) return 'Approved';
    if (esignCompletedAt == mostRecent) return 'E-sign Completed';
    if (clientPreviewAt == mostRecent) return 'Client Preview'; // NEW
    if (documentsUploadedAt == mostRecent) return 'Documents Uploaded';
    if (previewCompletedAt == mostRecent) return 'Preview Completed';
    if (segmentSelectedAt == mostRecent) return 'Segment Selected';
    if (nomineesRegisteredAt == mostRecent) return 'Nominees Registered';
    if (nominationCompletedAt == mostRecent) return 'Nomination Completed';
    if (basicDetailsCompletedAt == mostRecent) return 'Basic Details Completed';
    if (bankRegisteredAt == mostRecent) return 'Bank Registered';
    if (panRegisteredAt == mostRecent) return 'PAN Registered';
    if (emailRegisteredAt == mostRecent) return 'Email Registered';
    if (leadCreatedAt == mostRecent) return 'Lead Created';
    return 'Updated';
  }

  /// Get user context display
  String get userContextDisplay {
    if (rmName == null || branchLocation == null || vertical == null) {
      return 'User context not available';
    }
    return '$rmName | $branchLocation | $vertical';
  }

  /// ⭐ NEW: Get role mapping display for dashboard
  String get roleMappingDisplay {
    if (mappedDealerName == null && mappedSalesPersonName == null) {
      return 'No team assigned';
    }
    
    final parts = <String>[];
    if (mappedDealerName != null) {
      parts.add('D: $mappedDealerName');
    }
    if (mappedSalesPersonName != null) {
      parts.add('S: $mappedSalesPersonName');
    }
    
    return parts.join(' | ');
  }

  /// ⭐ NEW: Get detailed team assignment display
  String get teamAssignmentDisplay {
    if (mappedDealerName == null && mappedSalesPersonName == null) {
      return 'Team not assigned';
    }
    
    final result = StringBuffer();
    
    if (mappedBranchName != null) {
      result.writeln('Branch: $mappedBranchName');
    }
    
    if (mappedDealerName != null) {
      result.writeln('Dealer: $mappedDealerName (${mappedDealerEmployeeCode ?? "N/A"})');
    }
    
    if (mappedSalesPersonName != null) {
      result.writeln('Sales: $mappedSalesPersonName (${mappedSalesPersonEmployeeCode ?? "N/A"})');
    }
    
    return result.toString().trim();
  }

  /// Get business type display with color
  String get businessTypeDisplay {
    if (businessType == null) return 'Not specified';
    if (businessType == 'branch') return 'Branch';
    if (businessType == 'franchisee') return 'Franchisee';
    return businessType!;
  }

  /// Get role display
  String get roleDisplay {
    if (rmRole == null) return 'Not specified';
    // Convert from enum name to display name
    switch (rmRole) {
      case 'branchDealer':
        return 'Branch Dealer';
      case 'branchSales':
        return 'Branch Sales';
      case 'branchSalesTrader':
        return 'Branch Sales Trader';
      case 'franchiseeDealer':
        return 'Franchisee Dealer';
      case 'franchiseeSales':
        return 'Franchisee Sales';
      case 'franchiseeSalesTrader':
        return 'Franchisee Sales Trader';
      default:
        return rmRole!;
    }
  }

  /// Get selected segments display text - UPDATED WITH SEBI MTF
  String get segmentsDisplayText {
    if (selectedSegments == null || selectedSegments!.isEmpty) {
      return 'No segments selected';
    }

    final segments = selectedSegments!.map((segmentName) {
      final segment = TradingSegment.fromString(segmentName);
      return segment.displayName;
    }).toList();

    if (segments.length <= 3) {
      return segments.join(', ');
    } else {
      return '${segments.take(2).join(', ')} +${segments.length - 2} more';
    }
  }

  /// Get DP type display text
  String get dpTypeDisplayText {
    return dpType?.displayName ?? 'Not selected';
  }

  /// Get DP tariff display text - NEW
  String get dpTariffDisplayText {
    return dpTariff ?? 'T_30';
  }

  /// Get SEBI MTF rate display text - NEW
  String get sebiMtfRateDisplayText {
    if (sebiMtfSelected == true && sebiMtfRate != null) {
      return '${sebiMtfRate!.toStringAsFixed(1)}%';
    }
    return 'Not applicable';
  }

  /// Formatted mobile number with +91 prefix
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Formatted bank account number for display - FIXED MISSING GETTER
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

  /// Get nomination display text for dashboard
  String get nominationDisplayText {
    if (nominationStatus == null) return 'Pending';
    if (nominationStatus == NominationStatus.optedOut) return 'Opted Out';
    if (nominationStatus == NominationStatus.optedIn) {
      if (totalNominees != null && totalNominees! > 0) {
        return 'Registered ${totalNominees} Nominee${totalNominees! > 1 ? 's' : ''}';
      }
      if (dpStatementDisplay == DpStatementDisplay.showNames) {
        return 'Opted In - Show Names';
      } else {
        return 'Opted In - Yes';
      }
    }
    return 'Pending';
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
        leadStatus == LeadStatus.clientPreview || // NEW
        leadStatus == LeadStatus.esignCompleted;
  }

  /// Check if lead needs action
  bool get needsAction {
    return leadStatus == LeadStatus.pending ||
        leadStatus == LeadStatus.emailVerified ||
        leadStatus == LeadStatus.panVerified ||
        leadStatus == LeadStatus.bankRegistered ||
        leadStatus == LeadStatus.basicDetailsCompleted ||
        leadStatus == LeadStatus.nominationCompleted ||
        leadStatus == LeadStatus.nomineesRegistered;
  }

  /// Get completion percentage based on completed stages - UPDATED WITH CLIENT PREVIEW
  double get completionPercentage {
    double percentage = 0.0;
    final stageCount =
        13.0; // Updated for 13 stages total (added clientPreview)

    if (leadCreatedAt != null) percentage += (100.0 / stageCount);
    if (emailRegisteredAt != null) percentage += (100.0 / stageCount);
    if (panRegisteredAt != null) percentage += (100.0 / stageCount);
    if (bankRegisteredAt != null) percentage += (100.0 / stageCount);
    if (basicDetailsCompletedAt != null) percentage += (100.0 / stageCount);
    if (nominationCompletedAt != null) percentage += (100.0 / stageCount);
    if (nomineesRegisteredAt != null) percentage += (100.0 / stageCount);
    if (segmentSelectedAt != null) percentage += (100.0 / stageCount);
    if (previewCompletedAt != null) percentage += (100.0 / stageCount);
    if (documentsUploadedAt != null) percentage += (100.0 / stageCount);
    if (clientPreviewAt != null) percentage += (100.0 / stageCount); // NEW
    if (esignCompletedAt != null) percentage += (100.0 / stageCount);
    if (convertedAt != null) percentage += (100.0 / stageCount);

    return percentage;
  }

  /// Copy with method for updating lead - UPDATED WITH NEW ROLE MAPPING FIELDS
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
    // User Context Parameters
    String? userId,
    String? employeeCode,
    String? rmName,
    String? rmRole,
    String? businessType,
    String? branchLocation,
    String? vertical,
    // ⭐ NEW: Role Mapping Parameters
    String? mappedDealerId,
    String? mappedDealerName,
    String? mappedDealerEmployeeCode,
    String? mappedSalesPersonId,
    String? mappedSalesPersonName,
    String? mappedSalesPersonEmployeeCode,
    String? mappedBranchCode,
    String? mappedBranchName,
    String? mappingReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? leadCreatedAt,
    DateTime? emailRegisteredAt,
    DateTime? panRegisteredAt,
    DateTime? bankRegisteredAt,
    DateTime? basicDetailsCompletedAt,
    DateTime? nominationCompletedAt,
    DateTime? nomineesRegisteredAt,
    DateTime? segmentSelectedAt,
    DateTime? previewCompletedAt,
    DateTime? documentsUploadedAt,
    DateTime? clientPreviewAt, // NEW PARAMETER
    DateTime? esignCompletedAt,
    DateTime? approvedAt,
    DateTime? convertedAt,
    CvlKraMode? cvlKraMode,
    String? cvlKraAddress, // NEW PARAMETER
    String? digilockerAddress, // NEW PARAMETER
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
    String? contractNoteMode, // NEW PARAMETER
    NominationStatus? nominationStatus,
    DpStatementDisplay? dpStatementDisplay,
    int? totalNominees,
    double? totalNominationPercentage,
    DpType? dpType,
    String? dpTariff,
    List<String>? selectedSegments,
    bool? derivativeSegmentsSelected,
    bool? sebiMtfSelected,
    double? sebiMtfRate,
    String? aiRecommendedBrokerage,
    String? selectedBrokerage,
    bool? incomeProofRequired,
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
      // User Context Fields
      userId: userId ?? this.userId,
      employeeCode: employeeCode ?? this.employeeCode,
      rmName: rmName ?? this.rmName,
      rmRole: rmRole ?? this.rmRole,
      businessType: businessType ?? this.businessType,
      branchLocation: branchLocation ?? this.branchLocation,
      vertical: vertical ?? this.vertical,
      // ⭐ NEW: Role Mapping Fields
      mappedDealerId: mappedDealerId ?? this.mappedDealerId,
      mappedDealerName: mappedDealerName ?? this.mappedDealerName,
      mappedDealerEmployeeCode: mappedDealerEmployeeCode ?? this.mappedDealerEmployeeCode,
      mappedSalesPersonId: mappedSalesPersonId ?? this.mappedSalesPersonId,
      mappedSalesPersonName: mappedSalesPersonName ?? this.mappedSalesPersonName,
      mappedSalesPersonEmployeeCode: mappedSalesPersonEmployeeCode ?? this.mappedSalesPersonEmployeeCode,
      mappedBranchCode: mappedBranchCode ?? this.mappedBranchCode,
      mappedBranchName: mappedBranchName ?? this.mappedBranchName,
      mappingReason: mappingReason ?? this.mappingReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      leadCreatedAt: leadCreatedAt ?? this.leadCreatedAt,
      emailRegisteredAt: emailRegisteredAt ?? this.emailRegisteredAt,
      panRegisteredAt: panRegisteredAt ?? this.panRegisteredAt,
      bankRegisteredAt: bankRegisteredAt ?? this.bankRegisteredAt,
      basicDetailsCompletedAt:
          basicDetailsCompletedAt ?? this.basicDetailsCompletedAt,
      nominationCompletedAt:
          nominationCompletedAt ?? this.nominationCompletedAt,
      nomineesRegisteredAt: nomineesRegisteredAt ?? this.nomineesRegisteredAt,
      segmentSelectedAt: segmentSelectedAt ?? this.segmentSelectedAt,
      previewCompletedAt: previewCompletedAt ?? this.previewCompletedAt,
      documentsUploadedAt: documentsUploadedAt ?? this.documentsUploadedAt,
      clientPreviewAt: clientPreviewAt ?? this.clientPreviewAt, // NEW FIELD
      esignCompletedAt: esignCompletedAt ?? this.esignCompletedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      convertedAt: convertedAt ?? this.convertedAt,
      cvlKraMode: cvlKraMode ?? this.cvlKraMode,
      cvlKraAddress: cvlKraAddress ?? this.cvlKraAddress, // NEW FIELD
      digilockerAddress:
          digilockerAddress ?? this.digilockerAddress, // NEW FIELD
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
      politicalExposed: politicalExposed ?? this.politicalExposed,
      tradingExperience: tradingExperience ?? this.tradingExperience,
      annualIncome: annualIncome ?? this.annualIncome,
      sourceOfIncome: sourceOfIncome ?? this.sourceOfIncome,
      education: education ?? this.education,
      contractNoteMode: contractNoteMode ?? this.contractNoteMode, // NEW FIELD
      nominationStatus: nominationStatus ?? this.nominationStatus,
      dpStatementDisplay: dpStatementDisplay ?? this.dpStatementDisplay,
      totalNominees: totalNominees ?? this.totalNominees,
      totalNominationPercentage:
          totalNominationPercentage ?? this.totalNominationPercentage,
      dpType: dpType ?? this.dpType,
      dpTariff: dpTariff ?? this.dpTariff,
      selectedSegments: selectedSegments ?? this.selectedSegments,
      derivativeSegmentsSelected:
          derivativeSegmentsSelected ?? this.derivativeSegmentsSelected,
      sebiMtfSelected: sebiMtfSelected ?? this.sebiMtfSelected,
      sebiMtfRate: sebiMtfRate ?? this.sebiMtfRate,
      aiRecommendedBrokerage:
          aiRecommendedBrokerage ?? this.aiRecommendedBrokerage,
      selectedBrokerage: selectedBrokerage ?? this.selectedBrokerage,
      incomeProofRequired: incomeProofRequired ?? this.incomeProofRequired,
    );
  }

  /// Copy with stage timestamp update - UPDATED WITH NEW ROLE MAPPING FIELDS
  ClientLead copyWithStageUpdate({
    required LeadStatus newStatus,
    String? emailAddress,
    String? fullName,
    String? panNumber,
    String? dateOfBirth,
    String? notes,
    CvlKraMode? cvlKraMode,
    String? cvlKraAddress, // NEW PARAMETER
    String? digilockerAddress, // NEW PARAMETER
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
    String? contractNoteMode, // NEW PARAMETER
    NominationStatus? nominationStatus,
    DpStatementDisplay? dpStatementDisplay,
    int? totalNominees,
    double? totalNominationPercentage,
    DpType? dpType,
    String? dpTariff,
    List<String>? selectedSegments,
    bool? derivativeSegmentsSelected,
    bool? sebiMtfSelected,
    double? sebiMtfRate,
    String? aiRecommendedBrokerage,
    String? selectedBrokerage,
    bool? incomeProofRequired,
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
      cvlKraAddress: cvlKraAddress ?? this.cvlKraAddress, // NEW FIELD
      digilockerAddress:
          digilockerAddress ?? this.digilockerAddress, // NEW FIELD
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
      politicalExposed: politicalExposed ?? this.politicalExposed,
      tradingExperience: tradingExperience ?? this.tradingExperience,
      annualIncome: annualIncome ?? this.annualIncome,
      sourceOfIncome: sourceOfIncome ?? this.sourceOfIncome,
      education: education ?? this.education,
      contractNoteMode: contractNoteMode ?? this.contractNoteMode, // NEW FIELD
      nominationStatus: nominationStatus ?? this.nominationStatus,
      dpStatementDisplay: dpStatementDisplay ?? this.dpStatementDisplay,
      totalNominees: totalNominees ?? this.totalNominees,
      totalNominationPercentage:
          totalNominationPercentage ?? this.totalNominationPercentage,
      dpType: dpType ?? this.dpType,
      dpTariff: dpTariff ?? this.dpTariff,
      selectedSegments: selectedSegments ?? this.selectedSegments,
      derivativeSegmentsSelected:
          derivativeSegmentsSelected ?? this.derivativeSegmentsSelected,
      sebiMtfSelected: sebiMtfSelected ?? this.sebiMtfSelected,
      sebiMtfRate: sebiMtfRate ?? this.sebiMtfRate,
      aiRecommendedBrokerage:
          aiRecommendedBrokerage ?? this.aiRecommendedBrokerage,
      selectedBrokerage: selectedBrokerage ?? this.selectedBrokerage,
      incomeProofRequired: incomeProofRequired ?? this.incomeProofRequired,
      updatedAt: now,
      emailRegisteredAt: newStatus == LeadStatus.emailVerified
          ? (emailRegisteredAt ?? now)
          : emailRegisteredAt,
      panRegisteredAt: (newStatus == LeadStatus.panVerified ||
              newStatus == LeadStatus.bankRegistered ||
              newStatus == LeadStatus.basicDetailsCompleted ||
              newStatus == LeadStatus.nominationCompleted ||
              newStatus == LeadStatus.nomineesRegistered ||
              newStatus == LeadStatus.segmentSelected ||
              newStatus == LeadStatus.previewCompleted ||
              newStatus == LeadStatus.inProgress ||
              newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (panRegisteredAt ?? now)
          : panRegisteredAt,
      bankRegisteredAt: (newStatus == LeadStatus.bankRegistered ||
              newStatus == LeadStatus.basicDetailsCompleted ||
              newStatus == LeadStatus.nominationCompleted ||
              newStatus == LeadStatus.nomineesRegistered ||
              newStatus == LeadStatus.segmentSelected ||
              newStatus == LeadStatus.previewCompleted ||
              newStatus == LeadStatus.inProgress ||
              newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (bankRegisteredAt ?? now)
          : bankRegisteredAt,
      basicDetailsCompletedAt: (newStatus == LeadStatus.basicDetailsCompleted ||
              newStatus == LeadStatus.nominationCompleted ||
              newStatus == LeadStatus.nomineesRegistered ||
              newStatus == LeadStatus.segmentSelected ||
              newStatus == LeadStatus.previewCompleted ||
              newStatus == LeadStatus.inProgress ||
              newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (basicDetailsCompletedAt ?? now)
          : basicDetailsCompletedAt,
      nominationCompletedAt: (newStatus == LeadStatus.nominationCompleted ||
              newStatus == LeadStatus.nomineesRegistered ||
              newStatus == LeadStatus.segmentSelected ||
              newStatus == LeadStatus.previewCompleted ||
              newStatus == LeadStatus.inProgress ||
              newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (nominationCompletedAt ?? now)
          : nominationCompletedAt,
      nomineesRegisteredAt: (newStatus == LeadStatus.nomineesRegistered ||
              newStatus == LeadStatus.segmentSelected ||
              newStatus == LeadStatus.previewCompleted ||
              newStatus == LeadStatus.inProgress ||
              newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (nomineesRegisteredAt ?? now)
          : nomineesRegisteredAt,
      segmentSelectedAt: (newStatus == LeadStatus.segmentSelected ||
              newStatus == LeadStatus.previewCompleted ||
              newStatus == LeadStatus.inProgress ||
              newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (segmentSelectedAt ?? now)
          : segmentSelectedAt,
      previewCompletedAt: (newStatus == LeadStatus.previewCompleted ||
              newStatus == LeadStatus.inProgress ||
              newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (previewCompletedAt ?? now)
          : previewCompletedAt,
      documentsUploadedAt: (newStatus == LeadStatus.documentsUploaded ||
              newStatus == LeadStatus.clientPreview)
          ? (documentsUploadedAt ?? now)
          : documentsUploadedAt,
      clientPreviewAt:
          newStatus == LeadStatus.clientPreview // NEW TIMESTAMP UPDATE
              ? (clientPreviewAt ?? now)
              : clientPreviewAt,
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

  /// Convert to JSON for database storage - UPDATED WITH NEW ROLE MAPPING FIELDS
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
      // User Context Fields
      'user_id': userId,
      'employee_code': employeeCode,
      'rm_name': rmName,
      'rm_role': rmRole,
      'business_type': businessType,
      'branch_location': branchLocation,
      'vertical': vertical,
      // ⭐ NEW: Role Mapping Fields
      'mapped_dealer_id': mappedDealerId,
      'mapped_dealer_name': mappedDealerName,
      'mapped_dealer_employee_code': mappedDealerEmployeeCode,
      'mapped_sales_person_id': mappedSalesPersonId,
      'mapped_sales_person_name': mappedSalesPersonName,
      'mapped_sales_person_employee_code': mappedSalesPersonEmployeeCode,
      'mapped_branch_code': mappedBranchCode,
      'mapped_branch_name': mappedBranchName,
      'mapping_reason': mappingReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'lead_created_at': leadCreatedAt?.toIso8601String(),
      'email_registered_at': emailRegisteredAt?.toIso8601String(),
      'pan_registered_at': panRegisteredAt?.toIso8601String(),
      'bank_registered_at': bankRegisteredAt?.toIso8601String(),
      'basic_details_completed_at': basicDetailsCompletedAt?.toIso8601String(),
      'nomination_completed_at': nominationCompletedAt?.toIso8601String(),
      'nominees_registered_at': nomineesRegisteredAt?.toIso8601String(),
      'segment_selected_at': segmentSelectedAt?.toIso8601String(),
      'preview_completed_at': previewCompletedAt?.toIso8601String(),
      'documents_uploaded_at': documentsUploadedAt?.toIso8601String(),
      'client_preview_at': clientPreviewAt?.toIso8601String(), // NEW FIELD
      'esign_completed_at': esignCompletedAt?.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
      'converted_at': convertedAt?.toIso8601String(),
      'cvl_kra_mode': cvlKraMode?.name,
      // Address Fields
      'cvl_kra_address': cvlKraAddress,
      'digilocker_address': digilockerAddress,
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
      'political_exposed': politicalExposed,
      'trading_experience': tradingExperience?.name,
      'annual_income': annualIncome?.name,
      'source_of_income': sourceOfIncome?.name,
      'education': education?.name,
      // Contract Note Field
      'contract_note_mode': contractNoteMode,
      // Nomination JSON
      'nomination_status': nominationStatus?.name,
      'dp_statement_display': dpStatementDisplay?.name,
      'total_nominees': totalNominees,
      'total_nomination_percentage': totalNominationPercentage,
      // Segment Selection JSON - UPDATED WITH NEW FIELDS
      'dp_type': dpType?.name,
      'dp_tariff': dpTariff,
      'selected_segments': selectedSegments,
      'derivative_segments_selected': derivativeSegmentsSelected,
      'sebi_mtf_selected': sebiMtfSelected,
      'sebi_mtf_rate': sebiMtfRate,
      'ai_recommended_brokerage': aiRecommendedBrokerage,
      'selected_brokerage': selectedBrokerage,
      'income_proof_required': incomeProofRequired,
    };
  }

  /// Create from JSON (database response) - UPDATED WITH NEW ROLE MAPPING FIELDS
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
      // User Context Fields Parsing
      userId: json['user_id'] as String?,
      employeeCode: json['employee_code'] as String?,
      rmName: json['rm_name'] as String?,
      rmRole: json['rm_role'] as String?,
      businessType: json['business_type'] as String?,
      branchLocation: json['branch_location'] as String?,
      vertical: json['vertical'] as String?,
      // ⭐ NEW: Role Mapping Fields Parsing
      mappedDealerId: json['mapped_dealer_id'] as String?,
      mappedDealerName: json['mapped_dealer_name'] as String?,
      mappedDealerEmployeeCode: json['mapped_dealer_employee_code'] as String?,
      mappedSalesPersonId: json['mapped_sales_person_id'] as String?,
      mappedSalesPersonName: json['mapped_sales_person_name'] as String?,
      mappedSalesPersonEmployeeCode: json['mapped_sales_person_employee_code'] as String?,
      mappedBranchCode: json['mapped_branch_code'] as String?,
      mappedBranchName: json['mapped_branch_name'] as String?,
      mappingReason: json['mapping_reason'] as String?,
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
      nominationCompletedAt: json['nomination_completed_at'] != null
          ? DateTime.parse(json['nomination_completed_at'] as String)
          : null,
      nomineesRegisteredAt: json['nominees_registered_at'] != null
          ? DateTime.parse(json['nominees_registered_at'] as String)
          : null,
      segmentSelectedAt: json['segment_selected_at'] != null
          ? DateTime.parse(json['segment_selected_at'] as String)
          : null,
      previewCompletedAt: json['preview_completed_at'] != null
          ? DateTime.parse(json['preview_completed_at'] as String)
          : null,
      documentsUploadedAt: json['documents_uploaded_at'] != null
          ? DateTime.parse(json['documents_uploaded_at'] as String)
          : null,
      clientPreviewAt: json['client_preview_at'] != null // NEW PARSING
          ? DateTime.parse(json['client_preview_at'] as String)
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
      // Address Fields Parsing
      cvlKraAddress: json['cvl_kra_address'] as String?,
      digilockerAddress: json['digilocker_address'] as String?,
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
      // Contract Note Field Parsing
      contractNoteMode: json['contract_note_mode'] as String?,
      // Nomination from JSON
      nominationStatus: json['nomination_status'] != null
          ? NominationStatus.fromString(json['nomination_status'] as String)
          : null,
      dpStatementDisplay: json['dp_statement_display'] != null
          ? DpStatementDisplay.fromString(
              json['dp_statement_display'] as String)
          : null,
      totalNominees: json['total_nominees'] as int?,
      totalNominationPercentage:
          (json['total_nomination_percentage'] as num?)?.toDouble(),
      // Segment Selection from JSON - UPDATED WITH NEW FIELDS
      dpType: json['dp_type'] != null
          ? DpType.fromString(json['dp_type'] as String)
          : null,
      dpTariff: json['dp_tariff'] as String?,
      selectedSegments: json['selected_segments'] != null
          ? List<String>.from(json['selected_segments'])
          : null,
      derivativeSegmentsSelected: json['derivative_segments_selected'] as bool?,
      sebiMtfSelected: json['sebi_mtf_selected'] as bool?,
      sebiMtfRate: (json['sebi_mtf_rate'] as num?)?.toDouble(),
      aiRecommendedBrokerage: json['ai_recommended_brokerage'] as String?,
      selectedBrokerage: json['selected_brokerage'] as String?,
      incomeProofRequired: json['income_proof_required'] as bool?,
    );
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
        // User Context Props
        userId,
        employeeCode,
        rmName,
        rmRole,
        businessType,
        branchLocation,
        vertical,
        // ⭐ NEW: Role Mapping Props
        mappedDealerId,
        mappedDealerName,
        mappedDealerEmployeeCode,
        mappedSalesPersonId,
        mappedSalesPersonName,
        mappedSalesPersonEmployeeCode,
        mappedBranchCode,
        mappedBranchName,
        mappingReason,
        createdAt,
        updatedAt,
        leadCreatedAt,
        emailRegisteredAt,
        panRegisteredAt,
        bankRegisteredAt,
        basicDetailsCompletedAt,
        nominationCompletedAt,
        nomineesRegisteredAt,
        segmentSelectedAt,
        previewCompletedAt,
        documentsUploadedAt,
        clientPreviewAt, // NEW PROP
        esignCompletedAt,
        approvedAt,
        convertedAt,
        cvlKraMode,
        cvlKraAddress, // NEW PROP
        digilockerAddress, // NEW PROP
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
        politicalExposed,
        tradingExperience,
        annualIncome,
        sourceOfIncome,
        education,
        contractNoteMode, // NEW PROP
        nominationStatus,
        dpStatementDisplay,
        totalNominees,
        totalNominationPercentage,
        dpType,
        dpTariff,
        selectedSegments,
        derivativeSegmentsSelected,
        sebiMtfSelected,
        sebiMtfRate,
        aiRecommendedBrokerage,
        selectedBrokerage,
        incomeProofRequired,
      ];

  @override
  String toString() {
    return 'ClientLead{id: $id, mobile: $mobileNumber, status: ${leadStatus.displayName}, user: ${rmName ?? "Unknown"}, dealer: ${mappedDealerName ?? "Not assigned"}, sales: ${mappedSalesPersonName ?? "Not assigned"}}';
  }
}