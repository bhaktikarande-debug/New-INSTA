// lib/blocs/dashboard/dashboard_state.dart - FIXED WITHOUT DASHBOARDDATA CONFLICT

import 'package:equatable/equatable.dart';
import '../../models/lead_summary.dart';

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

/// Dashboard Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Load dashboard data
class DashboardLoadRequested extends DashboardEvent {
  const DashboardLoadRequested();
}

/// Refresh dashboard data
class DashboardRefreshRequested extends DashboardEvent {
  const DashboardRefreshRequested();
}

/// Search for leads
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