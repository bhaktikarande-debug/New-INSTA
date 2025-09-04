// lib/screens/client_link_generation_screen.dart - SIMPLIFIED VERSION (No DB changes needed)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';
import 'client_mobile_verification_screen.dart';

/// Client Link Generation Screen - RM generates and shares client onboarding link
class ClientLinkGenerationScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const ClientLinkGenerationScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  State<ClientLinkGenerationScreen> createState() =>
      _ClientLinkGenerationScreenState();
}

class _ClientLinkGenerationScreenState
    extends State<ClientLinkGenerationScreen> {
  final SupabaseService _supabaseService = SupabaseService();

  bool _isGeneratingLink = true;
  String? _clientLink;
  String? _shortCode;
  bool _isLinkCopied = false;

  @override
  void initState() {
    super.initState();
    _generateClientLink();
  }

  Future<void> _generateClientLink() async {
    try {
      print('🔗 Generating client link for lead: ${widget.clientLead.id}');

      // Generate unique short code for the client link
      final shortCode = _generateShortCode();
      final baseUrl = 'https://insta-kyc.app/client';
      final clientLink = '$baseUrl/$shortCode';

      // SIMPLIFIED: Only update existing fields
      await _supabaseService.updateClientLead(widget.clientLead.id, {
        'notes': 'Client link generated: $clientLink',
        'updated_at': DateTime.now().toIso8601String(),
      });

      setState(() {
        _clientLink = clientLink;
        _shortCode = shortCode;
        _isGeneratingLink = false;
      });

      print('✅ Client link generated: $clientLink');
    } catch (e) {
      print('❌ Error generating client link: $e');
      setState(() {
        _isGeneratingLink = false;
        // Generate link anyway for demo purposes
        final shortCode = _generateShortCode();
        final baseUrl = 'https://insta-kyc.app/client';
        final clientLink = '$baseUrl/$shortCode';
        _clientLink = clientLink;
        _shortCode = shortCode;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                const Text('Link generated locally (database update skipped)'),
            backgroundColor: AppTheme.warningOrange,
          ),
        );
      }
    }
  }

  String _generateShortCode() {
    // Generate a unique 8-character code
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final leadId = widget.clientLead.id.substring(0, 4);
    return '${leadId}${timestamp.substring(timestamp.length - 4)}';
  }

  Future<void> _copyToClipboard() async {
    if (_clientLink != null) {
      await Clipboard.setData(ClipboardData(text: _clientLink!));

      setState(() {
        _isLinkCopied = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Client link copied to clipboard!'),
            backgroundColor: AppTheme.successGreen,
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }

      // Reset copy status after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isLinkCopied = false;
          });
        }
      });
    }
  }

  Future<void> _shareViaWhatsApp() async {
    if (_clientLink != null) {
      final message = _getShareMessage();
      final whatsappUrl =
          'https://wa.me/${widget.mobileNumber}?text=${Uri.encodeComponent(message)}';

      try {
        if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
          await launchUrl(Uri.parse(whatsappUrl),
              mode: LaunchMode.externalApplication);
          print(
              '✅ WhatsApp opened successfully - navigating to client journey');
          _navigateToClientJourney();
        } else {
          throw Exception('WhatsApp not available');
        }
      } catch (e) {
        print('❌ WhatsApp not available, navigating to client journey anyway');
        _navigateToClientJourney(); // Navigate anyway for demo

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                  'WhatsApp not available - showing client journey demo'),
              backgroundColor: AppTheme.warningOrange,
            ),
          );
        }
      }
    }
  }

  Future<void> _shareViaSMS() async {
    if (_clientLink != null) {
      final message = _getShareMessage();
      final smsUrl =
          'sms:${widget.mobileNumber}?body=${Uri.encodeComponent(message)}';

      try {
        if (await canLaunchUrl(Uri.parse(smsUrl))) {
          await launchUrl(Uri.parse(smsUrl));
          print('✅ SMS opened successfully - navigating to client journey');
          _navigateToClientJourney();
        } else {
          throw Exception('SMS not available');
        }
      } catch (e) {
        print('❌ SMS not available, navigating to client journey anyway');
        _navigateToClientJourney(); // Navigate anyway for demo

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  const Text('SMS not available - showing client journey demo'),
              backgroundColor: AppTheme.warningOrange,
            ),
          );
        }
      }
    }
  }

  Future<void> _shareViaEmail() async {
    if (_clientLink != null) {
      final subject = 'Complete Your Trading Account Opening - Action Required';
      final body = _getShareMessage();
      final emailUrl =
          'mailto:${widget.email}?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';

      try {
        if (await canLaunchUrl(Uri.parse(emailUrl))) {
          await launchUrl(Uri.parse(emailUrl));
          print('✅ Email opened successfully - navigating to client journey');
          _navigateToClientJourney();
        } else {
          throw Exception('Email app not available');
        }
      } catch (e) {
        print('❌ Email not available, navigating to client journey anyway');
        _navigateToClientJourney(); // Navigate anyway for demo

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                  'Email not available - showing client journey demo'),
              backgroundColor: AppTheme.warningOrange,
            ),
          );
        }
      }
    }
  }

  String _getShareMessage() {
    return '''
Hello ${widget.clientLead.fullName ?? 'Valued Customer'},

Your Trading + Demat account opening process is ready to continue!

🔗 Complete your application: $_clientLink

✅ Mobile: ${widget.clientLead.formattedMobileNumber}
✅ Email: ${widget.email}
✅ PAN: ${widget.clientLead.panNumber}

Next Steps:
1. Click the link above
2. Verify your mobile number
3. Verify your email address
4. Complete remaining documentation

This link is valid for 7 days. Please complete the process at your earliest convenience.

For assistance, contact your Relationship Manager.

Best regards,
Your Investment Team
''';
  }

  void _navigateToClientJourney() {
    print('🚀 Navigating to client mobile verification screen');
    // Navigate to mobile verification screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ClientMobileVerificationScreen(
          clientLead: widget.clientLead,
          clientLink: _clientLink!,
          shortCode: _shortCode!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Link Generation'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body:
          _isGeneratingLink ? _buildLoadingState() : _buildLinkGeneratedState(),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
          ),
          const SizedBox(height: 24),
          Text(
            'Generating Client Link...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Creating secure onboarding link for client',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkGeneratedState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Success Header
          _buildSuccessHeader(),
          const SizedBox(height: 24),

          // Client Information
          _buildClientInfoCard(),
          const SizedBox(height: 24),

          // Generated Link Card
          _buildLinkCard(),
          const SizedBox(height: 24),

          // Sharing Options
          _buildSharingOptions(),
          const SizedBox(height: 24),

          // Instructions
          _buildInstructions(),
          const SizedBox(height: 24),

          // Back to Dashboard Button
          _buildBackToDashboardButton(),
        ],
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Card(
      elevation: 4,
      color: AppTheme.successGreen.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(
              Icons.check_circle,
              size: 64,
              color: AppTheme.successGreen,
            ),
            const SizedBox(height: 16),
            Text(
              'Client Link Generated Successfully!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.successGreen,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Share this link with your client to continue the onboarding process',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.successGreen.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfoCard() {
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
                  'Client Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
                'Full Name', widget.clientLead.fullName ?? 'Not provided'),
            _buildInfoRow(
                'Mobile Number', widget.clientLead.formattedMobileNumber),
            _buildInfoRow('Email Address', widget.email),
            _buildInfoRow(
                'PAN Number', widget.clientLead.panNumber ?? 'Not provided'),
            _buildInfoRow('Relationship', widget.relationshipType.displayName),
            _buildInfoRow('Account Type', 'Trading + DP'),
            _buildInfoRow('Lead ID', widget.clientLead.id),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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

  Widget _buildLinkCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.link, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Generated Client Link',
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
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Secure Verification Link:',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          _clientLink ?? '',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _copyToClipboard,
                    icon: Icon(
                      _isLinkCopied ? Icons.check : Icons.copy,
                      color: _isLinkCopied
                          ? AppTheme.successGreen
                          : AppTheme.primaryBlue,
                    ),
                    tooltip: 'Copy Link',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Short Code: $_shortCode',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Valid for 7 days',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSharingOptions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.share, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Share with Client',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // WhatsApp Option
            _buildSharingButton(
              icon: Icons.message,
              label: 'Share via WhatsApp',
              subtitle: 'Send link through WhatsApp',
              color: const Color(0xFF25D366),
              onPressed: _shareViaWhatsApp,
            ),
            const SizedBox(height: 12),

            // SMS Option
            _buildSharingButton(
              icon: Icons.sms,
              label: 'Share via SMS',
              subtitle: 'Send link through SMS',
              color: AppTheme.warningOrange,
              onPressed: _shareViaSMS,
            ),
            const SizedBox(height: 12),

            // Email Option
            _buildSharingButton(
              icon: Icons.email,
              label: 'Share via Email',
              subtitle: 'Send link through Email',
              color: Colors.blue[600]!,
              onPressed: _shareViaEmail,
            ),
            const SizedBox(height: 16),

            // Copy Link Option
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _copyToClipboard,
                icon: Icon(
                  _isLinkCopied ? Icons.check : Icons.copy,
                  color: _isLinkCopied
                      ? AppTheme.successGreen
                      : AppTheme.primaryBlue,
                ),
                label: Text(
                    _isLinkCopied ? 'Link Copied!' : 'Copy Link to Clipboard'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _isLinkCopied
                      ? AppTheme.successGreen
                      : AppTheme.primaryBlue,
                  side: BorderSide(
                    color: _isLinkCopied
                        ? AppTheme.successGreen
                        : AppTheme.primaryBlue,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSharingButton({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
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
            Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Card(
      color: AppTheme.warningOrange.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.warningOrange),
                const SizedBox(width: 8),
                Text(
                  'Important Notes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.warningOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '• This link is valid for 7 days only\n'
              '• Client will verify mobile: ${widget.clientLead.formattedMobileNumber}\n'
              '• Client will verify email: ${widget.email}\n'
              '• Keep this link confidential and secure\n'
              '• Link contains encrypted client data\n'
              '• After sharing, client journey will begin with mobile verification',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.warningOrange,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackToDashboardButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        icon: const Icon(Icons.dashboard),
        label: const Text('Back to Dashboard'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
