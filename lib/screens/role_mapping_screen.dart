// lib/screens/role_mapping_screen.dart - UPDATED TO NAVIGATE TO SEGMENT SELECTION

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/role_mapping/role_mapping_cubit.dart';
import '../blocs/user_authentication/user_authentication_cubit.dart';
import '../blocs/early_segment_selection/early_segment_selection_cubit.dart';
import '../models/role_mapping_model.dart';
import '../models/user_model.dart';
import '../config/app_theme.dart';
import '../screens/early_segment_selection_screen.dart';

/// Role Mapping Screen for Lead Team Assignment
/// UPDATED: Now navigates to Early Segment Selection instead of directly to Add New Client
/// Flow: Role Mapping → Early Segment Selection → Add New Client → Email Registration
class RoleMappingScreen extends StatefulWidget {
  const RoleMappingScreen({super.key});

  @override
  State<RoleMappingScreen> createState() => _RoleMappingScreenState();
}

class _RoleMappingScreenState extends State<RoleMappingScreen> {
  User? _selectedDealer;
  User? _selectedSalesPerson;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeMapping();
  }

  void _initializeMapping() {
    final authCubit = context.read<UserAuthenticationCubit>();
    final currentUser = authCubit.currentUser;

    if (currentUser != null) {
      context
          .read<RoleMappingCubit>()
          .initializeMapping(currentUser: currentUser);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Team Assignment'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<RoleMappingCubit, RoleMappingState>(
        builder: (context, state) {
          if (state is RoleMappingLoading) {
            return const _LoadingView();
          }

          if (state is RoleMappingLoaded) {
            return _RoleMappingView(
              roleMapping: state.roleMapping,
              availableUsers: state.availableUsers,
              onBranchChanged: _onBranchChanged,
              onDealerAssignmentChanged: _onDealerAssignmentChanged,
              onSalesAssignmentChanged: _onSalesAssignmentChanged,
              onContinue: _handleContinue,
              isLoading: _isLoading,
            );
          }

          if (state is RoleMappingError) {
            return _ErrorView(
              message: state.message,
              onRetry: _initializeMapping,
            );
          }

          return const _ErrorView(
            message: 'Unknown state',
            onRetry: null,
          );
        },
      ),
    );
  }

  void _onBranchChanged(BranchLocation branch) {
    context.read<RoleMappingCubit>().updateBranch(branch);
  }

  void _onDealerAssignmentChanged({
    required bool assignToSelf,
    User? selectedUser,
  }) {
    if (assignToSelf) {
      context.read<RoleMappingCubit>().assignDealerToSelf();
      setState(() => _selectedDealer = null);
    } else if (selectedUser != null) {
      context.read<RoleMappingCubit>().assignDealerToOther(selectedUser);
      setState(() => _selectedDealer = selectedUser);
    }
  }

  void _onSalesAssignmentChanged({
    required bool assignToSelf,
    User? selectedUser,
  }) {
    if (assignToSelf) {
      context.read<RoleMappingCubit>().assignSalesPersonToSelf();
      setState(() => _selectedSalesPerson = null);
    } else if (selectedUser != null) {
      context.read<RoleMappingCubit>().assignSalesPersonToOther(selectedUser);
      setState(() => _selectedSalesPerson = selectedUser);
    }
  }

  /// UPDATED: Navigate to Early Segment Selection instead of Add New Client
  Future<void> _handleContinue() async {
    final roleMappingCubit = context.read<RoleMappingCubit>();
    final authCubit = context.read<UserAuthenticationCubit>();
    final currentUser = authCubit.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User authentication required'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    if (!roleMappingCubit.validateMapping()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required assignments'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final roleMapping = roleMappingCubit.getCurrentMapping();
    if (roleMapping == null) return;

    setState(() => _isLoading = true);

    try {
      print('🔄 Role Mapping Complete - Navigating to Segment Selection');
      print('   User: ${currentUser.fullName}');
      print('   Branch: ${roleMapping.selectedBranch?.displayName}');
      print('   Dealer: ${roleMapping.assignedDealerDisplay}');
      print('   Sales: ${roleMapping.assignedSalesPersonDisplay}');

      // Navigate to Early Segment Selection Screen with role mapping context
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => EarlySegmentSelectionCubit(),
            child: EarlySegmentSelectionScreen(
              currentUser: currentUser,
              roleMapping: roleMapping,
            ),
          ),
        ),
      );

      setState(() => _isLoading = false);

      // If segment selection and subsequent flow was successful, return to dashboard
      if (result == true && mounted) {
        print('✅ Complete flow successful - returning to dashboard');
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }
}

/// Role Mapping View Component (unchanged - keeping existing UI)
class _RoleMappingView extends StatelessWidget {
  final RoleMapping roleMapping;
  final List<User> availableUsers;
  final Function(BranchLocation) onBranchChanged;
  final Function({required bool assignToSelf, User? selectedUser})
      onDealerAssignmentChanged;
  final Function({required bool assignToSelf, User? selectedUser})
      onSalesAssignmentChanged;
  final VoidCallback onContinue;
  final bool isLoading;

  const _RoleMappingView({
    required this.roleMapping,
    required this.availableUsers,
    required this.onBranchChanged,
    required this.onDealerAssignmentChanged,
    required this.onSalesAssignmentChanged,
    required this.onContinue,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(context),
          const SizedBox(height: 20),
          _buildCurrentUserCard(),
          const SizedBox(height: 20),
          _buildBranchSelectionCard(),
          const SizedBox(height: 20),
          _buildDealerAssignmentCard(),
          const SizedBox(height: 20),
          _buildSalesPersonAssignmentCard(),
          const SizedBox(height: 20),
          _buildSummaryCard(),
          const SizedBox(height: 24),
          _buildContinueButton(),
          const SizedBox(height: 16),
          _buildGuidelinesCard(),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.group,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lead Team Assignment',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Step 1: Assign dealer and sales person before segment configuration',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentUserCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Current User',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roleMapping.currentUserDisplay,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Role: ${roleMapping.currentUserRoleDisplay}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  Text(
                    'Primary Branch: ${roleMapping.primaryBranchDisplay}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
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

  Widget _buildBranchSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.business, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Select Branch for Lead',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...roleMapping.availableBranches.map((branch) {
              final isSelected = roleMapping.selectedBranch == branch;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: RadioListTile<BranchLocation>(
                  title: Text(
                    branch.displayName,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  value: branch,
                  groupValue: roleMapping.selectedBranch,
                  onChanged: (value) {
                    if (value != null) {
                      onBranchChanged(value);
                    }
                  },
                  activeColor: AppTheme.primaryBlue,
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildDealerAssignmentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.badge, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Dealer Assignment',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
                if (roleMapping.scenario == RoleMappingScenario.salesUser) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.errorRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Required',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.errorRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            _buildDealerAssignmentOptions(),
          ],
        ),
      ),
    );
  }

  Widget _buildDealerAssignmentOptions() {
    switch (roleMapping.scenario) {
      case RoleMappingScenario.salesUser:
        // Sales user must select a dealer
        return _buildDealerSelection();

      case RoleMappingScenario.dealerUser:
        // Dealer user is auto-assigned as dealer
        return _buildAutoAssignedDealer();

      case RoleMappingScenario.salesTraderUser:
        // Sales trader can choose self or others
        return _buildDealerSelfOrOtherSelection();

      case RoleMappingScenario.unknown:
        return _buildDealerSelfOrOtherSelection();
    }
  }

  Widget _buildDealerSelection() {
    final availableDealers = availableUsers
        .where((user) => user.userRole.isDealer || user.userRole.hasTrading)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.warningOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info, color: AppTheme.warningOrange, size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Available Dealers:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...availableDealers.map((dealer) {
          final isSelected = roleMapping.assignedDealerId == dealer.id;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: RadioListTile<User>(
              title: Text(
                dealer.displayName,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              subtitle: Text(
                '${dealer.userRole.displayName} - ${dealer.branchLocation.displayName}',
                style: const TextStyle(fontSize: 12),
              ),
              value: dealer,
              groupValue: availableDealers.firstWhere(
                (user) => user.id == roleMapping.assignedDealerId,
                orElse: () => availableDealers.first,
              ),
              onChanged: (value) {
                if (value != null) {
                  onDealerAssignmentChanged(
                      assignToSelf: false, selectedUser: value);
                }
              },
              activeColor: AppTheme.primaryBlue,
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildAutoAssignedDealer() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppTheme.successGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dealer: You (Auto-assigned)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.successGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  roleMapping.currentUserDisplay,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.successGreen.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDealerSelfOrOtherSelection() {
    final availableDealers = availableUsers
        .where((user) => user.userRole.isDealer || user.userRole.hasTrading)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Assign to Self option
        RadioListTile<bool>(
          title: Text(
            'Assign to Self (Recommended)',
            style: TextStyle(
              fontWeight: roleMapping.isDealerAssignedToSelf
                  ? FontWeight.w600
                  : FontWeight.w500,
              color: roleMapping.isDealerAssignedToSelf
                  ? AppTheme.successGreen
                  : null,
            ),
          ),
          subtitle: Text(
            '${roleMapping.currentUserDisplay} - ${roleMapping.currentUserRoleDisplay}',
            style: TextStyle(
              fontSize: 12,
              color: roleMapping.isDealerAssignedToSelf
                  ? AppTheme.successGreen.withOpacity(0.8)
                  : Colors.grey[600],
            ),
          ),
          value: true,
          groupValue: roleMapping.isDealerAssignedToSelf,
          onChanged: (value) {
            if (value == true) {
              onDealerAssignmentChanged(assignToSelf: true);
            }
          },
          activeColor: AppTheme.successGreen,
        ),

        // Select Other Dealer option
        RadioListTile<bool>(
          title: Text(
            'Select Other Dealer',
            style: TextStyle(
              fontWeight: !roleMapping.isDealerAssignedToSelf
                  ? FontWeight.w600
                  : FontWeight.w500,
            ),
          ),
          subtitle: !roleMapping.isDealerAssignedToSelf &&
                  roleMapping.assignedDealerName != null
              ? Text(
                  'Selected: ${roleMapping.assignedDealerName} (${roleMapping.assignedDealerEmployeeCode})',
                  style: const TextStyle(fontSize: 12),
                )
              : const Text('Choose from available dealers',
                  style: TextStyle(fontSize: 12)),
          value: false,
          groupValue: roleMapping.isDealerAssignedToSelf,
          onChanged: (value) {
            if (value == false) {
              // Show dealer selection
            }
          },
          activeColor: AppTheme.primaryBlue,
        ),

        // Show available dealers if "Select Other" is chosen
        if (!roleMapping.isDealerAssignedToSelf) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Dealers:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                ...availableDealers.map((dealer) {
                  final isSelected = roleMapping.assignedDealerId == dealer.id;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    child: InkWell(
                      onTap: () => onDealerAssignmentChanged(
                          assignToSelf: false, selectedUser: dealer),
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 4),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: isSelected
                                  ? AppTheme.primaryBlue
                                  : Colors.grey,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dealer.displayName,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    dealer.userRole.displayName,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSalesPersonAssignmentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Sales Person Assignment',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
                if (roleMapping.scenario == RoleMappingScenario.dealerUser) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.errorRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Required',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.errorRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            _buildSalesPersonAssignmentOptions(),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesPersonAssignmentOptions() {
    switch (roleMapping.scenario) {
      case RoleMappingScenario.salesUser:
        // Sales user is auto-assigned as sales person
        return _buildAutoAssignedSalesPerson();

      case RoleMappingScenario.dealerUser:
        // Dealer user must select a sales person
        return _buildSalesPersonSelection();

      case RoleMappingScenario.salesTraderUser:
        // Sales trader can choose self or others
        return _buildSalesPersonSelfOrOtherSelection();

      case RoleMappingScenario.unknown:
        return _buildSalesPersonSelfOrOtherSelection();
    }
  }

  Widget _buildAutoAssignedSalesPerson() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppTheme.successGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sales Person: You (Auto-assigned)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.successGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  roleMapping.currentUserDisplay,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.successGreen.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesPersonSelection() {
    final availableSalesPersons = availableUsers
        .where((user) =>
            user.userRole == UserRole.branchSales ||
            user.userRole == UserRole.branchSalesTrader ||
            user.userRole == UserRole.franchiseeSales ||
            user.userRole == UserRole.franchiseeSalesTrader)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.warningOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info, color: AppTheme.warningOrange, size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Available Sales Persons:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...availableSalesPersons.map((salesPerson) {
          final isSelected =
              roleMapping.assignedSalesPersonId == salesPerson.id;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: RadioListTile<User>(
              title: Text(
                salesPerson.displayName,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              subtitle: Text(
                '${salesPerson.userRole.displayName} - ${salesPerson.branchLocation.displayName}',
                style: const TextStyle(fontSize: 12),
              ),
              value: salesPerson,
              groupValue: availableSalesPersons.firstWhere(
                (user) => user.id == roleMapping.assignedSalesPersonId,
                orElse: () => availableSalesPersons.first,
              ),
              onChanged: (value) {
                if (value != null) {
                  onSalesAssignmentChanged(
                      assignToSelf: false, selectedUser: value);
                }
              },
              activeColor: AppTheme.primaryBlue,
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSalesPersonSelfOrOtherSelection() {
    final availableSalesPersons = availableUsers
        .where((user) =>
            user.userRole == UserRole.branchSales ||
            user.userRole == UserRole.branchSalesTrader ||
            user.userRole == UserRole.franchiseeSales ||
            user.userRole == UserRole.franchiseeSalesTrader)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Assign to Self option
        RadioListTile<bool>(
          title: Text(
            'Assign to Self (Recommended)',
            style: TextStyle(
              fontWeight: roleMapping.isSalesPersonAssignedToSelf
                  ? FontWeight.w600
                  : FontWeight.w500,
              color: roleMapping.isSalesPersonAssignedToSelf
                  ? AppTheme.successGreen
                  : null,
            ),
          ),
          subtitle: Text(
            '${roleMapping.currentUserDisplay} - ${roleMapping.currentUserRoleDisplay}',
            style: TextStyle(
              fontSize: 12,
              color: roleMapping.isSalesPersonAssignedToSelf
                  ? AppTheme.successGreen.withOpacity(0.8)
                  : Colors.grey[600],
            ),
          ),
          value: true,
          groupValue: roleMapping.isSalesPersonAssignedToSelf,
          onChanged: (value) {
            if (value == true) {
              onSalesAssignmentChanged(assignToSelf: true);
            }
          },
          activeColor: AppTheme.successGreen,
        ),

        // Select Other Sales Person option
        RadioListTile<bool>(
          title: Text(
            'Select Other Sales Person',
            style: TextStyle(
              fontWeight: !roleMapping.isSalesPersonAssignedToSelf
                  ? FontWeight.w600
                  : FontWeight.w500,
            ),
          ),
          subtitle: !roleMapping.isSalesPersonAssignedToSelf &&
                  roleMapping.assignedSalesPersonName != null
              ? Text(
                  'Selected: ${roleMapping.assignedSalesPersonName} (${roleMapping.assignedSalesPersonEmployeeCode})',
                  style: const TextStyle(fontSize: 12),
                )
              : const Text('Choose from available sales persons',
                  style: TextStyle(fontSize: 12)),
          value: false,
          groupValue: roleMapping.isSalesPersonAssignedToSelf,
          onChanged: (value) {
            if (value == false) {
              // Show sales person selection
            }
          },
          activeColor: AppTheme.primaryBlue,
        ),

        // Show available sales persons if "Select Other" is chosen
        if (!roleMapping.isSalesPersonAssignedToSelf) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Sales Persons:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                ...availableSalesPersons.map((salesPerson) {
                  final isSelected =
                      roleMapping.assignedSalesPersonId == salesPerson.id;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    child: InkWell(
                      onTap: () => onSalesAssignmentChanged(
                          assignToSelf: false, selectedUser: salesPerson),
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 4),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: isSelected
                                  ? AppTheme.primaryBlue
                                  : Colors.grey,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    salesPerson.displayName,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    salesPerson.userRole.displayName,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.successGreen.withOpacity(0.1),
              AppTheme.successGreen.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppTheme.successGreen.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.summarize, color: AppTheme.successGreen),
                  const SizedBox(width: 8),
                  Text(
                    'Assignment Summary',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.successGreen,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSummaryRow('Branch',
                  roleMapping.selectedBranch?.displayName ?? 'Not selected'),
              _buildSummaryRow('Dealer', roleMapping.assignedDealerDisplay),
              _buildSummaryRow(
                  'Sales Person', roleMapping.assignedSalesPersonDisplay),
              _buildSummaryRow('Created by', roleMapping.currentUserDisplay),
              if (roleMapping.mappingReason != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Reason: ${roleMapping.mappingReason}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    final isValid = roleMapping.isComplete;

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: isValid && !isLoading ? onContinue : null,
        icon: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.arrow_forward),
        label:
            Text(isLoading ? 'Processing...' : 'Continue to Segment Selection'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: isValid ? AppTheme.primaryBlue : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildGuidelinesCard() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.primaryBlue, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Assignment Guidelines',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              roleMapping.recommendationsText,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '• Branch selection determines available team members\n'
              '• Dealer assignment is mandatory for all leads\n'
              '• Sales person assignment is required for compliance\n'
              '• Self-assignment is recommended for efficiency\n'
              '• Team assignments will be used for all leads in this session\n'
              '• Next: Configure trading segments and brokerage plans',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading View Component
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
          Text('Loading role mapping data...'),
        ],
      ),
    );
  }
}

/// Error View Component
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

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
              color: AppTheme.errorRed,
            ),
            const SizedBox(height: 16),
            Text(
              'Role Mapping Error',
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
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
