// lib/blocs/dashboard/dashboard_bloc.dart - FIXED IMPORT CONFLICTS

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';
import '../../models/relationship_type.dart';
import '../../models/lead_summary.dart' as lead_models; // ALIAS to avoid conflict
import '../../services/enhanced_supabase_service.dart';
import 'dashboard_state.dart'; // This has our DashboardData
import '../../models/user_model.dart' as app_user;
import 'dart:html' as html;
import 'dart:convert';

/// Dashboard BLoC - Compatible with existing code structure
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final EnhancedSupabaseService _supabaseService;
  app_user.User? _currentUser;

  // Constructor accepts supabaseService parameter
  DashboardBloc({required EnhancedSupabaseService supabaseService})
      : _supabaseService = supabaseService,
        super(DashboardLoading()) {
    // Handle existing events from dashboard_state.dart
    on<DashboardLoadRequested>(_onLoadRequested);
    on<DashboardRefreshRequested>(_onRefreshRequested);
    on<DashboardSearchChanged>(_onSearchChanged);
    on<DashboardFilterByStatus>(_onFilterByStatus);
    on<DashboardFilterByRelationship>(_onFilterByRelationship);
    on<DashboardClearFilters>(_onClearFilters);
    
    // Handle new events for user authentication
    on<DashboardInitialized>(_onInitialized);
    on<DashboardReset>(_onReset);
    on<DashboardNewClientTapped>(_onNewClientTapped);
  }

  /// Initialize dashboard with user context
  Future<void> _onInitialized(
    DashboardInitialized event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      print('🏠 DashboardBloc: Initializing dashboard for user: ${event.user.fullName} (${event.user.employeeCode})');
      
      _currentUser = event.user;
      
      // DEBUG: Check browser storage directly
      debugBrowserStorage();
      
      emit(DashboardLoading());

      // Debug: Check service data before loading
      _supabaseService.debugPrintMockData();
      
      // Get leads for the specific user
      final leads = await _supabaseService.getClientLeadsForUser(event.user.id);
      
      print('✅ DashboardBloc: Loaded ${leads.length} leads for user');
      
      // Debug current user details
      print('🔍 DASHBOARD DEBUG: Current user details...');
      print('   User ID: "${event.user.id}"');
      print('   User Name: "${event.user.fullName}"');
      print('   Employee Code: "${event.user.employeeCode}"');
      print('   All Leads Count: ${leads.length}');
      
      // FIXED: Use DashboardData from dashboard_state.dart (no conflict)
      final dashboardData = DashboardData.fromLeadsWithUser(leads, event.user);
      
      print('   Filtered Leads Count: ${dashboardData.filteredLeads.length}');

      emit(DashboardLoaded(dashboardData));
    } catch (e) {
      print('❌ DashboardBloc: Error initializing dashboard: $e');
      emit(DashboardError(message: 'Failed to load dashboard: ${e.toString()}'));
    }
  }

  /// Handle reset event
  void _onReset(
    DashboardReset event,
    Emitter<DashboardState> emit,
  ) {
    print('🔄 DashboardBloc: Reset requested');
    _currentUser = null;
    emit(DashboardLoading());
  }

  /// Handle load requested event - USER-SPECIFIC
  Future<void> _onLoadRequested(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    if (_currentUser == null) {
      print('❌ DashboardBloc: No current user set');
      emit(DashboardError(message: 'No user context available'));
      return;
    }

    try {
      print('📊 DashboardBloc: Loading leads for user: ${_currentUser!.id}');
      
      // DEBUG: Check browser storage
      debugBrowserStorage();
      
      emit(DashboardLoading());

      // Get leads for the current user only
      final leads = await _supabaseService.getClientLeadsForUser(_currentUser!.id);
      
      print('✅ DashboardBloc: Loaded ${leads.length} leads for user ${_currentUser!.id}');
      
      // FIXED: Use DashboardData from dashboard_state.dart (no conflict)
      final dashboardData = DashboardData.fromLeadsWithUser(leads, _currentUser!);

      emit(DashboardLoaded(dashboardData));
    } catch (e) {
      print('❌ DashboardBloc: Error loading leads: $e');
      emit(DashboardError(message: 'Failed to load dashboard: ${e.toString()}'));
    }
  }

  /// Handle refresh requested event - USER-SPECIFIC
  Future<void> _onRefreshRequested(
    DashboardRefreshRequested event,
    Emitter<DashboardState> emit,
  ) async {
    if (_currentUser == null) {
      print('❌ DashboardBloc: No current user set for refresh');
      return;
    }

    try {
      // Show refreshing state if we have existing data
      final currentState = state;
      if (currentState is DashboardLoaded) {
        emit(DashboardRefreshing(currentState.data));
      }

      print('🔄 DashboardBloc: Refreshing leads for user: ${_currentUser!.id}');
      
      // Debug service data
      print('🔍 DASHBOARD DEBUG: Calling debugPrintMockData()...');
      _supabaseService.debugPrintMockData();
      debugBrowserStorage();

      final leads = await _supabaseService.getClientLeadsForUser(_currentUser!.id);
      
      // FIXED: Use DashboardData from dashboard_state.dart (no conflict)
      final dashboardData = DashboardData.fromLeadsWithUser(leads, _currentUser!);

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

  /// Handle new client button tapped
  void _onNewClientTapped(
    DashboardNewClientTapped event,
    Emitter<DashboardState> emit,
  ) {
    print('➕ DashboardBloc: New client button tapped');
    // The navigation will be handled by the UI layer
    // This event is mainly for logging and potential future logic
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

  /// DEBUG: Direct browser storage check
  void debugBrowserStorage() {
    print('🔍 DIRECT BROWSER STORAGE CHECK:');
    try {
      // Check if we're in a web environment
      print('   Running in web environment');
      
      // Try to access localStorage directly
      var storage = html.window.localStorage;
      print('   localStorage available: ${storage != null}');
      
      // Check for our specific data
      var leadsData = storage['insta_kyc_leads'];
      if (leadsData != null && leadsData.isNotEmpty) {
        var decoded = jsonDecode(leadsData);
        print('   Raw leads in storage: ${decoded.length}');
        for (var lead in decoded) {
          print('   Lead: UserID=${lead['user_id']}, Mobile=${lead['mobile_number']}, Status=${lead['lead_status']}');
        }
      } else {
        print('   No leads found in localStorage');
      }
      
      // Check if users are stored
      var usersData = storage['insta_kyc_users'];
      if (usersData != null && usersData.isNotEmpty) {
        var decodedUsers = jsonDecode(usersData);
        print('   Users in storage: ${decodedUsers.length}');
      } else {
        print('   No users found in localStorage');
      }
      
      // Check initialization flag
      var initFlag = storage['insta_kyc_initialized'];
      print('   Initialization flag: $initFlag');
      
    } catch (e) {
      print('   Error accessing browser storage: $e');
    }
  }

  /// Get current user
  app_user.User? get currentUser => _currentUser;
}