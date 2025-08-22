// lib/screens/pan_verification_screen.dart - UPDATED WITH BANK REGISTRATION NAVIGATION

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/pan_verification/pan_verification_cubit.dart';
import '../blocs/pan_verification/pan_verification_state.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../config/app_theme.dart';
import 'bank_registration_screen.dart';

/// Enhanced PAN Verification Screen with Bank Registration Navigation
class PanVerificationScreen extends StatelessWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const PanVerificationScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PanVerificationCubit(
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
        email: email,
        clientLead: clientLead,
      )..initializePanVerification(),
      child: const _PanVerificationView(),
    );
  }
}

class _PanVerificationView extends StatelessWidget {
  const _PanVerificationView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PAN Verification'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<PanVerificationCubit, PanVerificationState>(
        listener: (context, state) {
          if (state is PanVerificationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorRed,
                duration: const Duration(seconds: 4),
              ),
            );
          }

          if (state is PanVerificationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(child: Text(state.message)),
                  ],
                ),
                backgroundColor: AppTheme.successGreen,
                duration: const Duration(seconds: 2),
              ),
            );

            // Show success dialog with navigation options
            _showSuccessDialog(context, state);
          }

          // Handle validation-specific popups
          if (state is PanVerificationReady) {
            _handleValidationPopups(context, state);
          }
        },
        builder: (context, state) {
          if (state is PanVerificationLoading) {
            return const _LoadingView();
          }

          if (state is PanVerificationError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context
                  .read<PanVerificationCubit>()
                  .initializePanVerification(),
            );
          }

          if (state is PanVerificationReady) {
            return _PanVerificationContent(state: state);
          }

          if (state is PanVerificationSuccess) {
            return _SuccessView(state: state);
          }

          return const _LoadingView();
        },
      ),
    );
  }

  /// Show success dialog with navigation options
  void _showSuccessDialog(BuildContext context, PanVerificationSuccess state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.verified_user, color: AppTheme.successGreen, size: 48),
          title: const Text('PAN Verification Complete!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              
              // CVL KRA Mode Display
              if (state.cvlKraMode != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getCvlKraColor(state.cvlKraMode!).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _getCvlKraColor(state.cvlKraMode!).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance,
                        color: _getCvlKraColor(state.cvlKraMode!),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.cvlKraMode!.displayName,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _getCvlKraColor(state.cvlKraMode!),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              state.cvlKraMode!.description,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop(true); // Return to dashboard
              },
              child: const Text('Back to Dashboard'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                
                // Get the widget instance to access original parameters
                final panScreen = context.findAncestorWidgetOfExactType<PanVerificationScreen>();
                
                if (panScreen != null) {
                  // Navigate to Bank Registration Screen using original widget parameters
                  final result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (context) => BankRegistrationScreen(
                        clientLead: state.updatedLead ?? panScreen.clientLead,
                        mobileNumber: panScreen.mobileNumber,
                        relationshipType: panScreen.relationshipType,
                        email: panScreen.email,
                      ),
                    ),
                  );
                  
                  if (result == true && context.mounted) {
                    // If bank registration is successful, return to dashboard
                    Navigator.of(context).pop(true);
                  }
                }
              },
              icon: const Icon(Icons.account_balance),
              label: const Text('Continue to Bank Registration'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Handle validation-specific error popups
  void _handleValidationPopups(
      BuildContext context, PanVerificationReady state) {
    final steps = state.validationSteps;

    // Handle duplicate PAN popup
    if (!steps.dedupeCheckPassed && steps.duplicateDetails.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showDuplicatePanPopup(context, steps.duplicateDetails);
      });
    }

    // Handle debarred PAN popup
    if (!steps.trakwizzCheckPassed && steps.trakwizzCheckMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showDebarredPanPopup(context);
      });
    }

    // Handle minor PAN popup
    if (steps.isMinor) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showMinorPanPopup(context);
      });
    }
  }

  void _showDuplicatePanPopup(BuildContext context, List<String> details) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.warning_amber, color: AppTheme.errorRed, size: 48),
          title: const Text('Duplicate PAN Detected'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PAN already exists in system:'),
              const SizedBox(height: 12),
              ...details.map((detail) => Padding(
                    padding: const EdgeInsets.only(left: 8, top: 4),
                    child:
                        Text('• $detail', style: const TextStyle(fontSize: 12)),
                  )),
              const SizedBox(height: 16),
              const Text('Please enter another PAN number.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<PanVerificationCubit>().resetPanVerification();
              },
              child: const Text('Enter Different PAN'),
            ),
          ],
        );
      },
    );
  }

  void _showDebarredPanPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.block, color: AppTheme.errorRed, size: 48),
          title: const Text('Debarred PAN'),
          content: const Text(
              'PAN is in debarred category. Please enter valid PAN.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<PanVerificationCubit>().resetPanVerification();
              },
              child: const Text('Enter Valid PAN'),
            ),
          ],
        );
      },
    );
  }

  void _showMinorPanPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.child_care, color: AppTheme.warningOrange, size: 48),
          title: const Text('Minor PAN Holder'),
          content: const Text(
              'PAN holder is in minor category. Please enter valid PAN.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<PanVerificationCubit>().resetPanVerification();
              },
              child: const Text('Enter Valid PAN'),
            ),
          ],
        );
      },
    );
  }

  /// Helper method for CVL KRA color
  Color _getCvlKraColor(CvlKraMode mode) {
    switch (mode) {
      case CvlKraMode.cvlFound:
        return AppTheme.successGreen;
      case CvlKraMode.nonCvl:
        return AppTheme.warningOrange;
      case CvlKraMode.checking:
        return AppTheme.primaryBlue;
      case CvlKraMode.failed:
        return AppTheme.errorRed;
    }
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Initializing PAN verification...'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text(
              'PAN Verification Error',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// NEW: Success View for when PAN verification is complete
class _SuccessView extends StatelessWidget {
  final PanVerificationSuccess state;

  const _SuccessView({required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Card(
            color: AppTheme.successGreen.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 80,
                    color: AppTheme.successGreen,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'PAN Verification Complete!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.successGreen,
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // CVL KRA Mode Display
                  if (state.cvlKraMode != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getCvlKraColor(state.cvlKraMode!).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _getCvlKraColor(state.cvlKraMode!).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.account_balance,
                            color: _getCvlKraColor(state.cvlKraMode!),
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.cvlKraMode!.displayName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _getCvlKraColor(state.cvlKraMode!),
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.cvlKraMode!.description,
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
                    const SizedBox(height: 24),
                  ],

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop(true);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Back to Dashboard'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            // Get the widget instance to access original parameters
                            final panScreen = context.findAncestorWidgetOfExactType<PanVerificationScreen>();
                            
                            if (panScreen != null) {
                              // Navigate to Bank Registration Screen using original widget parameters
                              final result = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(
                                  builder: (context) => BankRegistrationScreen(
                                    clientLead: state.updatedLead ?? panScreen.clientLead,
                                    mobileNumber: panScreen.mobileNumber,
                                    relationshipType: panScreen.relationshipType,
                                    email: panScreen.email,
                                  ),
                                ),
                              );
                              
                              if (result == true && context.mounted) {
                                // If bank registration is successful, return to dashboard
                                Navigator.of(context).pop(true);
                              }
                            }
                          },
                          icon: const Icon(Icons.account_balance),
                          label: const Text('Continue to Bank Registration'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Helper method for CVL KRA color
  Color _getCvlKraColor(CvlKraMode mode) {
    switch (mode) {
      case CvlKraMode.cvlFound:
        return AppTheme.successGreen;
      case CvlKraMode.nonCvl:
        return AppTheme.warningOrange;
      case CvlKraMode.checking:
        return AppTheme.primaryBlue;
      case CvlKraMode.failed:
        return AppTheme.errorRed;
    }
  }
}

class _PanVerificationContent extends StatefulWidget {
  final PanVerificationReady state;

  const _PanVerificationContent({required this.state});

  @override
  State<_PanVerificationContent> createState() =>
      _PanVerificationContentState();
}

class _PanVerificationContentState extends State<_PanVerificationContent> {
  final TextEditingController _panController = TextEditingController();
  final FocusNode _panFocusNode = FocusNode();
  bool _isHelpExpanded = false;

  @override
  void initState() {
    super.initState();
    _panController.addListener(_onPanChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _panFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _panController.dispose();
    _panFocusNode.dispose();
    super.dispose();
  }

  void _onPanChanged() {
    final pan = _panController.text.trim().toUpperCase();
    if (_panController.text != pan) {
      _panController.value = _panController.value.copyWith(
        text: pan,
        selection: TextSelection.collapsed(offset: pan.length),
      );
    }

    if (pan.isNotEmpty) {
      context.read<PanVerificationCubit>().validatePanRealTime(pan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(),
          const SizedBox(height: 24),
          _buildPanInputCard(),
          const SizedBox(height: 24),
          _buildValidationProgressCard(),
          const SizedBox(height: 24),
          if (widget.state.panDetails != null) ...[
            _buildPanDetailsCard(),
            const SizedBox(height: 24),
          ],
          if (widget.state.canProceedToOfficialVerification &&
              widget.state.itdVerificationStatus == null) ...[
            _buildProceedToVerificationButton(),
            const SizedBox(height: 24),
          ],
          // CVL KRA Mode Display
          if (widget.state.cvlKraMode != null) ...[
            _buildCvlKraModeCard(),
            const SizedBox(height: 24),
          ],
          if (widget.state.canCompleteVerification) ...[
            _buildCompleteVerificationButton(),
            const SizedBox(height: 24),
          ],
          if (widget.state.currentValidationStep == ValidationStep.failed ||
              widget.state.currentValidationStep ==
                  ValidationStep.officialVerificationFailed) ...[
            _buildRetryButton(),
            const SizedBox(height: 24),
          ],
          _buildHelpCard(),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.credit_card_outlined,
                    color: AppTheme.primaryBlue, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Step 5: PAN Verification',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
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
                  Row(
                    children: [
                      Icon(Icons.phone_android,
                          color: AppTheme.primaryBlue, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Mobile: ${widget.state.formattedMobileNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.email_outlined,
                          color: AppTheme.primaryBlue, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Email: ${widget.state.email}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanInputCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter PAN Number',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Only individual PANs accepted. Format: AAAAA9999A (5 letters + 4 digits + 1 letter)',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _panController,
              focusNode: _panFocusNode,
              textCapitalization: TextCapitalization.characters,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                UpperCaseTextFormatter(),
              ],
              decoration: const InputDecoration(
                labelText: 'PAN Number',
                hintText: 'ABCDE1234F',
                prefixIcon: Icon(Icons.credit_card),
                counterText: '',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValidationProgressCard() {
    final steps = widget.state.validationSteps;
    final currentStatus = steps.currentStatus;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.checklist_outlined, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Validation Progress',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Step 1: Format Validation
            _buildValidationStep(
              'PAN Format Validation',
              steps.formatValidationPassed,
              steps.isFormatValidating,
              steps.formatValidationMessage,
            ),

            // Step 2: Dedupe Check
            _buildValidationStep(
              'Duplicate Check',
              steps.dedupeCheckPassed,
              steps.isDedupeChecking,
              steps.dedupeCheckMessage,
            ),

            // Step 3: Regulatory Check
            _buildValidationStep(
              'Regulatory Status Check',
              steps.trakwizzCheckPassed,
              steps.isTrakwizzChecking,
              steps.trakwizzCheckMessage,
            ),

            // Step 4: Government Database
            _buildValidationStep(
              'Government Database Verification',
              steps.governmentVerificationPassed,
              steps.isGovernmentVerifying,
              steps.governmentVerificationMessage,
            ),

            // Overall status
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: currentStatus.isError
                    ? AppTheme.errorRed.withOpacity(0.1)
                    : currentStatus.isInProgress
                        ? Colors.blue.shade50
                        : currentStatus == ValidationStepStatus.allPassed
                            ? AppTheme.successGreen.withOpacity(0.1)
                            : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: currentStatus.isError
                      ? AppTheme.errorRed.withOpacity(0.3)
                      : currentStatus.isInProgress
                          ? Colors.blue.shade200
                          : currentStatus == ValidationStepStatus.allPassed
                              ? AppTheme.successGreen.withOpacity(0.3)
                              : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    currentStatus.isError
                        ? Icons.error
                        : currentStatus.isInProgress
                            ? Icons.hourglass_top
                            : currentStatus == ValidationStepStatus.allPassed
                                ? Icons.check_circle
                                : Icons.info_outline,
                    color: currentStatus.isError
                        ? AppTheme.errorRed
                        : currentStatus.isInProgress
                            ? AppTheme.primaryBlue
                            : currentStatus == ValidationStepStatus.allPassed
                                ? AppTheme.successGreen
                                : Colors.grey[600],
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      currentStatus.description,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: currentStatus.isError
                            ? AppTheme.errorRed
                            : currentStatus == ValidationStepStatus.allPassed
                                ? AppTheme.successGreen
                                : null,
                      ),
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

  Widget _buildValidationStep(
      String title, bool passed, bool inProgress, String? message) {
    Color getStepColor() {
      if (inProgress) return AppTheme.primaryBlue;
      if (passed) return AppTheme.successGreen;
      if (message != null && message.isNotEmpty && !passed)
        return AppTheme.errorRed;
      return Colors.grey[400]!;
    }

    IconData getStepIcon() {
      if (inProgress) return Icons.hourglass_top;
      if (passed) return Icons.check_circle;
      if (message != null && message.isNotEmpty && !passed) return Icons.cancel;
      return Icons.radio_button_unchecked;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: getStepColor().withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: getStepColor(), width: 1),
            ),
            child: Icon(
              getStepIcon(),
              size: 16,
              color: getStepColor(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (message != null && message.isNotEmpty)
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 12,
                      color: passed
                          ? AppTheme.successGreen
                          : inProgress
                              ? AppTheme.primaryBlue
                              : AppTheme.errorRed,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanDetailsCard() {
    final panDetails = widget.state.panDetails!;
    final verificationStatus = widget.state.itdVerificationStatus;
    final isOfficiallyVerified = verificationStatus?.isVerified ?? false;
    final isVerifying = verificationStatus?.isVerifying ?? false;

    Color cardColor;
    Color iconColor;
    String title;
    String subtitle;

    if (isVerifying) {
      cardColor = Colors.blue.shade50;
      iconColor = AppTheme.primaryBlue;
      title = 'PAN Details Retrieved - Verifying...';
      subtitle = 'Verifying with official records...';
    } else if (isOfficiallyVerified) {
      cardColor = AppTheme.successGreen.withOpacity(0.1);
      iconColor = AppTheme.successGreen;
      title = 'PAN Details Retrieved';
      subtitle = 'All details verified with official records!';
    } else {
      cardColor = AppTheme.successGreen.withOpacity(0.1);
      iconColor = AppTheme.successGreen;
      title = 'PAN Details Retrieved';
      subtitle = 'Government verified data:';
    }

    return Card(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isVerifying)
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: iconColor,
                    ),
                  )
                else
                  Icon(Icons.verified_user, color: iconColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: iconColor,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: iconColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),

            // PAN details with verification status
            _buildDetailRow(
              'PAN Number',
              panDetails.panNumber,
              isOfficiallyVerified
                  ? (verificationStatus?.panVerified ?? false)
                  : null,
            ),
            _buildDetailRow(
              'Name',
              panDetails.name,
              isOfficiallyVerified
                  ? (verificationStatus?.nameVerified ?? false)
                  : null,
            ),
            _buildDetailRow(
              'Date of Birth',
              panDetails.dateOfBirth,
              isOfficiallyVerified
                  ? (verificationStatus?.dobVerified ?? false)
                  : null,
            ),

            if (isOfficiallyVerified) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.successGreen.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppTheme.successGreen,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'All PAN details have been successfully verified with official records!',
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
    );
  }

  Widget _buildDetailRow(String label, String value, bool? isVerified) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (isVerified != null) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isVerified
                          ? AppTheme.successGreen.withOpacity(0.1)
                          : AppTheme.errorRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isVerified ? Icons.check_circle : Icons.cancel,
                      color: isVerified
                          ? AppTheme.successGreen
                          : AppTheme.errorRed,
                      size: 20,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProceedToVerificationButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: widget.state.isProcessing == true
            ? null
            : () => _handleOfficialVerification(),
        icon: widget.state.isProcessing == true
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.security),
        label: Text(
          widget.state.isProcessing == true
              ? 'Initiating verification...'
              : 'Continue to Official Verification',
        ),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppTheme.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildCvlKraModeCard() {
    final cvlMode = widget.state.cvlKraMode!;

    Color getBackgroundColor() {
      switch (cvlMode) {
        case CvlKraMode.checking:
          return Colors.blue.shade50;
        case CvlKraMode.cvlFound:
          return AppTheme.successGreen.withOpacity(0.1);
        case CvlKraMode.nonCvl:
          return AppTheme.warningOrange.withOpacity(0.1);
        case CvlKraMode.failed:
          return AppTheme.errorRed.withOpacity(0.1);
      }
    }

    Color getIconColor() {
      switch (cvlMode) {
        case CvlKraMode.checking:
          return AppTheme.primaryBlue;
        case CvlKraMode.cvlFound:
          return AppTheme.successGreen;
        case CvlKraMode.nonCvl:
          return AppTheme.warningOrange;
        case CvlKraMode.failed:
          return AppTheme.errorRed;
      }
    }

    IconData getIcon() {
      switch (cvlMode) {
        case CvlKraMode.checking:
          return Icons.hourglass_top;
        case CvlKraMode.cvlFound:
          return Icons.verified_user;
        case CvlKraMode.nonCvl:
          return Icons.info;
        case CvlKraMode.failed:
          return Icons.error;
      }
    }

    return Card(
      color: getBackgroundColor(),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (cvlMode.isProcessing)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(getIcon(), color: getIconColor(), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Process Mode Detected',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: getIconColor(),
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: getIconColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: getIconColor().withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.account_balance,
                          size: 16, color: getIconColor()),
                      const SizedBox(width: 8),
                      Text(
                        'Mode: ${cvlMode.displayName}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: getIconColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cvlMode.description,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            if (cvlMode == CvlKraMode.cvlFound) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.fast_forward,
                        size: 14, color: AppTheme.successGreen),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Benefit: AOF E-sign only required',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (cvlMode == CvlKraMode.nonCvl) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.warningOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 14, color: AppTheme.warningOrange),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Process: KRA + AOF E-signs required',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w500),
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

  Widget _buildCompleteVerificationButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: widget.state.isProcessing == true
            ? null
            : _handleCompleteVerification,
        icon: widget.state.isProcessing == true
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.arrow_forward),
        label: Text(
          widget.state.isProcessing == true
              ? 'Saving PAN Details...'
              : 'Complete PAN Verification',
        ),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppTheme.successGreen,
        ),
      ),
    );
  }

  Widget _buildRetryButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _handleRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('Try Different PAN Number'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          foregroundColor: AppTheme.errorRed,
          side: BorderSide(color: AppTheme.errorRed),
        ),
      ),
    );
  }

  Widget _buildHelpCard() {
    return Card(
      color: Colors.blue.shade50,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isHelpExpanded = !_isHelpExpanded;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.help_outline,
                      color: AppTheme.primaryBlue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'PAN Verification Process',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  Icon(
                    _isHelpExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppTheme.primaryBlue,
                  ),
                ],
              ),
            ),
          ),
          if (_isHelpExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Validation Steps:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Format Check → Duplicate Check → Regulatory Check → Government Database → Official Verification → CVL KRA Mode Check',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Test PAN Numbers:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• ABCPD1234F (Success + CVL) • CVLKR1234A (CVL Mode) • DUPPP1234D (Duplicate) • DEBRP1234F (Debarred) • MINRP1234fM (Minor)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _handleOfficialVerification() {
    final pan = _panController.text.trim().toUpperCase();
    if (pan.length == 10) {
      context.read<PanVerificationCubit>().verifyWithItdNsdl(pan);
    }
  }

  void _handleCompleteVerification() {
    final pan = _panController.text.trim().toUpperCase();
    if (pan.length == 10) {
      context.read<PanVerificationCubit>().proceedWithPanVerification(pan);
    }
  }

  void _handleRetry() {
    setState(() {
      _panController.clear();
    });
    context.read<PanVerificationCubit>().resetPanVerification();
    _panFocusNode.requestFocus();
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}