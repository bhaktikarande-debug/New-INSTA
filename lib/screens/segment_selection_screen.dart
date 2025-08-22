// lib/screens/segment_selection_screen.dart - UPDATED WITH SEGMENT-BASED BROKERAGE

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';
import 'preview_screen.dart';

/// Segment-Based Brokerage Plans
class SegmentBrokeragePlan {
  final String planName;
  final String planDetails;
  final String category; // Delivery, Trading, Future, Option

  const SegmentBrokeragePlan({
    required this.planName,
    required this.planDetails,
    required this.category,
  });
}

/// Segment Selection Screen - DP Configuration and Trading Segments with Segment-Based Brokerage
class SegmentSelectionScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const SegmentSelectionScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  State<SegmentSelectionScreen> createState() => _SegmentSelectionScreenState();
}

class _SegmentSelectionScreenState extends State<SegmentSelectionScreen> {
  final SupabaseService _supabaseService = SupabaseService();

  // Form state
  DpType _selectedDpType = DpType.cdsl; // Default to CDSL
  final TextEditingController _dpTariffController =
      TextEditingController(); // NEW
  final Set<TradingSegment> _selectedSegments = {};
  bool _derivativeSegmentsSelected = false;
  bool _sebiMtfSelected = false; // NEW
  final TextEditingController _sebiMtfRateController =
      TextEditingController(); // NEW
  String? _selectedBrokerage;
  bool _incomeProofRequired = false;

  // Segment-based brokerage plans
  final Map<String, SegmentBrokeragePlan> _segmentBrokeragePlans = {};

  // UI state
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  @override
  void dispose() {
    _dpTariffController.dispose();
    _sebiMtfRateController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    // Initialize DP tariff with default value
    _dpTariffController.text = widget.clientLead.dpTariff ?? 'T_30';

    // Initialize SEBI MTF rate with default value
    _sebiMtfRateController.text =
        widget.clientLead.sebiMtfRate?.toStringAsFixed(1) ?? '18.0';

    // Auto-select default segments (Cash, MF, SLM, DDPI)
    _selectedSegments.addAll(TradingSegment.defaultSegments);

    // Check if SEBI MTF was previously selected
    if (widget.clientLead.selectedSegments != null) {
      for (final segmentName in widget.clientLead.selectedSegments!) {
        final segment = TradingSegment.fromString(segmentName);
        _selectedSegments.add(segment);
        if (segment == TradingSegment.sebiMtf) {
          _sebiMtfSelected = true;
        }
      }
    }

    // Initialize other values from existing data
    if (widget.clientLead.dpType != null) {
      _selectedDpType = widget.clientLead.dpType!;
    }
    if (widget.clientLead.derivativeSegmentsSelected == true) {
      _derivativeSegmentsSelected = true;
    }
    if (widget.clientLead.sebiMtfSelected == true) {
      _sebiMtfSelected = true;
    }
    if (widget.clientLead.incomeProofRequired == true) {
      _incomeProofRequired = true;
    }

    // Initialize segment-based brokerage plans
    _initializeSegmentBrokeragePlans();

    // Generate segment-based brokerage selection
    _generateSegmentBasedBrokerage();

    print('🎯 SegmentSelectionScreen initialized');
    print(
        '   Default segments: ${_selectedSegments.map((s) => s.displayName).toList()}');
    print('   DP Type: ${_selectedDpType.displayName}');
    print('   DP Tariff: ${_dpTariffController.text}');
    print('   SEBI MTF Selected: $_sebiMtfSelected');
    print('   SEBI MTF Rate: ${_sebiMtfRateController.text}%');
    print('   Segment-Based Brokerage: $_selectedBrokerage');
  }

  void _initializeSegmentBrokeragePlans() {
    // Default Cash segments (always available)
    _segmentBrokeragePlans['delivery'] = const SegmentBrokeragePlan(
      planName: 'Del - 0.30% Min - 0.05 Paise UL - 10',
      planDetails: 'Delivery brokerage for cash segments',
      category: 'Delivery',
    );

    _segmentBrokeragePlans['trading'] = const SegmentBrokeragePlan(
      planName: 'Trd - 0.05% Min - 0.05 Paise UL - 10',
      planDetails: 'Trading brokerage for cash segments',
      category: 'Trading',
    );

    // Currency segment plans
    _segmentBrokeragePlans['currency_future'] = const SegmentBrokeragePlan(
      planName: 'Trd - 0.005% Min 0.01 Paise UL - 10',
      planDetails: 'Currency future brokerage',
      category: 'Future',
    );

    _segmentBrokeragePlans['currency_option'] = const SegmentBrokeragePlan(
      planName: 'FLAT 100 RS',
      planDetails: 'Currency option brokerage',
      category: 'Option',
    );

    // Equity F&O segment plans
    _segmentBrokeragePlans['equity_future'] = const SegmentBrokeragePlan(
      planName: 'TRD - 0.25% MIN - 0.25 PAISE UL - 10',
      planDetails: 'Equity F&O future brokerage',
      category: 'Future',
    );

    _segmentBrokeragePlans['equity_option'] = const SegmentBrokeragePlan(
      planName: 'FLAT 100 RS',
      planDetails: 'Equity F&O option brokerage',
      category: 'Option',
    );

    // Commodity segment plans
    _segmentBrokeragePlans['commodity_future'] = const SegmentBrokeragePlan(
      planName: 'TRD - 0.005% UL - 10',
      planDetails: 'Commodity future brokerage',
      category: 'Future',
    );

    _segmentBrokeragePlans['commodity_option'] = const SegmentBrokeragePlan(
      planName: 'FLAT 50 RS_COMM OPTION',
      planDetails: 'Commodity option brokerage',
      category: 'Option',
    );
  }

  void _generateSegmentBasedBrokerage() {
    // Always include default cash segments
    List<String> brokeragePlans = [];

    // Default plans for cash segments
    brokeragePlans.add(_segmentBrokeragePlans['delivery']!.planName);
    brokeragePlans.add(_segmentBrokeragePlans['trading']!.planName);

    // Add derivative segment plans
    if (_selectedSegments.contains(TradingSegment.currency)) {
      brokeragePlans.add(_segmentBrokeragePlans['currency_future']!.planName);
      brokeragePlans.add(_segmentBrokeragePlans['currency_option']!.planName);
    }

    if (_selectedSegments.contains(TradingSegment.equityFno)) {
      brokeragePlans.add(_segmentBrokeragePlans['equity_future']!.planName);
      brokeragePlans.add(_segmentBrokeragePlans['equity_option']!.planName);
    }

    if (_selectedSegments.contains(TradingSegment.commodity)) {
      brokeragePlans.add(_segmentBrokeragePlans['commodity_future']!.planName);
      brokeragePlans.add(_segmentBrokeragePlans['commodity_option']!.planName);
    }

    _selectedBrokerage = brokeragePlans.join(' | ');

    print('✅ Segment-Based Brokerage Generated: $_selectedBrokerage');
  }

  void _toggleSegment(TradingSegment segment) {
    setState(() {
      // Default segments cannot be unchecked
      if (TradingSegment.defaultSegments.contains(segment)) {
        return;
      }

      // Handle derivative segments
      if (TradingSegment.derivativeSegments.contains(segment)) {
        if (_selectedSegments.contains(segment)) {
          _selectedSegments.remove(segment);
          _checkDerivativeStatus();
        } else {
          _showIncomeProofDialog(segment);
        }
      }
      // Handle SEBI MTF segment - NEW
      else if (segment == TradingSegment.sebiMtf) {
        if (_selectedSegments.contains(segment)) {
          _selectedSegments.remove(segment);
          _sebiMtfSelected = false;
        } else {
          _selectedSegments.add(segment);
          _sebiMtfSelected = true;
        }
      }
      // Handle other segments
      else {
        if (_selectedSegments.contains(segment)) {
          _selectedSegments.remove(segment);
        } else {
          _selectedSegments.add(segment);
        }
      }

      // Regenerate brokerage based on new segments
      _generateSegmentBasedBrokerage();
    });
  }

  void _checkDerivativeStatus() {
    final hasDerivatives = _selectedSegments
        .any((segment) => TradingSegment.derivativeSegments.contains(segment));

    setState(() {
      _derivativeSegmentsSelected = hasDerivatives;
      _incomeProofRequired = hasDerivatives;
    });
  }

  void _showIncomeProofDialog(TradingSegment segment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.warning, color: AppTheme.warningOrange, size: 48),
        title: const Text('Derivative Segment Check'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'If derivative segments selected',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.warningOrange,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Show popup notification\nIncome proof requirement',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.warningOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Icon(Icons.description, color: AppTheme.warningOrange),
                  const SizedBox(height: 8),
                  Text(
                    'Income Proof Required',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warningOrange,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'ITR, Salary Slips, or Net Worth Certificate needed for derivative segments',
                    style: TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Do not add segment
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.close, color: AppTheme.errorRed),
                const SizedBox(width: 4),
                Text('Cancel', style: TextStyle(color: AppTheme.errorRed)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _selectedSegments.add(segment);
                _checkDerivativeStatus();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successGreen,
              foregroundColor: Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, color: Colors.white),
                const SizedBox(width: 4),
                const Text('Continue'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleContinue() async {
    if (_selectedSegments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least one trading segment'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    // Validate DP tariff
    if (_dpTariffController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter DP tariff'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    // Validate SEBI MTF rate if SEBI MTF is selected
    if (_sebiMtfSelected) {
      final rateText = _sebiMtfRateController.text.trim();
      if (rateText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please enter SEBI MTF rate'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
        return;
      }
      final rate = double.tryParse(rateText);
      if (rate == null || rate < 0 || rate > 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please enter valid SEBI MTF rate (0-100)'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      print('💾 Saving segment selection...');

      // Convert segments to string list
      final segmentNames = _selectedSegments.map((s) => s.name).toList();

      // Parse SEBI MTF rate
      double? sebiMtfRate;
      if (_sebiMtfSelected) {
        sebiMtfRate = double.tryParse(_sebiMtfRateController.text.trim());
      }

      print('   DP Type: ${_selectedDpType.name}');
      print('   DP Tariff: ${_dpTariffController.text.trim()}');
      print('   Segments: $segmentNames');
      print('   Derivatives: $_derivativeSegmentsSelected');
      print('   SEBI MTF Selected: $_sebiMtfSelected');
      print('   SEBI MTF Rate: ${sebiMtfRate ?? "N/A"}%');
      print('   Segment-Based Brokerage: $_selectedBrokerage');
      print('   Income Proof: $_incomeProofRequired');

      // Save to database
      final updatedLead = await _supabaseService.updateClientLeadWithSegments(
        widget.clientLead.id,
        dpType: _selectedDpType,
        dpTariff: _dpTariffController.text.trim(),
        selectedSegments: segmentNames,
        derivativeSegmentsSelected: _derivativeSegmentsSelected,
        sebiMtfSelected: _sebiMtfSelected,
        sebiMtfRate: sebiMtfRate,
        aiRecommendedBrokerage: 'Auto-selected based on RM & Branch Mapping',
        selectedBrokerage: _selectedBrokerage,
        incomeProofRequired: _incomeProofRequired,
      );

      print('✅ Segment selection saved successfully');

      if (mounted) {
        // Navigate to Preview
        final result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => PreviewScreen(
              clientLead: updatedLead,
              mobileNumber: widget.mobileNumber,
              relationshipType: widget.relationshipType,
              email: widget.email,
              clientLink: null,
            ),
          ),
        );

        if (result == true && mounted) {
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      print('❌ Error saving segment selection: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving segment selection: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Client Info Card
                  _buildClientInfoCard(),
                  const SizedBox(height: 20),

                  // DP Configuration Section - UPDATED WITH DP TARIFF
                  _buildDpConfigurationSection(),
                  const SizedBox(height: 20),

                  // Trading Segments Section - UPDATED WITH SEBI MTF
                  _buildTradingSegmentsSection(),
                  const SizedBox(height: 20),

                  // SEBI MTF Rate Section - NEW
                  if (_sebiMtfSelected) ...[
                    _buildSebiMtfRateSection(),
                    const SizedBox(height: 20),
                  ],

                  // Segment-Based Brokerage Section - UPDATED
                  _buildSegmentBasedBrokerageSection(),
                  const SizedBox(height: 20),

                  // Income Proof Requirement (if derivatives selected)
                  if (_incomeProofRequired) ...[
                    _buildIncomeProofSection(),
                    const SizedBox(height: 20),
                  ],

                  // Continue Button
                  _buildContinueButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildClientInfoCard() {
    return Card(
      elevation: 2,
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
                  'Client Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Mobile', widget.clientLead.formattedMobileNumber),
            _buildInfoRow('Name', widget.clientLead.fullName ?? 'Not provided'),
            _buildInfoRow('PAN', widget.clientLead.panNumber ?? 'Not provided'),
            _buildInfoRow('Relationship', widget.relationshipType.displayName),
            _buildInfoRow('Account Type', 'Trading + DP'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Text(
            ': $value',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildDpConfigurationSection() {
    return Card(
      elevation: 2,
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
                  'DP & Segment Configuration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // DP Type Selection
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DP Type: CDSL (Default) / NSDL option',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: DpType.values.map((dpType) {
                      return Expanded(
                        child: RadioListTile<DpType>(
                          value: dpType,
                          groupValue: _selectedDpType,
                          onChanged: (value) {
                            setState(() {
                              _selectedDpType = value!;
                            });
                          },
                          title: Text(
                            dpType.displayName,
                            style: TextStyle(
                              fontWeight: dpType == DpType.cdsl
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          dense: true,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // DP Tariff Field - NEW
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DP Tariff',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _dpTariffController,
                    decoration: InputDecoration(
                      hintText: 'Enter DP tariff (e.g., T_30)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(20),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Default: T_30 (editable)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Segment Information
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
                    'Default Segments: Cash, MF, SLM, DDPI',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.successGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Optional: Derivative Segments & SEBI MTF',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Commodity, Currency, Equity F&O\n• SEBI MTF with custom rate\n• SEB/MTF selection available',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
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

  Widget _buildTradingSegmentsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Trading Segments',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Default Segments (Always Selected)
            Text(
              'Default Segments (Always Included)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.successGreen,
              ),
            ),
            const SizedBox(height: 8),
            ...TradingSegment.defaultSegments.map((segment) {
              return CheckboxListTile(
                value: true,
                onChanged: null, // Disabled - always selected
                title: Text(segment.displayName),
                subtitle: const Text('Required for trading'),
                checkColor: Colors.white,
                activeColor: AppTheme.successGreen,
                dense: true,
              );
            }).toList(),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Optional Derivative Segments
            Text(
              'Optional Derivative Segments',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.warningOrange,
              ),
            ),
            const SizedBox(height: 8),
            ...TradingSegment.derivativeSegments.map((segment) {
              final isSelected = _selectedSegments.contains(segment);
              return CheckboxListTile(
                value: isSelected,
                onChanged: (value) => _toggleSegment(segment),
                title: Text(segment.displayName),
                subtitle: const Text('Income proof required'),
                checkColor: Colors.white,
                activeColor: AppTheme.warningOrange,
                dense: true,
              );
            }).toList(),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // SEBI MTF Segment - NEW
            Text(
              'SEBI MTF Segment',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              value: _sebiMtfSelected,
              onChanged: (value) => _toggleSegment(TradingSegment.sebiMtf),
              title: Text(TradingSegment.sebiMtf.displayName),
              subtitle: Text(
                  'Custom rate of interest${_sebiMtfSelected ? " - ${_sebiMtfRateController.text}%" : ""}'),
              checkColor: Colors.white,
              activeColor: AppTheme.primaryBlue,
              dense: true,
            ),

            if (_derivativeSegmentsSelected) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.warningOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppTheme.warningOrange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: AppTheme.warningOrange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Derivative segments selected - Income proof will be required during document collection',
                        style: TextStyle(
                          color: AppTheme.warningOrange,
                          fontWeight: FontWeight.w500,
                        ),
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

  Widget _buildSebiMtfRateSection() {
    return Card(
      elevation: 2,
      color: AppTheme.primaryBlue.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.percent, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'SEBI MTF Rate Configuration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rate of Interest (%)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _sebiMtfRateController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            hintText: 'Enter rate (e.g., 18.0)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            suffixText: '%',
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d*')),
                            LengthLimitingTextInputFormatter(6),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Default: 18%',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.successGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Default 18% rate of interest for SEBI MTF (editable)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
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

  Widget _buildSegmentBasedBrokerageSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_tree, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Segment-Based Brokerage Plans',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // RM & Branch Mapping Display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryBlue.withOpacity(0.1),
                    AppTheme.successGreen.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.map, color: AppTheme.primaryBlue),
                      const SizedBox(width: 8),
                      Text(
                        'Auto-Selected Brokerage Plans',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Based on RM & Branch Mapping from ORANGE Database',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.successGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Every branch has unique brokerage plans mapped in Brokerage Master',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Segment-Based Brokerage Display
            Text(
              'Selected Brokerage Plans by Segment',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 12),

            // Default Cash Segments Brokerage
            _buildBrokerageDropdown(
                'Delivery', _segmentBrokeragePlans['delivery']!),
            const SizedBox(height: 8),
            _buildBrokerageDropdown(
                'Trading', _segmentBrokeragePlans['trading']!),

            // Currency Segment Brokerage
            if (_selectedSegments.contains(TradingSegment.currency)) ...[
              const SizedBox(height: 8),
              _buildBrokerageDropdown('Currency Future',
                  _segmentBrokeragePlans['currency_future']!),
              const SizedBox(height: 8),
              _buildBrokerageDropdown('Currency Option',
                  _segmentBrokeragePlans['currency_option']!),
            ],

            // Equity F&O Segment Brokerage
            if (_selectedSegments.contains(TradingSegment.equityFno)) ...[
              const SizedBox(height: 8),
              _buildBrokerageDropdown('Equity F&O Future',
                  _segmentBrokeragePlans['equity_future']!),
              const SizedBox(height: 8),
              _buildBrokerageDropdown('Equity F&O Option',
                  _segmentBrokeragePlans['equity_option']!),
            ],

            // Commodity Segment Brokerage
            if (_selectedSegments.contains(TradingSegment.commodity)) ...[
              const SizedBox(height: 8),
              _buildBrokerageDropdown('Commodity Future',
                  _segmentBrokeragePlans['commodity_future']!),
              const SizedBox(height: 8),
              _buildBrokerageDropdown('Commodity Option',
                  _segmentBrokeragePlans['commodity_option']!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBrokerageDropdown(String title, SegmentBrokeragePlan plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[50],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                plan.planName,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeProofSection() {
    return Card(
      elevation: 2,
      color: AppTheme.warningOrange.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: AppTheme.warningOrange),
                const SizedBox(width: 8),
                Text(
                  'Income Proof Requirement',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.warningOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.warningOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Required Documents for Derivative Segments:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warningOrange,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('• Income Tax Return (ITR)'),
                  const Text('• Form 16 / Salary Slips'),
                  const Text('• Net Worth Certificate'),
                  const Text('• Bank Statements (optional)'),
                  const SizedBox(height: 8),
                  Text(
                    'Note: These documents will be collected during the document upload stage.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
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

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _handleContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.preview),
                  const SizedBox(width: 8),
                  const Text(
                    'Continue to Preview',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
