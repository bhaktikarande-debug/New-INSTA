// lib/screens/esign_screen.dart - Digital E-signature Process

import 'package:flutter/material.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';

/// E-signature Screen - Digital Signature Process
class EsignScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const EsignScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  State<EsignScreen> createState() => _EsignScreenState();
}

class _EsignScreenState extends State<EsignScreen> {
  final SupabaseService _supabaseService = SupabaseService();

  bool _isLoading = false;
  bool _aadhaarOtpSent = false;
  bool _kraEsignCompleted = false;
  bool _aofEsignCompleted = false;
  String _aadhaarNumber = '';
  String _otpCode = '';

  bool get _isNonCvlMode =>
      widget.clientLead.cvlKraMode
          ?.toString()
          .toLowerCase()
          .contains('noncvl') ==
      true;
  bool get _isCvlMode =>
      widget.clientLead.cvlKraMode
          ?.toString()
          .toLowerCase()
          .contains('cvlfound') ==
      true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital E-signature'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeaderCard(),
            const SizedBox(height: 20),

            // KRA Mode Information
            _buildKraModeCard(),
            const SizedBox(height: 20),

            // E-signature Process
            if (_isNonCvlMode) ...[
              // Non-CVL: Both KRA and AOF E-sign required
              _buildKraEsignSection(),
              const SizedBox(height: 16),
              _buildAofEsignSection(),
            ] else if (_isCvlMode) ...[
              // CVL: Only AOF E-sign required
              _buildAofEsignSection(),
            ] else ...[
              // Default case
              _buildAofEsignSection(),
            ],

            const SizedBox(height: 20),

            // Complete button
            _buildCompleteButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      color: AppTheme.primaryBlue.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(
              Icons.edit_document,
              size: 48,
              color: AppTheme.primaryBlue,
            ),
            const SizedBox(height: 12),
            Text(
              'Digital E-signature',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete your account opening with digital signature',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKraModeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'E-signature Process',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isCvlMode) ...[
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
                    Icon(Icons.check_circle, color: AppTheme.successGreen),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CVL KRA Found',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.successGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Only AOF (Account Opening Form) e-signature required',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.successGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (_isNonCvlMode) ...[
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
                    Icon(Icons.warning, color: AppTheme.warningOrange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Non-CVL KRA',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.warningOrange,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Both KRA and AOF e-signatures required',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.warningOrange,
                            ),
                          ),
                        ],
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

  Widget _buildKraEsignSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _kraEsignCompleted ? Icons.check_circle : Icons.pending,
                  color: _kraEsignCompleted
                      ? AppTheme.successGreen
                      : AppTheme.warningOrange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Step 1: KRA E-signature',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _kraEsignCompleted
                        ? AppTheme.successGreen
                        : AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!_kraEsignCompleted) ...[
              Text(
                'Complete KRA (Know Your Customer) e-signature first',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleKraEsign,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Complete KRA E-signature'),
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check, color: AppTheme.successGreen),
                    const SizedBox(width: 8),
                    Text(
                      'KRA E-signature completed successfully',
                      style: TextStyle(
                        color: AppTheme.successGreen,
                        fontWeight: FontWeight.w500,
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

  Widget _buildAofEsignSection() {
    final isEnabled = _isNonCvlMode ? _kraEsignCompleted : true;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _aofEsignCompleted
                      ? Icons.check_circle
                      : isEnabled
                          ? Icons.pending
                          : Icons.lock,
                  color: _aofEsignCompleted
                      ? AppTheme.successGreen
                      : isEnabled
                          ? AppTheme.warningOrange
                          : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  _isNonCvlMode ? 'Step 2: AOF E-signature' : 'AOF E-signature',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _aofEsignCompleted
                        ? AppTheme.successGreen
                        : isEnabled
                            ? AppTheme.primaryBlue
                            : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!_aofEsignCompleted) ...[
              Text(
                'Complete Account Opening Form (AOF) e-signature using Aadhaar OTP',
                style: TextStyle(
                  color: isEnabled ? Colors.grey[600] : Colors.grey[400],
                ),
              ),
              const SizedBox(height: 12),

              // Aadhaar Number Input
              TextField(
                enabled: isEnabled,
                decoration: InputDecoration(
                  labelText: 'Aadhaar Number',
                  hintText: 'Enter 12-digit Aadhaar number',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.credit_card),
                ),
                keyboardType: TextInputType.number,
                maxLength: 12,
                onChanged: (value) {
                  setState(() {
                    _aadhaarNumber = value;
                  });
                },
              ),
              const SizedBox(height: 12),

              if (!_aadhaarOtpSent) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isEnabled && _aadhaarNumber.length == 12
                        ? _sendAadhaarOtp
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Send Aadhaar OTP'),
                  ),
                ),
              ] else ...[
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'OTP',
                    hintText: 'Enter 6-digit OTP',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.sms),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  onChanged: (value) {
                    setState(() {
                      _otpCode = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _otpCode.length == 6 ? _verifyAadhaarOtp : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Verify OTP & Complete E-signature'),
                  ),
                ),
              ],
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check, color: AppTheme.successGreen),
                    const SizedBox(width: 8),
                    Text(
                      'AOF E-signature completed successfully',
                      style: TextStyle(
                        color: AppTheme.successGreen,
                        fontWeight: FontWeight.w500,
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

  Widget _buildCompleteButton() {
    final isCompleted = _isCvlMode
        ? _aofEsignCompleted
        : (_kraEsignCompleted && _aofEsignCompleted);

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isCompleted ? _handleCompleteEsign : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isCompleted ? AppTheme.successGreen : Colors.grey,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isCompleted ? Icons.check_circle : Icons.lock),
            const SizedBox(width: 8),
            Text(
              isCompleted
                  ? 'Complete Application'
                  : 'Complete E-signatures to Continue',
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

  void _handleKraEsign() {
    // Simulate KRA e-signature process
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _kraEsignCompleted = true;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('KRA E-signature completed successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    });
  }

  void _sendAadhaarOtp() {
    // Simulate sending Aadhaar OTP
    setState(() {
      _aadhaarOtpSent = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('OTP sent to your registered mobile number'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
  }

  void _verifyAadhaarOtp() {
    // Simulate OTP verification and AOF e-signature
    setState(() {
      _aofEsignCompleted = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('AOF E-signature completed successfully!'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }

  Future<void> _handleCompleteEsign() async {
    try {
      // Update lead status to E-sign completed
      await _supabaseService.updateLeadStatusSimple(
        widget.clientLead.id,
        'esignCompleted',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'E-signature process completed! Application submitted for approval.'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing e-signature: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }
}
