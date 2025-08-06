// lib/blocs/dashboard/dashboard_event.dart - Complete Dashboard Events

import 'package:equatable/equatable.dart';

/// Base dashboard event
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Load dashboard data
class LoadDashboard extends DashboardEvent {
  const LoadDashboard();

  @override
  String toString() => 'LoadDashboard';
}

/// Search leads with query
class SearchLeads extends DashboardEvent {
  final String query;

  const SearchLeads(this.query);

  @override
  List<Object?> get props => [query];

  @override
  String toString() => 'SearchLeads { query: $query }';
}

/// Filter leads by stage
class FilterByStage extends DashboardEvent {
  final String stageFilter;

  const FilterByStage(this.stageFilter);

  @override
  List<Object?> get props => [stageFilter];

  @override
  String toString() => 'FilterByStage { stageFilter: $stageFilter }';
}

/// Refresh dashboard data
class RefreshDashboard extends DashboardEvent {
  const RefreshDashboard();

  @override
  String toString() => 'RefreshDashboard';
}

/// Clear all filters
class ClearFilters extends DashboardEvent {
  const ClearFilters();

  @override
  String toString() => 'ClearFilters';
}

/// Update lead status locally
class UpdateLeadStatus extends DashboardEvent {
  final String leadId;
  final String newStatus;

  const UpdateLeadStatus({
    required this.leadId,
    required this.newStatus,
  });

  @override
  List<Object?> get props => [leadId, newStatus];

  @override
  String toString() => 'UpdateLeadStatus { leadId: $leadId, newStatus: $newStatus }';
}