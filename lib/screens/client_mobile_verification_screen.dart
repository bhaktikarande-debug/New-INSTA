// lib/screens/client_mobile_verification_screen.dart - VOICE OTP AFTER 3 RESEND ATTEMPTS

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../models/client_lead_model.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';
import 'client_email_verification_screen.dart';

/// Client Mobile Verification Screen with Voice OTP fallback after 3 SMS resend attempts
class ClientMobileVerificationScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String clientLink;
  final String shortCode;

  const ClientMobileVerificationScreen({
    super.key,
    required this.clientLead,
    required this.clientLink,
    required this.shortCode,
  });

  @override
  State<ClientMobileVerificationScreen> createState() =>
      _ClientMobileVerificationScreenState();
}

class _ClientMobileVerificationScreenState
    extends State<ClientMobileVerificationScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
      List.generate(6, (index) => FocusNode());

  // OTP State Management
  bool _isLoading = false;
  bool _isResending = false;
  bool _otpSent = false;
  int _resendTimer = 30;
  Timer? _timer;
  String? _sessionId;

  // SMS Resend Attempt Tracking - CHANGED LOGIC
  int _smsResendAttempts = 0; // Track resend button clicks
  final int _maxSmsResendAttempts = 3; // Max resend attempts before voice OTP

  // Voice OTP State
  bool _isVoiceOtpMode = false;
  bool _isVoiceCallInProgress = false;
  bool _voiceOtpSent = false;
  String? _voiceOtpCode; // For demo purposes

  @override
  void initState() {
    super.initState();
    _sendSMSOTP();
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

  Future<void> _sendSMSOTP() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('📱 Sending SMS OTP to mobile: ${widget.clientLead.mobileNumber}');

      // Simulate SMS OTP sending
      await Future.delayed(const Duration(seconds: 2));

      _sessionId = 'sms_session_${DateTime.now().millisecondsSinceEpoch}';

      setState(() {
        _otpSent = true;
        _isLoading = false;
      });

      _startResendTimer();

      print('✅ SMS OTP sent successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('SMS OTP sent to your mobile number'),
            backgroundColor: AppTheme.successGreen,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Error sending SMS OTP: $e');
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending SMS OTP: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _sendVoiceOTP() async {
    setState(() {
      _isLoading = true;
      _isVoiceCallInProgress = true;
    });

    try {
      print(
          '📞 Initiating Voice OTP call to: ${widget.clientLead.mobileNumber}');

      // Simulate voice call initiation
      await Future.delayed(const Duration(seconds: 3));

      // Generate voice OTP code for demo
      _voiceOtpCode =
          'VOICE_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      _sessionId = 'voice_session_${DateTime.now().millisecondsSinceEpoch}';

      setState(() {
        _isVoiceOtpMode = true;
        _voiceOtpSent = true;
        _isLoading = false;
        _isVoiceCallInProgress = false;
      });

      print('✅ Voice OTP call initiated successfully');
      print('🔊 Voice OTP Code (for demo): $_voiceOtpCode');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'Voice call initiated! You should receive a call shortly.'),
            backgroundColor: AppTheme.warningOrange,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      print('❌ Error initiating voice call: $e');
      setState(() {
        _isLoading = false;
        _isVoiceCallInProgress = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error initiating voice call: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  void _startResendTimer() {
    _resendTimer = 30;
    _timer?.cancel(); // Cancel any existing timer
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

  Future<void> _resendSMSOTP() async {
    if (_resendTimer > 0) return;

    // Check if max resend attempts reached
    if (_smsResendAttempts >= _maxSmsResendAttempts) {
      print('🚨 Max SMS resend attempts reached. Switching to Voice OTP...');
      await _showVoiceOtpDialog();
      return;
    }

    setState(() {
      _isResending = true;
      _smsResendAttempts++; // Increment resend attempts
    });

    try {
      print(
          '🔄 Resending SMS OTP to mobile: ${widget.clientLead.mobileNumber} (Resend attempt: $_smsResendAttempts)');

      // Clear previous OTP input
      for (var controller in _otpControllers) {
        controller.clear();
      }

      // Simulate SMS OTP resending
      await Future.delayed(const Duration(seconds: 2));

      _sessionId = 'sms_session_${DateTime.now().millisecondsSinceEpoch}';

      setState(() {
        _isResending = false;
      });

      _startResendTimer();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'SMS OTP resent successfully (Resend attempt: $_smsResendAttempts/$_maxSmsResendAttempts)'),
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
            content: Text('Error resending SMS OTP: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _verifySMSOTP() async {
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
          '🔐 Verifying SMS OTP: $otp for mobile: ${widget.clientLead.mobileNumber}');

      // Simulate OTP verification
      await Future.delayed(const Duration(seconds: 2));

      // For demo: Accept "123456" or simulate random success
      bool isValidOtp = false;

      if (otp == "123456") {
        isValidOtp = true;
      } else {
        // Random success for other codes (simulate real behavior)
        isValidOtp = (DateTime.now().millisecond % 3 == 0);
      }

      if (isValidOtp) {
        // SUCCESS: Navigate to email verification
        await _supabaseService.updateClientLead(widget.clientLead.id, {
          'mobile_verified': true,
          'mobile_verified_at': DateTime.now().toIso8601String(),
          'client_journey_started': true,
          'client_journey_started_at': DateTime.now().toIso8601String(),
        });

        print('✅ SMS Mobile verification successful');

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => ClientEmailVerificationScreen(
                clientLead: widget.clientLead,
                clientLink: widget.clientLink,
                shortCode: widget.shortCode,
              ),
            ),
          );
        }
      } else {
        // FAILED: Just show error, no voice OTP trigger here
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Invalid OTP. Please try again or resend.'),
              backgroundColor: AppTheme.errorRed,
            ),
          );

          // Clear OTP input
          for (var controller in _otpControllers) {
            controller.clear();
          }
          _otpFocusNodes[0].requestFocus();
        }
      }
    } catch (e) {
      print('❌ Error verifying SMS OTP: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error verifying OTP: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showVoiceOtpDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.phone, color: AppTheme.warningOrange, size: 28),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Max SMS Resends - Voice OTP',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You\'ve reached the maximum SMS resend attempts (3).',
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'We\'ll now call you for voice verification. When you receive the call, press the appropriate key:',
              style: TextStyle(color: Colors.grey[700]),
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
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            '1',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                          child: Text('Press 1 to ACCEPT verification')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.errorRed,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            '2',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                          child: Text('Press 2 to REJECT verification')),
                    ],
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
              // Start voice OTP process immediately
              _sendVoiceOTP();
            },
            style: TextButton.styleFrom(
              backgroundColor: AppTheme.warningOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text(
              'Start Voice Call',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleVoiceOtpResponse(bool accepted) async {
    setState(() {
      _isLoading = true;
    });

    try {
      print(
          '📞 Voice OTP response: ${accepted ? "ACCEPTED (1)" : "REJECTED (2)"}');

      // Simulate voice verification processing
      await Future.delayed(const Duration(seconds: 2));

      if (accepted) {
        // SUCCESS: Voice verification accepted
        await _supabaseService.updateClientLead(widget.clientLead.id, {
          'mobile_verified': true,
          'mobile_verified_at': DateTime.now().toIso8601String(),
          'client_journey_started': true,
          'client_journey_started_at': DateTime.now().toIso8601String(),
        });

        print('✅ Voice mobile verification successful');

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => ClientEmailVerificationScreen(
                clientLead: widget.clientLead,
                clientLink: widget.clientLink,
                shortCode: widget.shortCode,
              ),
            ),
          );
        }
      } else {
        // REJECTED: Show error and allow retry
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                  'Voice verification rejected. You can try voice call again.'),
              backgroundColor: AppTheme.errorRed,
              duration: const Duration(seconds: 4),
            ),
          );

          setState(() {
            _voiceOtpSent = false; // Allow retry of voice call
          });
        }
      }
    } catch (e) {
      print('❌ Error processing voice OTP response: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Error processing voice verification: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }

    // Auto-verify when all 6 digits are entered (only in SMS mode)
    if (!_isVoiceOtpMode && index == 5 && value.isNotEmpty) {
      final otp = _otpControllers.map((controller) => controller.text).join();
      if (otp.length == 6) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _verifySMSOTP();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            _isVoiceOtpMode ? 'Voice Verification' : 'Mobile Verification'),
        backgroundColor:
            _isVoiceOtpMode ? AppTheme.warningOrange : AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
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

            // Mobile Number Display
            _buildMobileNumberSection(),
            const SizedBox(height: 32),

            // Main Content based on mode
            if (_isVoiceOtpMode) ...[
              _buildVoiceOtpSection(),
            ] else if (_otpSent) ...[
              _buildSMSOTPInputSection(),
              const SizedBox(height: 24),
              _buildResendSection(),
              const SizedBox(height: 32),
              _buildVerifyButton(),
            ] else ...[
              _buildSendingOTPSection(),
            ],

            const SizedBox(height: 40),

            // Help Section
            _buildHelpSection(),

            // Debug Info (for testing)
            if (!_isVoiceOtpMode) _buildDebugInfo(),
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
            color: (_isVoiceOtpMode
                    ? AppTheme.warningOrange
                    : AppTheme.primaryBlue)
                .withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _isVoiceOtpMode ? Icons.phone : Icons.smartphone,
            size: 40,
            color:
                _isVoiceOtpMode ? AppTheme.warningOrange : AppTheme.primaryBlue,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _isVoiceOtpMode
              ? 'Voice Call Verification'
              : 'Verify Your Mobile Number',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color:
                _isVoiceOtpMode ? AppTheme.warningOrange : AppTheme.primaryBlue,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          _isVoiceOtpMode
              ? 'You will receive a call. Press 1 to accept or 2 to reject.'
              : 'We\'ve sent a 6-digit verification code to your mobile number',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMobileNumberSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (_isVoiceOtpMode ? AppTheme.warningOrange : AppTheme.primaryBlue)
            .withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: (_isVoiceOtpMode
                    ? AppTheme.warningOrange
                    : AppTheme.primaryBlue)
                .withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isVoiceOtpMode ? Icons.phone : Icons.smartphone,
            color:
                _isVoiceOtpMode ? AppTheme.warningOrange : AppTheme.primaryBlue,
          ),
          const SizedBox(width: 8),
          Text(
            widget.clientLead.formattedMobileNumber,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _isVoiceOtpMode
                  ? AppTheme.warningOrange
                  : AppTheme.primaryBlue,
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
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
        ),
        const SizedBox(height: 16),
        Text(
          'Sending verification code...',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSMSOTPInputSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Enter Verification Code',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _smsResendAttempts > 0
                    ? AppTheme.warningOrange.withOpacity(0.1)
                    : AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Resends: $_smsResendAttempts/$_maxSmsResendAttempts',
                style: TextStyle(
                  fontSize: 12,
                  color: _smsResendAttempts > 0
                      ? AppTheme.warningOrange
                      : AppTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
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
                        BorderSide(color: AppTheme.primaryBlue, width: 2),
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

  Widget _buildVoiceOtpSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.warningOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          if (_isVoiceCallInProgress) ...[
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.warningOrange),
            ),
            const SizedBox(height: 16),
            Text(
              'Initiating voice call...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.warningOrange,
              ),
            ),
          ] else if (_voiceOtpSent) ...[
            Icon(
              Icons.phone_in_talk,
              size: 48,
              color: AppTheme.warningOrange,
            ),
            const SizedBox(height: 16),
            Text(
              'Voice Call In Progress',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.warningOrange,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You should receive a call shortly.\nWhen prompted, press:',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        _isLoading ? null : () => _handleVoiceOtpResponse(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Column(
                            children: [
                              Text(
                                '1',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'ACCEPT',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () => _handleVoiceOtpResponse(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          '2',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'REJECT',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_voiceOtpCode != null)
              Text(
                'Demo: Voice OTP Code: $_voiceOtpCode\n(In real app, this would be an actual voice call)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
          ] else ...[
            // Show retry voice call option
            ElevatedButton(
              onPressed: _sendVoiceOTP,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.warningOrange,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Retry Voice Call'),
            ),
          ],
        ],
      ),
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
        else if (_smsResendAttempts >= _maxSmsResendAttempts)
          GestureDetector(
            onTap: () => _showVoiceOtpDialog(),
            child: Text(
              'Try Voice Call',
              style: TextStyle(
                color: AppTheme.warningOrange,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          )
        else
          GestureDetector(
            onTap: _isResending ? null : _resendSMSOTP,
            child: Text(
              _isResending ? 'Resending...' : 'Resend SMS OTP',
              style: TextStyle(
                color: _isResending ? Colors.grey[500] : AppTheme.primaryBlue,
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
        onPressed: (_isLoading || !isOtpComplete) ? null : _verifySMSOTP,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlue,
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
                  const Icon(Icons.verified_user),
                  const SizedBox(width: 8),
                  const Text(
                    'Verify Mobile Number',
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

  Widget _buildHelpSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (_isVoiceOtpMode ? Colors.orange[50] : Colors.blue[50]),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: (_isVoiceOtpMode ? Colors.orange[200] : Colors.blue[200])!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color:
                    (_isVoiceOtpMode ? Colors.orange[700] : Colors.blue[700]),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Need Help?',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color:
                      (_isVoiceOtpMode ? Colors.orange[700] : Colors.blue[700]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _isVoiceOtpMode
                ? '• You will receive an automated voice call\n'
                    '• Listen to the instructions carefully\n'
                    '• Press 1 on your keypad to accept verification\n'
                    '• Press 2 on your keypad to reject and retry\n'
                    '• Contact support if you don\'t receive the call'
                : '• Make sure your mobile number is correct\n'
                    '• Check for SMS in your message app\n'
                    '• Wait 30 seconds before requesting a new code\n'
                    '• After 3 resend attempts, voice call option will appear\n'
                    '• Contact support if you continue to face issues',
            style: TextStyle(
              fontSize: 12,
              color: (_isVoiceOtpMode ? Colors.orange[600] : Colors.blue[600]),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugInfo() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Debug Info (Testing):',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '• Enter "123456" for instant success\n'
            '• Click "Resend SMS OTP" 3 times to trigger voice OTP\n'
            '• Resend attempts: $_smsResendAttempts/$_maxSmsResendAttempts\n'
            '• Voice mode: $_isVoiceOtpMode',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 11,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
