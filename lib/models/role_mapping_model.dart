// lib/models/role_mapping_model.dart - ROLE MAPPING MODEL FOR TEAM ASSIGNMENT

import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'user_model.dart';

/// Role Mapping Model for Lead Team Assignment
/// Handles dealer and sales person assignments for compliance
class RoleMapping extends Equatable {
  final String id;
  final String? leadId; // Add leadId field
  final String currentUserId;
  final String currentUserName;
  final String currentUserEmployeeCode;
  final UserRole currentUserRole;
  final BusinessType currentBusinessType;
  final BranchLocation currentBranchLocation;
  final Vertical currentVertical;

  // Selected Branch for Lead
  final BranchLocation? selectedBranch;
  final String? selectedBranchCode;
  final String? selectedBranchName;

  // Assigned Dealer
  final String? assignedDealerId;
  final String? assignedDealerName;
  final String? assignedDealerEmployeeCode;
  final UserRole? assignedDealerRole;

  // Assigned Sales Person
  final String? assignedSalesPersonId;
  final String? assignedSalesPersonName;
  final String? assignedSalesPersonEmployeeCode;
  final UserRole? assignedSalesPersonRole;

  // Assignment Logic
  final bool isDealerAssignedToSelf;
  final bool isSalesPersonAssignedToSelf;
  final String? mappingReason;

  final DateTime createdAt;

  const RoleMapping({
    required this.id,
    this.leadId,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserEmployeeCode,
    required this.currentUserRole,
    required this.currentBusinessType,
    required this.currentBranchLocation,
    required this.currentVertical,
    this.selectedBranch,
    this.selectedBranchCode,
    this.selectedBranchName,
    this.assignedDealerId,
    this.assignedDealerName,
    this.assignedDealerEmployeeCode,
    this.assignedDealerRole,
    this.assignedSalesPersonId,
    this.assignedSalesPersonName,
    this.assignedSalesPersonEmployeeCode,
    this.assignedSalesPersonRole,
    this.isDealerAssignedToSelf = false,
    this.isSalesPersonAssignedToSelf = false,
    this.mappingReason,
    required this.createdAt,
  });

  /// Create new role mapping for current user
  factory RoleMapping.createNew({
    required String currentUserId,
    required String currentUserName,
    required String currentUserEmployeeCode,
    required UserRole currentUserRole,
    required BusinessType currentBusinessType,
    required BranchLocation currentBranchLocation,
    required Vertical currentVertical,
  }) {
    final now = DateTime.now();
    return RoleMapping(
      id: const Uuid().v4(),
      currentUserId: currentUserId,
      currentUserName: currentUserName,
      currentUserEmployeeCode: currentUserEmployeeCode,
      currentUserRole: currentUserRole,
      currentBusinessType: currentBusinessType,
      currentBranchLocation: currentBranchLocation,
      currentVertical: currentVertical,
      // Default to current user's branch
      selectedBranch: currentBranchLocation,
      selectedBranchCode: currentBranchLocation.name,
      selectedBranchName: currentBranchLocation.displayName,
      createdAt: now,
    );
  }

  /// Create from JSON - Required for database operations
  factory RoleMapping.fromJson(Map<String, dynamic> json) {
    return RoleMapping(
      id: json['id'] as String,
      leadId: json['lead_id'] as String?,
      currentUserId: json['current_user_id'] as String,
      currentUserName: json['current_user_name'] as String,
      currentUserEmployeeCode: json['current_user_employee_code'] as String,
      currentUserRole: UserRole.values.firstWhere(
        (role) => role.name == json['current_user_role'],
        orElse: () => UserRole.branchSales,
      ),
      currentBusinessType: BusinessType.values.firstWhere(
        (type) => type.name == json['current_business_type'],
        orElse: () => BusinessType.branch,
      ),
      currentBranchLocation: BranchLocation.values.firstWhere(
        (location) => location.name == json['current_branch_location'],
        orElse: () => BranchLocation.andheri, // FIXED: Using actual enum value
      ),
      currentVertical: Vertical.values.firstWhere(
        (vertical) => vertical.name == json['current_vertical'],
        orElse: () => Vertical.ebg, // FIXED: Using actual enum value
      ),
      selectedBranch: json['selected_branch'] != null
          ? BranchLocation.values.firstWhere(
              (location) => location.name == json['selected_branch'],
              orElse: () =>
                  BranchLocation.andheri, // FIXED: Using actual enum value
            )
          : null,
      selectedBranchCode: json['selected_branch_code'] as String?,
      selectedBranchName: json['selected_branch_name'] as String?,
      assignedDealerId: json['assigned_dealer_id'] as String?,
      assignedDealerName: json['assigned_dealer_name'] as String?,
      assignedDealerEmployeeCode:
          json['assigned_dealer_employee_code'] as String?,
      assignedDealerRole: json['assigned_dealer_role'] != null
          ? UserRole.values.firstWhere(
              (role) => role.name == json['assigned_dealer_role'],
              orElse: () => UserRole.branchDealer,
            )
          : null,
      assignedSalesPersonId: json['assigned_sales_person_id'] as String?,
      assignedSalesPersonName: json['assigned_sales_person_name'] as String?,
      assignedSalesPersonEmployeeCode:
          json['assigned_sales_person_employee_code'] as String?,
      assignedSalesPersonRole: json['assigned_sales_person_role'] != null
          ? UserRole.values.firstWhere(
              (role) => role.name == json['assigned_sales_person_role'],
              orElse: () => UserRole.branchSales,
            )
          : null,
      isDealerAssignedToSelf:
          json['is_dealer_assigned_to_self'] as bool? ?? false,
      isSalesPersonAssignedToSelf:
          json['is_sales_person_assigned_to_self'] as bool? ?? false,
      mappingReason: json['mapping_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert to JSON - Required for database operations
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lead_id': leadId,
      'current_user_id': currentUserId,
      'current_user_name': currentUserName,
      'current_user_employee_code': currentUserEmployeeCode,
      'current_user_role': currentUserRole.name,
      'current_business_type': currentBusinessType.name,
      'current_branch_location': currentBranchLocation.name,
      'current_vertical': currentVertical.name,
      'selected_branch': selectedBranch?.name,
      'selected_branch_code': selectedBranchCode,
      'selected_branch_name': selectedBranchName,
      'assigned_dealer_id': assignedDealerId,
      'assigned_dealer_name': assignedDealerName,
      'assigned_dealer_employee_code': assignedDealerEmployeeCode,
      'assigned_dealer_role': assignedDealerRole?.name,
      'assigned_sales_person_id': assignedSalesPersonId,
      'assigned_sales_person_name': assignedSalesPersonName,
      'assigned_sales_person_employee_code': assignedSalesPersonEmployeeCode,
      'assigned_sales_person_role': assignedSalesPersonRole?.name,
      'is_dealer_assigned_to_self': isDealerAssignedToSelf,
      'is_sales_person_assigned_to_self': isSalesPersonAssignedToSelf,
      'mapping_reason': mappingReason,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Missing getters required by enhanced_supabase_service.dart
  String? get dealerName => assignedDealerName;
  String? get salesPersonName => assignedSalesPersonName;
  String? get dealerUserId => assignedDealerId;
  String? get salesPersonUserId => assignedSalesPersonId;

  /// Copy with leadId - Required for service operations
  RoleMapping copyWithLeadId(String newLeadId) {
    return copyWith(leadId: newLeadId);
  }

  /// Get display text for current user context
  String get currentUserDisplay {
    return '$currentUserName ($currentUserEmployeeCode)';
  }

  /// Get current user role display
  String get currentUserRoleDisplay {
    return currentUserRole.displayName;
  }

  /// Get primary branch display
  String get primaryBranchDisplay {
    return currentBranchLocation.displayName;
  }

  /// Get current business context display
  String get businessContextDisplay {
    return '${currentBranchLocation.displayName} | ${currentVertical.displayName}';
  }

  /// Get available branches for current business type
  List<BranchLocation> get availableBranches {
    return BranchLocation.getByBusinessType(currentBusinessType);
  }

  /// Check if current user can be assigned as dealer
  bool get canAssignSelfAsDealer {
    return currentUserRole.isDealer || currentUserRole.hasTrading;
  }

  /// Check if current user can be assigned as sales person
  bool get canAssignSelfAsSalesPerson {
    return currentUserRole == UserRole.branchSales ||
        currentUserRole == UserRole.branchSalesTrader ||
        currentUserRole == UserRole.franchiseeSales ||
        currentUserRole == UserRole.franchiseeSalesTrader;
  }

  /// Check if dealer assignment is required (user is not a dealer)
  bool get isDealerAssignmentRequired {
    return !currentUserRole.isDealer;
  }

  /// Check if sales person assignment is required (user is dealer only)
  bool get isSalesPersonAssignmentRequired {
    return currentUserRole.isDealer && !canAssignSelfAsSalesPerson;
  }

  /// Get role mapping scenario based on current user role
  RoleMappingScenario get scenario {
    if (currentUserRole == UserRole.branchSales ||
        currentUserRole == UserRole.franchiseeSales) {
      return RoleMappingScenario.salesUser;
    } else if (currentUserRole == UserRole.branchDealer ||
        currentUserRole == UserRole.franchiseeDealer) {
      return RoleMappingScenario.dealerUser;
    } else if (currentUserRole == UserRole.branchSalesTrader ||
        currentUserRole == UserRole.franchiseeSalesTrader) {
      return RoleMappingScenario.salesTraderUser;
    } else {
      return RoleMappingScenario.unknown;
    }
  }

  /// Get assigned dealer display text
  String get assignedDealerDisplay {
    if (isDealerAssignedToSelf) {
      return 'Assigned to Self ($currentUserName)';
    } else if (assignedDealerName != null) {
      return '$assignedDealerName (${assignedDealerEmployeeCode ?? "N/A"})';
    } else {
      return 'Not assigned';
    }
  }

  /// Get assigned sales person display text
  String get assignedSalesPersonDisplay {
    if (isSalesPersonAssignedToSelf) {
      return 'Assigned to Self ($currentUserName)';
    } else if (assignedSalesPersonName != null) {
      return '$assignedSalesPersonName (${assignedSalesPersonEmployeeCode ?? "N/A"})';
    } else {
      return 'Not assigned';
    }
  }

  /// Check if role mapping is complete
  bool get isComplete {
    final hasDealer = isDealerAssignedToSelf || assignedDealerId != null;
    final hasSalesPerson =
        isSalesPersonAssignedToSelf || assignedSalesPersonId != null;
    final hasBranch = selectedBranch != null;

    return hasDealer && hasSalesPerson && hasBranch;
  }

  /// Get validation errors
  List<String> get validationErrors {
    final errors = <String>[];

    if (selectedBranch == null) {
      errors.add('Branch selection is required');
    }

    if (!isDealerAssignedToSelf && assignedDealerId == null) {
      errors.add('Dealer assignment is required');
    }

    if (!isSalesPersonAssignedToSelf && assignedSalesPersonId == null) {
      errors.add('Sales person assignment is required');
    }

    return errors;
  }

  /// Get recommended assignments text
  String get recommendationsText {
    switch (scenario) {
      case RoleMappingScenario.salesUser:
        return 'As a Sales user, you must select a Dealer and will be auto-assigned as Sales Person';
      case RoleMappingScenario.dealerUser:
        return 'As a Dealer, you will be auto-assigned as Dealer and must select a Sales Person';
      case RoleMappingScenario.salesTraderUser:
        return 'As a Sales Trader, you can assign yourself to both roles or select others';
      case RoleMappingScenario.unknown:
        return 'Please configure dealer and sales person assignments';
    }
  }

  /// Copy with method for updates
  RoleMapping copyWith({
    String? id,
    String? leadId,
    String? currentUserId,
    String? currentUserName,
    String? currentUserEmployeeCode,
    UserRole? currentUserRole,
    BusinessType? currentBusinessType,
    BranchLocation? currentBranchLocation,
    Vertical? currentVertical,
    BranchLocation? selectedBranch,
    String? selectedBranchCode,
    String? selectedBranchName,
    String? assignedDealerId,
    String? assignedDealerName,
    String? assignedDealerEmployeeCode,
    UserRole? assignedDealerRole,
    String? assignedSalesPersonId,
    String? assignedSalesPersonName,
    String? assignedSalesPersonEmployeeCode,
    UserRole? assignedSalesPersonRole,
    bool? isDealerAssignedToSelf,
    bool? isSalesPersonAssignedToSelf,
    String? mappingReason,
    DateTime? createdAt,
  }) {
    return RoleMapping(
      id: id ?? this.id,
      leadId: leadId ?? this.leadId,
      currentUserId: currentUserId ?? this.currentUserId,
      currentUserName: currentUserName ?? this.currentUserName,
      currentUserEmployeeCode:
          currentUserEmployeeCode ?? this.currentUserEmployeeCode,
      currentUserRole: currentUserRole ?? this.currentUserRole,
      currentBusinessType: currentBusinessType ?? this.currentBusinessType,
      currentBranchLocation:
          currentBranchLocation ?? this.currentBranchLocation,
      currentVertical: currentVertical ?? this.currentVertical,
      selectedBranch: selectedBranch ?? this.selectedBranch,
      selectedBranchCode: selectedBranchCode ?? this.selectedBranchCode,
      selectedBranchName: selectedBranchName ?? this.selectedBranchName,
      assignedDealerId: assignedDealerId ?? this.assignedDealerId,
      assignedDealerName: assignedDealerName ?? this.assignedDealerName,
      assignedDealerEmployeeCode:
          assignedDealerEmployeeCode ?? this.assignedDealerEmployeeCode,
      assignedDealerRole: assignedDealerRole ?? this.assignedDealerRole,
      assignedSalesPersonId:
          assignedSalesPersonId ?? this.assignedSalesPersonId,
      assignedSalesPersonName:
          assignedSalesPersonName ?? this.assignedSalesPersonName,
      assignedSalesPersonEmployeeCode: assignedSalesPersonEmployeeCode ??
          this.assignedSalesPersonEmployeeCode,
      assignedSalesPersonRole:
          assignedSalesPersonRole ?? this.assignedSalesPersonRole,
      isDealerAssignedToSelf:
          isDealerAssignedToSelf ?? this.isDealerAssignedToSelf,
      isSalesPersonAssignedToSelf:
          isSalesPersonAssignedToSelf ?? this.isSalesPersonAssignedToSelf,
      mappingReason: mappingReason ?? this.mappingReason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        leadId,
        currentUserId,
        currentUserName,
        currentUserEmployeeCode,
        currentUserRole,
        currentBusinessType,
        currentBranchLocation,
        currentVertical,
        selectedBranch,
        selectedBranchCode,
        selectedBranchName,
        assignedDealerId,
        assignedDealerName,
        assignedDealerEmployeeCode,
        assignedDealerRole,
        assignedSalesPersonId,
        assignedSalesPersonName,
        assignedSalesPersonEmployeeCode,
        assignedSalesPersonRole,
        isDealerAssignedToSelf,
        isSalesPersonAssignedToSelf,
        mappingReason,
        createdAt,
      ];

  @override
  String toString() {
    return 'RoleMapping{user: $currentUserName, scenario: ${scenario.name}, dealer: $assignedDealerDisplay, sales: $assignedSalesPersonDisplay}';
  }
}

/// Role Mapping Scenarios based on current user role
enum RoleMappingScenario {
  salesUser, // Branch/Franchisee Sales - must select dealer, auto-assigned as sales
  dealerUser, // Branch/Franchisee Dealer - auto-assigned as dealer, must select sales
  salesTraderUser, // Branch/Franchisee Sales Trader - can assign to self or others
  unknown; // Unknown or unsupported role

  String get displayName {
    switch (this) {
      case RoleMappingScenario.salesUser:
        return 'Sales User';
      case RoleMappingScenario.dealerUser:
        return 'Dealer User';
      case RoleMappingScenario.salesTraderUser:
        return 'Sales Trader User';
      case RoleMappingScenario.unknown:
        return 'Unknown User';
    }
  }
}
