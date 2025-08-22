// lib/screens/nomination_screen.dart - FIXED: Direct navigation to nominee registration

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../blocs/nomination/nomination_cubit.dart';
import '../blocs/nomination/nomination_state.dart';
import '../services/supabase_service.dart';
import '../config/app_theme.dart';
import 'nominee_registration_screen.dart'; // ADDED: Import nominee registration screen

/// Nomination Registration Screen
class NominationScreen extends StatelessWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const NominationScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NominationCubit(
        supabaseService: SupabaseService(),
        clientLead: clientLead,
      ),
      child: _NominationView(
        clientLead: clientLead,
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
        email: email,
      ),
    );
  }
}

class _NominationView extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const _NominationView({
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  State<_NominationView> createState() => _NominationViewState();
}

class _NominationViewState extends State<_NominationView> {
  NominationStatus? _selectedNominationStatus;
  DpStatementDisplay? _selectedDpDisplay;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nomination Registration'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<NominationCubit, NominationState>(
        listener: (context, state) {
          // FIXED: Handle navigation based on nomination status
          if (state is NominationCompleted) {
            // Check if user opted in - navigate to nominee registration
            if (_selectedNominationStatus == NominationStatus.optedIn) {
              print('🎯 Navigating to nominee registration screen...');
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => NomineeRegistrationScreen(
                    clientLead: state.updatedLead,
                    mobileNumber: widget.mobileNumber,
                    relationshipType: widget.relationshipType,
                    email: widget.email,
                  ),
                ),
              );
            } else {
              // For opt-out, show success dialog and go back to dashboard
              _showSuccessDialog(context, state.message, () {
                Navigator.of(context).pop(true);
              });
            }
          } else if (state is NominationError) {
            _showErrorDialog(context, state.message);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Client Information Card
                _buildClientInfoCard(context),
                const SizedBox(height: 24),

                // Nomination Selection
                _buildNominationSection(context, state),
                const SizedBox(height: 24),

                // Submit Button
                _buildSubmitButton(context, state),

                // Bottom spacing
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildClientInfoCard(BuildContext context) {
    final lead = widget.clientLead;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Client Information',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Mobile Number',
              lead.formattedMobileNumber,
              Icons.phone,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Relationship',
              lead.relationshipType.displayName,
              Icons.family_restroom,
            ),
            const SizedBox(height: 8),
            if (lead.fullName != null && lead.fullName!.isNotEmpty)
              _buildInfoRow(
                'Full Name',
                lead.fullName!,
                Icons.badge,
              ),
            const SizedBox(height: 8),
            if (lead.panNumber != null && lead.panNumber!.isNotEmpty)
              _buildInfoRow(
                'PAN Number',
                lead.panNumber!,
                Icons.credit_card,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNominationSection(BuildContext context, NominationState state) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.how_to_vote, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Nomination Selection',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text(
              'Please select your nomination preference:',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 20),

            // Opt Out Option
            _buildNominationOption(
              title: 'Opt Out',
              description: 'I do not want to nominate anyone for this account.',
              value: NominationStatus.optedOut,
              groupValue: _selectedNominationStatus,
              onChanged: (value) {
                setState(() {
                  _selectedNominationStatus = value;
                  _selectedDpDisplay = null; // Clear DP display when opting out
                });
                context.read<NominationCubit>().updateNominationSelection(
                      nominationStatus: value,
                      dpStatementDisplay: null,
                    );
              },
              icon: Icons.block,
              color: AppTheme.errorRed,
            ),

            const SizedBox(height: 16),

            // Opt In Option
            _buildNominationOption(
              title: 'Opt In',
              description: 'I want to nominate someone for this account.',
              value: NominationStatus.optedIn,
              groupValue: _selectedNominationStatus,
              onChanged: (value) {
                setState(() {
                  _selectedNominationStatus = value;
                  // Default to showing "Nominee Opt In - Yes"
                  _selectedDpDisplay = DpStatementDisplay.showOptInOnly;
                });
                context.read<NominationCubit>().updateNominationSelection(
                      nominationStatus: value,
                      dpStatementDisplay: DpStatementDisplay.showOptInOnly,
                    );
              },
              icon: Icons.check_circle,
              color: AppTheme.successGreen,
            ),

            // DP Statement Display Options (only show if Opt In is selected)
            if (_selectedNominationStatus == NominationStatus.optedIn) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.successGreen.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DP Statement Display Option',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.successGreen,
                          ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'How would you like nomination to appear on DP statements?',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[700],
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Show Names Option
                    _buildDpDisplayOption(
                      title: 'Show Nominee Names',
                      description:
                          'Nominee names will be displayed on DP holding statements.',
                      value: DpStatementDisplay.showNames,
                      groupValue: _selectedDpDisplay,
                      onChanged: (value) {
                        setState(() {
                          _selectedDpDisplay = value;
                        });
                        context
                            .read<NominationCubit>()
                            .updateNominationSelection(
                              dpStatementDisplay: value,
                            );
                      },
                      icon: Icons.visibility,
                    ),

                    const SizedBox(height: 12),

                    // Show Opt In Only
                    _buildDpDisplayOption(
                      title: 'Show "Nominee Opt In - Yes"',
                      description:
                          'Only "Nominee Opt In - Yes" will be shown, names will be hidden.',
                      value: DpStatementDisplay.showOptInOnly,
                      groupValue: _selectedDpDisplay,
                      onChanged: (value) {
                        setState(() {
                          _selectedDpDisplay = value;
                        });
                        context
                            .read<NominationCubit>()
                            .updateNominationSelection(
                              dpStatementDisplay: value,
                            );
                      },
                      icon: Icons.visibility_off,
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

  Widget _buildNominationOption({
    required String title,
    required String description,
    required NominationStatus value,
    required NominationStatus? groupValue,
    required ValueChanged<NominationStatus?> onChanged,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = groupValue == value;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<NominationStatus>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: color,
            ),
            const SizedBox(width: 12),
            Icon(
              icon,
              color: isSelected ? color : Colors.grey[600],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: isSelected ? color : Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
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

  Widget _buildDpDisplayOption({
    required String title,
    required String description,
    required DpStatementDisplay value,
    required DpStatementDisplay? groupValue,
    required ValueChanged<DpStatementDisplay?> onChanged,
    required IconData icon,
  }) {
    final isSelected = groupValue == value;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.grey[50],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppTheme.successGreen : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<DpStatementDisplay>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: AppTheme.successGreen,
            ),
            const SizedBox(width: 8),
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppTheme.successGreen : Colors.grey[600],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color:
                          isSelected ? AppTheme.successGreen : Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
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

  Widget _buildSubmitButton(BuildContext context, NominationState state) {
    final isProcessing = state is NominationProcessing;
    final canSubmit = _selectedNominationStatus != null &&
        (_selectedNominationStatus == NominationStatus.optedOut ||
            (_selectedNominationStatus == NominationStatus.optedIn &&
                _selectedDpDisplay != null));

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: canSubmit && !isProcessing
            ? () => context.read<NominationCubit>().submitNomination()
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[300],
          disabledForegroundColor: Colors.grey[600],
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: isProcessing
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Processing...'),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle),
                  const SizedBox(width: 8),
                  const Text(
                    'Complete Nomination',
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

  void _showSuccessDialog(
      BuildContext context, String message, VoidCallback onOk) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.check_circle,
          color: AppTheme.successGreen,
          size: 48,
        ),
        title: const Text('Nomination Completed'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: onOk,
            child: Text(
              'Continue to Dashboard',
              style: TextStyle(color: AppTheme.primaryBlue),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.error,
          color: AppTheme.errorRed,
          size: 48,
        ),
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: TextStyle(color: AppTheme.primaryBlue),
            ),
          ),
        ],
      ),
    );
  }
}
