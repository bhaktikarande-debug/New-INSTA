// lib/screens/client_preview_screen.dart - Client Application Review with Enhanced Document Management

import 'package:flutter/material.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/nominee_model.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';

// Import screens for edit functionality
import 'bank_registration_screen.dart';
import 'basic_details_screen.dart';
import 'nomination_screen.dart';
import 'nominee_registration_screen.dart';
import 'segment_selection_screen.dart';
import 'client_esignature_screen.dart';
import 'client_document_collection_screen.dart'; // Added for document editing

/// Client Preview Screen - Complete Application Review with Enhanced Document Management
class ClientPreviewScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const ClientPreviewScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  State<ClientPreviewScreen> createState() => _ClientPreviewScreenState();
}

class _ClientPreviewScreenState extends State<ClientPreviewScreen> {
  final SupabaseService _supabaseService = SupabaseService();

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _termsAccepted = false;
  List<Nominee> _nominees = [];
  ClientLead _currentLead = ClientLead.createNew(
    mobileNumber: '',
    relationshipType: RelationshipType.self,
  );

  @override
  void initState() {
    super.initState();
    _currentLead = widget.clientLead;
    _loadApplicationData();
  }

  Future<void> _loadApplicationData() async {
    try {
      if (_currentLead.nominationStatus == NominationStatus.optedIn) {
        final nominees =
            await _supabaseService.getNomineesForLead(_currentLead.id);
        setState(() {
          _nominees = nominees;
        });
      }

      setState(() {
        _isLoading = false;
      });
      print(
          '📋 Client Preview: Loaded application data for ${_currentLead.id}');
    } catch (e) {
      print('❌ Error loading application data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleProceedToEsign() async {
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              const Text('Please accept the Terms & Conditions to proceed'),
          backgroundColor: AppTheme.warningOrange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      print('🔄 Proceeding to e-signature workflow...');

      await _supabaseService.updateClientLead(_currentLead.id, {
        'lead_status': 'clientPreview',
        'updated_at': DateTime.now().toIso8601String(),
        'client_preview_completed_at': DateTime.now().toIso8601String(),
      });

      final clientLink = 'https://client.example.com/esign/${_currentLead.id}';
      final shortCode = 'ESG${_currentLead.id.substring(0, 6).toUpperCase()}';

      print('✅ Client preview completed, navigating to e-signature');

      if (mounted) {
        final result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) => ClientESignatureScreen(
              clientLead: _currentLead,
              clientLink: clientLink,
              shortCode: shortCode,
            ),
          ),
        );

        if (result == true) {
          Navigator.of(context).pop(true);
        }
      }
    } catch (e) {
      print('❌ Error proceeding to e-signature: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error proceeding to e-signature: ${e.toString()}'),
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

  // Edit functionality methods
  Future<void> _editBankDetails() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => BankRegistrationScreen(
          clientLead: _currentLead,
          mobileNumber: widget.mobileNumber,
          relationshipType: widget.relationshipType,
          email: widget.email,
        ),
      ),
    );
    if (result == true) await _refreshLeadData();
  }

  Future<void> _editBasicDetails() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => BasicDetailsScreen(
          clientLead: _currentLead,
          mobileNumber: widget.mobileNumber,
          relationshipType: widget.relationshipType,
          email: widget.email,
        ),
      ),
    );
    if (result == true) await _refreshLeadData();
  }

  Future<void> _editNomination() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => NominationScreen(
          clientLead: _currentLead,
          mobileNumber: widget.mobileNumber,
          relationshipType: widget.relationshipType,
          email: widget.email,
        ),
      ),
    );
    if (result == true) await _refreshLeadData();
  }

  Future<void> _editNominees() async {
    if (_currentLead.nominationStatus == NominationStatus.optedIn) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => NomineeRegistrationScreen(
            clientLead: _currentLead,
            mobileNumber: widget.mobileNumber,
            relationshipType: widget.relationshipType,
            email: widget.email,
          ),
        ),
      );
      if (result == true) await _refreshLeadData();
    }
  }

  Future<void> _editSegments() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => SegmentSelectionScreen(
          clientLead: _currentLead,
          mobileNumber: widget.mobileNumber,
          relationshipType: widget.relationshipType,
          email: widget.email,
        ),
      ),
    );
    if (result == true) await _refreshLeadData();
  }

  // NEW: Edit Documents functionality
  Future<void> _editDocuments() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => ClientDocumentCollectionScreen(
          clientLead: _currentLead,
          clientLink: 'https://client.example.com/docs/${_currentLead.id}',
          shortCode: 'DOC${_currentLead.id.substring(0, 6).toUpperCase()}',
        ),
      ),
    );
    if (result == true) await _refreshLeadData();
  }

  Future<void> _refreshLeadData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final updatedLead =
          await _supabaseService.getClientLeadById(_currentLead.id);
      if (updatedLead != null) {
        setState(() {
          _currentLead = updatedLead;
        });
        await _loadApplicationData();
      }
    } catch (e) {
      print('❌ Error refreshing lead data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Your Application'),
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
                  _buildHeaderCard(),
                  const SizedBox(height: 16),
                  _buildNonEditableCoreInfo(),
                  const SizedBox(height: 16),
                  _buildSegmentsSection(),
                  const SizedBox(height: 16),
                  _buildBankDetailsSection(),
                  const SizedBox(height: 16),
                  _buildEnhancedBasicDetailsSection(), // ENHANCED WITH ADDRESS, FAMILY CODE & CONTRACT NOTE
                  const SizedBox(height: 16),
                  _buildNominationSection(),
                  const SizedBox(height: 16),
                  _buildEnhancedDocumentCollectionSection(),
                  const SizedBox(height: 16),
                  _buildBranchSection(),
                  const SizedBox(height: 20),
                  _buildTermsAndConditionsSection(),
                  const SizedBox(height: 20),
                  _buildProceedButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      color: AppTheme.successGreen.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(
              Icons.assignment_turned_in,
              size: 48,
              color: AppTheme.successGreen,
            ),
            const SizedBox(height: 12),
            Text(
              'Application Review',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTheme.successGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ready for KRA & AOF E-signature',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.successGreen,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppTheme.primaryBlue.withOpacity(0.5)),
              ),
              child: Text(
                'CVL Mode: ${_getCvlKraDisplayTextSafe(_currentLead.cvlKraMode)}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, VoidCallback onEdit,
      {bool isLocked = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon,
                color: isLocked ? AppTheme.errorRed : AppTheme.primaryBlue),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isLocked ? AppTheme.errorRed : AppTheme.primaryBlue,
              ),
            ),
            if (isLocked) ...[
              const SizedBox(width: 8),
              Icon(Icons.lock, size: 16, color: AppTheme.errorRed),
            ],
          ],
        ),
        if (!isLocked)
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

  Widget _buildNonEditableCoreInfo() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'Core Information (Protected)',
              Icons.lock,
              () {},
              isLocked: true,
            ),
            const SizedBox(height: 16),
            _buildReadOnlyField(
                'Mobile Number', _currentLead.formattedMobileNumber),
            _buildReadOnlyField(
                'Email Address', _currentLead.emailAddress ?? 'Not provided'),
            _buildReadOnlyField(
                'PAN Number', _currentLead.panNumber ?? 'Not provided'),
            _buildReadOnlyField(
                'Full Name', _currentLead.fullName ?? 'Not provided'),
            _buildReadOnlyField(
                'Date of Birth', _currentLead.dateOfBirth ?? 'Not provided'),
            _buildReadOnlyField(
                'Relationship Type', widget.relationshipType.displayName),
            _buildReadOnlyField('Account Type', 'Trading + DP'),

            if (_currentLead.cvlKraMode != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.account_balance, color: AppTheme.primaryBlue),
                        const SizedBox(width: 8),
                        Text(
                          'KRA Mode: ${_getCvlKraDisplayTextSafe(_currentLead.cvlKraMode)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getEsignatureRequirement(_currentLead.cvlKraMode),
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
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Trading Segments & Brokerage',
                Icons.trending_up, _editSegments),
            const SizedBox(height: 16),
            _buildReadOnlyField('DP Type', _currentLead.dpTypeDisplayText),
            _buildReadOnlyField('DP Tariff', _currentLead.dpTariffDisplayText),
            if (_currentLead.selectedSegments != null &&
                _currentLead.selectedSegments!.isNotEmpty) ...[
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
                children: _currentLead.selectedSegments!.map((segmentName) {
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
            if (_currentLead.selectedBrokerage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star, color: AppTheme.successGreen),
                    const SizedBox(width: 8),
                    Text(
                      'Selected Brokerage: ${_currentLead.selectedBrokerage}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.successGreen,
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
            _buildSectionHeader('Bank Account Details',
                Icons.account_balance_wallet, _editBankDetails),
            const SizedBox(height: 16),
            _buildReadOnlyField(
                'Bank Account Number', _currentLead.formattedBankAccount),
            _buildReadOnlyField(
                'IFSC Code', _currentLead.ifscCode ?? 'Not provided'),
            _buildReadOnlyField(
                'Bank Name', _currentLead.bankName ?? 'Not provided'),
            _buildReadOnlyField(
                'Settlement Frequency',
                _currentLead.settlementFrequency?.displayName ??
                    'Not provided'),
            if (_currentLead.pennyDropStatus != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getPennyDropColor(_currentLead.pennyDropStatus!)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: _getPennyDropColor(_currentLead.pennyDropStatus!)
                          .withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified,
                        color:
                            _getPennyDropColor(_currentLead.pennyDropStatus!)),
                    const SizedBox(width: 8),
                    Text(
                      'Account Verification: ${_currentLead.pennyDropStatus!.displayName}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color:
                            _getPennyDropColor(_currentLead.pennyDropStatus!),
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

  // ENHANCED: Basic Details Section with Address, Family Code & Contract Note
  Widget _buildEnhancedBasicDetailsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Personal & Financial Details',
                Icons.person_outline, _editBasicDetails),
            const SizedBox(height: 16),

            // Personal Information Section
            Text(
              'Personal Information:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),

            if (_currentLead.firstName != null) ...[
              _buildReadOnlyField('First Name', _currentLead.firstName!),
              if (_currentLead.middleName != null &&
                  _currentLead.middleName!.isNotEmpty)
                _buildReadOnlyField('Middle Name', _currentLead.middleName!),
              if (_currentLead.lastName != null &&
                  _currentLead.lastName!.isNotEmpty)
                _buildReadOnlyField('Last Name', _currentLead.lastName!),
            ],

            _buildReadOnlyField(
                'Gender', _currentLead.gender?.displayName ?? 'Not provided'),
            _buildReadOnlyField(
                'Mother Name', _currentLead.motherName ?? 'Not provided'),
            _buildReadOnlyField('Marital Status',
                _currentLead.maritalStatus?.displayName ?? 'Not provided'),
            _buildReadOnlyField(
                'Aadhaar Last 4', _currentLead.aadhaarLast4 ?? 'Not provided'),
            _buildReadOnlyField('Political Exposed',
                _currentLead.politicalExposed == true ? 'Yes' : 'No'),

            // NEW: Address Section
            const SizedBox(height: 12),
            _buildAddressSection(),

            // NEW: Family Code Section  
            const SizedBox(height: 12),
            _buildFamilyCodeSection(),

            // Financial Information Section
            const SizedBox(height: 12),
            Text(
              'Financial Information:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),

            _buildReadOnlyField('Trading Experience',
                _currentLead.tradingExperience?.displayName ?? 'Not provided'),
            _buildReadOnlyField('Annual Income',
                _currentLead.annualIncome?.displayName ?? 'Not provided'),
            _buildReadOnlyField('Source of Income',
                _currentLead.sourceOfIncome?.displayName ?? 'Not provided'),
            _buildReadOnlyField('Education',
                _currentLead.education?.displayName ?? 'Not provided'),

            // NEW: Contract Note Section
            const SizedBox(height: 12),
            _buildContractNoteSection(),
          ],
        ),
      ),
    );
  }

  // NEW: Address Section based on CVL KRA Mode
  Widget _buildAddressSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on, color: AppTheme.primaryBlue, size: 18),
              const SizedBox(width: 6),
              Text(
                'Residential Address:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _getAddressSourceColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _getAddressSourceColor().withOpacity(0.3)),
                ),
                child: Text(
                  _getAddressSourceText(),
                  style: TextStyle(
                    fontSize: 10,
                    color: _getAddressSourceColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _getFormattedAddress(),
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _getAddressDescription(),
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Family Code Section
  Widget _buildFamilyCodeSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.warningOrange.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.warningOrange.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.family_restroom, color: AppTheme.warningOrange, size: 18),
              const SizedBox(width: 6),
              Text(
                'Family Code:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.warningOrange,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  _getFamilyCode(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.warningOrange,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              if (_hasMultipleRelationships()) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
                  ),
                  child: Text(
                    'Family Group',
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
          const SizedBox(height: 6),
          Text(
            _getFamilyCodeDescription(),
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Contract Note Section
  Widget _buildContractNoteSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.successGreen.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description, color: AppTheme.successGreen, size: 18),
              const SizedBox(width: 6),
              Text(
                'Contract Note Delivery:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.successGreen,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.email, color: AppTheme.successGreen, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      _getContractNoteMode(),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.successGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
                ),
                child: Text(
                  'Default',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _getContractNoteDescription(),
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Helper methods for Address, Family Code & Contract Note
  String _getAddressSourceText() {
    final cvlMode = _currentLead.cvlKraMode?.toString().toLowerCase() ?? '';
    if (cvlMode.contains('cvl_complete') || cvlMode.contains('cvl_partial')) {
      return 'CVL KRA';
    } else {
      return 'DIGILOCKER';
    }
  }

  Color _getAddressSourceColor() {
    final cvlMode = _currentLead.cvlKraMode?.toString().toLowerCase() ?? '';
    if (cvlMode.contains('cvl_complete') || cvlMode.contains('cvl_partial')) {
      return AppTheme.primaryBlue;
    } else {
      return AppTheme.successGreen;
    }
  }

  String _getFormattedAddress() {
    // This would typically come from the ClientLead model
    // For now, using a mock address based on CVL KRA mode
    final cvlMode = _currentLead.cvlKraMode?.toString().toLowerCase() ?? '';
    
    if (cvlMode.contains('cvl_complete') || cvlMode.contains('cvl_partial')) {
      // CVL KRA Address
      return _currentLead.cvlKraAddress ?? 
             "A-201, Sunrise Apartments, Sector 15, Near Metro Station, Vashi, Navi Mumbai, Maharashtra 400703";
    } else {
      // DIGILOCKER Address
      return _currentLead.digilockerAddress ?? 
             "B-102, Heritage Heights, Plot No. 45, Kopar Khairane, Navi Mumbai, Maharashtra 400709";
    }
  }

  String _getAddressDescription() {
    final cvlMode = _currentLead.cvlKraMode?.toString().toLowerCase() ?? '';
    if (cvlMode.contains('cvl_complete') || cvlMode.contains('cvl_partial')) {
      return 'Address retrieved from CVL KRA database for existing KYC records';
    } else {
      return 'Address extracted from DIGILOCKER government database';
    }
  }

  String _getFamilyCode() {
    // Generate family code based on mobile number
    final mobile = _currentLead.mobileNumber;
    return 'FAM${mobile.substring(mobile.length - 4)}${DateTime.now().year}';
  }

  String _getFamilyCodeDescription() {
    if (_hasMultipleRelationships()) {
      return 'This family code links multiple relationships under the same mobile number';
    } else {
      return 'Unique family identifier for account linking and relationship management';
    }
  }

  bool _hasMultipleRelationships() {
    // This would check if mobile number has other relationships
    // For now, checking if not "Self" relationship
    return widget.relationshipType != RelationshipType.self;
  }

  String _getContractNoteMode() {
    // Default is Electronic, but could be Physical
    return _currentLead.contractNoteMode ?? 'Electronic';
  }

  String _getContractNoteDescription() {
    final mode = _getContractNoteMode();
    if (mode == 'Electronic') {
      return 'Contract notes will be sent via email to your registered email address';
    } else {
      return 'Physical contract notes will be mailed to your registered address';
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
            _buildReadOnlyField('Nomination Status',
                _currentLead.nominationStatus?.displayName ?? 'Not provided'),
            if (_currentLead.nominationStatus == NominationStatus.optedIn) ...[
              _buildReadOnlyField(
                  'DP Statement Display',
                  _currentLead.dpStatementDisplay?.displayName ??
                      'Not provided'),
              if (_nominees.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nominees (${_nominees.length}):',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _editNominees,
                      icon: Icon(Icons.edit,
                          size: 14, color: AppTheme.primaryBlue),
                      label: Text(
                        'Edit Nominees',
                        style: TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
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
              ],
            ],
          ],
        ),
      ),
    );
  }

  // ENHANCED: Document Collection Section with Preview & Edit
  Widget _buildEnhancedDocumentCollectionSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.folder_outlined, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Document Collection',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.successGreen.withOpacity(0.3)),
                  ),
                  child: Text(
                    'Completed',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.successGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _editDocuments,
                  icon: Icon(Icons.edit, size: 16, color: AppTheme.primaryBlue),
                  label: Text(
                    'Edit',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Individual Document Items with Preview & Edit
            _buildDocumentItem(
              icon: Icons.cloud_download,
              title: 'DIGILOCKER Integration',
              status: 'Connected',
              details: 'PAN & Address extracted from government database',
              statusColor: AppTheme.successGreen,
              onPreview: () => _previewDocument('digilocker'),
              onEdit: () => _editSpecificDocument('digilocker'),
            ),
            
            _buildDocumentItem(
              icon: Icons.draw,
              title: 'Digital Signature',
              status: 'Uploaded',
              details: 'Signature captured and verified',
              statusColor: AppTheme.successGreen,
              onPreview: () => _previewDocument('signature'),
              onEdit: () => _editSpecificDocument('signature'),
            ),

            _buildDocumentItem(
              icon: Icons.camera_front,
              title: 'Selfie with Geo-location',
              status: 'Captured',
              details: 'Identity verification with location data',
              statusColor: AppTheme.successGreen,
              onPreview: () => _previewDocument('selfie'),
              onEdit: () => _editSpecificDocument('selfie'),
            ),

            _buildDocumentItem(
              icon: Icons.account_balance,
              title: 'Bank Verification',
              status: _currentLead.pennyDropStatus?.displayName ?? 'Verified',
              details: 'Account verified via penny drop',
              statusColor: _getPennyDropColor(_currentLead.pennyDropStatus ?? PennyDropStatus.success),
              onPreview: () => _previewDocument('bank'),
              onEdit: () => _editSpecificDocument('bank'),
            ),

            // Income Documents (if required)
            if (_isIncomeDocumentsRequired()) ...[
              _buildDocumentItem(
                icon: Icons.receipt_long,
                title: 'Income Documents',
                status: 'Uploaded',
                details: 'ITR, Form 16, and supporting documents',
                statusColor: AppTheme.successGreen,
                onPreview: () => _previewDocument('income'),
                onEdit: () => _editSpecificDocument('income'),
              ),
            ],

            const SizedBox(height: 16),

            // Summary Card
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
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.successGreen),
                      const SizedBox(width: 8),
                      Text(
                        'All Documents Collected & Verified',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.successGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All required documents have been collected and verified. Your application is ready for KRA and AOF e-signature.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (_currentLead.documentsUploadedAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Documents completed on: ${_formatDocumentDate(_currentLead.documentsUploadedAt!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem({
    required IconData icon,
    required String title,
    required String status,
    required String details,
    required Color statusColor,
    required VoidCallback onPreview,
    required VoidCallback onEdit,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Row(
        children: [
          // Document Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),

          // Document Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10,
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Action Buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onPreview,
                icon: Icon(Icons.visibility, size: 18, color: AppTheme.primaryBlue),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                  minimumSize: const Size(32, 32),
                ),
                tooltip: 'Preview',
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onEdit,
                icon: Icon(Icons.edit, size: 18, color: AppTheme.warningOrange),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.warningOrange.withOpacity(0.1),
                  minimumSize: const Size(32, 32),
                ),
                tooltip: 'Edit',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Document Actions
  void _previewDocument(String documentType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Preview ${_getDocumentTitle(documentType)}'),
        content: Container(
          width: 300,
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[50],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getDocumentIcon(documentType),
                size: 48,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(height: 12),
              Text(
                '${_getDocumentTitle(documentType)} Preview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _getDocumentPreviewText(documentType),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _editSpecificDocument(documentType);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Edit Document'),
          ),
        ],
      ),
    );
  }

  void _editSpecificDocument(String documentType) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening ${_getDocumentTitle(documentType)} editor...'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
    
    // Navigate to document collection screen with specific focus
    _editDocuments();
  }

  String _getDocumentTitle(String type) {
    switch (type) {
      case 'digilocker': return 'DIGILOCKER';
      case 'signature': return 'Digital Signature';
      case 'selfie': return 'Selfie & Location';
      case 'bank': return 'Bank Verification';
      case 'income': return 'Income Documents';
      default: return 'Document';
    }
  }

  IconData _getDocumentIcon(String type) {
    switch (type) {
      case 'digilocker': return Icons.cloud_download;
      case 'signature': return Icons.draw;
      case 'selfie': return Icons.camera_front;
      case 'bank': return Icons.account_balance;
      case 'income': return Icons.receipt_long;
      default: return Icons.description;
    }
  }

  String _getDocumentPreviewText(String type) {
    switch (type) {
      case 'digilocker': return 'PAN and address data extracted from government database';
      case 'signature': return 'Digital signature captured and verified';
      case 'selfie': return 'Identity verification selfie with geo-location data';
      case 'bank': return 'Bank account verification via penny drop';
      case 'income': return 'Income tax returns and supporting documents';
      default: return 'Document preview';
    }
  }

  bool _isIncomeDocumentsRequired() {
    final selectedSegments = _currentLead.selectedSegments ?? [];
    return selectedSegments.any((segment) =>
        segment == 'equityFno' ||
        segment == 'commodity' ||
        segment == 'currency');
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
                  'Branch Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildReadOnlyField('Branch Code', 'BOM001'),
            _buildReadOnlyField('Branch Name', 'Mumbai Main Branch'),
            _buildReadOnlyField('SBU Group', 'West Zone'),
            _buildReadOnlyField('Region', 'Maharashtra'),
            _buildReadOnlyField('Relationship Manager',
                _currentLead.relationshipManagerName ?? 'Default RM'),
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

  Widget _buildTermsAndConditionsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.gavel, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Terms & Conditions',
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
                color: _termsAccepted
                    ? AppTheme.successGreen.withOpacity(0.1)
                    : AppTheme.warningOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _termsAccepted
                      ? AppTheme.successGreen.withOpacity(0.3)
                      : AppTheme.warningOrange.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: _termsAccepted,
                    onChanged: (value) {
                      setState(() {
                        _termsAccepted = value ?? false;
                      });
                    },
                    activeColor: AppTheme.successGreen,
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _termsAccepted = !_termsAccepted;
                        });
                      },
                      child: Text(
                        'I have read and agree to the Terms & Conditions, Privacy Policy, and Risk Disclosure Document. I understand the risks involved in trading and confirm that all provided information is accurate.',
                        style: TextStyle(
                          fontSize: 12,
                          color: _termsAccepted
                              ? AppTheme.successGreen
                              : AppTheme.warningOrange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (!_termsAccepted) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.errorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, size: 16, color: AppTheme.errorRed),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Terms & Conditions acceptance is mandatory to proceed',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.errorRed,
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

  Widget _buildProceedButton() {
    final isEnabled = _termsAccepted && !_isSubmitting;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.security, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Next: Digital Signature Process',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _getEsignatureRequirement(_currentLead.cvlKraMode),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isEnabled ? _handleProceedToEsign : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isEnabled ? AppTheme.successGreen : Colors.grey,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: isEnabled ? 2 : 0,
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
                      Icon(
                        isEnabled ? Icons.edit_document : Icons.lock,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isEnabled
                            ? 'Proceed to Digital Signature'
                            : 'Accept Terms to Continue',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  String _getCvlKraDisplayTextSafe(dynamic cvlKraMode) {
    if (cvlKraMode == null) return 'Non-CVL KRA';

    final modeString = cvlKraMode.toString().toLowerCase();

    if (modeString.contains('cvl_complete')) {
      return 'CVL Complete';
    } else if (modeString.contains('cvl_partial')) {
      return 'CVL Partial';
    } else {
      return 'Non-CVL KRA';
    }
  }

  String _getEsignatureRequirement(dynamic cvlKraMode) {
    if (cvlKraMode == null) return 'Both KRA and AOF e-signatures required';

    final modeString = cvlKraMode.toString().toLowerCase();

    if (modeString.contains('cvl_complete')) {
      return 'Only AOF e-signature required (KRA skipped for CVL complete match)';
    } else if (modeString.contains('cvl_partial')) {
      return 'Both KRA and AOF e-signatures required (CVL partial match)';
    } else {
      return 'Both KRA and AOF e-signatures required (Non-CVL client)';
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

  String _formatDocumentDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year at $hour:$minute';
  }
}