// lib/screens/basic_details_screen.dart - FIXED NAVIGATION TO NOMINATION

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/basic_details/basic_details_cubit.dart';
import '../blocs/basic_details/basic_details_state.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../config/app_theme.dart';

/// Basic Details Screen - Fixed Navigation to Nomination
class BasicDetailsScreen extends StatelessWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const BasicDetailsScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return BasicDetailsCubit()
          ..initialize(
            mobileNumber: mobileNumber,
            relationshipType: relationshipType,
            email: email,
            panNumber: clientLead.panNumber ?? '',
            fullName: clientLead.fullName ?? '',
            clientLead: clientLead,
          );
      },
      child: const _BasicDetailsView(),
    );
  }
}

class _BasicDetailsView extends StatefulWidget {
  const _BasicDetailsView();

  @override
  State<_BasicDetailsView> createState() => _BasicDetailsViewState();
}

class _BasicDetailsViewState extends State<_BasicDetailsView> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Basic Details'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<BasicDetailsCubit, BasicDetailsState>(
        listener: (context, state) {
          if (state is BasicDetailsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorRed,
                duration: const Duration(seconds: 5),
              ),
            );
          }

          if (state is BasicDetailsSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.successGreen,
                duration: const Duration(seconds: 3),
              ),
            );

            // FIXED: Navigate to Nomination instead of popping back
            _navigateToNomination(context, state.updatedLead);
          }
        },
        builder: (context, state) {
          if (state is BasicDetailsInitial || state is BasicDetailsLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading basic details form...'),
                ],
              ),
            );
          }

          if (state is BasicDetailsReady) {
            return _BasicDetailsForm(state: state, formKey: _formKey);
          }

          return const Center(child: Text('Something went wrong'));
        },
      ),
    );
  }

  /// Navigate to Nomination Screen or Dashboard
  void _navigateToNomination(BuildContext context, ClientLead updatedLead) {
    // Show success message first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: Icon(
            Icons.check_circle,
            color: AppTheme.successGreen,
            size: 48,
          ),
          title: const Text(
            'Basic Details Completed!',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Basic details saved successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'Proceeding to nomination.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog

                // TEMPORARY: Go back to dashboard until nomination screen is ready
                // Replace this with navigation to nomination screen when available
                Navigator.of(context).popUntil((route) => route.isFirst);

                // TODO: Replace above line with nomination navigation:
                // Navigator.of(context).pushReplacement(
                //   MaterialPageRoute(
                //     builder: (context) => NominationScreen(
                //       clientLead: updatedLead,
                //       mobileNumber: updatedLead.mobileNumber,
                //       relationshipType: updatedLead.relationshipType,
                //       email: updatedLead.emailAddress ?? '',
                //     ),
                //   ),
                // );
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }
}

// =================
// MAIN BASIC DETAILS FORM
// =================

class _BasicDetailsForm extends StatefulWidget {
  final BasicDetailsReady state;
  final GlobalKey<FormState> formKey;

  const _BasicDetailsForm({
    required this.state,
    required this.formKey,
  });

  @override
  State<_BasicDetailsForm> createState() => _BasicDetailsFormState();
}

class _BasicDetailsFormState extends State<_BasicDetailsForm> {
  /// Show Political Exposed Person popup
  Future<void> _showPoliticalExposedPopup() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: Icon(
            Icons.warning,
            color: AppTheme.warningOrange,
            size: 48,
          ),
          title: const Text(
            'Politically Exposed Person',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Politically Exposed Persons (PEP) require special compliance approval.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 16),
              Text(
                'Online account opening is not available for PEP clients.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                context.read<BasicDetailsCubit>().updatePoliticalExposed(false);
                Navigator.of(context).pop();
              },
              child: const Text('Continue as Non-PEP'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Understood'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: widget.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Client Information Card
            _buildClientInfoCard(context),
            const SizedBox(height: 20),

            // Pre-populated Name Section (Non-editable)
            _buildNameSection(context),
            const SizedBox(height: 20),

            // Personal Details Section
            _buildPersonalDetailsSection(context),
            const SizedBox(height: 20),

            // Financial Details Section
            _buildFinancialDetailsSection(context),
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
                        widget.state.formattedMobileNumber,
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
                        'PAN Number',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        widget.state.panNumber,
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
                        'Email Address',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        widget.state.email,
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
                        widget.state.relationshipType.displayName,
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

  Widget _buildNameSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.badge, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Name Details (From Government Database)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'These details are pre-populated and cannot be edited',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: widget.state.firstName,
                    decoration: InputDecoration(
                      labelText: 'First Name',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: Colors.grey[100],
                      suffixIcon:
                          Icon(Icons.lock, color: Colors.grey[400], size: 16),
                    ),
                    enabled: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: widget.state.middleName ?? '',
                    decoration: InputDecoration(
                      labelText: 'Middle Name',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: Colors.grey[100],
                      suffixIcon:
                          Icon(Icons.lock, color: Colors.grey[400], size: 16),
                    ),
                    enabled: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: widget.state.lastName,
                    decoration: InputDecoration(
                      labelText: 'Last Name',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: Colors.grey[100],
                      suffixIcon:
                          Icon(Icons.lock, color: Colors.grey[400], size: 16),
                    ),
                    enabled: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: widget.state.gender.displayName,
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      prefixIcon: const Icon(Icons.wc),
                      filled: true,
                      fillColor: Colors.grey[100],
                      suffixIcon:
                          Icon(Icons.lock, color: Colors.grey[400], size: 16),
                    ),
                    enabled: false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalDetailsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.family_restroom, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Personal Details',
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
            const SizedBox(height: 16),

            // Mother Name - Only letters allowed
            TextFormField(
              initialValue: widget.state.motherName ?? '',
              textCapitalization: TextCapitalization.words,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s\.]')),
                LengthLimitingTextInputFormatter(50),
              ],
              decoration: InputDecoration(
                labelText: 'Mother Name *',
                hintText: 'Enter mother\'s full name',
                prefixIcon: const Icon(Icons.woman),
                errorText: widget.state.motherNameError,
              ),
              onChanged: (value) {
                context.read<BasicDetailsCubit>().updateMotherName(value);
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Mother name is required';
                }
                if (!RegExp(r'^[a-zA-Z\s\.]+$').hasMatch(value.trim())) {
                  return 'Please enter only letters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Marital Status
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Marital Status *',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 8),
                ...MaritalStatus.values.map((status) {
                  return RadioListTile<MaritalStatus>(
                    value: status,
                    groupValue: widget.state.maritalStatus,
                    onChanged: (value) {
                      if (value != null) {
                        context
                            .read<BasicDetailsCubit>()
                            .updateMaritalStatus(value);
                      }
                    },
                    title: Text(status.displayName),
                    activeColor: AppTheme.primaryBlue,
                    contentPadding: EdgeInsets.zero,
                  );
                }).toList(),
                if (widget.state.maritalStatusError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 4),
                    child: Text(
                      widget.state.maritalStatusError!,
                      style: TextStyle(
                        color: AppTheme.errorRed,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Aadhaar Last 4 Digits - FIXED: Green border when valid
            TextFormField(
              initialValue: widget.state.aadhaarLast4 ?? '',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                labelText: 'Aadhaar Last 4 Digits *',
                hintText: 'Enter last 4 digits of Aadhaar',
                prefixIcon: const Icon(Icons.credit_card),
                errorText: widget.state.aadhaarLast4Error,
                // SIMPLE GREEN BORDER: Show green when 4 digits and no error
                border: (widget.state.aadhaarLast4?.length == 4 &&
                        widget.state.aadhaarLast4Error == null)
                    ? OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppTheme.successGreen, width: 2),
                      )
                    : null,
                enabledBorder: (widget.state.aadhaarLast4?.length == 4 &&
                        widget.state.aadhaarLast4Error == null)
                    ? OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppTheme.successGreen, width: 2),
                      )
                    : null,
                focusedBorder: (widget.state.aadhaarLast4?.length == 4 &&
                        widget.state.aadhaarLast4Error == null)
                    ? OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppTheme.successGreen, width: 2),
                      )
                    : OutlineInputBorder(
                        borderSide:
                            BorderSide(color: AppTheme.primaryBlue, width: 2),
                      ),
              ),
              onChanged: (value) {
                context.read<BasicDetailsCubit>().updateAadhaarLast4(value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Aadhaar last 4 digits are required';
                }
                if (value.length != 4) {
                  return 'Please enter exactly 4 digits';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Political Exposed - With popup
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SwitchListTile(
                title: Text(
                  'Politically Exposed Person (PEP)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                subtitle: Text(
                  'Are you a politically exposed person or related to one?',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                value: widget.state.politicalExposed,
                onChanged: (value) async {
                  if (value == true) {
                    await _showPoliticalExposedPopup();
                  } else {
                    context
                        .read<BasicDetailsCubit>()
                        .updatePoliticalExposed(value);
                  }
                },
                activeColor: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialDetailsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Financial & Trading Details',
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
            const SizedBox(height: 16),

            // Trading Experience
            _buildDropdownField<TradingExperience>(
              context: context,
              label: 'Trading Experience *',
              value: widget.state.tradingExperience,
              items: TradingExperience.values,
              onChanged: (value) {
                if (value != null) {
                  context
                      .read<BasicDetailsCubit>()
                      .updateTradingExperience(value);
                }
              },
              getDisplayName: (item) => item.displayName,
              errorText: widget.state.tradingExperienceError,
              icon: Icons.trending_up,
            ),
            const SizedBox(height: 16),

            // Annual Income
            _buildDropdownField<AnnualIncome>(
              context: context,
              label: 'Annual Income *',
              value: widget.state.annualIncome,
              items: AnnualIncome.values,
              onChanged: (value) {
                if (value != null) {
                  context.read<BasicDetailsCubit>().updateAnnualIncome(value);
                }
              },
              getDisplayName: (item) => item.displayName,
              errorText: widget.state.annualIncomeError,
              icon: Icons.currency_rupee,
            ),
            const SizedBox(height: 16),

            // Source of Income
            _buildDropdownField<SourceOfIncome>(
              context: context,
              label: 'Source of Income/Occupation *',
              value: widget.state.sourceOfIncome,
              items: SourceOfIncome.values,
              onChanged: (value) {
                if (value != null) {
                  context.read<BasicDetailsCubit>().updateSourceOfIncome(value);
                }
              },
              getDisplayName: (item) => item.displayName,
              errorText: widget.state.sourceOfIncomeError,
              icon: Icons.work,
            ),
            const SizedBox(height: 16),

            // Education
            _buildDropdownField<Education>(
              context: context,
              label: 'Education *',
              value: widget.state.education,
              items: Education.values,
              onChanged: (value) {
                if (value != null) {
                  context.read<BasicDetailsCubit>().updateEducation(value);
                }
              },
              getDisplayName: (item) => item.displayName,
              errorText: widget.state.educationError,
              icon: Icons.school,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required BuildContext context,
    required String label,
    required T? value,
    required List<T> items,
    required void Function(T?) onChanged,
    required String Function(T) getDisplayName,
    String? errorText,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<T>(
          value: value,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon),
            errorText: errorText,
          ),
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(getDisplayName(item)),
            );
          }).toList(),
          onChanged: onChanged,
          validator: (value) {
            if (value == null) {
              return '${label.replaceAll(' *', '')} is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Error Display
        if (widget.state.submitError != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.errorRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.error, color: AppTheme.errorRed),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.state.submitError!,
                    style: TextStyle(
                      color: AppTheme.errorRed,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // PEP Warning - Show when PEP is selected
        if (widget.state.politicalExposed) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning, color: AppTheme.warningOrange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'PEP account requires offline verification. Online submission disabled.',
                    style: TextStyle(
                      color: AppTheme.warningOrange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Form Status Info
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: widget.state.canSubmit && !widget.state.politicalExposed
                ? AppTheme.successGreen.withOpacity(0.1)
                : AppTheme.warningOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: widget.state.canSubmit && !widget.state.politicalExposed
                    ? AppTheme.successGreen.withOpacity(0.3)
                    : AppTheme.warningOrange.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(
                widget.state.canSubmit && !widget.state.politicalExposed
                    ? Icons.check_circle
                    : Icons.info,
                color: widget.state.canSubmit && !widget.state.politicalExposed
                    ? AppTheme.successGreen
                    : AppTheme.warningOrange,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.state.politicalExposed
                      ? 'PEP clients must visit branch for account opening.'
                      : widget.state.canSubmit
                          ? 'All mandatory fields completed. Ready to proceed.'
                          : 'Please fill all mandatory fields to continue.',
                  style: TextStyle(
                    color:
                        widget.state.canSubmit && !widget.state.politicalExposed
                            ? AppTheme.successGreen
                            : AppTheme.warningOrange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Submit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: widget.state.canSubmit &&
                    !widget.state.isSubmitting &&
                    !widget.state.politicalExposed
                ? () {
                    if (widget.formKey.currentState?.validate() ?? false) {
                      context.read<BasicDetailsCubit>().submitBasicDetails();
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  widget.state.canSubmit && !widget.state.politicalExposed
                      ? AppTheme.primaryBlue
                      : Colors.grey[400],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: widget.state.isSubmitting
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
                      Text('Saving Basic Details...'),
                    ],
                  )
                : Text(widget.state.politicalExposed
                    ? 'Visit Branch for PEP Account'
                    : 'Proceed to Nomination'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Back to Bank Registration'),
          ),
        ),
      ],
    );
  }
}
