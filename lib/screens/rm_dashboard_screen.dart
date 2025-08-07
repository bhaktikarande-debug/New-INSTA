// lib/screens/enhanced_rm_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:insta_kyc_prototype/blocs/dashboard/dashboard_state.dart';
import '../blocs/dashboard/dashboard_bloc.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../config/app_theme.dart';
import 'add_new_client_screen.dart';

/// Enhanced RM Dashboard Screen with BLoC and Analytics
///
/// Features:
/// - Professional analytics cards
/// - Relationship distribution
/// - Status breakdown
/// - Real-time updates
/// - Mobile relationship insights
/// - ALL LEADS with scrolling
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

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('RM Dashboard'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          BlocBuilder<DashboardBloc, DashboardState>(
            builder: (context, state) {
              return IconButton(
                onPressed: state is DashboardLoading
                    ? null
                    : () => context
                        .read<DashboardBloc>()
                        .add(const DashboardRefreshRequested()),
                icon: state is DashboardRefreshing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh),
                tooltip: 'Refresh Dashboard',
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddNewClientScreen(),
            ),
          );

          // Refresh dashboard after returning
          if (context.mounted) {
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

          if (state is DashboardError && state.previousData == null) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context
                  .read<DashboardBloc>()
                  .add(const DashboardLoadRequested()),
            );
          }

          // Show data (either loaded or refreshing with previous data)
          final data = state is DashboardLoaded
              ? state.data
              : state is DashboardRefreshing
                  ? state.data
                  : (state as DashboardError).previousData!;

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<DashboardBloc>()
                  .add(const DashboardRefreshRequested());
              // Wait for refresh to complete
              await context
                  .read<DashboardBloc>()
                  .stream
                  .firstWhere((state) => state is! DashboardRefreshing);
            },
            child: _DashboardContent(
              data: data,
              isRefreshing: state is DashboardRefreshing,
              errorMessage: state is DashboardError ? state.message : null,
            ),
          );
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

class _DashboardContent extends StatelessWidget {
  final DashboardData data;
  final bool isRefreshing;
  final String? errorMessage;

  const _DashboardContent({
    required this.data,
    required this.isRefreshing,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================
          // HEADER SECTION
          // =================
          _DashboardHeader(data: data),

          const SizedBox(height: 20),

          // =================
          // ERROR MESSAGE (if refreshing failed)
          // =================
          if (errorMessage != null)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red.shade600, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Refresh failed: $errorMessage',
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (errorMessage != null) const SizedBox(height: 16),

          // =================
          // MAIN STATISTICS CARDS
          // =================
          _StatisticsGrid(data: data),

          const SizedBox(height: 24),

          // =================
          // RELATIONSHIP DISTRIBUTION
          // =================
          _RelationshipDistribution(data: data),

          const SizedBox(height: 24),

          // =================
          // STATUS BREAKDOWN
          // =================
          _StatusBreakdown(data: data),

          const SizedBox(height: 24),

          // =================
          // MOBILE INSIGHTS
          // =================
          _MobileInsights(data: data),

          const SizedBox(height: 24),

          // =================
          // ALL LEADS (UPDATED - Shows all leads with scrolling)
          // =================
          _AllLeads(data: data),

          // Bottom padding for FAB
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// =================
// DASHBOARD HEADER
// =================

class _DashboardHeader extends StatelessWidget {
  final DashboardData data;

  const _DashboardHeader({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.dashboard, color: theme.primaryColor, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Welcome back!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your client leads and track KYC progress.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.update, size: 16, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  'Last updated: ${_formatTime(data.lastUpdated)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}

// =================
// STATISTICS GRID
// =================

class _StatisticsGrid extends StatelessWidget {
  final DashboardData data;

  const _StatisticsGrid({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Metrics',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Total Leads',
                value: '${data.totalLeads}',
                icon: Icons.group,
                color: AppTheme.primaryBlue,
                subtitle: '${data.uniqueMobileNumbers} unique mobiles',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Pending',
                value: '${data.statusDistribution[LeadStatus.pending] ?? 0}',
                icon: Icons.pending,
                color: AppTheme.warningOrange,
                subtitle: 'Awaiting action',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Approved',
                value: '${data.statusDistribution[LeadStatus.approved] ?? 0}',
                icon: Icons.check_circle,
                color: AppTheme.successGreen,
                subtitle: 'Ready to convert',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Multiple Relations',
                value: '${data.mobilesWithMultipleRelationships}',
                icon: Icons.family_restroom,
                color: AppTheme.primaryBlue,
                subtitle: 'Mobiles with 2+ leads',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// =================
// RELATIONSHIP DISTRIBUTION
// =================

class _RelationshipDistribution extends StatelessWidget {
  final DashboardData data;

  const _RelationshipDistribution({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.donut_small, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Relationship Distribution',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...RelationshipType.values.map((type) {
              final count = data.relationshipDistribution[type] ?? 0;
              final percentage = data.totalLeads > 0
                  ? (count / data.totalLeads * 100).toStringAsFixed(1)
                  : '0.0';

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getRelationshipColor(type),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        type.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      '$count ($percentage%)',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _getRelationshipColor(RelationshipType type) {
    switch (type) {
      case RelationshipType.self:
        return AppTheme.successGreen;
      case RelationshipType.spouse:
        return const Color(0xFFE91E63);
      case RelationshipType.dependentChild:
        return AppTheme.warningOrange;
      case RelationshipType.dependentParent:
        return const Color(0xFF9C27B0);
    }
  }
}

// =================
// STATUS BREAKDOWN
// =================

class _StatusBreakdown extends StatelessWidget {
  final DashboardData data;

  const _StatusBreakdown({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Status Overview',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...LeadStatus.values
                .where((status) => (data.statusDistribution[status] ?? 0) > 0)
                .map((status) {
              final count = data.statusDistribution[status] ?? 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppTheme.getStatusColor(status.name),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        status.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.getStatusColor(status.name)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          color: AppTheme.getStatusColor(status.name),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// =================
// MOBILE INSIGHTS
// =================

class _MobileInsights extends StatelessWidget {
  final DashboardData data;

  const _MobileInsights({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.phone_android, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Mobile Number Insights',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _InsightItem(
                    title: 'Unique Mobiles',
                    value: '${data.uniqueMobileNumbers}',
                    subtitle: 'Total registered',
                  ),
                ),
                Expanded(
                  child: _InsightItem(
                    title: 'Avg Relations',
                    value:
                        data.averageRelationshipsPerMobile.toStringAsFixed(1),
                    subtitle: 'Per mobile number',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightItem extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;

  const _InsightItem({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryBlue,
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

// =================
// ALL LEADS SECTION (UPDATED - Shows all leads with scrolling)
// =================

class _AllLeads extends StatelessWidget {
  final DashboardData data;

  const _AllLeads({required this.data});

  @override
  Widget build(BuildContext context) {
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
                    '${data.totalLeads} total',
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
            if (data.allLeads.isEmpty)
              Container(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No leads yet',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create your first client lead to get started',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              // Scrollable list of ALL leads
              Container(
                height: 400, // Fixed height to make it scrollable
                child: ListView.separated(
                  itemCount: data.allLeads.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final lead = data.allLeads[index];
                    return _LeadListItem(lead: lead);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// =================
// INDIVIDUAL LEAD LIST ITEM
// =================

class _LeadListItem extends StatelessWidget {
  final ClientLead lead;

  const _LeadListItem({required this.lead});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Relationship Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor:
                _getRelationshipColor(lead.relationshipType).withOpacity(0.1),
            child: Icon(
              _getRelationshipIcon(lead.relationshipType),
              size: 18,
              color: _getRelationshipColor(lead.relationshipType),
            ),
          ),
          const SizedBox(width: 12),

          // Lead Information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mobile Number and Name
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lead.formattedMobileNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (lead.fullName != null && lead.fullName!.isNotEmpty)
                      Text(
                        lead.fullName!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),

                // Relationship and Account Type
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getRelationshipColor(lead.relationshipType)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        lead.relationshipType.displayName,
                        style: TextStyle(
                          fontSize: 10,
                          color: _getRelationshipColor(lead.relationshipType),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      lead.accountType,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Lead ID and Creation Date
                Row(
                  children: [
                    Icon(Icons.tag, size: 12, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        lead.id,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      _formatDate(lead.createdAt),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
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
        ],
      ),
    );
  }

  Color _getRelationshipColor(RelationshipType type) {
    switch (type) {
      case RelationshipType.self:
        return AppTheme.successGreen;
      case RelationshipType.spouse:
        return const Color(0xFFE91E63);
      case RelationshipType.dependentChild:
        return AppTheme.warningOrange;
      case RelationshipType.dependentParent:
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
        return Icons.child_care;
      case RelationshipType.dependentParent:
        return Icons.elderly;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
