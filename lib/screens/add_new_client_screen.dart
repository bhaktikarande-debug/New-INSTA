// lib/screens/add_new_client_screen.dart - FIXED FOR ENHANCED SUPABASE SERVICE

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/role_mapping_model.dart';
import '../services/enhanced_supabase_service.dart';
import '../config/app_theme.dart';
import 'email_registration_screen.dart';
import '../models/user_model.dart' as app_user;

/// Add New Client Screen - Step 1 in KYC Journey
/// FIXED FOR ENHANCED SUPABASE SERVICE:
/// - Uses EnhancedSupabaseService methods
/// - Handles user context properly
/// - Works with browser localStorage persistence
class AddNewClientScreen extends StatefulWidget {
  final app_user.User currentUser;
  final RoleMapping? roleMapping;

  const AddNewClientScreen({
    super.key,
    required this.currentUser,
    this.roleMapping,
  });

  @override
  State<AddNewClientScreen> createState() => _AddNewClientScreenState();
}

class _AddNewClientScreenState extends State<AddNewClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _supabaseService = EnhancedSupabaseService();

  RelationshipType? _selectedRelationship;
  bool _isLoading = false;
  List<RelationshipType> _existingRelationships = [];
  List<RelationshipType> _availableRelationships = [];
  String? _errorMessage;
  bool _isAutoSelected = false; // Track if relationship was auto-selected

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Client Registration'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 20),
              // User Context Display
              _buildUserContextCard(),
              const SizedBox(height: 20),
              // Team Assignment Display (if role mapping provided)
              if (widget.roleMapping != null) ...[
                _buildTeamAssignmentCard(),
                const SizedBox(height: 20),
              ],
              // Account Type Card
              _buildAccountTypeCard(),
              const SizedBox(height: 24),
              _buildMobileInputCard(),
              const SizedBox(height: 24),
              if (_existingRelationships.isNotEmpty) ...[
                _buildExistingRelationshipsCard(),
                const SizedBox(height: 24),
              ],
              // Always show relationship selection card
              _buildRelationshipSelectionCard(),
              const SizedBox(height: 24),
              _buildContinueButton(),
              const SizedBox(height: 16),
              _buildHelpCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person_add,
                  color: AppTheme.primaryBlue,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Step 1: Client Information',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Enter mobile number and select relationship type to begin KYC process.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  // User Context Display Card
  Widget _buildUserContextCard() {
    return Card(
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryBlue.withOpacity(0.1),
              AppTheme.primaryBlue.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppTheme.primaryBlue.withOpacity(0.3),
            width: 1.5,
          ),
        ),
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
                      Icons.person,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Creating Lead As',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryBlue,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Authenticated user context',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryBlue.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Authenticated',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildUserInfoRow(
                        'Name:', widget.currentUser.fullName, Icons.person),
                    const SizedBox(height: 8),
                    _buildUserInfoRow('Employee Code:',
                        widget.currentUser.employeeCode, Icons.badge),
                    const SizedBox(height: 8),
                    _buildUserInfoRow('Role:',
                        widget.currentUser.userRole.displayName, Icons.work),
                    const SizedBox(height: 8),
                    _buildUserInfoRow(
                        'Branch:',
                        widget.currentUser.branchLocation.displayName,
                        Icons.business),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryBlue),
        const SizedBox(width: 8),
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Team Assignment Display Card
  Widget _buildTeamAssignmentCard() {
    if (widget.roleMapping == null) return const SizedBox.shrink();

    final roleMapping = widget.roleMapping!;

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
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.group,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lead Team Information',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.successGreen,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Compliance team assignment complete',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.successGreen.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Assigned',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildTeamInfoRow(
                      'Branch:',
                      roleMapping.selectedBranch?.displayName ?? 'Not selected',
                      Icons.business,
                    ),
                    const SizedBox(height: 8),
                    _buildTeamInfoRow(
                      'Dealer:',
                      roleMapping.assignedDealerDisplay,
                      Icons.badge,
                    ),
                    const SizedBox(height: 8),
                    _buildTeamInfoRow(
                      'Sales:',
                      roleMapping.assignedSalesPersonDisplay,
                      Icons.person_outline,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.successGreen),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Account Type Card
  Widget _buildAccountTypeCard() {
    return Card(
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryBlue.withOpacity(0.1),
              AppTheme.primaryBlue.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppTheme.primaryBlue.withOpacity(0.3),
            width: 1.5,
          ),
        ),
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
                      Icons.account_balance,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Type',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryBlue,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryBlue,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Trading + DP',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.successGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.successGreen.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                'Default',
                                style: TextStyle(
                                  color: AppTheme.successGreen,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.check_circle,
                    color: AppTheme.successGreen,
                    size: 24,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.primaryBlue,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'All new client accounts are automatically configured with Trading + Demat services',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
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
  }

  Widget _buildMobileInputCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mobile Number',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Enter 10-digit mobile number',
                hintText: '9876543210',
                prefixText: '+91 ',
                prefixIcon: Icon(Icons.phone_android),
                counterText: '', // Hide character counter
              ),
              validator: _validateMobileNumber,
              onChanged: (value) => _onMobileNumberChanged(value),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: AppTheme.errorRed,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExistingRelationshipsCard() {
    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.family_restroom, color: Colors.orange.shade700),
                const SizedBox(width: 8),
                Text(
                  'Existing Relationships',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'This mobile number already has ${_existingRelationships.length} relationship(s):',
              style: TextStyle(fontSize: 12, color: Colors.orange.shade700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _existingRelationships.map((relationship) {
                return Chip(
                  label: Text(
                    relationship.displayName,
                    style: const TextStyle(fontSize: 11),
                  ),
                  backgroundColor: Colors.orange.shade100,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelationshipSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Relationship Type',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (_isAutoSelected) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Auto-selected',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.successGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // Show message about auto-selection or filtering
            if (_mobileController.text.length == 10 &&
                _isValidMobile(_mobileController.text))
              _buildSelectionStatusMessage(),

            const SizedBox(height: 16),

            // Show available relationships
            if (_availableRelationships.isNotEmpty)
              ..._availableRelationships.map((relationship) {
                final isSelected = _selectedRelationship == relationship;
                final isAutoSelectedItem = _isAutoSelected && isSelected;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: RadioListTile<RelationshipType>(
                    title: Text(
                      relationship.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color:
                            isAutoSelectedItem ? AppTheme.successGreen : null,
                      ),
                    ),
                    subtitle: Text(
                      '${relationship.description}${isAutoSelectedItem ? " (Auto-selected for new mobile)" : ""}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isAutoSelectedItem
                            ? AppTheme.successGreen
                            : Colors.grey[600],
                      ),
                    ),
                    value: relationship,
                    groupValue: _selectedRelationship,
                    onChanged: (value) {
                      setState(() {
                        _selectedRelationship = value;
                        _isAutoSelected =
                            false; // Clear auto-selection flag when manually changed
                        _errorMessage = null;
                      });
                    },
                    activeColor: isAutoSelectedItem
                        ? AppTheme.successGreen
                        : AppTheme.primaryBlue,
                    secondary: Icon(
                      _getRelationshipIcon(relationship),
                      color: isAutoSelectedItem
                          ? AppTheme.successGreen
                          : AppTheme.primaryBlue,
                    ),
                  ),
                );
              })
            else if (_mobileController.text.length == 10 && !_isLoading)
              // No available relationships
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.block, color: AppTheme.errorRed, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'All relationship types are already used for this mobile number (Maximum 6 relationships reached)',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500),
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

  Widget _buildSelectionStatusMessage() {
    if (_existingRelationships.isEmpty &&
        _selectedRelationship == RelationshipType.self) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.successGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome, color: AppTheme.successGreen, size: 16),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'New mobile number detected - "Self" automatically selected as primary relationship',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    } else if (_existingRelationships.isNotEmpty) {
      final remainingCount = 6 - _existingRelationships.length;
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.filter_list, color: AppTheme.primaryBlue, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Showing available relationships for this mobile ($remainingCount remaining out of 6 total)',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isLoading || !_canContinue() ? null : _handleContinue,
        icon: _isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.arrow_forward),
        label: Text(_isLoading ? 'Creating Lead...' : 'Continue to Email'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildHelpCard() {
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
                  'Registration Guidelines',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '• Mobile numbers starting with 6, 7, 8, or 9 are valid\n'
              '• "Self" is auto-selected for new mobile numbers\n'
              '• Maximum 6 relationships per mobile number:\n'
              '  - Self (primary account holder)\n'
              '  - Spouse (legally married partner)\n'
              '  - Dependent Child 1 & 2 (children under care)\n'
              '  - Dependent Parent 1 & 2 (parents under care)\n'
              '• System shows only available relationships for existing mobiles\n'
              '• All accounts include Trading + Demat services by default\n'
              '• Leads are saved with your authenticated user context\n'
              '${widget.roleMapping != null ? '• Lead team assignments are pre-configured for compliance' : ''}',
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

  // =================
  // EVENT HANDLERS - FIXED FOR ENHANCED SERVICE
  // =================

  Future<void> _onMobileNumberChanged(String mobile) async {
    if (mobile.length == 10 && _isValidMobile(mobile)) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _selectedRelationship = null; // Clear current selection
        _isAutoSelected = false;
      });

      try {
        print('🔍 Checking existing relationships for mobile: $mobile');

        // Get all leads and filter by mobile number to find existing relationships
        final allLeads =
            await _supabaseService.getClientLeadsForUser(widget.currentUser.id);
        final existingLeadsForMobile =
            allLeads.where((lead) => lead.mobileNumber == mobile).toList();

        final existingRelationships = existingLeadsForMobile
            .map((lead) => lead.relationshipType)
            .toList();

        print(
            '📋 Found ${existingRelationships.length} existing relationships for mobile: $mobile');

        setState(() {
          _existingRelationships = existingRelationships;
          _availableRelationships =
              _getAvailableRelationships(existingRelationships);
          _isLoading = false;

          // AUTO-SELECTION LOGIC
          if (existingRelationships.isEmpty) {
            // NEW MOBILE NUMBER - Auto-select "Self"
            _selectedRelationship = RelationshipType.self;
            _isAutoSelected = true;
            print('✅ Auto-selected "Self" for new mobile number');
          } else {
            // EXISTING MOBILE NUMBER - No auto-selection, user must choose
            _selectedRelationship = null;
            _isAutoSelected = false;
            print(
                '📝 Existing mobile - user must choose from ${_availableRelationships.length} available relationships');
          }
        });
      } catch (e) {
        print('❌ Error checking existing relationships: $e');
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Failed to check existing relationships: ${e.toString()}';
          _availableRelationships = [];
        });
      }
    } else {
      setState(() {
        _existingRelationships = [];
        _availableRelationships = [];
        _selectedRelationship = null;
        _isAutoSelected = false;
        _errorMessage = null;
      });
    }
  }

  /// Get available relationships based on existing ones
  List<RelationshipType> _getAvailableRelationships(
      List<RelationshipType> existingRelationships) {
    // All possible relationships (6 total)
    final allRelationships = RelationshipType.values;

    // Filter out existing relationships
    return allRelationships
        .where((relationship) => !existingRelationships.contains(relationship))
        .toList();
  }

  /// FIXED: Handle continue with Enhanced Supabase Service
  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate() || _selectedRelationship == null) {
      return;
    }

    final mobile = _mobileController.text.trim();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🏗️ Creating lead with user context...');
      print(
          '   User: ${widget.currentUser.fullName} (${widget.currentUser.employeeCode})');
      print('   Role: ${widget.currentUser.userRole.name}');
      print('   Business: ${widget.currentUser.businessType.name}');
      print('   Branch: ${widget.currentUser.branchLocation.name}');

      // Check if this exact combination already exists (double-check)
      final allLeads =
          await _supabaseService.getClientLeadsForUser(widget.currentUser.id);
      final exists = allLeads.any((lead) =>
          lead.mobileNumber == mobile &&
          lead.relationshipType == _selectedRelationship!);

      if (exists) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'This relationship already exists for this mobile number';
        });
        return;
      }

      // Create new client lead with user context
      final newLead = ClientLead.createNewWithUser(
        mobileNumber: mobile,
        relationshipType: _selectedRelationship!,
        relationshipManagerId: widget.currentUser.id,
        relationshipManagerName: widget.currentUser.fullName,
        notes: _isAutoSelected
            ? 'Created via mobile app - Self auto-selected - Trading + DP'
            : 'Created via mobile app - Trading + DP',
        // User Context
        userId: widget.currentUser.id,
        employeeCode: widget.currentUser.employeeCode,
        rmName: widget.currentUser.fullName,
        rmRole: widget.currentUser.userRole.name,
        businessType: widget.currentUser.businessType.name,
        branchLocation: widget.currentUser.branchLocation.name,
        vertical: widget.currentUser.vertical.name,
      );

      // Save to database with Enhanced Supabase Service
      final savedLead = await _supabaseService.createClientLead(newLead);

      print('✅ Lead created successfully with ID: ${savedLead.id}');

      setState(() {
        _isLoading = false;
      });

      // Navigate to email registration
      if (mounted) {
        final result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => EmailRegistrationScreen(
              clientLead: savedLead,
              mobileNumber: mobile,
              relationshipType: _selectedRelationship!,
            ),
          ),
        );

        // If email registration was successful, go back to dashboard
        if (result == true && mounted) {
          Navigator.of(context).pop(true); // Return true to indicate success
        }
      }
    } catch (e) {
      print('❌ Error creating lead: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to create lead: ${e.toString()}';
      });
    }
  }

  // =================
  // VALIDATION METHODS
  // =================

  String? _validateMobileNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mobile number is required';
    }

    if (value.length != 10) {
      return 'Mobile number must be 10 digits';
    }

    if (!_isValidMobile(value)) {
      return 'Mobile number must start with 6, 7, 8, or 9';
    }

    return null;
  }

  bool _isValidMobile(String mobile) {
    if (mobile.length != 10) return false;
    final firstDigit = mobile[0];
    return ['6', '7', '8', '9'].contains(firstDigit);
  }

  bool _canContinue() {
    return _mobileController.text.length == 10 &&
        _isValidMobile(_mobileController.text) &&
        _selectedRelationship != null &&
        !_isLoading;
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
}
