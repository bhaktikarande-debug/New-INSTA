// lib/screens/enhanced_rm_dashboard_screen.dart - FIXED WITH BASIC DETAILS SUPPORT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/dashboard/dashboard_bloc.dart';
import '../blocs/dashboard/dashboard_state.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/lead_summary.dart';
import '../config/app_theme.dart';
import '../blocs/pan_verification/pan_verification_state.dart' show CvlKraMode;
import 'add_new_client_screen.dart';
import 'email_registration_screen.dart';
import 'pan_verification_screen.dart';
import 'bank_registration_screen.dart';
import 'basic_details_screen.dart';

/// Enhanced RM Dashboard Screen with Bank Registration and Basic Details Support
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
            return _DashboardContent(data: state.data);
          }

          if (state is DashboardRefreshing) {
            return _DashboardContent(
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
// LOADING VIEW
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

// =================
// ERROR VIEW
// =================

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

// =================
// MAIN DASHBOARD CONTENT
// =================

class _DashboardContent extends StatefulWidget {
  final DashboardData data;
  final bool isRefreshing;

  const _DashboardContent({
    required this.data,
    this.isRefreshing = false,
  });

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.data.searchQuery;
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

            // Search Section
            _buildSearchSection(context),
            const SizedBox(height: 20),

            // Refreshing indicator
            if (widget.isRefreshing) _buildRefreshingIndicator(),

            // Lead Funnel - UPDATED WITH BASIC DETAILS
            _buildLeadFunnel(context),
            const SizedBox(height: 24),

            // Filter Chips - UPDATED WITH BASIC DETAILS
            _buildFilterChips(context),
            const SizedBox(height: 16),

            // All Leads
            _buildAllLeads(context),

            // Bottom padding
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTypeBanner() {
    return Card(
      color: AppTheme.primaryBlue.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by mobile, name, or PAN...',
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
              Text(
                'Showing ${widget.data.filteredLeadsCount} results for "${widget.data.searchQuery}"',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRefreshingIndicator() {
    return Card(
      color: Colors.blue.shade50,
      child: const Padding(
        padding: EdgeInsets.all(12.0),
        child: Row(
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
      ),
    );
  }

  // UPDATED: Lead Conversion Chart - WITH BASIC DETAILS
  Widget _buildLeadFunnel(BuildContext context) {
    final totalLeads = widget.data.totalLeads;
    final statusCounts = widget.data.statusDistribution;

    // Define chart data in order - UPDATED WITH BASIC DETAILS
    final chartData = [
      {
        'label': 'Total\nLeads',
        'count': totalLeads,
        'color': AppTheme.primaryBlue,
        'status': null
      },
      {
        'label': 'Lead\nCreated',
        'count': statusCounts[LeadStatus.pending] ?? 0,
        'color': AppTheme.warningOrange,
        'status': LeadStatus.pending
      },
      {
        'label': 'Email\nRegistered',
        'count': statusCounts[LeadStatus.emailVerified] ?? 0,
        'color': Colors.blue,
        'status': LeadStatus.emailVerified
      },
      {
        'label': 'PAN\nRegistered',
        'count': statusCounts[LeadStatus.panVerified] ?? 0,
        'color': Colors.purple,
        'status': LeadStatus.panVerified
      },
      {
        'label': 'Bank\nRegistered',
        'count': statusCounts[LeadStatus.bankRegistered] ?? 0,
        'color': Colors.indigo,
        'status': LeadStatus.bankRegistered
      },
      {
        'label': 'Basic Details\nCompleted',
        'count': statusCounts[LeadStatus.basicDetailsCompleted] ?? 0,
        'color': Colors.teal,
        'status': LeadStatus.basicDetailsCompleted
      },
      {
        'label': 'Documents\nProgress',
        'count': statusCounts[LeadStatus.inProgress] ?? 0,
        'color': Colors.cyan,
        'status': LeadStatus.inProgress
      },
      {
        'label': 'Approved',
        'count': statusCounts[LeadStatus.approved] ?? 0,
        'color': AppTheme.successGreen,
        'status': LeadStatus.approved
      },
      {
        'label': 'Converted',
        'count': statusCounts[LeadStatus.converted] ?? 0,
        'color': Colors.green[800]!,
        'status': LeadStatus.converted
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Lead Conversion Chart',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Chart Container - WITH PERCENTAGE DISPLAY
            Container(
              height: 300,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  // Percentage labels row - ALWAYS VISIBLE
                  SizedBox(
                    height: 20,
                    child: Row(
                      children: chartData.map((data) {
                        final count = data['count'] as int;
                        final percentage =
                            totalLeads > 0 ? (count / totalLeads) * 100 : 0.0;

                        return Expanded(
                          child: Center(
                            child: Text(
                              count > 0
                                  ? '${percentage.toStringAsFixed(0)}%'
                                  : '0%',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Chart bars
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: chartData.map((data) {
                        final count = data['count'] as int;
                        final maxHeight = 180.0;
                        final barHeight = totalLeads > 0
                            ? (count / totalLeads) * maxHeight
                            : 0.0;

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: _buildChartBar(
                              height: barHeight.clamp(15.0, maxHeight),
                              count: count,
                              color: data['color'] as Color,
                              totalLeads: totalLeads,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Labels
                  Row(
                    children: chartData.map((data) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Text(
                            data['label'] as String,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Chart Bar - No changes needed
  Widget _buildChartBar({
    required double height,
    required int count,
    required Color color,
    required int totalLeads,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            color,
            color.withOpacity(0.7),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ),
    );
  }

  // UPDATED: Filter Chips with Basic Details
  Widget _buildFilterChips(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Filters',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Status filters - INCLUDES BASIC DETAILS
                ...LeadStatus.values.map((status) {
                  final isSelected = widget.data.selectedStatusFilter == status;
                  return FilterChip(
                    label: Text(status.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      context.read<DashboardBloc>().add(
                            DashboardFilterByStatus(selected ? status : null),
                          );
                    },
                    selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
                  );
                }),

                // Clear filters button
                if (widget.data.selectedStatusFilter != null ||
                    widget.data.selectedRelationshipFilter != null ||
                    widget.data.searchQuery.isNotEmpty)
                  ActionChip(
                    label: const Text('Clear All'),
                    onPressed: () {
                      _searchController.clear();
                      context.read<DashboardBloc>().add(
                            const DashboardSearchChanged(''),
                          );
                      context.read<DashboardBloc>().add(
                            const DashboardClearFilters(),
                          );
                    },
                    backgroundColor: Colors.red.shade50,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllLeads(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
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
                              color: _getCvlKraColor(lead.cvlKraMode!),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getCvlKraColor(lead.cvlKraMode!)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getCvlKraColor(lead.cvlKraMode!)
                                      .withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                _getCvlKraShortDisplay(lead.cvlKraMode!),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _getCvlKraColor(lead.cvlKraMode!),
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

  // FIXED: Navigation with Basic Details Support
  void _navigateToAppropriateScreen(
      BuildContext context, ClientLead lead) async {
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
        // TODO: Navigate to nomination screen (next stage)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Basic details completed! Next: Nomination (Coming soon)'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        break;

      case LeadStatus.inProgress:
      case LeadStatus.documentsUploaded:
      case LeadStatus.esignCompleted:
      case LeadStatus.approved:
      case LeadStatus.converted:
      case LeadStatus.rejected:
      case LeadStatus.deleted:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lead Status: ${lead.leadStatus.displayName}'),
            action: SnackBarAction(
              label: 'View Details',
              onPressed: () {
                // TODO: Navigate to lead details screen
              },
            ),
          ),
        );
        return;
    }

    if (result == true && context.mounted) {
      context.read<DashboardBloc>().add(const DashboardRefreshRequested());
    }
  }

  // UPDATED: Next Action with Basic Details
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
      case LeadStatus.inProgress:
        return 'Continue with documents';
      case LeadStatus.documentsUploaded:
        return 'Continue with e-signature';
      case LeadStatus.esignCompleted:
        return 'Awaiting approval';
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
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }

  // Helper methods for CVL KRA Mode display
  String _getCvlKraShortDisplay(CvlKraMode mode) {
    switch (mode) {
      case CvlKraMode.cvlFound:
        return 'CVL KRA';
      case CvlKraMode.nonCvl:
        return 'Non CVL KRA';
      case CvlKraMode.checking:
        return 'Checking...';
      case CvlKraMode.failed:
        return 'Failed';
    }
  }

  Color _getCvlKraColor(CvlKraMode mode) {
    switch (mode) {
      case CvlKraMode.cvlFound:
        return AppTheme.successGreen;
      case CvlKraMode.nonCvl:
        return AppTheme.warningOrange;
      case CvlKraMode.checking:
        return AppTheme.primaryBlue;
      case CvlKraMode.failed:
        return AppTheme.errorRed;
    }
  }
}
