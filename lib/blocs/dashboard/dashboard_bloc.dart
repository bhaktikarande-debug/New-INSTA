// lib/blocs/dashboard/dashboard_bloc.dart - FIXED IMPORTS

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/lead_summary.dart';
import '../../services/supabase_service.dart';
import 'dashboard_state.dart';

/// Dashboard BLoC - Manages dashboard state and operations
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final SupabaseService _supabaseService = SupabaseService();

  DashboardBloc() : super(DashboardLoading()) {
    on<DashboardLoadRequested>(_onLoadRequested);
    on<DashboardRefreshRequested>(_onRefreshRequested);
    on<DashboardSearchChanged>(_onSearchChanged);
    on<DashboardFilterByStatus>(_onFilterByStatus);
    on<DashboardFilterByRelationship>(_onFilterByRelationship);
    on<DashboardClearFilters>(_onClearFilters);
  }

  /// Handle load requested event
  Future<void> _onLoadRequested(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      emit(DashboardLoading());

      final leads = await _supabaseService.getAllClientLeads();
      final dashboardData = DashboardData.fromLeads(leads);

      emit(DashboardLoaded(dashboardData));
    } catch (e) {
      emit(DashboardError(message: 'Failed to load dashboard: ${e.toString()}'));
    }
  }

  /// Handle refresh requested event
  Future<void> _onRefreshRequested(
    DashboardRefreshRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      // Show refreshing state if we have existing data
      final currentState = state;
      if (currentState is DashboardLoaded) {
        emit(DashboardRefreshing(currentState.data));
      }

      final leads = await _supabaseService.getAllClientLeads();
      final dashboardData = DashboardData.fromLeads(leads);

      emit(DashboardLoaded(dashboardData));
    } catch (e) {
      emit(DashboardError(message: 'Failed to refresh dashboard: ${e.toString()}'));
    }
  }

  /// Handle search changed event
  void _onSearchChanged(
    DashboardSearchChanged event,
    Emitter<DashboardState> emit,
  ) {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      final filteredLeads = _filterLeads(
        currentState.data.allLeads,
        searchQuery: event.query,
        statusFilter: currentState.data.selectedStatusFilter,
        relationshipFilter: currentState.data.selectedRelationshipFilter,
      );

      final updatedData = currentState.data.copyWith(
        filteredLeads: filteredLeads,
        searchQuery: event.query,
      );

      emit(DashboardLoaded(updatedData));
    }
  }

  /// Handle filter by status event
  void _onFilterByStatus(
    DashboardFilterByStatus event,
    Emitter<DashboardState> emit,
  ) {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      final statusFilter = event.status as LeadStatus?;
      
      final filteredLeads = _filterLeads(
        currentState.data.allLeads,
        searchQuery: currentState.data.searchQuery,
        statusFilter: statusFilter,
        relationshipFilter: currentState.data.selectedRelationshipFilter,
      );

      final updatedData = currentState.data.copyWith(
        filteredLeads: filteredLeads,
        selectedStatusFilter: statusFilter,
      );

      emit(DashboardLoaded(updatedData));
    }
  }

  /// Handle filter by relationship event
  void _onFilterByRelationship(
    DashboardFilterByRelationship event,
    Emitter<DashboardState> emit,
  ) {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      final relationshipFilter = event.relationshipType as RelationshipType?;
      
      final filteredLeads = _filterLeads(
        currentState.data.allLeads,
        searchQuery: currentState.data.searchQuery,
        statusFilter: currentState.data.selectedStatusFilter,
        relationshipFilter: relationshipFilter,
      );

      final updatedData = currentState.data.copyWith(
        filteredLeads: filteredLeads,
        selectedRelationshipFilter: relationshipFilter,
      );

      emit(DashboardLoaded(updatedData));
    }
  }

  /// Handle clear filters event
  void _onClearFilters(
    DashboardClearFilters event,
    Emitter<DashboardState> emit,
  ) {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      final clearedData = currentState.data.clearFilters();
      emit(DashboardLoaded(clearedData));
    }
  }

  /// Filter leads based on search query and filters
  List<ClientLead> _filterLeads(
    List<ClientLead> leads, {
    String? searchQuery,
    LeadStatus? statusFilter,
    RelationshipType? relationshipFilter,
  }) {
    var filteredLeads = leads;

    // Apply search filter
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filteredLeads = filteredLeads.where((lead) {
        return lead.mobileNumber.contains(query) ||
            (lead.fullName?.toLowerCase().contains(query) ?? false) ||
            (lead.panNumber?.toLowerCase().contains(query) ?? false) ||
            (lead.emailAddress?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Apply status filter
    if (statusFilter != null) {
      filteredLeads = filteredLeads.where((lead) {
        return lead.leadStatus == statusFilter;
      }).toList();
    }

    // Apply relationship filter
    if (relationshipFilter != null) {
      filteredLeads = filteredLeads.where((lead) {
        return lead.relationshipType == relationshipFilter;
      }).toList();
    }

    return filteredLeads;
  }
}