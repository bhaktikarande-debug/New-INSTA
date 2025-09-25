// lib/blocs/role_mapping/role_mapping_cubit.dart - ROLE MAPPING CUBIT FOR TEAM ASSIGNMENT

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/role_mapping_model.dart';
import '../../models/user_model.dart';

part 'role_mapping_state.dart';

/// Role Mapping Cubit for Team Assignment Logic
/// Handles dealer and sales person assignment based on user roles
class RoleMappingCubit extends Cubit<RoleMappingState> {
  RoleMappingCubit() : super(const RoleMappingInitial());

  /// Initialize role mapping for current user
  void initializeMapping({
    required User currentUser,
  }) {
    emit(const RoleMappingLoading());

    try {
      final roleMapping = RoleMapping.createNew(
        currentUserId: currentUser.id,
        currentUserName: currentUser.fullName,
        currentUserEmployeeCode: currentUser.employeeCode,
        currentUserRole: currentUser.userRole,
        currentBusinessType: currentUser.businessType,
        currentBranchLocation: currentUser.branchLocation,
        currentVertical: currentUser.vertical,
      );

      // Apply automatic assignments based on user role
      final updatedMapping = _applyAutomaticAssignments(roleMapping);

      emit(RoleMappingLoaded(
        roleMapping: updatedMapping,
        availableUsers: _generateMockUsers(currentUser),
      ));
    } catch (e) {
      emit(RoleMappingError('Failed to initialize role mapping: ${e.toString()}'));
    }
  }

  /// Apply automatic assignments based on user role scenarios
  RoleMapping _applyAutomaticAssignments(RoleMapping mapping) {
    switch (mapping.scenario) {
      case RoleMappingScenario.salesUser:
        // Sales user is auto-assigned as sales person, must select dealer
        return mapping.copyWith(
          isSalesPersonAssignedToSelf: true,
          assignedSalesPersonId: mapping.currentUserId,
          assignedSalesPersonName: mapping.currentUserName,
          assignedSalesPersonEmployeeCode: mapping.currentUserEmployeeCode,
          assignedSalesPersonRole: mapping.currentUserRole,
          mappingReason: 'Sales user auto-assigned as sales person',
        );

      case RoleMappingScenario.dealerUser:
        // Dealer user is auto-assigned as dealer, must select sales person
        return mapping.copyWith(
          isDealerAssignedToSelf: true,
          assignedDealerId: mapping.currentUserId,
          assignedDealerName: mapping.currentUserName,
          assignedDealerEmployeeCode: mapping.currentUserEmployeeCode,
          assignedDealerRole: mapping.currentUserRole,
          mappingReason: 'Dealer user auto-assigned as dealer',
        );

      case RoleMappingScenario.salesTraderUser:
        // Sales trader can assign to self or others - start with self recommendation
        return mapping.copyWith(
          isDealerAssignedToSelf: true,
          assignedDealerId: mapping.currentUserId,
          assignedDealerName: mapping.currentUserName,
          assignedDealerEmployeeCode: mapping.currentUserEmployeeCode,
          assignedDealerRole: mapping.currentUserRole,
          isSalesPersonAssignedToSelf: true,
          assignedSalesPersonId: mapping.currentUserId,
          assignedSalesPersonName: mapping.currentUserName,
          assignedSalesPersonEmployeeCode: mapping.currentUserEmployeeCode,
          assignedSalesPersonRole: mapping.currentUserRole,
          mappingReason: 'Sales trader recommended self-assignment',
        );

      case RoleMappingScenario.unknown:
        // No automatic assignments for unknown roles
        return mapping;
    }
  }

  /// Update selected branch
  void updateBranch(BranchLocation branch) {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      final updatedMapping = currentState.roleMapping.copyWith(
        selectedBranch: branch,
        selectedBranchCode: branch.name,
        selectedBranchName: branch.displayName,
      );

      emit(currentState.copyWith(roleMapping: updatedMapping));
    }
  }

  /// Assign dealer to self
  void assignDealerToSelf() {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      final mapping = currentState.roleMapping;
      final updatedMapping = mapping.copyWith(
        isDealerAssignedToSelf: true,
        assignedDealerId: mapping.currentUserId,
        assignedDealerName: mapping.currentUserName,
        assignedDealerEmployeeCode: mapping.currentUserEmployeeCode,
        assignedDealerRole: mapping.currentUserRole,
        mappingReason: 'User chose to assign dealer role to self',
      );

      emit(currentState.copyWith(roleMapping: updatedMapping));
    }
  }

  /// Assign dealer to another user
  void assignDealerToOther(User dealer) {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      final updatedMapping = currentState.roleMapping.copyWith(
        isDealerAssignedToSelf: false,
        assignedDealerId: dealer.id,
        assignedDealerName: dealer.fullName,
        assignedDealerEmployeeCode: dealer.employeeCode,
        assignedDealerRole: dealer.userRole,
        mappingReason: 'User selected ${dealer.fullName} as dealer',
      );

      emit(currentState.copyWith(roleMapping: updatedMapping));
    }
  }

  /// Assign sales person to self
  void assignSalesPersonToSelf() {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      final mapping = currentState.roleMapping;
      final updatedMapping = mapping.copyWith(
        isSalesPersonAssignedToSelf: true,
        assignedSalesPersonId: mapping.currentUserId,
        assignedSalesPersonName: mapping.currentUserName,
        assignedSalesPersonEmployeeCode: mapping.currentUserEmployeeCode,
        assignedSalesPersonRole: mapping.currentUserRole,
        mappingReason: 'User chose to assign sales person role to self',
      );

      emit(currentState.copyWith(roleMapping: updatedMapping));
    }
  }

  /// Assign sales person to another user
  void assignSalesPersonToOther(User salesPerson) {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      final updatedMapping = currentState.roleMapping.copyWith(
        isSalesPersonAssignedToSelf: false,
        assignedSalesPersonId: salesPerson.id,
        assignedSalesPersonName: salesPerson.fullName,
        assignedSalesPersonEmployeeCode: salesPerson.employeeCode,
        assignedSalesPersonRole: salesPerson.userRole,
        mappingReason: 'User selected ${salesPerson.fullName} as sales person',
      );

      emit(currentState.copyWith(roleMapping: updatedMapping));
    }
  }

  /// Validate current mapping
  bool validateMapping() {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      final mapping = currentState.roleMapping;
      return mapping.isComplete && mapping.validationErrors.isEmpty;
    }
    return false;
  }

  /// Get current role mapping if loaded
  RoleMapping? getCurrentMapping() {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      return currentState.roleMapping;
    }
    return null;
  }

  /// Reset to initial state
  void reset() {
    emit(const RoleMappingInitial());
  }

  /// Generate mock users for demonstration (in real app, fetch from database)
  List<User> _generateMockUsers(User currentUser) {
    final mockUsers = <User>[];
    final now = DateTime.now();

    // Generate dealers for current business type and location
    if (currentUser.businessType == BusinessType.branch) {
      // Branch dealers
      mockUsers.add(User(
        id: 'dealer-001',
        employeeCode: 'EMP001',
        fullName: 'Rajesh Kumar',
        mobileNumber: '9876543210',
        emailAddress: 'rajesh.kumar@branch.com',
        userRole: UserRole.branchDealer,
        businessType: BusinessType.branch,
        branchLocation: currentUser.branchLocation,
        vertical: currentUser.vertical,
        createdAt: now,
        updatedAt: now,
      ));

      mockUsers.add(User(
        id: 'dealer-002',
        employeeCode: 'EMP003',
        fullName: 'Amit Patel',
        mobileNumber: '9876543211',
        emailAddress: 'amit.patel@branch.com',
        userRole: UserRole.branchDealer,
        businessType: BusinessType.branch,
        branchLocation: currentUser.branchLocation,
        vertical: currentUser.vertical,
        createdAt: now,
        updatedAt: now,
      ));
    } else {
      // Franchisee dealers
      mockUsers.add(User(
        id: 'dealer-003',
        employeeCode: 'FR001',
        fullName: 'Ganesh Sharma',
        mobileNumber: '9876543212',
        emailAddress: 'ganesh.sharma@franchisee.com',
        userRole: UserRole.franchiseeDealer,
        businessType: BusinessType.franchisee,
        branchLocation: currentUser.branchLocation,
        vertical: currentUser.vertical,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // Generate sales persons for current business type and location
    if (currentUser.businessType == BusinessType.branch) {
      // Branch sales
      mockUsers.add(User(
        id: 'sales-001',
        employeeCode: 'EMP002',
        fullName: 'Priya Shah',
        mobileNumber: '9876543213',
        emailAddress: 'priya.shah@branch.com',
        userRole: UserRole.branchSales,
        businessType: BusinessType.branch,
        branchLocation: currentUser.branchLocation,
        vertical: currentUser.vertical,
        createdAt: now,
        updatedAt: now,
      ));

      mockUsers.add(User(
        id: 'sales-002',
        employeeCode: 'EMP004',
        fullName: 'John Smith',
        mobileNumber: '9876543214',
        emailAddress: 'john.smith@branch.com',
        userRole: UserRole.branchSalesTrader,
        businessType: BusinessType.branch,
        branchLocation: currentUser.branchLocation,
        vertical: currentUser.vertical,
        createdAt: now,
        updatedAt: now,
      ));
    } else {
      // Franchisee sales
      mockUsers.add(User(
        id: 'sales-003',
        employeeCode: 'FR002',
        fullName: 'Meena Joshi',
        mobileNumber: '9876543215',
        emailAddress: 'meena.joshi@franchisee.com',
        userRole: UserRole.franchiseeSales,
        businessType: BusinessType.franchisee,
        branchLocation: currentUser.branchLocation,
        vertical: currentUser.vertical,
        createdAt: now,
        updatedAt: now,
      ));
    }

    // Filter out current user from available users
    return mockUsers.where((user) => user.id != currentUser.id).toList();
  }

  /// Get available dealers for selection
  List<User> getAvailableDealers() {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      return currentState.availableUsers
          .where((user) => user.userRole.isDealer || user.userRole.hasTrading)
          .toList();
    }
    return [];
  }

  /// Get available sales persons for selection
  List<User> getAvailableSalesPersons() {
    final currentState = state;
    if (currentState is RoleMappingLoaded) {
      return currentState.availableUsers
          .where((user) => 
            user.userRole == UserRole.branchSales ||
            user.userRole == UserRole.branchSalesTrader ||
            user.userRole == UserRole.franchiseeSales ||
            user.userRole == UserRole.franchiseeSalesTrader)
          .toList();
    }
    return [];
  }
}