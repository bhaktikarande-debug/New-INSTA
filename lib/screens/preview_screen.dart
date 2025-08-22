// lib/screens/preview_screen.dart - UPDATED: Brokerage plans shown in popup

import 'package:flutter/material.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/nominee_model.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';
import 'client_link_generation_screen.dart';

// Define CvlKraMode enum locally to avoid import issues
enum CvlKraMode {
  cvlFound,
  nonCvl,
  checking,
  failed;

  static CvlKraMode fromString(String value) {
    switch (value.toLowerCase()) {
      case 'cvlfound':
        return CvlKraMode.cvlFound;
      case 'noncvl':
        return CvlKraMode.nonCvl;
      case 'checking':
        return CvlKraMode.checking;
      case 'failed':
        return CvlKraMode.failed;
      default:
        return CvlKraMode.checking;
    }
  }
}

/// Preview Screen - Comprehensive Data Review with Edit Functionality and Brokerage Popup
class PreviewScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  final dynamic clientLink;

  const PreviewScreen({
    super.key,
    required this.clientLead,
    required this.clientLink,
    required this.relationshipType,
    required this.email,
    required this.mobileNumber,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  final SupabaseService _supabaseService = SupabaseService();

  bool _isLoading = true;
  bool _isSubmitting = false;
  List<Nominee> _nominees = [];
  bool _isPreviewAlreadyCompleted = false;

  @override
  void initState() {
    super.initState();
    _checkPreviewStatus();
    _loadNominees();
  }

  void _checkPreviewStatus() {
    // Check if preview is already completed
    final currentStatus = widget.clientLead.leadStatus?.name ?? '';
    _isPreviewAlreadyCompleted = currentStatus == 'previewCompleted' ||
        currentStatus == 'clientLinkGenerated' ||
        currentStatus == 'mobileVerified' ||
        currentStatus == 'emailVerified' ||
        currentStatus == 'documentsUploaded' ||
        currentStatus == 'esignCompleted' ||
        currentStatus == 'approved' ||
        currentStatus == 'converted';

    print(
        '📋 Preview status check: Current status = $currentStatus, Already completed = $_isPreviewAlreadyCompleted');
  }

  Future<void> _loadNominees() async {
    try {
      final nominees =
          await _supabaseService.getNomineesForLead(widget.clientLead.id);
      setState(() {
        _nominees = nominees;
        _isLoading = false;
      });
      print('📋 Preview: Loaded ${nominees.length} nominees');
    } catch (e) {
      print('❌ Error loading nominees: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleContinueToClientLink() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      print('🔄 Continuing to client link generation...');

      ClientLead updatedLead = widget.clientLead;

      // Only update status if not already completed
      if (!_isPreviewAlreadyCompleted) {
        print('🔄 Marking preview as completed...');
        updatedLead = await _supabaseService.updateLeadStatusSimple(
          widget.clientLead.id,
          'previewCompleted',
        );
        print('✅ Preview completed successfully');
      } else {
        print('✅ Preview already completed, navigating directly');
      }

      if (mounted) {
        // Navigate to client link generation screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ClientLinkGenerationScreen(
              clientLead: updatedLead,
              mobileNumber: widget.mobileNumber,
              relationshipType: widget.relationshipType,
              email: widget.email,
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ Error continuing to client link: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error continuing to client link: ${e.toString()}'),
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

  void _showBrokeragePlansPopup() {
    final brokerage = widget.clientLead.selectedBrokerage;
    if (brokerage == null || brokerage.isEmpty) return;

    // Parse brokerage plans by splitting on "|"
    final brokeragePlans =
        brokerage.split(' | ').where((plan) => plan.trim().isNotEmpty).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.account_tree, color: AppTheme.primaryBlue),
            const SizedBox(width: 8),
            const Text('Selected Brokerage Plans'),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.map, color: AppTheme.primaryBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Auto-selected based on RM & Branch Mapping from ORANGE Database',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Brokerage Plans by Segment:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 400),
                child: SingleChildScrollView(
                  child: Column(
                    children: brokeragePlans.asMap().entries.map((entry) {
                      final index = entry.key;
                      final plan = entry.value.trim();
                      final category = _getBrokerageCategory(plan, index);
                      final color = _getBrokerageCategoryColor(category);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: color.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    category,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              plan,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.close, size: 16, color: AppTheme.primaryBlue),
                const SizedBox(width: 4),
                Text(
                  'Close',
                  style: TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getBrokerageCategory(String plan, int index) {
    final planLower = plan.toLowerCase();

    if (planLower.contains('del')) return 'DELIVERY';
    if (planLower.contains('trd') &&
        !planLower.contains('future') &&
        !planLower.contains('option')) {
      return 'TRADING';
    }
    if (planLower.contains('future') ||
        (planLower.contains('trd') && planLower.contains('%'))) {
      if (planLower.contains('0.005%')) return 'CURRENCY FUTURE';
      if (planLower.contains('0.25%')) return 'EQUITY F&O FUTURE';
      if (planLower.contains('commodity')) return 'COMMODITY FUTURE';
      return 'FUTURE';
    }
    if (planLower.contains('flat') || planLower.contains('rs')) {
      if (planLower.contains('100')) return 'OPTION';
      if (planLower.contains('50')) return 'COMMODITY OPTION';
      return 'OPTION';
    }

    return 'SEGMENT ${index + 1}';
  }

  Color _getBrokerageCategoryColor(String category) {
    switch (category) {
      case 'DELIVERY':
      case 'TRADING':
        return AppTheme.successGreen;
      case 'CURRENCY FUTURE':
      case 'EQUITY F&O FUTURE':
      case 'COMMODITY FUTURE':
      case 'FUTURE':
        return AppTheme.warningOrange;
      case 'OPTION':
      case 'COMMODITY OPTION':
        return AppTheme.errorRed;
      default:
        return AppTheme.primaryBlue;
    }
  }

  void _editBasicDetails() {
    print('🔄 Edit Basic Details functionality - Screen not available yet');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Basic Details editing will be available soon'),
        backgroundColor: AppTheme.warningOrange,
      ),
    );
  }

  void _editBankDetails() {
    print('🔄 Edit Bank Details functionality - Screen not available yet');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Bank Details editing will be available soon'),
        backgroundColor: AppTheme.warningOrange,
      ),
    );
  }

  void _editSegments() {
    print('🔄 Edit Segments functionality - Screen not available yet');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Segment Selection editing will be available soon'),
        backgroundColor: AppTheme.warningOrange,
      ),
    );
  }

  void _editNomination() {
    print('🔄 Edit Nomination functionality - Screen not available yet');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Nomination editing will be available soon'),
        backgroundColor: AppTheme.warningOrange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview Summary'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Show status banner if already completed
                if (_isPreviewAlreadyCompleted)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: AppTheme.successGreen,
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          'Preview completed! Ready for client link generation',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Info
                        _buildHeaderCard(),
                        const SizedBox(height: 16),

                        // Core Information (Non-editable)
                        _buildCoreInformationSection(),
                        const SizedBox(height: 16),

                        // Segments & DP Information
                        _buildSegmentsSection(),
                        const SizedBox(height: 16),

                        // Bank Details
                        _buildBankDetailsSection(),
                        const SizedBox(height: 16),

                        // Basic Details
                        _buildBasicDetailsSection(),
                        const SizedBox(height: 16),

                        // Nomination Details
                        _buildNominationSection(),
                        const SizedBox(height: 16),

                        // Branch & SBU Group (Mock Data)
                        _buildBranchSection(),
                        const SizedBox(height: 20),

                        // Continue Button
                        _buildContinueButton(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      color: _isPreviewAlreadyCompleted
          ? AppTheme.successGreen.withOpacity(0.1)
          : AppTheme.primaryBlue.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(
              _isPreviewAlreadyCompleted ? Icons.check_circle : Icons.preview,
              size: 48,
              color: _isPreviewAlreadyCompleted
                  ? AppTheme.successGreen
                  : AppTheme.primaryBlue,
            ),
            const SizedBox(height: 12),
            Text(
              _isPreviewAlreadyCompleted ? 'Preview Completed' : 'Summary',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _isPreviewAlreadyCompleted
                    ? AppTheme.successGreen
                    : AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isPreviewAlreadyCompleted
                  ? 'Ready for Client Link Generation'
                  : 'Comprehensive Data Review',
              style: TextStyle(
                fontSize: 16,
                color: _isPreviewAlreadyCompleted
                    ? AppTheme.successGreen
                    : AppTheme.primaryBlue,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.warningOrange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppTheme.warningOrange.withOpacity(0.5)),
              ),
              child: Text(
                'No edit allowed for Mobile No, Email, PAN',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.warningOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, VoidCallback onEdit) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: AppTheme.primaryBlue),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        // Hide edit buttons if preview is already completed
        if (!_isPreviewAlreadyCompleted)
          TextButton.icon(
            onPressed: onEdit,
            icon: Icon(Icons.edit, size: 16, color: AppTheme.primaryBlue),
            label: Text(
              'Edit',
              style: TextStyle(
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCoreInformationSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lock, color: AppTheme.errorRed),
                const SizedBox(width: 8),
                Text(
                  'Core Information (Non-Editable)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.errorRed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildReadOnlyField(
                'Mobile Number', widget.clientLead.formattedMobileNumber),
            _buildReadOnlyField('Email Address',
                widget.clientLead.emailAddress ?? 'Not provided'),
            _buildReadOnlyField(
                'PAN Number', widget.clientLead.panNumber ?? 'Not provided'),
            _buildReadOnlyField(
                'Full Name', widget.clientLead.fullName ?? 'Not provided'),
            _buildReadOnlyField('Date of Birth',
                widget.clientLead.dateOfBirth ?? 'Not provided'),
            _buildReadOnlyField(
                'Relationship Type', widget.relationshipType.displayName),
            _buildReadOnlyField('Account Type', 'Trading + DP'),

            // CVL KRA Mode Display
            _buildCvlKraModeDisplay(),
          ],
        ),
      ),
    );
  }

  Widget _buildCvlKraModeDisplay() {
    if (widget.clientLead.cvlKraMode != null) {
      final cvlModeText =
          _getCvlKraDisplayTextSafe(widget.clientLead.cvlKraMode);
      return Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.account_balance, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'CVL KRA Mode: $cvlModeText',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildSegmentsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                'Segments, DP Type & Tariff', Icons.trending_up, _editSegments),
            const SizedBox(height: 16),
            _buildReadOnlyField('DP Type', widget.clientLead.dpTypeDisplayText),
            _buildReadOnlyField(
                'DP Tariff', widget.clientLead.dpTariffDisplayText),

            if (widget.clientLead.selectedSegments != null &&
                widget.clientLead.selectedSegments!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Selected Trading Segments:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    widget.clientLead.selectedSegments!.map((segmentName) {
                  final segment = TradingSegment.fromString(segmentName);
                  final isDefault =
                      TradingSegment.defaultSegments.contains(segment);
                  final isDerivative =
                      TradingSegment.derivativeSegments.contains(segment);
                  final isSebiMtf = segment == TradingSegment.sebiMtf;

                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDefault
                          ? AppTheme.successGreen.withOpacity(0.1)
                          : isDerivative
                              ? AppTheme.warningOrange.withOpacity(0.1)
                              : isSebiMtf
                                  ? AppTheme.primaryBlue.withOpacity(0.1)
                                  : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDefault
                            ? AppTheme.successGreen
                            : isDerivative
                                ? AppTheme.warningOrange
                                : isSebiMtf
                                    ? AppTheme.primaryBlue
                                    : Colors.grey[400]!,
                      ),
                    ),
                    child: Text(
                      segment.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDefault
                            ? AppTheme.successGreen
                            : isDerivative
                                ? AppTheme.warningOrange
                                : isSebiMtf
                                    ? AppTheme.primaryBlue
                                    : Colors.grey[700],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],

            // SEBI MTF Rate Display
            if (widget.clientLead.sebiMtfSelected == true) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.percent, color: AppTheme.primaryBlue),
                    const SizedBox(width: 8),
                    Text(
                      'SEBI MTF Rate: ${widget.clientLead.sebiMtfRateDisplayText}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Brokerage Plans Display - UPDATED WITH POPUP BUTTON
            if (widget.clientLead.selectedBrokerage != null) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _showBrokeragePlansPopup,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppTheme.successGreen.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.star, color: AppTheme.successGreen),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Selected Brokerage Plans',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.successGreen,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View Details',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.successGreen,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.open_in_new,
                              size: 14,
                              color: AppTheme.successGreen,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (widget.clientLead.incomeProofRequired == true) ...[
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
                    Icon(Icons.description, color: AppTheme.warningOrange),
                    const SizedBox(width: 8),
                    Text(
                      'Income Proof Required for Derivative Segments',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warningOrange,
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

  Widget _buildBankDetailsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                'Bank Details', Icons.account_balance_wallet, _editBankDetails),
            const SizedBox(height: 16),
            _buildReadOnlyField(
                'Bank Account Number', widget.clientLead.formattedBankAccount),
            _buildReadOnlyField(
                'IFSC Code', widget.clientLead.ifscCode ?? 'Not provided'),
            _buildReadOnlyField(
                'Bank Name', widget.clientLead.bankName ?? 'Not provided'),
            _buildReadOnlyField(
                'Settlement Frequency',
                widget.clientLead.settlementFrequency?.displayName ??
                    'Not provided'),
            if (widget.clientLead.pennyDropStatus != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getPennyDropColor(widget.clientLead.pennyDropStatus!)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color:
                          _getPennyDropColor(widget.clientLead.pennyDropStatus!)
                              .withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified,
                        color: _getPennyDropColor(
                            widget.clientLead.pennyDropStatus!)),
                    const SizedBox(width: 8),
                    Text(
                      'Penny Drop Status: ${widget.clientLead.pennyDropStatus!.displayName}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _getPennyDropColor(
                            widget.clientLead.pennyDropStatus!),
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

  Widget _buildBasicDetailsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                'Basic Details', Icons.person_outline, _editBasicDetails),
            const SizedBox(height: 16),

            if (widget.clientLead.firstName != null) ...[
              _buildReadOnlyField('First Name', widget.clientLead.firstName!),
              if (widget.clientLead.middleName != null &&
                  widget.clientLead.middleName!.isNotEmpty)
                _buildReadOnlyField(
                    'Middle Name', widget.clientLead.middleName!),
              if (widget.clientLead.lastName != null &&
                  widget.clientLead.lastName!.isNotEmpty)
                _buildReadOnlyField('Last Name', widget.clientLead.lastName!),
            ],

            _buildReadOnlyField('Gender',
                widget.clientLead.gender?.displayName ?? 'Not provided'),
            _buildReadOnlyField(
                'Mother Name', widget.clientLead.motherName ?? 'Not provided'),
            _buildReadOnlyField('Marital Status',
                widget.clientLead.maritalStatus?.displayName ?? 'Not provided'),
            _buildReadOnlyField('Aadhaar Last 4',
                widget.clientLead.aadhaarLast4 ?? 'Not provided'),
            _buildReadOnlyField('Political Exposed',
                widget.clientLead.politicalExposed == true ? 'Yes' : 'No'),

            // Client Address Section
            const SizedBox(height: 12),
            Text(
              'Address Information:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),

            // Show CVL KRA address or placeholder
            _buildAddressDisplay(),

            const SizedBox(height: 12),
            Text(
              'Financial Information:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),

            _buildReadOnlyField(
                'Trading Experience',
                widget.clientLead.tradingExperience?.displayName ??
                    'Not provided'),
            _buildReadOnlyField('Annual Income',
                widget.clientLead.annualIncome?.displayName ?? 'Not provided'),
            _buildReadOnlyField(
                'Source of Income',
                widget.clientLead.sourceOfIncome?.displayName ??
                    'Not provided'),
            _buildReadOnlyField('Education',
                widget.clientLead.education?.displayName ?? 'Not provided'),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressDisplay() {
    // Since address fields are not in the current model, show placeholder
    if (widget.clientLead.cvlKraMode
            ?.toString()
            .toLowerCase()
            .contains('cvlfound') ==
        true) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.successGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: AppTheme.successGreen),
                const SizedBox(width: 8),
                Text(
                  'Address from CVL KRA',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.successGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Address will be fetched from CVL KRA database automatically',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Icon(Icons.location_off, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Text(
              'Address: Not available',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildNominationSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
                'Nomination Details', Icons.how_to_vote, _editNomination),
            const SizedBox(height: 16),
            _buildReadOnlyField(
                'Nomination Status',
                widget.clientLead.nominationStatus?.displayName ??
                    'Not provided'),
            if (widget.clientLead.nominationStatus ==
                NominationStatus.optedIn) ...[
              _buildReadOnlyField(
                  'DP Statement Display',
                  widget.clientLead.dpStatementDisplay?.displayName ??
                      'Not provided'),
              if (_nominees.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Nominees (${_nominees.length}):',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                ..._nominees
                    .map((nominee) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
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
                                '${nominee.nomineeOrder}. ${nominee.fullName}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                  'Share: ${nominee.sharePercentage.toStringAsFixed(1)}%'),
                              if (nominee.isEmpoweredNominee)
                                Text(
                                  'Empowered Nominee',
                                  style: TextStyle(
                                    color: AppTheme.successGreen,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ))
                    .toList(),
                if (widget.clientLead.totalNominationPercentage != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Total Allocation: ${widget.clientLead.totalNominationPercentage!.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.successGreen,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBranchSection() {
    return Card(
      elevation: 2,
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
                  'Branch, SBU Group',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Mock branch data - this would come from system configuration
            _buildReadOnlyField('Branch Code', 'BOM001'),
            _buildReadOnlyField('Branch Name', 'Mumbai Main Branch'),
            _buildReadOnlyField('SBU Group', 'West Zone'),
            _buildReadOnlyField('Region', 'Maharashtra'),
            _buildReadOnlyField('Relationship Manager',
                widget.clientLead.relationshipManagerName ?? 'Default RM'),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              ': $value',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _handleContinueToClientLink,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isPreviewAlreadyCompleted
              ? AppTheme.successGreen
              : AppTheme.primaryBlue,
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
                  Icon(_isPreviewAlreadyCompleted
                      ? Icons.arrow_forward
                      : Icons.link),
                  const SizedBox(width: 8),
                  Text(
                    _isPreviewAlreadyCompleted
                        ? 'Continue to Client Link Generation'
                        : 'Complete Preview & Generate Client Link',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  String _getCvlKraDisplayTextSafe(dynamic cvlKraMode) {
    if (cvlKraMode == null) return 'Not available';

    final modeString = cvlKraMode.toString().toLowerCase();

    if (modeString.contains('cvlfound')) {
      return 'CVL KRA (AOF E-sign Only)';
    } else if (modeString.contains('noncvl')) {
      return 'Non CVL KRA (KRA + AOF E-sign)';
    } else if (modeString.contains('checking')) {
      return 'Checking...';
    } else if (modeString.contains('failed')) {
      return 'Failed';
    } else {
      return 'Unknown';
    }
  }

  Color _getPennyDropColor(PennyDropStatus status) {
    switch (status) {
      case PennyDropStatus.success:
        return AppTheme.successGreen;
      case PennyDropStatus.failed:
      case PennyDropStatus.maxAttemptsReached:
        return AppTheme.errorRed;
      case PennyDropStatus.inProgress:
        return AppTheme.primaryBlue;
      case PennyDropStatus.pending:
        return AppTheme.warningOrange;
    }
  }
}
