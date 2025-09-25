// lib/screens/early_segment_selection_screen.dart - SEGMENT SELECTION BEFORE LEAD CREATION

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_model.dart' as app_user;
import '../models/role_mapping_model.dart';
import '../models/brokerage_plan_model.dart';
import '../config/app_theme.dart';
import '../screens/add_new_client_screen.dart';

/// Early Segment Selection Screen - Configure segments and brokerage before lead creation
/// This screen appears after Role Mapping and before Add New Client
/// It allows users to configure trading segments, DP settings, and brokerage plans
class EarlySegmentSelectionScreen extends StatefulWidget {
  final app_user.User currentUser;
  final RoleMapping roleMapping;

  const EarlySegmentSelectionScreen({
    super.key,
    required this.currentUser,
    required this.roleMapping,
  });

  @override
  State<EarlySegmentSelectionScreen> createState() =>
      _EarlySegmentSelectionScreenState();
}

class _EarlySegmentSelectionScreenState
    extends State<EarlySegmentSelectionScreen> {
  bool _isLoading = false;

  // Local state for segment selection
  bool _isFixedPlan = true;
  List<String> _selectedSegments = [
    'NSE_CASH',
    'BSE_CASH',
    'SLBM',
    'MF'
  ]; // Default segments
  String _selectedDpType = 'CDSL';
  String _selectedDpTariff = 'T_30';
  bool _isSebiMtfEnabled = false;
  double _sebiMtfRate = 18.5;
  String? _selectedBrokeragePlanId;

  // Available segments data
  final List<Map<String, dynamic>> _availableSegments = [
    {
      'id': 'NSE_CASH',
      'name': 'NSE Cash',
      'description': 'National Stock Exchange Cash segment',
      'isDefault': true,
      'isDerivative': false
    },
    {
      'id': 'BSE_CASH',
      'name': 'BSE Cash',
      'description': 'Bombay Stock Exchange Cash segment',
      'isDefault': true,
      'isDerivative': false
    },
    {
      'id': 'SLBM',
      'name': 'SLBM',
      'description': 'Securities Lending & Borrowing Mechanism',
      'isDefault': true,
      'isDerivative': false
    },
    {
      'id': 'MF',
      'name': 'Mutual Funds',
      'description': 'Mutual Fund investments',
      'isDefault': true,
      'isDerivative': false
    },
    {
      'id': 'COMMODITY',
      'name': 'Commodity',
      'description': 'Commodity derivatives trading',
      'isDefault': false,
      'isDerivative': true
    },
    {
      'id': 'CURRENCY',
      'name': 'Currency',
      'description': 'Currency derivatives trading',
      'isDefault': false,
      'isDerivative': true
    },
    {
      'id': 'EQUITY_FO',
      'name': 'Equity F&O',
      'description': 'Equity Futures & Options',
      'isDefault': false,
      'isDerivative': true
    },
  ];

  // Available brokerage plans
  late final List<BrokeragePlanModel> _availableBrokeragePlans;

  @override
  void initState() {
    super.initState();
    _initializeBrokeragePlans();
  }

  void _initializeBrokeragePlans() {
    // Create brokerage plans based on user's branch
    // Convert enum values to strings properly
    final branchLocationString =
        widget.currentUser.branchLocation.toString().split('.').last;
    final businessTypeString =
        widget.currentUser.businessType.toString().split('.').last;

    _availableBrokeragePlans = [
      BrokeragePlanModel(
        id: 'STANDARD_001',
        branchName: branchLocationString,
        businessType: businessTypeString,
        segmentType: 'Standard Trading',
        planDetails: 'Del - 0.30% Min - 0.03 Paise UL - 10',
        createdAt: DateTime.now(),
        planName: 'Standard Trading Plan',
        brokerageRates: {
          'NSE_CASH': '0.03%',
          'BSE_CASH': '0.03%',
          'COMMODITY': '0.02%',
          'F&O': '0.025%',
        },
      ),
      BrokeragePlanModel(
        id: 'PREMIUM_001',
        branchName: branchLocationString,
        businessType: businessTypeString,
        segmentType: 'Premium Trading',
        planDetails: 'Del - 0.25% Min - 0.02 Paise UL - 20',
        createdAt: DateTime.now(),
        planName: 'Premium Trading Plan',
        brokerageRates: {
          'NSE_CASH': '0.025%',
          'BSE_CASH': '0.025%',
          'COMMODITY': '0.015%',
          'F&O': '0.02%',
        },
      ),
    ];

    // Set default selection
    if (_availableBrokeragePlans.isNotEmpty) {
      _selectedBrokeragePlanId = _availableBrokeragePlans.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Segment & Brokerage Selection'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context),
            const SizedBox(height: 20),
            _buildPlanTypeSelectionCard(),
            const SizedBox(height: 20),
            if (!_isFixedPlan) ...[
              _buildSegmentSelectionCard(),
              const SizedBox(height: 20),
              if (_selectedSegments
                  .any((s) => _getSegmentById(s)?['isDerivative'] == true)) ...[
                _buildIncomeProofWarningCard(),
                const SizedBox(height: 20),
              ],
              _buildSebiMtfCard(),
              const SizedBox(height: 20),
            ],
            _buildDpConfigurationCard(),
            const SizedBox(height: 20),
            _buildBrokeragePlanCard(),
            const SizedBox(height: 20),
            _buildCostSummaryCard(),
            const SizedBox(height: 24),
            _buildContinueButton(),
            const SizedBox(height: 16),
            _buildGuidelinesCard(),
          ],
        ),
      ),
    );
  }

  // Helper methods
  Map<String, dynamic>? _getSegmentById(String id) {
    try {
      return _availableSegments.firstWhere((segment) => segment['id'] == id);
    } catch (e) {
      return null;
    }
  }

  List<Map<String, dynamic>> get _defaultSegments =>
      _availableSegments.where((s) => s['isDefault'] == true).toList();

  List<Map<String, dynamic>> get _optionalSegments =>
      _availableSegments.where((s) => s['isDefault'] == false).toList();

  bool get _incomeProofRequired =>
      _selectedSegments
          .any((s) => _getSegmentById(s)?['isDerivative'] == true) ||
      _isSebiMtfEnabled;

  BrokeragePlanModel? get _selectedBrokeragePlan => _availableBrokeragePlans
          .where((p) => p.id == _selectedBrokeragePlanId)
          .isNotEmpty
      ? _availableBrokeragePlans
          .firstWhere((p) => p.id == _selectedBrokeragePlanId)
      : null;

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
                    Icons.tune,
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
                        'Segment & Brokerage Configuration',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Configure trading segments and brokerage plans before creating leads',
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

  Widget _buildPlanTypeSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Plan Type Selection',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Fixed Plan Option
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isFixedPlan
                      ? AppTheme.primaryBlue
                      : Colors.grey.shade300,
                  width: _isFixedPlan ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
                color:
                    _isFixedPlan ? AppTheme.primaryBlue.withOpacity(0.1) : null,
              ),
              child: RadioListTile<bool>(
                title: const Text(
                  'Fixed Plan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Pre-configured segments: NSE Cash, BSE Cash, SLBM, MF\nDefault DP: CDSL T+30 tariff',
                  style: TextStyle(fontSize: 12),
                ),
                value: true,
                groupValue: _isFixedPlan,
                onChanged: (value) => _onPlanTypeChanged(value ?? true),
                activeColor: AppTheme.primaryBlue,
              ),
            ),

            // Dynamic Plan Option
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: !_isFixedPlan
                      ? AppTheme.primaryBlue
                      : Colors.grey.shade300,
                  width: !_isFixedPlan ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
                color: !_isFixedPlan
                    ? AppTheme.primaryBlue.withOpacity(0.1)
                    : null,
              ),
              child: RadioListTile<bool>(
                title: const Text(
                  'Dynamic Plan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Custom segment selection with DP configuration\nBranch-specific brokerage plans',
                  style: TextStyle(fontSize: 12),
                ),
                value: false,
                groupValue: _isFixedPlan,
                onChanged: (value) => _onPlanTypeChanged(value ?? false),
                activeColor: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.checklist, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Trading Segments',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Default Segments (always selected)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Default Segments (Auto-selected)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.successGreen,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _defaultSegments
                        .map((segment) => Chip(
                              label: Text(segment['name'],
                                  style: const TextStyle(fontSize: 12)),
                              backgroundColor:
                                  AppTheme.successGreen.withOpacity(0.2),
                              side: BorderSide(
                                  color:
                                      AppTheme.successGreen.withOpacity(0.5)),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Optional Segments
            Text(
              'Optional Segments',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),

            ..._optionalSegments.map((segment) {
              final isSelected = _selectedSegments.contains(segment['id']);
              final isDerivative = segment['isDerivative'] == true;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  title: Text(
                    segment['name'],
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${segment['description']}${isDerivative ? ' (Income proof required)' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDerivative
                          ? AppTheme.warningOrange
                          : Colors.grey[600],
                    ),
                  ),
                  value: isSelected,
                  onChanged: (value) =>
                      _onSegmentToggled(segment['id'], value ?? false),
                  activeColor: AppTheme.primaryBlue,
                  secondary: Icon(
                    isDerivative ? Icons.warning : Icons.trending_up,
                    color: isDerivative
                        ? AppTheme.warningOrange
                        : AppTheme.primaryBlue,
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeProofWarningCard() {
    return Card(
      color: AppTheme.warningOrange.withOpacity(0.1),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info, color: AppTheme.warningOrange),
                  const SizedBox(width: 8),
                  Text(
                    'Income Proof Required',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warningOrange,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'You have selected derivative segments that require income proof documentation. '
                'The following documents will be needed during the KYC process:\n\n'
                '• Income Tax Return (ITR)\n'
                '• Form 16 or Salary Certificate\n'
                '• Bank statements (6 months)\n'
                '• Net worth certificate (if applicable)',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.warningOrange.withOpacity(0.9),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSebiMtfCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'SEBI Margin Trading Facility (MTF)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text(
                'Enable SEBI MTF',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Margin Trading Facility with regulatory compliance',
                style: TextStyle(fontSize: 12),
              ),
              value: _isSebiMtfEnabled,
              onChanged: (value) => _onSebiMtfToggled(value ?? false),
              activeColor: AppTheme.primaryBlue,
            ),
            if (_isSebiMtfEnabled) ...[
              const SizedBox(height: 16),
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
                      'MTF Rate Configuration',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Annual Interest Rate',
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_sebiMtfRate.toStringAsFixed(1)}% per annum',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.successGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'SEBI Approved',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.successGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDpConfigurationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'DP Configuration',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // DP Type Selection
            Text(
              'DP Type',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text(
                      'CDSL',
                      style:
                          TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Default',
                      style: TextStyle(fontSize: 11),
                    ),
                    value: 'CDSL',
                    groupValue: _selectedDpType,
                    onChanged: (value) =>
                        setState(() => _selectedDpType = value ?? 'CDSL'),
                    activeColor: AppTheme.primaryBlue,
                    dense: true,
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text(
                      'NSDL',
                      style:
                          TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Alternative',
                      style: TextStyle(fontSize: 11),
                    ),
                    value: 'NSDL',
                    groupValue: _selectedDpType,
                    onChanged: (value) =>
                        setState(() => _selectedDpType = value ?? 'CDSL'),
                    activeColor: AppTheme.primaryBlue,
                    dense: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Tariff Selection
            Text(
              'Tariff Options',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),

            ...[
              {
                'value': 'T_30',
                'name': 'T+30 Days',
                'description': 'Free delivery within 30 days'
              },
              {
                'value': 'T_120',
                'name': 'T+120 Days',
                'description': 'Extended delivery period with charges'
              },
              {
                'value': 'T_365',
                'name': 'T+365 Days',
                'description': 'Annual tariff with maximum benefits'
              },
            ].map((tariff) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: RadioListTile<String>(
                  title: Text(
                    tariff['name']!,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    tariff['description']!,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: tariff['value']!,
                  groupValue: _selectedDpTariff,
                  onChanged: (value) =>
                      setState(() => _selectedDpTariff = value ?? 'T_30'),
                  activeColor: AppTheme.primaryBlue,
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildBrokeragePlanCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Brokerage Plan',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_availableBrokeragePlans.isNotEmpty) ...[
              ..._availableBrokeragePlans.map((plan) {
                final isSelected = _selectedBrokeragePlanId == plan.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: isSelected
                        ? AppTheme.primaryBlue.withOpacity(0.1)
                        : null,
                  ),
                  child: RadioListTile<String>(
                    title: Text(
                      plan.planName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Branch: ${plan.branchName}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'NSE Cash: ${plan.brokerageRates['NSE_CASH'] ?? 'N/A'}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    value: plan.id,
                    groupValue: _selectedBrokeragePlanId,
                    onChanged: (value) =>
                        setState(() => _selectedBrokeragePlanId = value),
                    activeColor: AppTheme.primaryBlue,
                  ),
                );
              }).toList(),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'No brokerage plans available for your branch',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummaryCard() {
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
                    'Configuration Summary',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.successGreen,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSummaryRow(
                  'Plan Type', _isFixedPlan ? 'Fixed Plan' : 'Dynamic Plan'),
              _buildSummaryRow(
                  'Segments', '${_selectedSegments.length} selected'),
              _buildSummaryRow('DP Type', _selectedDpType),
              _buildSummaryRow(
                  'DP Tariff', _selectedDpTariff.replaceAll('_', '+')),
              _buildSummaryRow(
                  'SEBI MTF',
                  _isSebiMtfEnabled
                      ? 'Enabled (${_sebiMtfRate}%)'
                      : 'Disabled'),
              _buildSummaryRow('Brokerage Plan',
                  _selectedBrokeragePlan?.planName ?? 'Not selected'),
              if (_incomeProofRequired) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.warningOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: AppTheme.warningOrange.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning,
                          color: AppTheme.warningOrange, size: 16),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Income proof will be required for derivative segments',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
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
    final isValid = _validateSelection();

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: isValid && !_isLoading ? _handleContinue : null,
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
        label: Text(_isLoading
            ? 'Saving Configuration...'
            : 'Continue to Lead Creation'),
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
                  'Configuration Guidelines',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '• Fixed Plans include pre-configured default segments with standard brokerage\n'
              '• Dynamic Plans allow custom segment selection with branch-specific brokerage\n'
              '• Derivative segments (F&O, Commodity, Currency) require income proof\n'
              '• SEBI MTF enables margin trading with regulatory compliance\n'
              '• DP configuration determines demat account type and tariff structure\n'
              '• All configurations apply to leads created in this session\n'
              '• Configuration can be modified before creating individual leads',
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

  // Event Handlers
  void _onPlanTypeChanged(bool isFixed) {
    setState(() {
      _isFixedPlan = isFixed;
      if (isFixed) {
        // Reset to default segments for fixed plan
        _selectedSegments = ['NSE_CASH', 'BSE_CASH', 'SLBM', 'MF'];
        _selectedDpType = 'CDSL';
        _selectedDpTariff = 'T_30';
        _isSebiMtfEnabled = false;
      }
    });
  }

  void _onSegmentToggled(String segmentId, bool isSelected) {
    setState(() {
      if (isSelected && !_selectedSegments.contains(segmentId)) {
        _selectedSegments.add(segmentId);
      } else if (!isSelected && _selectedSegments.contains(segmentId)) {
        _selectedSegments.remove(segmentId);
      }
    });
  }

  void _onSebiMtfToggled(bool isEnabled) {
    setState(() {
      _isSebiMtfEnabled = isEnabled;
    });
  }

  bool _validateSelection() {
    // Basic validation
    if (_selectedSegments.isEmpty) return false;
    if (_selectedBrokeragePlanId == null || _selectedBrokeragePlanId!.isEmpty)
      return false;

    return true;
  }

  Future<void> _handleContinue() async {
    if (!_validateSelection()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please complete segment selection and brokerage configuration'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Here you would save the segment selection configuration
      // For now, we'll just simulate the save
      await Future.delayed(const Duration(milliseconds: 1000));

      setState(() => _isLoading = false);

      // Navigate to Add New Client Screen
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => AddNewClientScreen(
            currentUser: widget.currentUser,
            roleMapping: widget.roleMapping,
          ),
        ),
      );

      // If client creation was successful, return to dashboard
      if (result == true && mounted) {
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
