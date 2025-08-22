// lib/screens/client_esignature_screen.dart - Complete Client E-Signature with CVL KRA Mode

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../models/client_lead_model.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';

/// Client E-Signature Screen - Final step of client journey
/// Handles both KRA and AOF e-signatures based on CVL KRA mode
class ClientESignatureScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String clientLink;
  final String shortCode;

  const ClientESignatureScreen({
    super.key,
    required this.clientLead,
    required this.clientLink,
    required this.shortCode,
  });

  @override
  State<ClientESignatureScreen> createState() => _ClientESignatureScreenState();
}

class _ClientESignatureScreenState extends State<ClientESignatureScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _aadhaarOtpController = TextEditingController();

  // E-signature State
  bool _isLoading = false;
  int _currentStep = 0;

  // CVL KRA Mode Detection
  bool _isKraSigningRequired = true;
  bool _isAofSigningRequired = true;
  String _cvlKraMode = 'non_cvl'; // cvl_complete, cvl_partial, non_cvl

  // KRA E-signature (Step 1 - if required)
  bool _kraEsignCompleted = false;
  bool _isKraEsigning = false;
  String? _kraDocumentUrl;

  // AOF E-signature (Step 2 - always required)
  bool _aofEsignCompleted = false;
  bool _isAofEsigning = false;
  String? _aofDocumentUrl;

  // Aadhaar OTP State
  bool _aadhaarOtpSent = false;
  bool _isAadhaarOtpSending = false;
  bool _isAadhaarOtpVerifying = false;
  int _aadhaarOtpResendTimer = 30;
  Timer? _aadhaarOtpTimer;

  // Application Submission
  bool _applicationSubmitted = false;
  bool _isSubmittingApplication = false;

  @override
  void initState() {
    super.initState();
    _determineCvlKraMode();
    _initializeESignatureProcess();
  }

  @override
  void dispose() {
    _aadhaarOtpController.dispose();
    _aadhaarOtpTimer?.cancel();
    super.dispose();
  }

  // =================
  // CVL KRA MODE DETECTION
  // =================

  void _determineCvlKraMode() {
    // Get CVL KRA mode from client lead data
    final cvlMode = widget.clientLead.cvlKraMode?.name ?? 'non_cvl';

    setState(() {
      _cvlKraMode = cvlMode;

      // Determine signing requirements based on CVL KRA mode
      if (cvlMode == 'cvl_complete') {
        // CVL Complete Match: Skip KRA, AOF only
        _isKraSigningRequired = false;
        _isAofSigningRequired = true;
        _kraEsignCompleted = true; // Mark as completed since not required
      } else if (cvlMode == 'cvl_partial') {
        // CVL Partial Match: Both KRA and AOF required
        _isKraSigningRequired = true;
        _isAofSigningRequired = true;
      } else {
        // Non-CVL: Both KRA and AOF required
        _isKraSigningRequired = true;
        _isAofSigningRequired = true;
      }
    });

    print('📝 CVL KRA Mode: $cvlMode');
    print('   KRA E-sign required: $_isKraSigningRequired');
    print('   AOF E-sign required: $_isAofSigningRequired');
  }

  Future<void> _initializeESignatureProcess() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('📝 Initializing e-signature process...');

      // Generate/fetch documents for signing
      await _generateDocuments();

      setState(() {
        _isLoading = false;
      });

      print('✅ E-signature process initialized');
    } catch (e) {
      print('❌ Error initializing e-signature: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _generateDocuments() async {
    try {
      print('📄 Generating e-signature documents...');

      // Simulate document generation
      await Future.delayed(const Duration(seconds: 2));

      if (_isKraSigningRequired) {
        _kraDocumentUrl =
            'https://docs.example.com/kra_${widget.clientLead.id}.pdf';
        print('📄 KRA document generated: $_kraDocumentUrl');
      }

      _aofDocumentUrl =
          'https://docs.example.com/aof_${widget.clientLead.id}.pdf';
      print('📄 AOF document generated: $_aofDocumentUrl');
    } catch (e) {
      print('❌ Error generating documents: $e');
      throw Exception('Failed to generate documents');
    }
  }

  // =================
  // KRA E-SIGNATURE (STEP 1)
  // =================

  Future<void> _signKraDocument() async {
    if (!_isKraSigningRequired) return;

    setState(() {
      _isKraEsigning = true;
    });

    try {
      print('✍️ Starting KRA e-signature...');

      // Send Aadhaar OTP for KRA signing
      await _sendAadhaarOtp('KRA Document');
    } catch (e) {
      print('❌ Error starting KRA e-signature: $e');
      setState(() {
        _isKraEsigning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting KRA e-signature: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _completeKraEsignature() async {
    try {
      print('✅ Completing KRA e-signature...');

      // Simulate KRA e-signature completion
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _kraEsignCompleted = true;
        _isKraEsigning = false;
        _currentStep = 1; // Move to AOF signing
      });

      print('✅ KRA e-signature completed successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('KRA e-signature completed successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      print('❌ Error completing KRA e-signature: $e');
      setState(() {
        _isKraEsigning = false;
      });
    }
  }

  // =================
  // AOF E-SIGNATURE (STEP 2)
  // =================

  Future<void> _signAofDocument() async {
    setState(() {
      _isAofEsigning = true;
    });

    try {
      print('✍️ Starting AOF e-signature...');

      // Send Aadhaar OTP for AOF signing
      await _sendAadhaarOtp('AOF Document');
    } catch (e) {
      print('❌ Error starting AOF e-signature: $e');
      setState(() {
        _isAofEsigning = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting AOF e-signature: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _completeAofEsignature() async {
    try {
      print('✅ Completing AOF e-signature...');

      // Simulate AOF e-signature completion
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _aofEsignCompleted = true;
        _isAofEsigning = false;
      });

      print('✅ AOF e-signature completed successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('AOF e-signature completed successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }

      // Automatically submit application after AOF completion
      await _submitApplication();
    } catch (e) {
      print('❌ Error completing AOF e-signature: $e');
      setState(() {
        _isAofEsigning = false;
      });
    }
  }

  // =================
  // AADHAAR OTP MANAGEMENT
  // =================

  Future<void> _sendAadhaarOtp(String documentType) async {
    setState(() {
      _isAadhaarOtpSending = true;
      _aadhaarOtpSent = false;
    });

    try {
      print('📱 Sending Aadhaar OTP for $documentType signing...');

      // Simulate Aadhaar OTP sending
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _aadhaarOtpSent = true;
        _isAadhaarOtpSending = false;
      });

      _startAadhaarOtpTimer();

      print('✅ Aadhaar OTP sent for $documentType');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'OTP sent to your Aadhaar-linked mobile for $documentType signing'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      print('❌ Error sending Aadhaar OTP: $e');
      setState(() {
        _isAadhaarOtpSending = false;
      });
    }
  }

  void _startAadhaarOtpTimer() {
    _aadhaarOtpResendTimer = 30;
    _aadhaarOtpTimer?.cancel();
    _aadhaarOtpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_aadhaarOtpResendTimer > 0) {
        setState(() {
          _aadhaarOtpResendTimer--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _verifyAadhaarOtpAndSign() async {
    final otp = _aadhaarOtpController.text.trim();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter 6-digit OTP'),
          backgroundColor: AppTheme.warningOrange,
        ),
      );
      return;
    }

    setState(() {
      _isAadhaarOtpVerifying = true;
    });

    try {
      print('🔐 Verifying Aadhaar OTP: $otp');

      // Simulate OTP verification and e-signature
      await Future.delayed(const Duration(seconds: 3));

      // For demo: Accept any 6-digit OTP
      final isValidOtp = otp.length == 6;

      if (isValidOtp) {
        // Clear OTP input
        _aadhaarOtpController.clear();

        setState(() {
          _aadhaarOtpSent = false;
          _isAadhaarOtpVerifying = false;
        });

        // Complete the appropriate signature based on current step
        if (_currentStep == 0 && _isKraSigningRequired && !_kraEsignCompleted) {
          await _completeKraEsignature();
        } else if (_isAofSigningRequired && !_aofEsignCompleted) {
          await _completeAofEsignature();
        }
      } else {
        throw Exception('Invalid OTP');
      }
    } catch (e) {
      print('❌ Error verifying Aadhaar OTP: $e');
      setState(() {
        _isAadhaarOtpVerifying = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Invalid OTP. Please try again.'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  // =================
  // APPLICATION SUBMISSION
  // =================

  Future<void> _submitApplication() async {
    setState(() {
      _isSubmittingApplication = true;
    });

    try {
      print('📤 Submitting application to HO verifier...');

      // Update database with e-signature completion
      await _supabaseService.updateClientLead(widget.clientLead.id, {
        'lead_status': 'esignCompleted',
        'updated_at': DateTime.now().toIso8601String(),
        'esign_completed_at': DateTime.now().toIso8601String(),
      });

      // Simulate application submission processing
      await Future.delayed(const Duration(seconds: 3));

      setState(() {
        _applicationSubmitted = true;
        _isSubmittingApplication = false;
      });

      print('✅ Application submitted successfully');

      // Show completion dialog
      _showApplicationSubmittedDialog();
    } catch (e) {
      print('❌ Error submitting application: $e');
      setState(() {
        _isSubmittingApplication = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting application: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  void _showApplicationSubmittedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: AppTheme.successGreen,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Application Submitted!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.successGreen,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your trading account application has been successfully submitted and assigned to HO verifier.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    'Next Steps:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• HO verifier will review your application\n'
                    '• You will receive SMS/email updates\n'
                    '• Account activation within 24-48 hours\n'
                    '• Login credentials will be shared',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // In real implementation, could navigate to a status tracking screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Track Application Status'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =================
  // UI BUILD METHODS
  // =================

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Signature'),
        backgroundColor: AppTheme.successGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Progress Indicator
          _buildProgressIndicator(),

          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: _buildMainContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Signature'),
        backgroundColor: AppTheme.successGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.successGreen),
            ),
            const SizedBox(height: 24),
            Text(
              'Preparing E-Signature Documents...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.successGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.green[50],
      child: Column(
        children: [
          // CVL KRA Mode Display
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: AppTheme.primaryBlue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getCvlModeDescription(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Progress Steps
          Row(
            children: [
              // KRA E-signature Step
              if (_isKraSigningRequired) ...[
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: _kraEsignCompleted
                          ? AppTheme.successGreen
                          : _currentStep == 0
                              ? AppTheme.warningOrange
                              : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              // AOF E-signature Step
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: _aofEsignCompleted
                        ? AppTheme.successGreen
                        : (!_isKraSigningRequired || _kraEsignCompleted)
                            ? AppTheme.warningOrange
                            : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            _getProgressText(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.successGreen,
            ),
          ),
        ],
      ),
    );
  }

  String _getCvlModeDescription() {
    switch (_cvlKraMode) {
      case 'cvl_complete':
        return 'CVL Complete Match: Only AOF e-signature required';
      case 'cvl_partial':
        return 'CVL Partial Match: Both KRA and AOF e-signatures required';
      default:
        return 'Non-CVL: Both KRA and AOF e-signatures required';
    }
  }

  String _getProgressText() {
    if (_applicationSubmitted) {
      return 'Application Submitted Successfully!';
    } else if (_aofEsignCompleted && _kraEsignCompleted) {
      return 'Submitting Application...';
    } else if (_isKraSigningRequired && !_kraEsignCompleted) {
      return 'Step 1: KRA E-Signature Required';
    } else {
      return _isKraSigningRequired
          ? 'Step 2: AOF E-Signature Required'
          : 'AOF E-Signature Required';
    }
  }

  Widget _buildMainContent() {
    if (_applicationSubmitted) {
      return _buildApplicationSubmittedContent();
    } else if (_isSubmittingApplication) {
      return _buildApplicationSubmittingContent();
    } else if (_aadhaarOtpSent) {
      return _buildOtpVerificationContent();
    } else if (_isKraSigningRequired && !_kraEsignCompleted) {
      return _buildKraSigningContent();
    } else {
      return _buildAofSigningContent();
    }
  }

  Widget _buildKraSigningContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDocumentHeader(
          icon: Icons.description,
          title: 'KRA E-Signature',
          subtitle:
              'Know Your Customer (KRA) document requires your digital signature',
          documentType: 'KRA',
        ),
        const SizedBox(height: 24),
        _buildDocumentInfo(
          title: 'KRA Document Details',
          items: [
            'Know Your Customer registration',
            'Required for trading account opening',
            'One-time KRA registration',
            'Valid across all stock exchanges',
          ],
        ),
        const SizedBox(height: 24),
        _buildSigningButton(
          title: 'Sign KRA Document',
          subtitle: 'Aadhaar-based e-signature',
          onPressed: _isKraEsigning ? null : _signKraDocument,
          isLoading: _isKraEsigning,
        ),
      ],
    );
  }

  Widget _buildAofSigningContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDocumentHeader(
          icon: Icons.assignment,
          title: 'AOF E-Signature',
          subtitle:
              'Account Opening Form (AOF) requires your digital signature',
          documentType: 'AOF',
        ),
        const SizedBox(height: 24),
        if (_isKraSigningRequired && _kraEsignCompleted) ...[
          Container(
            padding: const EdgeInsets.all(16),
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
                  child: Text(
                    'KRA e-signature completed successfully!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.successGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        _buildDocumentInfo(
          title: 'AOF Document Details',
          items: [
            'Account opening form with your details',
            'Selected segments and brokerage plan',
            'Nomination and bank account information',
            'Terms and conditions acceptance',
          ],
        ),
        const SizedBox(height: 24),
        _buildSigningButton(
          title: 'Sign AOF Document',
          subtitle: 'Final step - Aadhaar-based e-signature',
          onPressed: _isAofEsigning ? null : _signAofDocument,
          isLoading: _isAofEsigning,
        ),
      ],
    );
  }

  Widget _buildOtpVerificationContent() {
    final currentDocument =
        (_isKraSigningRequired && !_kraEsignCompleted) ? 'KRA' : 'AOF';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDocumentHeader(
          icon: Icons.security,
          title: 'Aadhaar OTP Verification',
          subtitle: 'Enter OTP received on your Aadhaar-linked mobile',
          documentType: currentDocument,
        ),
        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.warningOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.sms, color: AppTheme.warningOrange),
                  const SizedBox(width: 8),
                  Text(
                    'OTP Sent',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warningOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'A 6-digit OTP has been sent to your Aadhaar-linked mobile number for $currentDocument document signing.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // OTP Input
        Text(
          'Enter 6-Digit OTP',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _aadhaarOtpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            hintText: 'Enter OTP',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.successGreen, width: 2),
            ),
            counterText: '',
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
        ),
        const SizedBox(height: 16),

        // Resend OTP
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Didn\'t receive OTP? ',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            if (_aadhaarOtpResendTimer > 0)
              Text(
                'Resend in ${_aadhaarOtpResendTimer}s',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                ),
              )
            else
              GestureDetector(
                onTap: () => _sendAadhaarOtp(currentDocument),
                child: Text(
                  'Resend OTP',
                  style: TextStyle(
                    color: AppTheme.successGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // Verify Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isAadhaarOtpVerifying ? null : _verifyAadhaarOtpAndSign,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isAadhaarOtpVerifying
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text('Verify OTP & Sign $currentDocument'),
          ),
        ),
      ],
    );
  }

  Widget _buildApplicationSubmittingContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.successGreen),
          ),
          const SizedBox(height: 24),
          Text(
            'Submitting Application...',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.successGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait while we submit your application to HO verifier',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationSubmittedContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.verified,
            size: 120,
            color: AppTheme.successGreen,
          ),
          const SizedBox(height: 32),
          Text(
            'Application Submitted!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppTheme.successGreen,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Your trading account application has been successfully submitted.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required String documentType,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppTheme.successGreen),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.successGreen,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentInfo(
      {required String title, required List<String> items}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 12),
          ...items
              .map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle,
                            size: 16, color: AppTheme.primaryBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildSigningButton({
    required String title,
    required String subtitle,
    required VoidCallback? onPressed,
    required bool isLoading,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.successGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
