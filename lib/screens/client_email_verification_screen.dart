// lib/screens/client_email_verification_screen.dart - Client Email OTP Verification

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../models/client_lead_model.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';
import 'client_document_collection_screen.dart';

/// Client Email Verification Screen - Second step of client journey
class ClientEmailVerificationScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String clientLink;
  final String shortCode;

  const ClientEmailVerificationScreen({
    super.key,
    required this.clientLead,
    required this.clientLink,
    required this.shortCode,
  });

  @override
  State<ClientEmailVerificationScreen> createState() =>
      _ClientEmailVerificationScreenState();
}

class _ClientEmailVerificationScreenState
    extends State<ClientEmailVerificationScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
      List.generate(6, (index) => FocusNode());

  bool _isLoading = false;
  bool _isResending = false;
  bool _otpSent = false;
  bool _isCompleting = false;
  int _resendTimer = 30;
  Timer? _timer;
  String? _sessionId;

  @override
  void initState() {
    super.initState();
    _sendOTP();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _sendOTP() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('📧 Sending OTP to email: ${widget.clientLead.emailAddress}');

      // Simulate OTP sending (replace with actual email service integration)
      await Future.delayed(const Duration(seconds: 2));

      // Generate session ID for OTP verification
      _sessionId = 'email_session_${DateTime.now().millisecondsSinceEpoch}';

      // In real implementation, integrate with email service like SendGrid, AWS SES, etc.
      // For demo purposes, we'll simulate successful OTP send

      setState(() {
        _otpSent = true;
        _isLoading = false;
      });

      _startResendTimer();

      print('✅ Email OTP sent successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('OTP sent to your email address'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      print('❌ Error sending email OTP: $e');
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending OTP: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  void _startResendTimer() {
    _resendTimer = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        setState(() {
          _resendTimer--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _resendOTP() async {
    if (_resendTimer > 0) return;

    setState(() {
      _isResending = true;
    });

    try {
      print('🔄 Resending OTP to email: ${widget.clientLead.emailAddress}');

      // Clear previous OTP input
      for (var controller in _otpControllers) {
        controller.clear();
      }

      // Simulate OTP resending
      await Future.delayed(const Duration(seconds: 2));

      _sessionId = 'email_session_${DateTime.now().millisecondsSinceEpoch}';

      setState(() {
        _isResending = false;
      });

      _startResendTimer();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('OTP resent successfully'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isResending = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error resending OTP: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _verifyOTP() async {
    final otp = _otpControllers.map((controller) => controller.text).join();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter complete 6-digit OTP'),
          backgroundColor: AppTheme.warningOrange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print(
          '🔐 Verifying email OTP: $otp for email: ${widget.clientLead.emailAddress}');

      // Simulate OTP verification (replace with actual verification logic)
      await Future.delayed(const Duration(seconds: 2));

      // For demo purposes, accept any 6-digit OTP
      // In real implementation, verify against email service response

      // Update database with email verification status
      await _supabaseService.updateClientLead(widget.clientLead.id, {
        'email_verified': true,
        'email_verified_at': DateTime.now().toIso8601String(),
        'client_verification_completed': true,
        'client_verification_completed_at': DateTime.now().toIso8601String(),
        'lead_status': 'clientVerificationCompleted',
      });

      print('✅ Email verification successful');

      setState(() {
        _isLoading = false;
        _isCompleting = true;
      });

      // Show success and navigate to next step
      _showSuccessAndContinue();
    } catch (e) {
      print('❌ Error verifying email OTP: $e');
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid OTP. Please try again.'),
            backgroundColor: AppTheme.errorRed,
          ),
        );

        // Clear OTP input on error
        for (var controller in _otpControllers) {
          controller.clear();
        }
        _otpFocusNodes[0].requestFocus();
      }
    }
  }

  void _showSuccessAndContinue() {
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
              'Verification Complete!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.successGreen,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your mobile number and email have been successfully verified.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _navigateToNextStep();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Continue to Document Upload'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToNextStep() {
    // Navigate to document collection screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ClientDocumentCollectionScreen(
          clientLead: widget.clientLead,
          clientLink: widget.clientLink,
          shortCode: widget.shortCode,
        ),
      ),
    );
  }

  void _onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }

    // Auto-verify when all 6 digits are entered
    if (index == 5 && value.isNotEmpty) {
      final otp = _otpControllers.map((controller) => controller.text).join();
      if (otp.length == 6) {
        _verifyOTP();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Verification'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading:
            false, // Remove back button for client journey
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Header Section
            _buildHeaderSection(),
            const SizedBox(height: 40),

            // Email Address Display
            _buildEmailSection(),
            const SizedBox(height: 32),

            // OTP Input Section
            if (_otpSent) ...[
              _buildOTPInputSection(),
              const SizedBox(height: 24),

              // Resend OTP Section
              _buildResendSection(),
              const SizedBox(height: 32),

              // Verify Button
              _buildVerifyButton(),
            ] else ...[
              _buildSendingOTPSection(),
            ],

            const SizedBox(height: 40),

            // Progress Indicator
            _buildProgressIndicator(),
            const SizedBox(height: 24),

            // Help Section
            _buildHelpSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppTheme.warningOrange.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.email,
            size: 40,
            color: AppTheme.warningOrange,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Verify Your Email Address',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryBlue,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'We\'ve sent a 6-digit verification code to your email',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmailSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.warningOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.email, color: AppTheme.warningOrange),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              widget.clientLead.emailAddress ?? 'Not provided',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.warningOrange,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSendingOTPSection() {
    return Column(
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.warningOrange),
        ),
        const SizedBox(height: 16),
        Text(
          'Sending verification code to your email...',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildOTPInputSection() {
    return Column(
      children: [
        Text(
          'Enter Verification Code',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(6, (index) {
            return SizedBox(
              width: 45,
              height: 60,
              child: TextField(
                controller: _otpControllers[index],
                focusNode: _otpFocusNodes[index],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
                keyboardType: TextInputType.number,
                maxLength: 1,
                decoration: InputDecoration(
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppTheme.warningOrange, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (value) => _onOtpChanged(index, value),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildResendSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Didn\'t receive the code? ',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        if (_resendTimer > 0)
          Text(
            'Resend in ${_resendTimer}s',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
          )
        else
          GestureDetector(
            onTap: _isResending ? null : _resendOTP,
            child: Text(
              _isResending ? 'Resending...' : 'Resend OTP',
              style: TextStyle(
                color: _isResending ? Colors.grey[500] : AppTheme.warningOrange,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVerifyButton() {
    final otp = _otpControllers.map((controller) => controller.text).join();
    final isOtpComplete = otp.length == 6;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: (_isLoading || !isOtpComplete) ? null : _verifyOTP,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.warningOrange,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 2,
        ),
        child: _isLoading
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
                  const Icon(Icons.verified),
                  const SizedBox(width: 8),
                  const Text(
                    'Verify Email Address',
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

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: AppTheme.successGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Mobile Number Verified',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.successGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.radio_button_checked,
                  color: AppTheme.warningOrange, size: 20),
              const SizedBox(width: 8),
              Text(
                'Email Verification in Progress',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.warningOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHelpSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange[700], size: 20),
              const SizedBox(width: 8),
              Text(
                'Need Help?',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.orange[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '• Check your email inbox and spam folder\n'
            '• Make sure the email address is correct\n'
            '• Wait 30 seconds before requesting a new code\n'
            '• Contact support if you continue to face issues',
            style: TextStyle(
              fontSize: 12,
              color: Colors.orange[600],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
