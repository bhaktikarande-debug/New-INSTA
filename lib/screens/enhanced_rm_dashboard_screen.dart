// lib/screens/enhanced_rm_dashboard_screen.dart - FIXED WITH PROPER IMPORTS

import '../blocs/role_mapping/role_mapping_cubit.dart';
import '../screens/role_mapping_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import '../blocs/dashboard/dashboard_bloc.dart';
import '../blocs/dashboard/dashboard_state.dart';
import '../blocs/user_authentication/user_authentication_cubit.dart';
import '../services/enhanced_supabase_service.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/user_model.dart' as app_models;
import '../config/app_theme.dart';
import '../config/app_router.dart';
import 'add_new_client_screen.dart';

/// Dashboard Filter Groups for Better Organization
class DashboardFilterGroups {
  static final Map<String, List<LeadStatus>> filterGroups = {
    'Lead Creation': [LeadStatus.pending],
    'RM Journey': [
      LeadStatus.emailVerified,
      LeadStatus.panVerified,
      LeadStatus.bankRegistered,
      LeadStatus.basicDetailsCompleted,
      LeadStatus.nominationCompleted,
      LeadStatus.nomineesRegistered,
      LeadStatus.segmentSelected,
      LeadStatus.previewCompleted,
    ],
    'Client Journey': [
      LeadStatus.inProgress,
      LeadStatus.documentsUploaded,
      LeadStatus.clientPreview,
      LeadStatus.esignCompleted,
    ],
    'HO Verification': [LeadStatus.approved],
    'Client Activated': [
      LeadStatus.converted,
      LeadStatus.rejected,
      LeadStatus.deleted,
    ],
  };

  static final Map<String, Color> groupColors = {
    'Lead Creation': Colors.orange,
    'RM Journey': Colors.blue,
    'Client Journey': Colors.purple,
    'HO Verification': Colors.teal,
    'Client Activated': Colors.green,
  };

  static final Map<String, IconData> groupIcons = {
    'Lead Creation': Icons.add_circle_outline,
    'RM Journey': Icons.person_outline,
    'Client Journey': Icons.smartphone,
    'HO Verification': Icons.verified_user,
    'Client Activated': Icons.check_circle,
  };

  static int getGroupCount(String groupName, List<ClientLead> leads) {
    final statuses = filterGroups[groupName] ?? [];
    return leads.where((lead) => statuses.contains(lead.leadStatus)).length;
  }

  static List<LeadStatus> getStatusesInGroup(String groupName) {
    return filterGroups[groupName] ?? [];
  }

  static String? getGroupForStatus(LeadStatus status) {
    for (final entry in filterGroups.entries) {
      if (entry.value.contains(status)) {
        return entry.key;
      }
    }
    return null;
  }
}

/// Enhanced RM Dashboard Screen with User Authentication
class EnhancedRmDashboardScreen extends StatelessWidget {
  const EnhancedRmDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const _LoadingView();
        }

        if (state is DashboardLoaded) {
          return _DashboardView(
            user: state.data.currentUser,
            allLeads: state.data.allLeads,
            filteredLeads: state.data.filteredLeads,
            searchQuery: state.data.searchQuery,
          );
        }

        if (state is DashboardError) {
          return _ErrorView(
            message: state.message,
            onRetry: () => context.read<DashboardBloc>().add(const DashboardLoadRequested()),
          );
        }

        return const _LoadingView();
      },
    );
  }
}

class _DashboardView extends StatefulWidget {
  final app_models.User user;
  final List<ClientLead> allLeads;
  final List<ClientLead> filteredLeads;
  final String searchQuery;

  const _DashboardView({
    required this.user,
    required this.allLeads,
    required this.filteredLeads,
    required this.searchQuery,
  });

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  final TextEditingController _searchController = TextEditingController();
  String? selectedFilterGroup;
  LeadStatus? selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.searchQuery;

    // DEBUG CALL
    print('🔍 DASHBOARD DEBUG: Calling debugPrintMockData()...');
    context.read<EnhancedSupabaseService>().debugPrintMockData();
    print('🔍 DASHBOARD DEBUG: Current user details...');
    print('   User ID: "${widget.user.id}"');
    print('   User Name: "${widget.user.fullName}"');
    print('   Employee Code: "${widget.user.employeeCode}"');
    print('   All Leads Count: ${widget.allLeads.length}');
    print('   Filtered Leads Count: ${widget.filteredLeads.length}');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      floatingActionButton: _buildNewClientFab(context),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<DashboardBloc>().add(const DashboardLoadRequested());
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserContextHeader(),
              const SizedBox(height: 16),
              _buildAccountTypeBanner(),
              const SizedBox(height: 16),
              _buildEnhancedSearchSection(context),
              const SizedBox(height: 20),
              _buildJourneySummary(),
              const SizedBox(height: 20),
              _buildEnhancedLeadFunnel(context),
              const SizedBox(height: 24),
              _buildEnhancedAllLeads(context),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('RM Dashboard'),
          Text(
            'Welcome, ${widget.user.fullName}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
          ),
        ],
      ),
      backgroundColor: AppTheme.primaryBlue,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        IconButton(
          onPressed: () => context.read<DashboardBloc>().add(const DashboardLoadRequested()),
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh Dashboard',
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'logout') {
              _handleLogout(context);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'profile',
              child: Row(
                children: [
                  const Icon(Icons.person),
                  const SizedBox(width: 8),
                  Text(widget.user.displayName),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: AppTheme.errorRed),
                  SizedBox(width: 8),
                  Text('Logout', style: TextStyle(color: AppTheme.errorRed)),
                ],
              ),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: Color(int.parse('0xFF${widget.user.userRole.colorCode.substring(1)}')),
              child: Text(
                widget.user.initials,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserContextHeader() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(int.parse('0xFF${widget.user.userRole.colorCode.substring(1)}')),
            Color(int.parse('0xFF${widget.user.vertical.colorCode.substring(1)}')),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              widget.user.initials,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.user.fullName,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${widget.user.employeeCode} | ${widget.user.userRole.displayName}',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                Text(
                  widget.user.contextDisplay,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.user.businessType.displayName,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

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
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primaryBlue, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'All leads are mapped to Trading + Demat services',
                  style: TextStyle(fontSize: 12, color: AppTheme.primaryBlue.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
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
                      '${widget.filteredLeads.length} of ${widget.allLeads.length} leads',
                      style: TextStyle(fontSize: 11, color: AppTheme.primaryBlue, fontWeight: FontWeight.w600),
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
                        context.read<DashboardBloc>().add(const DashboardSearchChanged(''));
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onChanged: (value) {
              context.read<DashboardBloc>().add(DashboardSearchChanged(value));
            },
          ),
        ],
      ),
    );
  }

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
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: DashboardFilterGroups.filterGroups.entries.map((entry) {
              final groupName = entry.key;
              final count = DashboardFilterGroups.getGroupCount(groupName, widget.allLeads);
              final color = DashboardFilterGroups.groupColors[groupName]!;
              final icon = DashboardFilterGroups.groupIcons[groupName]!;

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    count.toString(),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    groupName,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color.withOpacity(0.8)),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedLeadFunnel(BuildContext context) {
    final totalLeads = widget.allLeads.length;

    if (totalLeads == 0) {
      return Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(child: Text('No leads data available')),
      );
    }

    final pieData = [
      {
        'label': 'New Leads',
        'count': widget.allLeads.where((lead) => lead.leadStatus == LeadStatus.pending).length,
        'color': AppTheme.warningOrange,
      },
      {
        'label': 'RM Pipeline',
        'count': widget.allLeads.where((lead) => [
              LeadStatus.emailVerified,
              LeadStatus.panVerified,
              LeadStatus.bankRegistered,
              LeadStatus.basicDetailsCompleted,
            ].contains(lead.leadStatus)).length,
        'color': AppTheme.primaryBlue,
      },
      {
        'label': 'Client Actions',
        'count': widget.allLeads.where((lead) => [
              LeadStatus.inProgress,
              LeadStatus.documentsUploaded,
              LeadStatus.clientPreview,
            ].contains(lead.leadStatus)).length,
        'color': Colors.purple,
      },
      {
        'label': 'Completed',
        'count': widget.allLeads.where((lead) => [
              LeadStatus.esignCompleted,
              LeadStatus.approved,
              LeadStatus.converted,
            ].contains(lead.leadStatus)).length,
        'color': AppTheme.successGreen,
      },
    ].where((data) => (data['count'] as int) > 0).toList();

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
            children: [
              Icon(Icons.pie_chart, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'Lead Conversion Overview',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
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
                  style: TextStyle(fontSize: 12, color: AppTheme.primaryBlue, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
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
              Expanded(
                flex: 1,
                child: Column(
                  children: pieData.map((data) {
                    final count = data['count'] as int;
                    final percentage = totalLeads > 0 ? (count / totalLeads) * 100 : 0;
                    final color = data['color'] as Color;
                    final label = data['label'] as String;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[800]),
                                ),
                                Text(
                                  '$count (${percentage.toStringAsFixed(1)}%)',
                                  style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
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
        ],
      ),
    );
  }

  Widget _buildEnhancedAllLeads(BuildContext context) {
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
            children: [
              Icon(Icons.list_alt, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'All Leads',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.filteredLeads.length} leads',
                  style: TextStyle(color: AppTheme.primaryBlue, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.filteredLeads.isEmpty)
            _buildEmptyState(context)
          else
            Container(
              height: 400,
              child: ListView.separated(
                itemCount: widget.filteredLeads.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final lead = widget.filteredLeads[index];
                  return _buildLeadItem(context, lead);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            'No leads found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            widget.searchQuery.isNotEmpty
                ? 'Try adjusting your search or filters'
                : 'Create your first client lead to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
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
                  backgroundColor: _getRelationshipColor(lead.relationshipType).withOpacity(0.1),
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
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getRelationshipColor(lead.relationshipType).withOpacity(0.1),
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
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (lead.fullName != null && lead.fullName!.isNotEmpty)
                        Text(
                          '👤 ${lead.fullName}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[700], fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.getStatusColor(lead.leadStatus.name).withOpacity(0.1),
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
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewClientFab(BuildContext context) {
  return FloatingActionButton.extended(
    onPressed: () {
      context.read<DashboardBloc>().add(const DashboardNewClientTapped());
      // FIXED: Navigate to Role Mapping Screen first (not directly to AddNewClientScreen)
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => RoleMappingCubit(),
            child: const RoleMappingScreen(),
          ),
        ),
      ).then((success) {
        if (success == true) {
          context.read<DashboardBloc>().add(const DashboardRefreshRequested());
        }
      });
    },
    backgroundColor: AppTheme.primaryBlue,
    icon: const Icon(Icons.person_add, color: Colors.white),
    label: const Text('New Client', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
  );
}

  // Helper Methods
  void _navigateToAppropriateScreen(BuildContext context, ClientLead lead) {
    AppRouter.navigateToLeadStage(context, lead.id, lead.leadStatus.name);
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

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<UserAuthenticationCubit>().logout();
              AppRouter.goToUserSelection(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

// 3D Pie Chart Painter
class PieChart3D extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final int total;

  PieChart3D(this.data, this.total);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2.5;

    double startAngle = -math.pi / 2;

    for (var item in data) {
      final count = item['count'] as int;
      final color = item['color'] as Color;
      final sweepAngle = total > 0 ? (count / total) * 2 * math.pi : 0;

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final rect = Rect.fromCircle(center: center, radius: radius);

      canvas.drawArc(rect, startAngle.toDouble(), sweepAngle.toDouble(), true, paint);

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

// Loading View
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading dashboard data...'),
          ],
        ),
      ),
    );
  }
}

// Error View
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
              const SizedBox(height: 16),
              Text(
                'Dashboard Error',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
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
      ),
    );
  }
}