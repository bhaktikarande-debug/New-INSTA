// lib/models/lead_summary.dart - UPDATED LEAD SUMMARY MODEL

import 'package:equatable/equatable.dart';
import 'client_lead_model.dart';
import 'relationship_type.dart';

/// Lead Summary Model - Represents dashboard statistics and metrics
class LeadSummary extends Equatable {
  final int totalLeads;
  final int uniqueMobileNumbers;
  final Map<LeadStatus, int> statusDistribution;
  final Map<RelationshipType, int> relationshipDistribution;
  final double averageCompletionPercentage;
  final DateTime? lastUpdated;

  const LeadSummary({
    required this.totalLeads,
    required this.uniqueMobileNumbers,
    required this.statusDistribution,
    required this.relationshipDistribution,
    required this.averageCompletionPercentage,
    this.lastUpdated,
  });

  /// Create from list of leads
  factory LeadSummary.fromLeads(List<ClientLead> leads) {
    final statusDistribution = <LeadStatus, int>{};
    final relationshipDistribution = <RelationshipType, int>{};
    final uniqueMobiles = <String>{};
    double totalCompletion = 0.0;

    for (final lead in leads) {
      // Count statuses
      statusDistribution[lead.leadStatus] = 
          (statusDistribution[lead.leadStatus] ?? 0) + 1;

      // Count relationships
      relationshipDistribution[lead.relationshipType] = 
          (relationshipDistribution[lead.relationshipType] ?? 0) + 1;

      // Count unique mobiles
      uniqueMobiles.add(lead.mobileNumber);

      // Sum completion percentages
      totalCompletion += lead.completionPercentage;
    }

    final averageCompletion = leads.isNotEmpty 
        ? totalCompletion / leads.length 
        : 0.0;

    return LeadSummary(
      totalLeads: leads.length,
      uniqueMobileNumbers: uniqueMobiles.length,
      statusDistribution: statusDistribution,
      relationshipDistribution: relationshipDistribution,
      averageCompletionPercentage: averageCompletion,
      lastUpdated: DateTime.now(),
    );
  }

  /// Create empty summary
  factory LeadSummary.empty() {
    return const LeadSummary(
      totalLeads: 0,
      uniqueMobileNumbers: 0,
      statusDistribution: {},
      relationshipDistribution: {},
      averageCompletionPercentage: 0.0,
    );
  }

  /// Get count for specific status
  int getStatusCount(LeadStatus status) {
    return statusDistribution[status] ?? 0;
  }

  /// Get count for specific relationship
  int getRelationshipCount(RelationshipType relationship) {
    return relationshipDistribution[relationship] ?? 0;
  }

  /// Get pending leads count
  int get pendingLeads => getStatusCount(LeadStatus.pending);

  /// Get completed leads count
  int get completedLeads => 
      getStatusCount(LeadStatus.approved) + getStatusCount(LeadStatus.converted);

  /// Get in-progress leads count
  int get inProgressLeads => 
      getStatusCount(LeadStatus.emailVerified) +
      getStatusCount(LeadStatus.panVerified) +
      getStatusCount(LeadStatus.inProgress) +
      getStatusCount(LeadStatus.documentsUploaded) +
      getStatusCount(LeadStatus.esignCompleted);

  /// Get conversion rate as percentage
  double get conversionRate {
    if (totalLeads == 0) return 0.0;
    return (getStatusCount(LeadStatus.converted) / totalLeads) * 100;
  }

  /// Get approval rate as percentage
  double get approvalRate {
    if (totalLeads == 0) return 0.0;
    return (completedLeads / totalLeads) * 100;
  }

  /// Check if summary is recent (within last 5 minutes)
  bool get isRecent {
    if (lastUpdated == null) return false;
    final difference = DateTime.now().difference(lastUpdated!);
    return difference.inMinutes < 5;
  }

  @override
  List<Object?> get props => [
        totalLeads,
        uniqueMobileNumbers,
        statusDistribution,
        relationshipDistribution,
        averageCompletionPercentage,
        lastUpdated,
      ];

  @override
  String toString() {
    return 'LeadSummary{total: $totalLeads, unique: $uniqueMobileNumbers, completion: ${averageCompletionPercentage.toStringAsFixed(1)}%}';
  }
}

/// Dashboard Data Model - Complete dashboard state
class DashboardData extends Equatable {
  final List<ClientLead> allLeads;
  final List<ClientLead> filteredLeads;
  final LeadSummary summary;
  final String searchQuery;
  final LeadStatus? selectedStatusFilter;
  final RelationshipType? selectedRelationshipFilter;
  final DateTime lastRefreshed;

  const DashboardData({
    required this.allLeads,
    required this.filteredLeads,
    required this.summary,
    this.searchQuery = '',
    this.selectedStatusFilter,
    this.selectedRelationshipFilter,
    required this.lastRefreshed,
  });

  /// Create from list of leads
  factory DashboardData.fromLeads(List<ClientLead> leads) {
    final summary = LeadSummary.fromLeads(leads);
    return DashboardData(
      allLeads: leads,
      filteredLeads: leads,
      summary: summary,
      lastRefreshed: DateTime.now(),
    );
  }

  /// Get total leads count
  int get totalLeads => allLeads.length;

  /// Get filtered leads count
  int get filteredLeadsCount => filteredLeads.length;

  /// Get unique mobile numbers count
  int get uniqueMobileNumbers => summary.uniqueMobileNumbers;

  /// Get status distribution
  Map<LeadStatus, int> get statusDistribution => summary.statusDistribution;

  /// Get relationship distribution
  Map<RelationshipType, int> get relationshipDistribution => summary.relationshipDistribution;

  /// Copy with method for state updates
  DashboardData copyWith({
    List<ClientLead>? allLeads,
    List<ClientLead>? filteredLeads,
    LeadSummary? summary,
    String? searchQuery,
    LeadStatus? selectedStatusFilter,
    RelationshipType? selectedRelationshipFilter,
    DateTime? lastRefreshed,
  }) {
    return DashboardData(
      allLeads: allLeads ?? this.allLeads,
      filteredLeads: filteredLeads ?? this.filteredLeads,
      summary: summary ?? this.summary,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatusFilter: selectedStatusFilter ?? this.selectedStatusFilter,
      selectedRelationshipFilter: selectedRelationshipFilter ?? this.selectedRelationshipFilter,
      lastRefreshed: lastRefreshed ?? this.lastRefreshed,
    );
  }

  /// Clear all filters
  DashboardData clearFilters() {
    return copyWith(
      filteredLeads: allLeads,
      searchQuery: '',
      selectedStatusFilter: null,
      selectedRelationshipFilter: null,
    );
  }

  @override
  List<Object?> get props => [
        allLeads,
        filteredLeads,
        summary,
        searchQuery,
        selectedStatusFilter,
        selectedRelationshipFilter,
        lastRefreshed,
      ];
}