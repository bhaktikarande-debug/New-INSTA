// lib/screens/bank_registration_screen.dart - FIXED VERSION

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/bank_registration/bank_registration_cubit.dart';
import '../blocs/bank_registration/bank_registration_state.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../config/app_theme.dart';
import 'basic_details_screen.dart';

/// Bank Registration Screen
class BankRegistrationScreen extends StatelessWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const BankRegistrationScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BankRegistrationCubit()
        ..initialize(
          mobileNumber: mobileNumber,
          relationshipType: relationshipType,
          email: email,
          panNumber: clientLead.panNumber ?? '',
          fullName: clientLead.fullName ?? '',
          clientLead: clientLead,
        ),
      child: const _BankRegistrationView(),
    );
  }
}

class _BankRegistrationView extends StatefulWidget {
  const _BankRegistrationView();

  @override
  State<_BankRegistrationView> createState() => _BankRegistrationViewState();
}

class _BankRegistrationViewState extends State<_BankRegistrationView> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _ifscController = TextEditingController();
  final _accountNumberFocusNode = FocusNode();
  final _ifscFocusNode = FocusNode();

  @override
  void dispose() {
    _accountNumberController.dispose();
    _ifscController.dispose();
    _accountNumberFocusNode.dispose();
    _ifscFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bank Registration'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<BankRegistrationCubit, BankRegistrationState>(
        listener: (context, state) {
          if (state is BankRegistrationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorRed,
              ),
            );
          }

          if (state is BankRegistrationPennyDropSuccess) {
            // Fixed message - removed "and debited"
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    const Text('Account verification successful, ₹1 credited.'),
                backgroundColor: AppTheme.successGreen,
              ),
            );
          }

          if (state is BankRegistrationPennyDropFailed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorRed,
                action: state.canRetry
                    ? SnackBarAction(
                        label: 'Retry',
                        onPressed: () {
                          context
                              .read<BankRegistrationCubit>()
                              .retryPennyDrop();
                        },
                      )
                    : null,
              ),
            );
          }

          if (state is BankRegistrationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.successGreen,
              ),
            );

            // Navigate to Basic Details Screen
            _navigateToBasicDetails(context, state.updatedLead);
          }
        },
        builder: (context, state) {
          if (state is BankRegistrationInitial ||
              state is BankRegistrationLoading) {
            return const _LoadingView();
          }

          if (state is BankRegistrationReady) {
            return _BankRegistrationForm(
              state: state,
              formKey: _formKey,
              accountNumberController: _accountNumberController,
              ifscController: _ifscController,
              accountNumberFocusNode: _accountNumberFocusNode,
              ifscFocusNode: _ifscFocusNode,
            );
          }

          if (state is BankRegistrationPennyDropInProgress) {
            return _PennyDropProgressView(state: state);
          }

          return const _LoadingView();
        },
      ),
    );
  }

  /// Navigate to Basic Details Screen
  void _navigateToBasicDetails(BuildContext context, ClientLead updatedLead) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => BasicDetailsScreen(
          clientLead: updatedLead,
          mobileNumber: updatedLead.mobileNumber,
          relationshipType: updatedLead.relationshipType,
          email: updatedLead.emailAddress ?? '',
        ),
      ),
    );
  }
}

// =================
// LOADING VIEW
// =================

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
          Text('Initializing bank registration...'),
        ],
      ),
    );
  }
}

// =================
// PENNY DROP PROGRESS VIEW
// =================

class _PennyDropProgressView extends StatelessWidget {
  final BankRegistrationPennyDropInProgress state;

  const _PennyDropProgressView({required this.state});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.account_balance,
                    size: 48,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Penny Drop Verification',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryBlue,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Attempt ${state.attemptNumber}/3',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Verifying bank account details...',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Account: ${_maskAccountNumber(state.accountNumber)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  Text(
                    'IFSC: ${state.ifscCode}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

  String _maskAccountNumber(String accountNumber) {
    if (accountNumber.length > 4) {
      final lastFour = accountNumber.substring(accountNumber.length - 4);
      final masked = 'X' * (accountNumber.length - 4);
      return '$masked$lastFour';
    }
    return accountNumber;
  }
}

// =================
// MAIN BANK REGISTRATION FORM
// =================

class _BankRegistrationForm extends StatelessWidget {
  final BankRegistrationReady state;
  final GlobalKey<FormState> formKey;
  final TextEditingController accountNumberController;
  final TextEditingController ifscController;
  final FocusNode accountNumberFocusNode;
  final FocusNode ifscFocusNode;

  const _BankRegistrationForm({
    required this.state,
    required this.formKey,
    required this.accountNumberController,
    required this.ifscController,
    required this.accountNumberFocusNode,
    required this.ifscFocusNode,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Client Information Card
            _buildClientInfoCard(context),
            const SizedBox(height: 20),

            // Bank Account Information
            _buildBankAccountSection(context),
            const SizedBox(height: 20),

            // IFSC Code Section
            _buildIfscSection(context),
            const SizedBox(height: 20),

            // Bank Details Display
            if (state.ifscDetails != null && state.ifscDetails!.isValid)
              _buildBankDetailsCard(context),

            // Penny Drop Section
            if (state.isAccountNumberValid && state.isIfscValid)
              _buildPennyDropSection(context),

            // Settlement Frequency Section
            if (state.isPennyDropSuccessful || state.isPennyDropFailed)
              _buildSettlementFrequencySection(context),

            const SizedBox(height: 20),

            // Action Buttons
            _buildActionButtons(context),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfoCard(BuildContext context) {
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
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mobile Number',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        state.formattedMobileNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Full Name',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        state.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PAN Number',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        state.panNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Relationship',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        state.relationshipType.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankAccountSection(BuildContext context) {
    // Check if account verification is complete
    final bool isAccountVerified = state.isPennyDropSuccessful;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_wallet, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Bank Account Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: accountNumberController,
              focusNode: accountNumberFocusNode,
              enabled: !isAccountVerified, // FIXED: Disable after verification
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(18),
              ],
              decoration: InputDecoration(
                labelText: 'Bank Account Number',
                hintText: isAccountVerified
                    ? 'Account verified and locked'
                    : 'Enter your bank account number',
                prefixIcon: const Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: state.isAccountNumberValid
                        ? AppTheme.successGreen
                        : (state.accountNumberError != null &&
                                state.accountNumberError!.isNotEmpty)
                            ? AppTheme.errorRed
                            : Colors.grey,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: state.isAccountNumberValid
                        ? AppTheme.successGreen
                        : (state.accountNumberError != null &&
                                state.accountNumberError!.isNotEmpty)
                            ? AppTheme.errorRed
                            : Colors.grey.shade300,
                  ),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppTheme.successGreen,
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: state.isAccountNumberValid
                        ? AppTheme.successGreen
                        : (state.accountNumberError != null &&
                                state.accountNumberError!.isNotEmpty)
                            ? AppTheme.errorRed
                            : AppTheme.primaryBlue,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppTheme.errorRed,
                    width: 2,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppTheme.errorRed,
                    width: 2,
                  ),
                ),
                errorText: (state.accountNumberError != null &&
                        state.accountNumberError!.isNotEmpty &&
                        !state.isAccountNumberValid &&
                        !isAccountVerified)
                    ? state.accountNumberError
                    : null,
                suffixIcon: isAccountVerified || state.isAccountNumberValid
                    ? Icon(Icons.check_circle, color: AppTheme.successGreen)
                    : null,
              ),
              onChanged: isAccountVerified
                  ? null
                  : (value) {
                      context
                          .read<BankRegistrationCubit>()
                          .validateAccountNumber(value);
                    },
              validator: (value) {
                if (!isAccountVerified && (value == null || value.isEmpty)) {
                  return 'Account number is required';
                }
                return null;
              },
            ),
            if (isAccountVerified) ...[
              const SizedBox(height: 8),
              Text(
                '✓ Account verified and locked for security',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.successGreen,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIfscSection(BuildContext context) {
    // Check if IFSC verification is complete
    final bool isIfscVerified = state.isPennyDropSuccessful;

    return Card(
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
                  'IFSC Code',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: ifscController,
              focusNode: ifscFocusNode,
              enabled: !isIfscVerified, // FIXED: Disable after verification
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                LengthLimitingTextInputFormatter(11),
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
              ],
              decoration: InputDecoration(
                labelText: 'IFSC Code',
                hintText: isIfscVerified
                    ? 'IFSC verified and locked'
                    : 'Enter 11-character IFSC code',
                prefixIcon: const Icon(Icons.business),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: state.isIfscValid
                        ? AppTheme.successGreen
                        : (state.ifscError != null &&
                                state.ifscError!.isNotEmpty)
                            ? AppTheme.errorRed
                            : Colors.grey,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: state.isIfscValid
                        ? AppTheme.successGreen
                        : (state.ifscError != null &&
                                state.ifscError!.isNotEmpty)
                            ? AppTheme.errorRed
                            : Colors.grey.shade300,
                  ),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppTheme.successGreen,
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: state.isIfscValid
                        ? AppTheme.successGreen
                        : (state.ifscError != null &&
                                state.ifscError!.isNotEmpty)
                            ? AppTheme.errorRed
                            : AppTheme.primaryBlue,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppTheme.errorRed,
                    width: 2,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppTheme.errorRed,
                    width: 2,
                  ),
                ),
                errorText: (state.ifscError != null &&
                        state.ifscError!.isNotEmpty &&
                        !state.isIfscValid &&
                        !isIfscVerified)
                    ? state.ifscError
                    : null,
                suffixIcon: state.isIfscLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : (isIfscVerified || state.isIfscValid)
                        ? Icon(Icons.check_circle, color: AppTheme.successGreen)
                        : null,
              ),
              onChanged: isIfscVerified
                  ? null
                  : (value) {
                      if (value.length == 11) {
                        context
                            .read<BankRegistrationCubit>()
                            .validateIfscCode(value.toUpperCase());
                      }
                    },
              validator: (value) {
                if (!isIfscVerified && (value == null || value.isEmpty)) {
                  return 'IFSC code is required';
                }
                if (!isIfscVerified && value!.length != 11) {
                  return 'IFSC code must be exactly 11 characters';
                }
                return null;
              },
            ),
            if (isIfscVerified) ...[
              const SizedBox(height: 8),
              Text(
                '✓ IFSC verified and locked for security',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.successGreen,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBankDetailsCard(BuildContext context) {
    final ifscDetails = state.ifscDetails!;

    return Card(
      color: AppTheme.successGreen.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified, color: AppTheme.successGreen),
                const SizedBox(width: 8),
                Text(
                  'Bank Details Verified',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.successGreen,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bank Name',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        ifscDetails.bankName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Branch',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        ifscDetails.branchName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (ifscDetails.city != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'City',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          ifscDetails.city!,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (ifscDetails.state != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'State',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            ifscDetails.state!,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPennyDropSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified_user, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Account Verification',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'We need to verify your bank account details through a penny drop process.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (state.pennyDropStatus == PennyDropStatus.pending) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<BankRegistrationCubit>().performPennyDrop(
                          accountNumberController.text,
                          ifscController.text.toUpperCase(),
                        );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Account Verification'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
            if (state.isPennyDropSuccessful) ...[
              Container(
                width: double.infinity,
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verification Successful',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.successGreen,
                            ),
                          ),
                          // FIXED: Remove "and debited" from display
                          Text(
                            'Account verification successful, ₹1 credited.',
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
            ],
            if (state.isPennyDropFailed) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.errorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error, color: AppTheme.errorRed),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Verification Failed',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.errorRed,
                                ),
                              ),
                              if (state.pennyDropMessage != null)
                                Text(
                                  state.pennyDropMessage!,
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
                    if (state.canRetryPennyDrop) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context
                                .read<BankRegistrationCubit>()
                                .retryPennyDrop();
                          },
                          icon: const Icon(Icons.refresh),
                          label: Text('Retry (${state.pennyDropAttempts}/3)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.warningOrange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      Text(
                        'Maximum attempts reached. Please upload a cancelled cheque in the next section.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSettlementFrequencySection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Running A/c Settlement Frequency',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  ' *',
                  style: TextStyle(color: AppTheme.errorRed),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Select how frequently you want to settle your trading account balance.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 16),
            ...SettlementFrequency.values.map((frequency) {
              return RadioListTile<SettlementFrequency>(
                value: frequency,
                groupValue: state.selectedSettlementFrequency,
                onChanged: (value) {
                  if (value != null) {
                    context
                        .read<BankRegistrationCubit>()
                        .updateSettlementFrequency(value);
                  }
                },
                title: Text(frequency.displayName),
                subtitle: Text(_getSettlementDescription(frequency)),
                activeColor: AppTheme.primaryBlue,
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: state.isFormReady && !state.isSubmitting
                ? () {
                    if (formKey.currentState?.validate() ?? false) {
                      context
                          .read<BankRegistrationCubit>()
                          .submitBankRegistration();
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: state.isSubmitting
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('Saving Bank Registration...'),
                    ],
                  )
                : const Text('Proceed to Basic Details'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Back to Previous Step'),
          ),
        ),
      ],
    );
  }

  String _getSettlementDescription(SettlementFrequency frequency) {
    switch (frequency) {
      case SettlementFrequency.quarterly:
        return 'Settlement every 3 months (Recommended for most traders)';
      case SettlementFrequency.monthly:
        return 'Settlement every month (For active traders)';
      case SettlementFrequency.billToBill:
        return 'Settlement on each transaction (For high-frequency traders)';
    }
  }
}
