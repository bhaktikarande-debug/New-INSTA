// lib/blocs/dashboard/dashboard_state.dart - FIXED USER CONSTRUCTOR

import 'package:equatable/equatable.dart';
import '../../models/lead_summary.dart'
    as lead_models; // ALIAS to avoid conflict
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/user_model.dart' as app_user;

/// Base Dashboard State
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// Loading State
class DashboardLoading extends DashboardState {}

/// Error State
class DashboardError extends DashboardState {
  final String message;

  const DashboardError({required this.message});

  @override
  List<Object> get props => [message];
}

/// Loaded State
class DashboardLoaded extends DashboardState {
  final DashboardData data;

  const DashboardLoaded(this.data);

  @override
  List<Object> get props => [data];
}

/// Refreshing State (when data already exists but refreshing)
class DashboardRefreshing extends DashboardState {
  final DashboardData data;

  const DashboardRefreshing(this.data);

  @override
  List<Object> get props => [data];
}

/// Dashboard Data Container - COMPLETE IMPLEMENTATION
class DashboardData extends Equatable {
  final app_user.User currentUser;
  final List<ClientLead> allLeads;
  final List<ClientLead> filteredLeads;
  final String searchQuery;
  final LeadStatus? selectedStatusFilter;
  final RelationshipType? selectedRelationshipFilter;
  final lead_models.LeadSummary summary;

  const DashboardData({
    required this.currentUser,
    required this.allLeads,
    required this.filteredLeads,
    required this.summary,
    this.searchQuery = '',
    this.selectedStatusFilter,
    this.selectedRelationshipFilter,
  });

  /// Create from leads list with user - FIXED METHOD
  factory DashboardData.fromLeadsWithUser(
      List<ClientLead> leads, app_user.User user) {
    final summary = lead_models.LeadSummary.fromLeads(leads);

    return DashboardData(
      currentUser: user,
      allLeads: leads,
      filteredLeads: leads,
      summary: summary,
      searchQuery: '',
      selectedStatusFilter: null,
      selectedRelationshipFilter: null,
    );
  }

  /// Create from leads list (for backward compatibility)
  factory DashboardData.fromLeads(List<ClientLead> leads) {
    // FIXED: Create a default user with ALL required parameters and correct enum values
    final now = DateTime.now();
    final defaultUser = app_user.User(
      id: 'default',
      employeeCode: 'DEFAULT',
      fullName: 'Default User',
      mobileNumber: '0000000000',
      emailAddress: 'default@example.com',
      userRole: app_user.UserRole.branchDealer, // Correct enum value
      businessType: app_user.BusinessType.branch, // Correct enum value
      branchLocation: app_user.BranchLocation.andheri, // Correct enum value
      vertical: app_user
          .Vertical.ebg, // FIXED: Using correct enum value (ebg, not trading)
      isActive: true,
      createdAt: now, // FIXED: Added required parameter
      updatedAt: now, // FIXED: Added required parameter
      lastLoginAt: null, // Optional parameter
    );

    return DashboardData.fromLeadsWithUser(leads, defaultUser);
  }

  /// Copy with new values
  DashboardData copyWith({
    app_user.User? currentUser,
    List<ClientLead>? allLeads,
    List<ClientLead>? filteredLeads,
    String? searchQuery,
    LeadStatus? selectedStatusFilter,
    RelationshipType? selectedRelationshipFilter,
    bool clearStatusFilter = false,
    bool clearRelationshipFilter = false,
  }) {
    final updatedLeads = allLeads ?? this.allLeads;
    final updatedSummary = lead_models.LeadSummary.fromLeads(updatedLeads);

    return DashboardData(
      currentUser: currentUser ?? this.currentUser,
      allLeads: updatedLeads,
      filteredLeads: filteredLeads ?? this.filteredLeads,
      summary: updatedSummary,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatusFilter: clearStatusFilter
          ? null
          : (selectedStatusFilter ?? this.selectedStatusFilter),
      selectedRelationshipFilter: clearRelationshipFilter
          ? null
          : (selectedRelationshipFilter ?? this.selectedRelationshipFilter),
    );
  }

  /// Clear all filters
  DashboardData clearFilters() {
    return DashboardData(
      currentUser: currentUser,
      allLeads: allLeads,
      filteredLeads: allLeads, // Reset to all leads
      summary: summary,
      searchQuery: '',
      selectedStatusFilter: null,
      selectedRelationshipFilter: null,
    );
  }

  @override
  List<Object?> get props => [
        currentUser,
        allLeads,
        filteredLeads,
        summary,
        searchQuery,
        selectedStatusFilter,
        selectedRelationshipFilter,
      ];
}

/// Dashboard Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Initialize dashboard with user - FIXED CONSTRUCTOR
class DashboardInitialized extends DashboardEvent {
  final app_user.User user;

  const DashboardInitialized({required this.user});

  @override
  List<Object> get props => [user];
}

/// Reset dashboard - FIXED CONSTRUCTOR
class DashboardReset extends DashboardEvent {
  const DashboardReset();
}

/// Load dashboard data - FIXED CONSTRUCTOR
class DashboardLoadRequested extends DashboardEvent {
  const DashboardLoadRequested();
}

/// Refresh dashboard data
class DashboardRefreshRequested extends DashboardEvent {
  const DashboardRefreshRequested();
}

/// Search for leads - FIXED CONSTRUCTOR
class DashboardSearchChanged extends DashboardEvent {
  final String query;

  const DashboardSearchChanged(this.query);

  @override
  List<Object> get props => [query];
}

/// Filter by status
class DashboardFilterByStatus extends DashboardEvent {
  final dynamic status; // Can be null to clear filter

  const DashboardFilterByStatus(this.status);

  @override
  List<Object?> get props => [status];
}

/// Filter by relationship
class DashboardFilterByRelationship extends DashboardEvent {
  final dynamic relationshipType; // Can be null to clear filter

  const DashboardFilterByRelationship(this.relationshipType);

  @override
  List<Object?> get props => [relationshipType];
}

/// Clear all filters
class DashboardClearFilters extends DashboardEvent {
  const DashboardClearFilters();
}

/// New client button tapped - FIXED CONSTRUCTOR
class DashboardNewClientTapped extends DashboardEvent {
  const DashboardNewClientTapped();
}
