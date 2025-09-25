// lib/models/user_model.dart - USER MODEL WITH BUSINESS TYPES AND ROLES

import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

/// User Role Enumeration
enum UserRole {
  branchDealer('branchDealer', 'Branch Dealer'),
  branchSales('branchSales', 'Branch Sales'),
  branchSalesTrader('branchSalesTrader', 'Branch Sales Trader'),
  franchiseeDealer('franchiseeDealer', 'Franchisee Dealer'),
  franchiseeSales('franchiseeSales', 'Franchisee Sales'),
  franchiseeSalesTrader('franchiseeSalesTrader', 'Franchisee Sales Trader');

  const UserRole(this.name, this.displayName);

  final String name;
  final String displayName;

  static UserRole fromString(String name) {
    return UserRole.values.firstWhere(
      (role) => role.name == name,
      orElse: () => UserRole.branchSales,
    );
  }

  /// Get role color for UI display
  String get colorCode {
    switch (this) {
      case UserRole.branchDealer:
      case UserRole.franchiseeDealer:
        return '#3B4BA8'; // Primary blue for dealers
      case UserRole.branchSales:
      case UserRole.franchiseeSales:
        return '#16A34A'; // Green for sales
      case UserRole.branchSalesTrader:
      case UserRole.franchiseeSalesTrader:
        return '#F59E0B'; // Orange for traders
    }
  }

  /// Check if role has dealer privileges
  bool get isDealer {
    return this == UserRole.branchDealer || this == UserRole.franchiseeDealer;
  }

  /// Check if role has trading privileges
  bool get hasTrading {
    return this == UserRole.branchSalesTrader ||
        this == UserRole.franchiseeSalesTrader;
  }
}

/// Business Type Enumeration
enum BusinessType {
  branch('branch', 'Branch'),
  franchisee('franchisee', 'Franchisee');

  const BusinessType(this.name, this.displayName);

  final String name;
  final String displayName;

  static BusinessType fromString(String name) {
    return BusinessType.values.firstWhere(
      (type) => type.name == name,
      orElse: () => BusinessType.branch,
    );
  }

  /// Get business type color
  String get colorCode {
    switch (this) {
      case BusinessType.branch:
        return '#3B4BA8'; // Blue for branch
      case BusinessType.franchisee:
        return '#7C3AED'; // Purple for franchisee
    }
  }
}

/// Branch Location Enumeration
enum BranchLocation {
  // Branch locations
  andheri('andheri', 'Andheri'),
  dadar('dadar', 'Dadar'),
  goregaon('goregaon', 'Goregaon'),
  borivali('borivali', 'Borivali'),
  thane('thane', 'Thane'),
  mumbaiCentral('mumbaiCentral', 'Mumbai Central'),
  // Franchisee locations
  ganeshFr('ganeshFr', 'Ganesh Franchisee'),
  ramFr('ramFr', 'Ram Franchisee'),
  raghuFr('raghuFr', 'Raghu Franchisee'),
  krishnaFr('krishnaFr', 'Krishna Franchisee'),
  govindFr('govindFr', 'Govind Franchisee');

  const BranchLocation(this.name, this.displayName);

  final String name;
  final String displayName;

  static BranchLocation fromString(String name) {
    return BranchLocation.values.firstWhere(
      (location) => location.name == name,
      orElse: () => BranchLocation.andheri,
    );
  }

  /// Check if location is a branch
  bool get isBranch {
    return [
      BranchLocation.andheri,
      BranchLocation.dadar,
      BranchLocation.goregaon,
      BranchLocation.borivali,
      BranchLocation.thane,
      BranchLocation.mumbaiCentral,
    ].contains(this);
  }

  /// Check if location is a franchisee
  bool get isFranchisee {
    return !isBranch;
  }

  /// Get locations by business type
  static List<BranchLocation> getByBusinessType(BusinessType businessType) {
    if (businessType == BusinessType.branch) {
      return BranchLocation.values.where((loc) => loc.isBranch).toList();
    } else {
      return BranchLocation.values.where((loc) => loc.isFranchisee).toList();
    }
  }
}

/// Vertical Enumeration
enum Vertical {
  ebg('ebg', 'EBG'),
  wealth('wealth', 'Wealth'),
  pwg('pwg', 'PWG');

  const Vertical(this.name, this.displayName);

  final String name;
  final String displayName;

  static Vertical fromString(String name) {
    return Vertical.values.firstWhere(
      (vertical) => vertical.name == name,
      orElse: () => Vertical.ebg,
    );
  }

  /// Get vertical color
  String get colorCode {
    switch (this) {
      case Vertical.ebg:
        return '#16A34A'; // Green
      case Vertical.wealth:
        return '#F59E0B'; // Orange
      case Vertical.pwg:
        return '#DC2626'; // Red
    }
  }
}

/// User Model
class User extends Equatable {
  final String id;
  final String employeeCode;
  final String fullName;
  final String mobileNumber;
  final String emailAddress;
  final UserRole userRole;
  final BusinessType businessType;
  final BranchLocation branchLocation;
  final Vertical vertical;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLoginAt;

  const User({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.mobileNumber,
    required this.emailAddress,
    required this.userRole,
    required this.businessType,
    required this.branchLocation,
    required this.vertical,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.lastLoginAt,
  });

  /// Create new user with automatic ID and timestamps
  factory User.createNew({
    required String employeeCode,
    required String fullName,
    required String mobileNumber,
    required String emailAddress,
    required UserRole userRole,
    required BusinessType businessType,
    required BranchLocation branchLocation,
    required Vertical vertical,
  }) {
    final now = DateTime.now();
    return User(
      id: const Uuid().v4(),
      employeeCode: employeeCode,
      fullName: fullName,
      mobileNumber: mobileNumber,
      emailAddress: emailAddress,
      userRole: userRole,
      businessType: businessType,
      branchLocation: branchLocation,
      vertical: vertical,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Get formatted mobile number with +91 prefix
  String get formattedMobileNumber {
    if (mobileNumber.length == 10) {
      return '+91 ${mobileNumber.substring(0, 5)} ${mobileNumber.substring(5)}';
    }
    return '+91 $mobileNumber';
  }

  /// Get user display name for UI
  String get displayName {
    return '$fullName (${employeeCode})';
  }

  /// Get short role name
  String get shortRoleName {
    switch (userRole) {
      case UserRole.branchDealer:
        return 'Dealer';
      case UserRole.branchSales:
        return 'Sales';
      case UserRole.branchSalesTrader:
        return 'Sales Trader';
      case UserRole.franchiseeDealer:
        return 'FR Dealer';
      case UserRole.franchiseeSales:
        return 'FR Sales';
      case UserRole.franchiseeSalesTrader:
        return 'FR Trader';
    }
  }

  /// Get complete user context for display
  String get contextDisplay {
    return '${branchLocation.displayName} | ${vertical.displayName} | ${userRole.displayName}';
  }

  /// Check if user can create leads
  bool get canCreateLeads {
    return isActive;
  }

  /// Check if user has admin privileges
  bool get hasAdminPrivileges {
    return userRole.isDealer;
  }

  /// Get user initials for avatar
  String get initials {
    final nameParts = fullName.split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else if (nameParts.isNotEmpty) {
      return nameParts[0].substring(0, 2).toUpperCase();
    }
    return 'UN';
  }

  /// Copy with method for updates
  User copyWith({
    String? id,
    String? employeeCode,
    String? fullName,
    String? mobileNumber,
    String? emailAddress,
    UserRole? userRole,
    BusinessType? businessType,
    BranchLocation? branchLocation,
    Vertical? vertical,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      id: id ?? this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      emailAddress: emailAddress ?? this.emailAddress,
      userRole: userRole ?? this.userRole,
      businessType: businessType ?? this.businessType,
      branchLocation: branchLocation ?? this.branchLocation,
      vertical: vertical ?? this.vertical,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  /// Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_code': employeeCode,
      'full_name': fullName,
      'mobile_number': mobileNumber,
      'email_address': emailAddress,
      'user_role': userRole.name,
      'business_type': businessType.name,
      'branch_location': branchLocation.name,
      'vertical': vertical.name,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }

  /// Create from JSON (database response)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      employeeCode: json['employee_code'] as String,
      fullName: json['full_name'] as String,
      mobileNumber: json['mobile_number'] as String,
      emailAddress: json['email_address'] as String,
      userRole: UserRole.fromString(json['user_role'] as String),
      businessType: BusinessType.fromString(json['business_type'] as String),
      branchLocation:
          BranchLocation.fromString(json['branch_location'] as String),
      vertical: Vertical.fromString(json['vertical'] as String),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeCode,
        fullName,
        mobileNumber,
        emailAddress,
        userRole,
        businessType,
        branchLocation,
        vertical,
        isActive,
        createdAt,
        updatedAt,
        lastLoginAt,
      ];

  @override
  String toString() {
    return 'User{employeeCode: $employeeCode, fullName: $fullName, role: ${userRole.displayName}, location: ${branchLocation.displayName}}';
  }
}
