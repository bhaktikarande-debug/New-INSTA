// lib/screens/enhanced_rm_dashboard_screen.dart - NO CARDS VERSION WITH 3D PIE CHART

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import '../blocs/dashboard/dashboard_bloc.dart';
import '../blocs/dashboard/dashboard_state.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/lead_summary.dart';
import '../config/app_theme.dart';
import 'add_new_client_screen.dart';
import 'email_registration_screen.dart';
import 'pan_verification_screen.dart';
import 'bank_registration_screen.dart';
import 'basic_details_screen.dart';
import 'nomination_screen.dart';
import 'nominee_registration_screen.dart';
import 'segment_selection_screen.dart';
import 'preview_screen.dart';
import 'client_link_generation_screen.dart';
import 'client_preview_screen.dart';
import 'esign_screen.dart';

/// Dashboard Filter Groups for Better Organization
class DashboardFilterGroups {
  
  // 5 Logical Groups based on Journey Stages
  static final Map<String, List<LeadStatus>> filterGroups = {
    'Lead Creation': [
      LeadStatus.pending, // Lead Created
    ],
    
    'RM Journey': [
      LeadStatus.emailVerified,           // Email Registered
      LeadStatus.panVerified,             // PAN Registered  
      LeadStatus.bankRegistered,          // Bank Registered
      LeadStatus.basicDetailsCompleted,   // Basic Details
      LeadStatus.nominationCompleted,     // Nomination
      LeadStatus.nomineesRegistered,      // Nominees
      LeadStatus.segmentSelected,         // Segments
      LeadStatus.previewCompleted,        // RM Preview
    ],
    
    'Client Journey': [
      LeadStatus.inProgress,              // Mobile/Email Verification
      LeadStatus.documentsUploaded,       // Documents Upload
      LeadStatus.clientPreview,           // Client Review
      LeadStatus.esignCompleted,          // E-signature
    ],
    
    'HO Verification': [
      LeadStatus.approved,                // HO Approved
    ],
    
    'Client Activated': [
      LeadStatus.converted,               // Successfully Activated
      LeadStatus.rejected,                // Application Rejected
      LeadStatus.deleted,                 // Lead Deleted
    ],
  };

  // Group Colors for Visual Organization
  static final Map<String, Color> groupColors = {
    'Lead Creation': Colors.orange,
    'RM Journey': Colors.blue,
    'Client Journey': Colors.purple,
    'HO Verification': Colors.teal,
    'Client Activated': Colors.green,
  };

  // Group Icons for Better UX
  static final Map<String, IconData> groupIcons = {
    'Lead Creation': Icons.add_circle_outline,
    'RM Journey': Icons.person_outline,
    'Client Journey': Icons.smartphone,
    'HO Verification': Icons.verified_user,
    'Client Activated': Icons.check_circle,
  };

  // Get count for specific group
  static int getGroupCount(String groupName, Map<LeadStatus, int> statusDistribution) {
    final statuses = filterGroups[groupName] ?? [];
    return statuses.fold(0, (sum, status) => sum + (statusDistribution[status] ?? 0));
  }

  // Get all statuses in a group
  static List<LeadStatus> getStatusesInGroup(String groupName) {
    return filterGroups[groupName] ?? [];
  }

  // Get group name for a status
  static String? getGroupForStatus(LeadStatus status) {
    for (final entry in filterGroups.entries) {
      if (entry.value.contains(status)) {
        return entry.key;
      }
    }
    return null;
  }
}

/// Enhanced RM Dashboard Screen without Cards
class EnhancedRMDashboardScreen extends StatelessWidget {
  const EnhancedRMDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardBloc()..add(const DashboardLoadRequested()),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RM Dashboard'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => context
                .read<DashboardBloc>()
                .add(const DashboardRefreshRequested()),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Dashboard',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (context) => const AddNewClientScreen(),
            ),
          );

          if (result == true && context.mounted) {
            context
                .read<DashboardBloc>()
                .add(const DashboardRefreshRequested());
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('New Client'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const _LoadingView();
          }

          if (state is DashboardError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context
                  .read<DashboardBloc>()
                  .add(const DashboardLoadRequested()),
            );
          }

          if (state is DashboardLoaded) {
            return _OptimizedDashboardContent(data: state.data);
          }

          if (state is DashboardRefreshing) {
            return _OptimizedDashboardContent(
              data: state.data,
              isRefreshing: true,
            );
          }

          return const _LoadingView();
        },
      ),
    );
  }
}

// =================
// OPTIMIZED DASHBOARD CONTENT WITH 3D PIE CHART
// =================

class _OptimizedDashboardContent extends StatefulWidget {
  final DashboardData data;
  final bool isRefreshing;

  const _OptimizedDashboardContent({
    required this.data,
    this.isRefreshing = false,
  });

  @override
  State<_OptimizedDashboardContent> createState() => _OptimizedDashboardContentState();
}

class _OptimizedDashboardContentState extends State<_OptimizedDashboardContent> {
  final TextEditingController _searchController = TextEditingController();
  String? selectedFilterGroup;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.data.searchQuery;
    
    // Determine which group is currently selected based on status filter
    if (widget.data.selectedStatusFilter != null) {
      selectedFilterGroup = DashboardFilterGroups.getGroupForStatus(widget.data.selectedStatusFilter!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<DashboardBloc>().add(const DashboardRefreshRequested());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Type Banner
            _buildAccountTypeBanner(),
            const SizedBox(height: 16),

            // Enhanced Search Section
            _buildEnhancedSearchSection(context),
            const SizedBox(height: 20),

            // Refreshing indicator
            if (widget.isRefreshing) _buildRefreshingIndicator(),

            // Journey Summary
            _buildJourneySummary(),
            const SizedBox(height: 20),

            // Grouped Filter System
            _buildGroupedFilterSystem(context),
            const SizedBox(height: 16),

            // 3D Pie Chart - COMPACT VERSION
            _buildEnhancedLeadFunnel(context),
            const SizedBox(height: 24),

            // Enhanced All Leads List
            _buildEnhancedAllLeads(context),

            // Bottom padding
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // Journey Summary - SIMPLIFIED WITHOUT INDIVIDUAL CARDS
  Widget _buildJourneySummary() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dashboard, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'Journey Overview',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Simple row of journey stages WITHOUT CARDS
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: DashboardFilterGroups.filterGroups.entries.map((entry) {
              final groupName = entry.key;
              final count = DashboardFilterGroups.getGroupCount(
                groupName, 
                widget.data.statusDistribution
              );
              final color = DashboardFilterGroups.groupColors[groupName]!;
              final icon = DashboardFilterGroups.groupIcons[groupName]!;
              final isSelected = selectedFilterGroup == groupName;

              return InkWell(
                onTap: () => _toggleGroupFilter(groupName),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon, 
                        color: color, 
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        count.toString(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        groupName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: color.withOpacity(0.8),
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Grouped Filter System
  Widget _buildGroupedFilterSystem(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.filter_list, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Filter by Journey Stage',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              if (selectedFilterGroup != null || widget.data.selectedStatusFilter != null)
                TextButton.icon(
                  onPressed: _clearAllFilters,
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('Clear All'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Show individual status chips for selected group
          if (selectedFilterGroup != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DashboardFilterGroups.groupColors[selectedFilterGroup]!.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: DashboardFilterGroups.groupColors[selectedFilterGroup]!.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        DashboardFilterGroups.groupIcons[selectedFilterGroup],
                        color: DashboardFilterGroups.groupColors[selectedFilterGroup],
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        selectedFilterGroup!,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: DashboardFilterGroups.groupColors[selectedFilterGroup],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${DashboardFilterGroups.getGroupCount(selectedFilterGroup!, widget.data.statusDistribution)} leads',
                        style: TextStyle(
                          fontSize: 12,
                          color: DashboardFilterGroups.groupColors[selectedFilterGroup]!.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: DashboardFilterGroups.getStatusesInGroup(selectedFilterGroup!).map((status) {
                      final isSelected = widget.data.selectedStatusFilter == status;
                      final count = widget.data.statusDistribution[status] ?? 0;
                      
                      return FilterChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _getDashboardFilterLabel(status),
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                count.toString(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          context.read<DashboardBloc>().add(
                            DashboardFilterByStatus(selected ? status : null),
                          );
                        },
                        selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Show message when no group is selected
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey.shade600, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Select a journey stage above to filter by specific statuses',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Enhanced Search Section
  Widget _buildEnhancedSearchSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.search, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'Search Leads',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              // Enhanced stats display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.analytics, size: 14, color: AppTheme.primaryBlue),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.data.filteredLeadsCount} of ${widget.data.totalLeads} leads',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by mobile, name, PAN, or bank account...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        context.read<DashboardBloc>().add(
                              const DashboardSearchChanged(''),
                            );
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (value) {
              context.read<DashboardBloc>().add(
                    DashboardSearchChanged(value),
                  );
            },
          ),
          if (widget.data.searchQuery.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search, size: 14, color: Colors.blue.shade700),
                  const SizedBox(width: 4),
                  Text(
                    'Showing ${widget.data.filteredLeadsCount} results for "${widget.data.searchQuery}"',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 3D Pie Chart - Compact Lead Conversion
  Widget _buildEnhancedLeadFunnel(BuildContext context) {
    final totalLeads = widget.data.totalLeads;
    final statusCounts = widget.data.statusDistribution;

    if (totalLeads == 0) {
      return Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(
          child: Text('No leads data available'),
        ),
      );
    }

    // Create pie chart data
    final pieData = [
      {
        'label': 'New Leads',
        'count': statusCounts[LeadStatus.pending] ?? 0,
        'color': AppTheme.warningOrange,
        'icon': Icons.fiber_new,
      },
      {
        'label': 'RM Pipeline',
        'count': (statusCounts[LeadStatus.emailVerified] ?? 0) +
                  (statusCounts[LeadStatus.panVerified] ?? 0) +
                  (statusCounts[LeadStatus.bankRegistered] ?? 0) +
                  (statusCounts[LeadStatus.basicDetailsCompleted] ?? 0) +
                  (statusCounts[LeadStatus.nominationCompleted] ?? 0) +
                  (statusCounts[LeadStatus.nomineesRegistered] ?? 0) +
                  (statusCounts[LeadStatus.segmentSelected] ?? 0) +
                  (statusCounts[LeadStatus.previewCompleted] ?? 0),
        'color': AppTheme.primaryBlue,
        'icon': Icons.trending_up,
      },
      {
        'label': 'Client Actions',
        'count': (statusCounts[LeadStatus.inProgress] ?? 0) +
                  (statusCounts[LeadStatus.documentsUploaded] ?? 0) +
                  (statusCounts[LeadStatus.clientPreview] ?? 0),
        'color': Colors.purple,
        'icon': Icons.smartphone,
      },
      {
        'label': 'Completed',
        'count': (statusCounts[LeadStatus.esignCompleted] ?? 0) +
                  (statusCounts[LeadStatus.approved] ?? 0) +
                  (statusCounts[LeadStatus.converted] ?? 0),
        'color': AppTheme.successGreen,
        'icon': Icons.check_circle,
      },
    ].where((data) => (data['count'] as int) > 0).toList(); // Only show non-zero segments

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.pie_chart, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'Lead Conversion Overview',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$totalLeads Total',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Compact layout with pie chart and legend side by side
          Row(
            children: [
              // 3D Pie Chart
              Expanded(
                flex: 1,
                child: Container(
                  height: 140,
                  child: CustomPaint(
                    painter: PieChart3D(pieData, totalLeads),
                    child: Container(),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Compact Legend
              Expanded(
                flex: 1,
                child: Column(
                  children: pieData.map((data) {
                    final count = data['count'] as int;
                    final percentage = (count / totalLeads) * 100;
                    final color = data['color'] as Color;
                    final label = data['label'] as String;
                    final icon = data['icon'] as IconData;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: color.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(icon, size: 14, color: color),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[800],
                                  ),
                                ),
                                Text(
                                  '$count (${percentage.toStringAsFixed(1)}%)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Conversion rate summary
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.successGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCompactMetric('Pipeline', 
                  (pieData.length > 1 ? pieData[1]['count'] as int : 0).toString(), 
                  AppTheme.primaryBlue),
                _buildCompactMetric('In Progress', 
                  (pieData.length > 2 ? pieData[2]['count'] as int : 0).toString(), 
                  Colors.purple),
                _buildCompactMetric('Success Rate', 
                  '${totalLeads > 0 ? (((statusCounts[LeadStatus.converted] ?? 0) / totalLeads) * 100).toStringAsFixed(1) : 0}%', 
                  AppTheme.successGreen),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  // Enhanced All Leads List
  Widget _buildEnhancedAllLeads(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.list_alt, color: theme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'All Leads',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  // Show filter indicator
                  if (selectedFilterGroup != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: DashboardFilterGroups.groupColors[selectedFilterGroup]!.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: DashboardFilterGroups.groupColors[selectedFilterGroup]!.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            DashboardFilterGroups.groupIcons[selectedFilterGroup],
                            size: 12,
                            color: DashboardFilterGroups.groupColors[selectedFilterGroup],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            selectedFilterGroup!,
                            style: TextStyle(
                              fontSize: 10,
                              color: DashboardFilterGroups.groupColors[selectedFilterGroup],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${widget.data.filteredLeadsCount} leads',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.data.filteredLeads.isEmpty)
            _buildEmptyState(context)
          else
            Container(
              height: 400,
              child: ListView.separated(
                itemCount: widget.data.filteredLeads.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final lead = widget.data.filteredLeads[index];
                  return _buildLeadItem(context, lead);
                },
              ),
            ),
        ],
      ),
    );
  }

  // Account Type Banner
  Widget _buildAccountTypeBanner() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.account_balance, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account Type: Trading + DP',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'All leads are mapped to Trading + Demat services',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryBlue.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshingIndicator() {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text('Refreshing data...'),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            'No leads found',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.data.searchQuery.isNotEmpty
                ? 'Try adjusting your search or filters'
                : 'Create your first client lead to get started',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Lead Item
  Widget _buildLeadItem(BuildContext context, ClientLead lead) {
    return InkWell(
      onTap: () => _navigateToAppropriateScreen(context, lead),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: _getRelationshipColor(lead.relationshipType)
                      .withOpacity(0.1),
                  child: Icon(
                    _getRelationshipIcon(lead.relationshipType),
                    size: 18,
                    color: _getRelationshipColor(lead.relationshipType),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            lead.formattedMobileNumber,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color:
                                  _getRelationshipColor(lead.relationshipType)
                                      .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              lead.relationshipType.displayName,
                              style: TextStyle(
                                fontSize: 10,
                                color: _getRelationshipColor(
                                    lead.relationshipType),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (lead.fullName != null && lead.fullName!.isNotEmpty)
                        Text(
                          '👤 ${lead.fullName}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      if (lead.panNumber != null && lead.panNumber!.isNotEmpty)
                        Text(
                          '🆔 ${lead.panNumber}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      // Bank Account Display
                      if (lead.bankAccountNumber != null &&
                          lead.bankAccountNumber!.isNotEmpty)
                        Text(
                          '🏦 ${lead.formattedBankAccount}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      // CVL KRA Mode Display
                      if (lead.cvlKraMode != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance,
                              size: 12,
                              color: _getCvlKraColorSafe(lead.cvlKraMode),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getCvlKraColorSafe(lead.cvlKraMode)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getCvlKraColorSafe(lead.cvlKraMode)
                                      .withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                _getCvlKraShortDisplaySafe(lead.cvlKraMode),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _getCvlKraColorSafe(lead.cvlKraMode),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.getStatusColor(lead.leadStatus.name)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        lead.leadStatus.displayName,
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.getStatusColor(lead.leadStatus.name),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatStageTimestamp(lead),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${lead.stageDescription} • ${_getNextAction(lead)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper Methods
  void _toggleGroupFilter(String groupName) {
    if (selectedFilterGroup == groupName) {
      // Clear filter
      setState(() {
        selectedFilterGroup = null;
      });
      context.read<DashboardBloc>().add(const DashboardClearFilters());
    } else {
      // Set new filter
      _setGroupFilter(groupName);
    }
  }

  void _setGroupFilter(String groupName) {
    setState(() {
      selectedFilterGroup = groupName;
    });
    
    // Clear any existing status filter first, then let user select individual status
    context.read<DashboardBloc>().add(const DashboardFilterByStatus(null));
  }

  void _clearAllFilters() {
    setState(() {
      selectedFilterGroup = null;
    });
    _searchController.clear();
    context.read<DashboardBloc>().add(const DashboardSearchChanged(''));
    context.read<DashboardBloc>().add(const DashboardClearFilters());
  }

  String _getDashboardFilterLabel(LeadStatus status) {
    switch (status) {
      case LeadStatus.previewCompleted:
        return 'RM Preview';
      case LeadStatus.inProgress:
        return 'Email/Mobile Verification';
      case LeadStatus.clientPreview:
        return 'Client Preview';
      default:
        return status.displayName;
    }
  }

  // Navigation and other helper methods
  
  void _navigateToAppropriateScreen(BuildContext context, ClientLead lead) async {
    bool? result;

    switch (lead.leadStatus) {
      case LeadStatus.pending:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => EmailRegistrationScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
            ),
          ),
        );
        break;
      case LeadStatus.emailVerified:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => PanVerificationScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      case LeadStatus.panVerified:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => BankRegistrationScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      case LeadStatus.bankRegistered:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => BasicDetailsScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      case LeadStatus.basicDetailsCompleted:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => NominationScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      case LeadStatus.nominationCompleted:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => NomineeRegistrationScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      case LeadStatus.nomineesRegistered:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => SegmentSelectionScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      case LeadStatus.segmentSelected:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => PreviewScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
              clientLink: null,
            ),
          ),
        );
        break;
      case LeadStatus.previewCompleted:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => ClientLinkGenerationScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      case LeadStatus.documentsUploaded:
      case LeadStatus.clientPreview:
        result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => ClientPreviewScreen(
              clientLead: lead,
              mobileNumber: lead.mobileNumber,
              relationshipType: lead.relationshipType,
              email: lead.emailAddress ?? '',
            ),
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lead Status: ${lead.leadStatus.displayName}'),
          ),
        );
        return;
    }

    if (result == true && context.mounted) {
      context.read<DashboardBloc>().add(const DashboardRefreshRequested());
    }
  }

  String _getNextAction(ClientLead lead) {
    switch (lead.leadStatus) {
      case LeadStatus.pending:
        return 'Continue with email registration';
      case LeadStatus.emailVerified:
        return 'Continue with PAN verification';
      case LeadStatus.panVerified:
        return 'Continue with bank registration';
      case LeadStatus.bankRegistered:
        return 'Continue with basic details';
      case LeadStatus.basicDetailsCompleted:
        return 'Continue with nomination';
      case LeadStatus.nominationCompleted:
        return 'Continue with nominee registration';
      case LeadStatus.nomineesRegistered:
        return 'Continue with segment selection';
      case LeadStatus.segmentSelected:
        return 'Continue with preview';
      case LeadStatus.previewCompleted:
        return 'Generate client link';
      case LeadStatus.inProgress:
        return 'Continue with mobile/email verification';
      case LeadStatus.documentsUploaded:
        return 'Review application details';
      case LeadStatus.clientPreview:
        return 'Complete application review';
      case LeadStatus.esignCompleted:
        return 'Application submitted for approval';
      case LeadStatus.approved:
        return 'Ready for account creation';
      case LeadStatus.converted:
        return 'Successfully converted to customer';
      case LeadStatus.rejected:
        return 'Application rejected';
      case LeadStatus.deleted:
        return 'Lead deleted';
    }
  }

  Color _getRelationshipColor(RelationshipType type) {
    switch (type) {
      case RelationshipType.self:
        return AppTheme.successGreen;
      case RelationshipType.spouse:
        return const Color(0xFFE91E63);
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return AppTheme.warningOrange;
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return const Color(0xFF9C27B0);
    }
  }

  IconData _getRelationshipIcon(RelationshipType type) {
    switch (type) {
      case RelationshipType.self:
        return Icons.person;
      case RelationshipType.spouse:
        return Icons.favorite;
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return Icons.child_care;
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return Icons.elderly;
    }
  }

  String _formatStageTimestamp(ClientLead lead) {
    final timestamp = lead.mostRecentStageTimestamp;
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    final day = timestamp.day.toString().padLeft(2, '0');
    final month = timestamp.month.toString().padLeft(2, '0');
    final year = timestamp.year.toString();
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');

    if (difference.inDays == 0) {
      return 'Today $hour:$minute';
    } else if (difference.inDays == 1) {
      return 'Yesterday $hour:$minute';
    } else if (difference.inDays < 7) {
      final weekday = _getWeekdayName(timestamp.weekday);
      return '$weekday $hour:$minute';
    } else {
      return '$day/$month/$year $hour:$minute';
    }
  }

  String _getWeekdayName(int weekday) {
    switch (weekday) {
      case 1: return 'Mon';
      case 2: return 'Tue';
      case 3: return 'Wed';
      case 4: return 'Thu';
      case 5: return 'Fri';
      case 6: return 'Sat';
      case 7: return 'Sun';
      default: return '';
    }
  }

  String _getCvlKraShortDisplaySafe(dynamic cvlKraMode) {
    if (cvlKraMode == null) return 'N/A';
    final modeString = cvlKraMode.toString().toLowerCase();
    if (modeString.contains('cvlfound')) {
      return 'CVL KRA';
    } else if (modeString.contains('noncvl')) {
      return 'Non CVL KRA';
    } else if (modeString.contains('checking')) {
      return 'Checking...';
    } else if (modeString.contains('failed')) {
      return 'Failed';
    } else {
      return 'Unknown';
    }
  }

  Color _getCvlKraColorSafe(dynamic cvlKraMode) {
    if (cvlKraMode == null) return Colors.grey;
    final modeString = cvlKraMode.toString().toLowerCase();
    if (modeString.contains('cvlfound')) {
      return AppTheme.successGreen;
    } else if (modeString.contains('noncvl')) {
      return AppTheme.warningOrange;
    } else if (modeString.contains('checking')) {
      return AppTheme.primaryBlue;
    } else if (modeString.contains('failed')) {
      return AppTheme.errorRed;
    } else {
      return Colors.grey;
    }
  }
}

// =================
// CUSTOM 3D PIE CHART PAINTER
// =================

class PieChart3D extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final int total;

  PieChart3D(this.data, this.total);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2.5;
    
    // 3D effect offset
    final shadowOffset = const Offset(3, 3);
    
    double startAngle = -math.pi / 2; // Start from top

    // Draw shadow first (3D effect)
    for (var item in data) {
      final count = item['count'] as int;
      final color = item['color'] as Color;
      final sweepAngle = (count / total) * 2 * math.pi;

      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.2)
        ..style = PaintingStyle.fill;

      final shadowRect = Rect.fromCircle(
        center: center + shadowOffset,
        radius: radius,
      );

      canvas.drawArc(
        shadowRect,
        startAngle,
        sweepAngle,
        true,
        shadowPaint,
      );

      startAngle += sweepAngle;
    }

    // Draw main pie chart with gradient effect
    startAngle = -math.pi / 2;
    for (var item in data) {
      final count = item['count'] as int;
      final color = item['color'] as Color;
      final sweepAngle = (count / total) * 2 * math.pi;

      // Gradient paint for 3D effect
      final gradient = RadialGradient(
        colors: [
          color.withOpacity(0.8),
          color,
          color.withOpacity(0.6),
        ],
        stops: const [0.3, 0.7, 1.0],
      );

      final paint = Paint()
        ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.fill;

      final rect = Rect.fromCircle(center: center, radius: radius);

      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);

      // Draw border for definition
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(rect, startAngle, sweepAngle, true, borderPaint);

      startAngle += sweepAngle;
    }

    // Draw center circle for 3D effect
    final centerPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          Colors.grey.shade200,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.3));

    canvas.drawCircle(center, radius * 0.3, centerPaint);

    // Draw center border
    final centerBorderPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius * 0.3, centerBorderPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

// =================
// LOADING AND ERROR VIEWS
// =================

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading dashboard data...'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Dashboard Error',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}