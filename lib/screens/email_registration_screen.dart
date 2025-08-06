// lib/screens/email_registration_screen.dart - FIXED WITH PROPER NAVIGATION RESULT

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/email_verification/email_registration_cubit.dart';
import '../blocs/email_verification/email_registration_state.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/validation_result.dart';
import '../config/app_theme.dart';
import 'pan_verification_screen.dart';

/// Email Registration Screen - Step 4 in KYC Journey
class EmailRegistrationScreen extends StatelessWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;

  const EmailRegistrationScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EmailRegistrationCubit(
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
        clientLead: clientLead,
      )..loadExistingEmails(),
      child: EmailRegistrationView(
        clientLead: clientLead,
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
      ),
    );
  }
}

class EmailRegistrationView extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;

  const EmailRegistrationView({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
  });

  @override
  State<EmailRegistrationView> createState() => _EmailRegistrationViewState();
}

class _EmailRegistrationViewState extends State<EmailRegistrationView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Registration'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<EmailRegistrationCubit, EmailRegistrationState>(
        listener: (context, state) {
          if (state is EmailRegistrationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorRed,
                duration: const Duration(seconds: 4),
              ),
            );
          }

          if (state is EmailRegistrationSuccess) {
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

            // Navigate to PAN Verification Screen or return to dashboard
            Future.delayed(const Duration(seconds: 1), () async {
              if (mounted) {
                final result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (context) => PanVerificationScreen(
                      clientLead: state.clientLead,
                      mobileNumber: widget.mobileNumber,
                      relationshipType: widget.relationshipType,
                      email: state.email,
                    ),
                  ),
                );

                // Return to dashboard with success result
                if (mounted) {
                  Navigator.of(context).pop(result ?? true); // Return true indicating success
                }
              }
            });
          }
        },
        builder: (context, state) {
          if (state is EmailRegistrationLoading) {
            return const _LoadingView();
          }

          if (state is EmailRegistrationLoaded) {
            return _EmailRegistrationContent(state: state);
          }

          return const _LoadingView();
        },
      ),
    );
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
          Text('Loading email options...'),
        ],
      ),
    );
  }
}

class _EmailRegistrationContent extends StatefulWidget {
  final EmailRegistrationLoaded state;

  const _EmailRegistrationContent({required this.state});

  @override
  State<_EmailRegistrationContent> createState() =>
      _EmailRegistrationContentState();
}

class _EmailRegistrationContentState extends State<_EmailRegistrationContent> {
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  String? _selectedExistingEmail;
  bool _showNewEmailInput = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
    _initializeEmailState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  void _initializeEmailState() {
    // FIXED: Proper initialization logic
    print('Initializing email state for ${widget.state.relationshipType.name}');
    print('Existing emails: ${widget.state.existingEmails}');

    if (widget.state.relationshipType == RelationshipType.self) {
      // For Self relationship, always show new email input
      _showNewEmailInput = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _emailFocusNode.requestFocus();
      });
    } else {
      // For other relationships, check if existing emails are available
      if (widget.state.existingEmails.isNotEmpty) {
        // Show existing emails section and don't auto-select
        _showNewEmailInput = false;
        _selectedExistingEmail = null;
      } else {
        // No existing emails, show new email input
        _showNewEmailInput = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _emailFocusNode.requestFocus();
        });
      }
    }
  }

  void _onEmailChanged() {
    final email = _emailController.text.trim();
    if (email.isNotEmpty) {
      context.read<EmailRegistrationCubit>().validateEmailRealTime(email);
    } else {
      context.read<EmailRegistrationCubit>().clearValidation();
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
          _buildEmailSelectionCard(),
          const SizedBox(height: 24),
          _buildContinueButton(),
          const SizedBox(height: 16),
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
                Icon(
                  Icons.email_outlined,
                  color: AppTheme.primaryBlue,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Step 4: Email Selection',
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
              child: Row(
                children: [
                  Icon(Icons.phone_android,
                      color: AppTheme.primaryBlue, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Mobile: ${widget.state.formattedMobileNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 16),
                  Icon(_getRelationshipIcon(widget.state.relationshipType),
                      color: AppTheme.primaryBlue, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    widget.state.relationshipType.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email Address Selection',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),

            // FIXED: Always show existing emails section if emails exist (for any relationship type)
            if (widget.state.existingEmails.isNotEmpty) ...[
              _buildExistingEmailsSection(),
              const SizedBox(height: 20),
              _buildDivider(),
              const SizedBox(height: 20),
            ],

            // Show new email section
            Text(
              widget.state.existingEmails.isEmpty
                  ? 'Enter Email Address'
                  : 'Or Add New Email Address',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),

            // For non-Self with existing emails, show toggle option
            if (widget.state.relationshipType != RelationshipType.self &&
                widget.state.existingEmails.isNotEmpty)
              _buildNewEmailToggle(),

            // Show email input field when appropriate
            if (_showNewEmailInput ||
                widget.state.existingEmails.isEmpty ||
                widget.state.relationshipType == RelationshipType.self)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: _buildEmailInputField(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExistingEmailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select from Existing Emails',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.family_restroom,
                  size: 16, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Found ${widget.state.existingEmails.length} existing email(s) for this mobile number',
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
        // Display all existing emails as selectable options
        ...widget.state.existingEmails
            .map((email) => _buildExistingEmailOption(email)),
      ],
    );
  }

  Widget _buildExistingEmailOption(String email) {
    final isSelected = _selectedExistingEmail == email;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _selectExistingEmail(email),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
            color: isSelected ? AppTheme.primaryBlue.withOpacity(0.05) : null,
          ),
          child: Row(
            children: [
              Radio<String>(
                value: email,
                groupValue: _selectedExistingEmail,
                onChanged: (value) => _selectExistingEmail(value!),
                activeColor: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  email,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? AppTheme.primaryBlue : null,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: AppTheme.primaryBlue, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewEmailToggle() {
    return InkWell(
      onTap: () => _toggleNewEmailInput(),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: _showNewEmailInput
                ? AppTheme.primaryBlue
                : Colors.grey.shade300,
            width: _showNewEmailInput ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: _showNewEmailInput
              ? AppTheme.primaryBlue.withOpacity(0.05)
              : null,
        ),
        child: Row(
          children: [
            Radio<bool>(
              value: true,
              groupValue: _showNewEmailInput,
              onChanged: (value) => _toggleNewEmailInput(),
              activeColor: AppTheme.primaryBlue,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'I want to add a different email address',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailInputField() {
    return BlocBuilder<EmailRegistrationCubit, EmailRegistrationState>(
      buildWhen: (previous, current) =>
          current is EmailRegistrationLoaded &&
          (previous is! EmailRegistrationLoaded ||
              previous.validationResult != current.validationResult),
      builder: (context, state) {
        final validation = (state as EmailRegistrationLoaded).validationResult;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _emailController,
              focusNode: _emailFocusNode,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Enter Email Address',
                hintText: 'example@domain.com',
                prefixIcon: const Icon(Icons.email_outlined),
                suffixIcon: _buildValidationIcon(validation),
                errorText: _getValidationError(validation),
              ),
              onFieldSubmitted: (_) => _handleContinue(),
            ),
            if (validation != null && _emailController.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildValidationFeedback(validation),
            ],
          ],
        );
      },
    );
  }

  Widget? _buildValidationIcon(ValidationResult? validation) {
    if (_emailController.text.isEmpty || validation == null) {
      return null;
    }

    if (validation.isValid) {
      return Icon(Icons.check_circle, color: AppTheme.successGreen);
    }

    return Icon(Icons.error, color: AppTheme.errorRed);
  }

  Widget _buildValidationFeedback(ValidationResult validation) {
    if (validation.isValid) {
      return Row(
        children: [
          Icon(Icons.check_circle_outline,
              size: 16, color: AppTheme.successGreen),
          const SizedBox(width: 8),
          Text(
            validation.errorMessage ?? 'Valid email format',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.successGreen,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Icon(Icons.error_outline, size: 16, color: AppTheme.errorRed),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            validation.errorMessage ?? 'Invalid email',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.errorRed,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  String? _getValidationError(ValidationResult? validation) {
    if (validation != null &&
        !validation.isValid &&
        _emailController.text.isNotEmpty) {
      return validation.errorMessage;
    }
    return null;
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildContinueButton() {
    return BlocBuilder<EmailRegistrationCubit, EmailRegistrationState>(
      buildWhen: (previous, current) =>
          current is EmailRegistrationLoaded &&
          (previous is! EmailRegistrationLoaded ||
              previous.canContinue != current.canContinue ||
              previous.isProcessing != current.isProcessing),
      builder: (context, state) {
        final currentState = state as EmailRegistrationLoaded;

        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: currentState.canContinue && !currentState.isProcessing
                ? _handleContinue
                : null,
            icon: currentState.isProcessing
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
              currentState.isProcessing
                  ? 'Validating Email...'
                  : 'Continue to PAN Verification',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHelpCard() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.primaryBlue, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Email Registration Process',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '• RFC standard email validation is performed in real-time\n'
              '• Domain verification ensures email deliverability\n'
              '• For existing relationships, you can reuse family emails\n'
              '• Next: PAN verification with KARZA integration',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectExistingEmail(String email) {
    setState(() {
      _selectedExistingEmail = email;
      _showNewEmailInput = false;
      _emailController.clear();
    });
    context.read<EmailRegistrationCubit>().selectExistingEmail(email);
  }

  void _toggleNewEmailInput() {
    setState(() {
      _showNewEmailInput = !_showNewEmailInput;
      if (_showNewEmailInput) {
        _selectedExistingEmail = null;
        _emailFocusNode.requestFocus();
      } else {
        _emailController.clear();
        context.read<EmailRegistrationCubit>().clearValidation();
      }
    });
  }

  void _handleContinue() {
    final cubit = context.read<EmailRegistrationCubit>();

    if (_showNewEmailInput && _emailController.text.isNotEmpty) {
      cubit.proceedWithNewEmail(_emailController.text.trim());
    } else if (_selectedExistingEmail != null) {
      cubit.proceedWithExistingEmail(_selectedExistingEmail!);
    }
  }

  IconData _getRelationshipIcon(RelationshipType type) {
    switch (type) {
      case RelationshipType.self:
        return Icons.person;
      case RelationshipType.spouse:
        return Icons.favorite;
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return Icons.child_care;
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return Icons.elderly;
    }
  }
}