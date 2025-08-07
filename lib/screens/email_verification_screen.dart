// lib/screens/email_verification_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/email_verification/email_verification_cubit.dart';
import '../blocs/email_verification/email_verification_state.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/validation_result.dart';
import '../config/app_theme.dart';

/// Email Verification Screen - Alternative implementation
class EmailVerificationScreen extends StatelessWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;

  const EmailVerificationScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EmailVerificationCubit(
        clientLead: clientLead,
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
      )..initialize(),
      child: const _EmailVerificationView(),
    );
  }
}

class _EmailVerificationView extends StatelessWidget {
  const _EmailVerificationView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Verification'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
        listener: (context, state) {
          if (state is EmailVerificationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorRed,
                duration: const Duration(seconds: 4),
              ),
            );
          }

          if (state is EmailVerificationSuccess) {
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

            // Navigate back or to next screen
            Future.delayed(const Duration(seconds: 1), () {
              if (context.mounted) {
                Navigator.of(context).pop(true);
              }
            });
          }
        },
        builder: (context, state) {
          if (state is EmailVerificationLoading) {
            return const _LoadingView();
          }

          if (state is EmailVerificationReady) {
            return _EmailVerificationContent(state: state);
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
          Text('Loading email verification...'),
        ],
      ),
    );
  }
}

class _EmailVerificationContent extends StatefulWidget {
  final EmailVerificationReady state;

  const _EmailVerificationContent({required this.state});

  @override
  State<_EmailVerificationContent> createState() =>
      _EmailVerificationContentState();
}

class _EmailVerificationContentState extends State<_EmailVerificationContent> {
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
    if (widget.state.relationshipType == RelationshipType.self) {
      _showNewEmailInput = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _emailFocusNode.requestFocus();
      });
    } else if (widget.state.existingEmails.isNotEmpty) {
      _selectedExistingEmail = widget.state.existingEmails.first;
      context
          .read<EmailVerificationCubit>()
          .selectExistingEmail(_selectedExistingEmail!);
    } else {
      _showNewEmailInput = true;
    }
  }

  void _onEmailChanged() {
    final email = _emailController.text.trim();
    if (email.isNotEmpty) {
      context.read<EmailVerificationCubit>().validateEmailRealTime(email);
    } else {
      context.read<EmailVerificationCubit>().clearValidation();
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
                  'Email Verification',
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
                      Icon(Icons.person, color: AppTheme.primaryBlue, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Relationship: ${widget.state.relationshipType.displayName}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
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

  Widget _buildEmailSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email Address',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            if (widget.state.relationshipType == RelationshipType.self)
              _buildSelfRelationshipEmailInput()
            else
              _buildOtherRelationshipEmailOptions(),
          ],
        ),
      ),
    );
  }

  Widget _buildSelfRelationshipEmailInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.successGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: AppTheme.successGreen),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Please enter your email address',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildEmailInputField(),
      ],
    );
  }

  Widget _buildOtherRelationshipEmailOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.state.existingEmails.isNotEmpty) ...[
          Text(
            'Select from Existing Emails',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          ...widget.state.existingEmails
              .map((email) => _buildExistingEmailOption(email)),
          const SizedBox(height: 20),
          _buildDivider(),
          const SizedBox(height: 20),
        ],
        Text(
          widget.state.existingEmails.isEmpty
              ? 'Enter Email Address'
              : 'Or Add New Email Address',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        if (widget.state.existingEmails.isNotEmpty) _buildNewEmailToggle(),
        if (_showNewEmailInput || widget.state.existingEmails.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildEmailInputField(),
          ),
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
    return BlocBuilder<EmailVerificationCubit, EmailVerificationState>(
      buildWhen: (previous, current) =>
          current is EmailVerificationReady &&
          (previous is! EmailVerificationReady ||
              previous.validationResult != current.validationResult),
      builder: (context, state) {
        final validation = (state as EmailVerificationReady).validationResult;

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
    return BlocBuilder<EmailVerificationCubit, EmailVerificationState>(
      buildWhen: (previous, current) =>
          current is EmailVerificationReady &&
          (previous is! EmailVerificationReady ||
              previous.canContinue != current.canContinue ||
              previous.isProcessing != current.isProcessing),
      builder: (context, state) {
        final currentState = state as EmailVerificationReady;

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
              currentState.isProcessing ? 'Processing...' : 'Continue',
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
                  'Email Verification',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '• Email validation is performed in real-time\n'
              '• For existing relationships, you can reuse family emails\n'
              '• Valid email format is required for account creation',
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
    context.read<EmailVerificationCubit>().selectExistingEmail(email);
  }

  void _toggleNewEmailInput() {
    setState(() {
      _showNewEmailInput = !_showNewEmailInput;
      if (_showNewEmailInput) {
        _selectedExistingEmail = null;
        _emailFocusNode.requestFocus();
      } else {
        _emailController.clear();
        context.read<EmailVerificationCubit>().clearValidation();
      }
    });
  }

  void _handleContinue() {
    final cubit = context.read<EmailVerificationCubit>();

    if (_showNewEmailInput && _emailController.text.isNotEmpty) {
      cubit.proceedWithNewEmail(_emailController.text.trim());
    } else if (_selectedExistingEmail != null) {
      cubit.proceedWithExistingEmail(_selectedExistingEmail!);
    }
  }
}
