// lib/models/nominee_model.dart - ENHANCED: Added empowered nominee fields

import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

/// Nominee Relationship Enumeration
enum NomineeRelationship {
  spouse('spouse', 'Spouse'),
  father('father', 'Father'),
  mother('mother', 'Mother'),
  son('son', 'Son'),
  daughter('daughter', 'Daughter'),
  brother('brother', 'Brother'),
  sister('sister', 'Sister'),
  grandfather('grandfather', 'Grandfather'),
  grandmother('grandmother', 'Grandmother'),
  uncle('uncle', 'Uncle'),
  aunt('aunt', 'Aunt'),
  nephew('nephew', 'Nephew'),
  niece('niece', 'Niece'),
  cousin('cousin', 'Cousin'),
  other('other', 'Other');

  const NomineeRelationship(this.name, this.displayName);

  final String name;
  final String displayName;

  static NomineeRelationship fromString(String name) {
    return NomineeRelationship.values.firstWhere(
      (relationship) => relationship.name == name,
      orElse: () => NomineeRelationship.father,
    );
  }
}

/// Nominee Address Model
class NomineeAddress extends Equatable {
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String pincode;
  final String country;

  const NomineeAddress({
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    this.country = 'India',
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'address_line_1': addressLine1,
      'address_line_2': addressLine2,
      'city': city,
      'state': state,
      'pincode': pincode,
      'country': country,
    };
  }

  /// Create from JSON
  factory NomineeAddress.fromJson(Map<String, dynamic> json) {
    return NomineeAddress(
      addressLine1: json['address_line_1'] as String? ?? '',
      addressLine2: json['address_line_2'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      country: json['country'] as String? ?? 'India',
    );
  }

  @override
  List<Object?> get props => [
        addressLine1,
        addressLine2,
        city,
        state,
        pincode,
        country,
      ];
}

/// Guardian Details Model (for minor nominees)
class GuardianDetails extends Equatable {
  final String guardianName;
  final String guardianPan;
  final String guardianMobile;
  final String guardianEmail;
  final NomineeAddress guardianAddress;
  final NomineeRelationship relationshipWithNominee;

  const GuardianDetails({
    required this.guardianName,
    required this.guardianPan,
    required this.guardianMobile,
    required this.guardianEmail,
    required this.guardianAddress,
    required this.relationshipWithNominee,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'guardian_name': guardianName,
      'guardian_pan': guardianPan,
      'guardian_mobile': guardianMobile,
      'guardian_email': guardianEmail,
      'guardian_address': guardianAddress.toJson(),
      'relationship_with_nominee': relationshipWithNominee.name,
    };
  }

  /// Create from JSON
  factory GuardianDetails.fromJson(Map<String, dynamic> json) {
    return GuardianDetails(
      guardianName: json['guardian_name'] as String? ?? '',
      guardianPan: json['guardian_pan'] as String? ?? '',
      guardianMobile: json['guardian_mobile'] as String? ?? '',
      guardianEmail: json['guardian_email'] as String? ?? '',
      guardianAddress: json['guardian_address'] != null
          ? NomineeAddress.fromJson(
              json['guardian_address'] as Map<String, dynamic>)
          : const NomineeAddress(
              addressLine1: '', city: '', state: '', pincode: ''),
      relationshipWithNominee: NomineeRelationship.fromString(
          json['relationship_with_nominee'] as String? ?? 'father'),
    );
  }

  @override
  List<Object?> get props => [
        guardianName,
        guardianPan,
        guardianMobile,
        guardianEmail,
        guardianAddress,
        relationshipWithNominee,
      ];
}

/// Nominee Model - ENHANCED: Added empowered nominee fields
class Nominee extends Equatable {
  final String id;
  final String clientLeadId;
  final int nomineeOrder;
  final String panNumber;
  final String fullName;
  final String dateOfBirth;
  final int age;
  final bool isMinor;
  final String mobileNumber;
  final String emailAddress;
  final NomineeAddress address;
  final bool isSameAddressAsApplicant;
  final NomineeRelationship relationshipWithApplicant;
  final double sharePercentage;
  final bool isEmpoweredNominee;
  final double empoweredNomineePercentage; // NEW: Empowered nominee percentage
  final double
      empoweredNomineeAmountRs; // NEW: Empowered nominee amount in rupees
  final GuardianDetails? guardianDetails;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Nominee({
    required this.id,
    required this.clientLeadId,
    required this.nomineeOrder,
    required this.panNumber,
    required this.fullName,
    required this.dateOfBirth,
    required this.age,
    required this.isMinor,
    required this.mobileNumber,
    required this.emailAddress,
    required this.address,
    required this.isSameAddressAsApplicant,
    required this.relationshipWithApplicant,
    required this.sharePercentage,
    required this.isEmpoweredNominee,
    required this.empoweredNomineePercentage,
    required this.empoweredNomineeAmountRs,
    this.guardianDetails,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create new nominee
  factory Nominee.createNew({
    required String clientLeadId,
    required int nomineeOrder,
  }) {
    final now = DateTime.now();
    return Nominee(
      id: const Uuid().v4(),
      clientLeadId: clientLeadId,
      nomineeOrder: nomineeOrder,
      panNumber: '',
      fullName: '',
      dateOfBirth: '',
      age: 0,
      isMinor: false,
      mobileNumber: '',
      emailAddress: '',
      address: const NomineeAddress(
        addressLine1: '',
        city: '',
        state: '',
        pincode: '',
      ),
      isSameAddressAsApplicant: true,
      relationshipWithApplicant: NomineeRelationship.father,
      sharePercentage: 0.0,
      isEmpoweredNominee: false,
      empoweredNomineePercentage: 0.0,
      empoweredNomineeAmountRs: 0.0,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Copy with method
  Nominee copyWith({
    String? id,
    String? clientLeadId,
    int? nomineeOrder,
    String? panNumber,
    String? fullName,
    String? dateOfBirth,
    int? age,
    bool? isMinor,
    String? mobileNumber,
    String? emailAddress,
    NomineeAddress? address,
    bool? isSameAddressAsApplicant,
    NomineeRelationship? relationshipWithApplicant,
    double? sharePercentage,
    bool? isEmpoweredNominee,
    double? empoweredNomineePercentage,
    double? empoweredNomineeAmountRs,
    GuardianDetails? guardianDetails,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Nominee(
      id: id ?? this.id,
      clientLeadId: clientLeadId ?? this.clientLeadId,
      nomineeOrder: nomineeOrder ?? this.nomineeOrder,
      panNumber: panNumber ?? this.panNumber,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      age: age ?? this.age,
      isMinor: isMinor ?? this.isMinor,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      emailAddress: emailAddress ?? this.emailAddress,
      address: address ?? this.address,
      isSameAddressAsApplicant:
          isSameAddressAsApplicant ?? this.isSameAddressAsApplicant,
      relationshipWithApplicant:
          relationshipWithApplicant ?? this.relationshipWithApplicant,
      sharePercentage: sharePercentage ?? this.sharePercentage,
      isEmpoweredNominee: isEmpoweredNominee ?? this.isEmpoweredNominee,
      empoweredNomineePercentage:
          empoweredNomineePercentage ?? this.empoweredNomineePercentage,
      empoweredNomineeAmountRs:
          empoweredNomineeAmountRs ?? this.empoweredNomineeAmountRs,
      guardianDetails: guardianDetails ?? this.guardianDetails,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to JSON for database
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_lead_id': clientLeadId,
      'nominee_order': nomineeOrder,
      'pan_number': panNumber,
      'full_name': fullName,
      'date_of_birth': dateOfBirth,
      'mobile_number': mobileNumber,
      'email_address': emailAddress,
      'address': address.toJson(),
      'is_same_address_as_applicant': isSameAddressAsApplicant,
      'relationship_with_applicant': relationshipWithApplicant.name,
      'share_percentage': sharePercentage,
      'is_empowered_nominee': isEmpoweredNominee,
      'empowered_nominee_percentage': empoweredNomineePercentage,
      'empowered_nominee_amount_rs': empoweredNomineeAmountRs,
      'guardian_details': guardianDetails?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory Nominee.fromJson(Map<String, dynamic> json) {
    final dateOfBirth = json['date_of_birth'] as String? ?? '';
    final calculatedAge = _calculateAgeFromDateString(dateOfBirth);
    final calculatedIsMinor = calculatedAge < 18;

    return Nominee(
      id: json['id'] as String,
      clientLeadId: json['client_lead_id'] as String,
      nomineeOrder: json['nominee_order'] as int? ?? 1,
      panNumber: json['pan_number'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      dateOfBirth: dateOfBirth,
      age: calculatedAge,
      isMinor: calculatedIsMinor,
      mobileNumber: json['mobile_number'] as String? ?? '',
      emailAddress: json['email_address'] as String? ?? '',
      address: json['address'] != null
          ? NomineeAddress.fromJson(json['address'] as Map<String, dynamic>)
          : const NomineeAddress(
              addressLine1: '', city: '', state: '', pincode: ''),
      isSameAddressAsApplicant:
          json['is_same_address_as_applicant'] as bool? ?? true,
      relationshipWithApplicant: NomineeRelationship.fromString(
          json['relationship_with_applicant'] as String? ?? 'father'),
      sharePercentage: (json['share_percentage'] as num?)?.toDouble() ?? 0.0,
      isEmpoweredNominee: json['is_empowered_nominee'] as bool? ?? false,
      empoweredNomineePercentage:
          (json['empowered_nominee_percentage'] as num?)?.toDouble() ?? 0.0,
      empoweredNomineeAmountRs:
          (json['empowered_nominee_amount_rs'] as num?)?.toDouble() ?? 0.0,
      guardianDetails: json['guardian_details'] != null
          ? GuardianDetails.fromJson(
              json['guardian_details'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Helper method to calculate age from date string
  static int _calculateAgeFromDateString(String dateOfBirth) {
    if (dateOfBirth.isEmpty) return 0;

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
      return 0;
    }
  }

  /// Formatted mobile number
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Check if nominee data is complete
  bool get isComplete {
    final basicDataComplete = panNumber.isNotEmpty &&
        fullName.isNotEmpty &&
        mobileNumber.isNotEmpty &&
        emailAddress.isNotEmpty &&
        sharePercentage > 0;

    if (!basicDataComplete) return false;

    // Check address if not same as applicant
    if (!isSameAddressAsApplicant) {
      final addressComplete = address.addressLine1.isNotEmpty &&
          address.city.isNotEmpty &&
          address.state.isNotEmpty &&
          address.pincode.isNotEmpty;
      if (!addressComplete) return false;
    }

    // Check guardian details if minor
    if (isMinor) {
      if (guardianDetails == null) return false;
      final guardianComplete = guardianDetails!.guardianName.isNotEmpty &&
          guardianDetails!.guardianPan.isNotEmpty &&
          guardianDetails!.guardianMobile.isNotEmpty &&
          guardianDetails!.guardianEmail.isNotEmpty;
      if (!guardianComplete) return false;
    }

    return true;
  }

  /// Check if this nominee can be empowered (major and completed)
  bool get canBeEmpowered {
    return !isMinor && isComplete;
  }

  @override
  List<Object?> get props => [
        id,
        clientLeadId,
        nomineeOrder,
        panNumber,
        fullName,
        dateOfBirth,
        age,
        isMinor,
        mobileNumber,
        emailAddress,
        address,
        isSameAddressAsApplicant,
        relationshipWithApplicant,
        sharePercentage,
        isEmpoweredNominee,
        empoweredNomineePercentage,
        empoweredNomineeAmountRs,
        guardianDetails,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'Nominee{id: $id, order: $nomineeOrder, name: $fullName, pan: $panNumber, share: ${sharePercentage}%, minor: $isMinor, empowered: $isEmpoweredNominee}';
  }
}
