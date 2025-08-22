// lib/screens/nominee_registration_screen.dart - FIXED: Navigate to Segment Selection after completion

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/nominee_model.dart';
import '../blocs/nominee_registration/nominee_registration_cubit.dart';
import '../blocs/nominee_registration/nominee_registration_state.dart';
import '../services/supabase_service.dart';
import '../services/pan_validation_service.dart';
import '../config/app_theme.dart';
import 'segment_selection_screen.dart'; // ADDED: Import for navigation

/// Nominee Registration Screen
class NomineeRegistrationScreen extends StatelessWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const NomineeRegistrationScreen({
    super.key,
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NomineeRegistrationCubit(
        supabaseService: SupabaseService(),
        panValidationService: PanValidationService(),
        clientLead: clientLead,
      )..startEditing(),
      child: _NomineeRegistrationView(
        clientLead: clientLead,
        mobileNumber: mobileNumber,
        relationshipType: relationshipType,
        email: email,
      ),
    );
  }
}

class _NomineeRegistrationView extends StatefulWidget {
  final ClientLead clientLead;
  final String mobileNumber;
  final RelationshipType relationshipType;
  final String email;

  const _NomineeRegistrationView({
    required this.clientLead,
    required this.mobileNumber,
    required this.relationshipType,
    required this.email,
  });

  @override
  State<_NomineeRegistrationView> createState() =>
      _NomineeRegistrationViewState();
}

class _NomineeRegistrationViewState extends State<_NomineeRegistrationView> {
  final PageController _pageController = PageController();
  final Map<String, TextEditingController> _controllers = {};

  // Controllers for empowered nominee selection
  final TextEditingController _empoweredPercentageController =
      TextEditingController();
  final TextEditingController _empoweredAmountController =
      TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _empoweredPercentageController.dispose();
    _empoweredAmountController.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nominee Registration'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<NomineeRegistrationCubit, NomineeRegistrationState>(
        listener: (context, state) {
          if (state is NomineeRegistrationCompleted) {
            // FIXED: Navigate to segment selection instead of dashboard
            _showSuccessDialog(context, state.message, () async {
              final result = await Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => SegmentSelectionScreen(
                    clientLead:
                        widget.clientLead, // FIXED: Use widget.clientLead
                    mobileNumber: widget.mobileNumber,
                    relationshipType: widget.relationshipType,
                    email: widget.email,
                  ),
                ),
              );

              // If segment selection returns true, pop back to dashboard
              if (result == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            });
          } else if (state is NomineeRegistrationError) {
            _showErrorDialog(context, state.message);
          } else if (state is NomineeRegistrationPanValidated) {
            // Auto-update nominee from PAN validation
            context
                .read<NomineeRegistrationCubit>()
                .updateNomineeFromPanValidation(
                  panNumber: state.panNumber,
                  fullName: state.fullName,
                  dateOfBirth: state.dateOfBirth,
                  isMinor: state.isMinor,
                  isGuardian: state.isGuardianPan,
                );
          } else if (state is NomineeRegistrationEmpoweredSelection) {
            // Update empowered selection controllers
            _updateEmpoweredControllers(state);
          }
        },
        builder: (context, state) {
          if (state is NomineeRegistrationInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is NomineeRegistrationEditing ||
              state is NomineeRegistrationPanValidating ||
              state is NomineeRegistrationPanValidated ||
              state is NomineeRegistrationPanValidationError ||
              state is NomineeRegistrationSaving) {
            return _buildEditingView(context, state);
          }

          // Handle empowered nominee selection state
          if (state is NomineeRegistrationEmpoweredSelection) {
            return _buildEmpoweredSelectionView(context, state);
          }

          return const Center(child: Text('Unknown state'));
        },
      ),
    );
  }

  Widget _buildEditingView(
      BuildContext context, NomineeRegistrationState state) {
    late List<Nominee> nominees;
    late int currentIndex;
    late ClientLead clientLead;
    late Map<String, String> validationErrors;
    late double totalSharePercentage;
    late bool isFormValid;

    if (state is NomineeRegistrationEditing) {
      nominees = state.nominees;
      currentIndex = state.currentNomineeIndex;
      clientLead = state.clientLead;
      validationErrors = state.validationErrors;
      totalSharePercentage = state.totalSharePercentage;
      isFormValid = state.isFormValid;
    } else if (state is NomineeRegistrationPanValidating) {
      nominees = state.nominees;
      currentIndex = state.currentNomineeIndex;
      clientLead = state.clientLead;
      validationErrors = {};
      totalSharePercentage = _calculateTotalShare(nominees);
      isFormValid = false;
    } else if (state is NomineeRegistrationPanValidated) {
      nominees = state.nominees;
      currentIndex = state.currentNomineeIndex;
      clientLead = state.clientLead;
      validationErrors = {};
      totalSharePercentage = _calculateTotalShare(nominees);
      isFormValid = false;
    } else if (state is NomineeRegistrationPanValidationError) {
      nominees = state.nominees;
      currentIndex = state.currentNomineeIndex;
      clientLead = state.clientLead;
      validationErrors = {};
      totalSharePercentage = _calculateTotalShare(nominees);
      isFormValid = false;
    } else if (state is NomineeRegistrationSaving) {
      nominees = state.nominees;
      currentIndex = 0;
      clientLead = state.clientLead;
      validationErrors = {};
      totalSharePercentage = _calculateTotalShare(nominees);
      isFormValid = true;
    } else {
      return const Center(child: Text('Error: Invalid state'));
    }

    final isProcessing = state is NomineeRegistrationSaving;

    return Column(
      children: [
        // Header with nominee tabs
        _buildNomineeHeader(
            context, nominees, currentIndex, totalSharePercentage),

        // Nominee form
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: nominees.length,
            onPageChanged: (index) {
              context.read<NomineeRegistrationCubit>().switchToNominee(index);
            },
            itemBuilder: (context, index) {
              return _buildNomineeForm(
                  context, nominees[index], index, state, validationErrors);
            },
          ),
        ),

        // Bottom action buttons
        _buildBottomActions(
            context, nominees, totalSharePercentage, isFormValid, isProcessing),
      ],
    );
  }

  // Build empowered nominee selection view with corrected business rules
  Widget _buildEmpoweredSelectionView(
      BuildContext context, NomineeRegistrationEmpoweredSelection state) {
    // Get eligible nominees (major nominees only)
    final eligibleNominees =
        state.nominees.where((nominee) => nominee.canBeEmpowered).toList();
    final isAutoSelected = eligibleNominees.length == 1;

    return Column(
      children: [
        // Header
        Container(
          color: Colors.grey[50],
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.verified_user, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Empowered Nominee Selection (Mandatory)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isAutoSelected
                    ? 'Only one major nominee found - automatically selected as empowered nominee'
                    : 'Select one major nominee as empowered nominee with percentage or amount',
                style: TextStyle(
                  fontSize: 14,
                  color:
                      isAutoSelected ? AppTheme.successGreen : Colors.grey[600],
                  fontWeight:
                      isAutoSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),

        // Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Eligible nominees list
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.how_to_vote,
                                color: AppTheme.primaryBlue),
                            const SizedBox(width: 8),
                            Text(
                              isAutoSelected
                                  ? 'Automatically Selected Empowered Nominee'
                                  : 'Select Empowered Nominee',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (!isAutoSelected) ...[
                          Text(
                            'Choose one major nominee to be empowered:',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Nominee selection list
                        ...eligibleNominees.map((nominee) {
                          final isSelected =
                              state.selectedEmpoweredNomineeId == nominee.id;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: isAutoSelected
                                ? Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppTheme.successGreen
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: AppTheme.successGreen),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.check_circle,
                                            color: AppTheme.successGreen),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                nominee.fullName,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 16),
                                              ),
                                              Text('PAN: ${nominee.panNumber}'),
                                              Text(
                                                  'Relationship: ${nominee.relationshipWithApplicant.displayName}'),
                                              Text(
                                                  'Share: ${nominee.sharePercentage.toStringAsFixed(1)}%'),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppTheme.successGreen,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Text(
                                            'AUTO SELECTED',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : RadioListTile<String>(
                                    title: Text(
                                      nominee.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('PAN: ${nominee.panNumber}'),
                                        Text(
                                            'Relationship: ${nominee.relationshipWithApplicant.displayName}'),
                                        Text(
                                            'Share: ${nominee.sharePercentage.toStringAsFixed(1)}%'),
                                      ],
                                    ),
                                    value: nominee.id,
                                    groupValue:
                                        state.selectedEmpoweredNomineeId,
                                    onChanged: (value) {
                                      if (value != null) {
                                        context
                                            .read<NomineeRegistrationCubit>()
                                            .selectEmpoweredNominee(value);
                                      }
                                    },
                                    activeColor: AppTheme.primaryBlue,
                                    tileColor: isSelected
                                        ? AppTheme.primaryBlue.withOpacity(0.1)
                                        : null,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppTheme.primaryBlue
                                            : Colors.grey[300]!,
                                      ),
                                    ),
                                  ),
                          );
                        }).toList(),

                        if (state.validationErrors
                            .containsKey('nominee_selection')) ...[
                          const SizedBox(height: 8),
                          Text(
                            state.validationErrors['nominee_selection']!,
                            style: TextStyle(
                              color: AppTheme.errorRed,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Empowered nominee details
                if (state.selectedEmpoweredNomineeId != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.settings, color: AppTheme.primaryBlue),
                              const SizedBox(width: 8),
                              Text(
                                'Empowered Nominee Details',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Either percentage OR amount info
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.warningOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color:
                                      AppTheme.warningOrange.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info,
                                    color: AppTheme.warningOrange, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Enter either percentage OR amount (both not required)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.warningOrange,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Empowered percentage
                          TextFormField(
                            controller: _empoweredPercentageController,
                            decoration: InputDecoration(
                              labelText: 'Empowered Nominee Percentage',
                              hintText:
                                  'Enter percentage (1-100) OR leave blank',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              prefixIcon: const Icon(Icons.percent),
                              suffixText: '%',
                              errorText: state
                                  .validationErrors['empowered_percentage'],
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            onChanged: (value) {
                              final percentage = double.tryParse(value) ?? 0.0;
                              context
                                  .read<NomineeRegistrationCubit>()
                                  .updateEmpoweredPercentage(percentage);
                            },
                          ),
                          const SizedBox(height: 16),

                          // Empowered amount
                          TextFormField(
                            controller: _empoweredAmountController,
                            decoration: InputDecoration(
                              labelText: 'Empowered Amount (Rs)',
                              hintText: 'Enter amount in rupees OR leave blank',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              prefixIcon: const Icon(Icons.currency_rupee),
                              prefixText: '₹ ',
                              errorText:
                                  state.validationErrors['empowered_amount'],
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            onChanged: (value) {
                              final amount = double.tryParse(value) ?? 0.0;
                              context
                                  .read<NomineeRegistrationCubit>()
                                  .updateEmpoweredAmount(amount);
                            },
                          ),

                          // Show validation error for either percentage OR amount
                          if (state.validationErrors
                              .containsKey('empowered_fields')) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.errorRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                state.validationErrors['empowered_fields']!,
                                style: TextStyle(
                                  color: AppTheme.errorRed,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 16),

                          // Info box
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppTheme.primaryBlue.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info,
                                    color: AppTheme.primaryBlue, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'The empowered nominee will have authority to operate the account with the specified percentage or amount limits.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Bottom actions without skip option
        _buildEmpoweredSelectionActions(context, state),
      ],
    );
  }

  // Build empowered selection bottom actions - mandatory save
  Widget _buildEmpoweredSelectionActions(
      BuildContext context, NomineeRegistrationEmpoweredSelection state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: state.isEmpoweredFormValid
              ? () => context.read<NomineeRegistrationCubit>().saveNominees()
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey[300],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Save Nominees with Empowered Nominee',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNomineeHeader(BuildContext context, List<Nominee> nominees,
      int currentIndex, double totalSharePercentage) {
    return Container(
      color: Colors.grey[50],
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Nominee tabs
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: nominees.asMap().entries.map((entry) {
                      final index = entry.key;
                      final nominee = entry.value;
                      final isActive = index == currentIndex;

                      return GestureDetector(
                        onTap: () {
                          _pageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                isActive ? AppTheme.primaryBlue : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isActive
                                  ? AppTheme.primaryBlue
                                  : Colors.grey[300]!,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Nominee ${index + 1}',
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.white
                                      : Colors.grey[700],
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                              if (nominee.fullName.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.check_circle,
                                  size: 14,
                                  color: isActive
                                      ? Colors.white
                                      : AppTheme.successGreen,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Add/Remove nominee buttons
              if (nominees.length < 3)
                IconButton(
                  onPressed: () =>
                      context.read<NomineeRegistrationCubit>().addNominee(),
                  icon: Icon(Icons.add_circle, color: AppTheme.successGreen),
                  tooltip: 'Add Nominee',
                ),
              if (nominees.length > 1)
                IconButton(
                  onPressed: () => context
                      .read<NomineeRegistrationCubit>()
                      .removeNominee(currentIndex),
                  icon: Icon(Icons.remove_circle, color: AppTheme.errorRed),
                  tooltip: 'Remove Nominee',
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Share percentage summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: totalSharePercentage > 100
                  ? AppTheme.errorRed.withOpacity(0.1)
                  : AppTheme.successGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: totalSharePercentage > 100
                    ? AppTheme.errorRed
                    : AppTheme.successGreen,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Share Percentage:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  '${totalSharePercentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: totalSharePercentage > 100
                        ? AppTheme.errorRed
                        : AppTheme.successGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNomineeForm(BuildContext context, Nominee nominee, int index,
      NomineeRegistrationState state, Map<String, String> validationErrors) {
    // Initialize controllers for this nominee
    _initializeControllersForNominee(index, nominee);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nominee title
          Text(
            'Nominee ${index + 1} Details',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryBlue,
                ),
          ),
          const SizedBox(height: 20),

          // PAN section
          _buildPanSection(context, nominee, index, state),
          const SizedBox(height: 20),

          // Personal details (only show if PAN is validated)
          if (nominee.panNumber.isNotEmpty && nominee.fullName.isNotEmpty) ...[
            _buildPersonalDetailsSection(context, nominee, index),
            const SizedBox(height: 20),

            // Contact details
            _buildContactDetailsSection(
                context, nominee, index, validationErrors),
            const SizedBox(height: 20),

            // Address section
            _buildAddressSection(context, nominee, index, validationErrors),
            const SizedBox(height: 20),

            // Relationship and share
            _buildRelationshipAndShareSection(
                context, nominee, index, validationErrors),
            const SizedBox(height: 20),

            // Guardian details (if minor)
            if (nominee.isMinor) ...[
              _buildGuardianSection(
                  context, nominee, index, state, validationErrors),
              const SizedBox(height: 20),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildPanSection(BuildContext context, Nominee nominee, int index,
      NomineeRegistrationState state) {
    final isValidating = state is NomineeRegistrationPanValidating &&
        (state).currentNomineeIndex == index &&
        !(state).isGuardianPan;
    final hasError = state is NomineeRegistrationPanValidationError &&
        (state).currentNomineeIndex == index &&
        !(state).isGuardianPan;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.credit_card, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'PAN Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // PAN input
            TextFormField(
              controller: _getController(index, 'pan'),
              decoration: InputDecoration(
                labelText: 'PAN Number',
                hintText: 'Enter nominee PAN (AAAAA9999A)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.credit_card),
                suffixIcon: isValidating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : nominee.panNumber.isNotEmpty
                        ? Icon(Icons.check_circle, color: AppTheme.successGreen)
                        : null,
                errorText: hasError
                    ? (state as NomineeRegistrationPanValidationError)
                        .errorMessage
                    : null,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                LengthLimitingTextInputFormatter(10),
                UpperCaseTextFormatter(),
              ],
              onChanged: (value) {
                if (value.length == 10) {
                  context
                      .read<NomineeRegistrationCubit>()
                      .validatePan(value, isGuardian: false);
                }
              },
              enabled: nominee.fullName.isEmpty, // Disable if already validated
            ),

            if (hasError) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.errorRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: AppTheme.errorRed, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        (state as NomineeRegistrationPanValidationError)
                            .errorMessage,
                        style: TextStyle(
                          color: AppTheme.errorRed,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<NomineeRegistrationCubit>()
                          .resetToEditing(),
                      child: Text('Retry',
                          style: TextStyle(color: AppTheme.errorRed)),
                    ),
                  ],
                ),
              ),
            ],

            // Validated PAN details (read-only)
            if (nominee.panNumber.isNotEmpty &&
                nominee.fullName.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    _buildReadOnlyField(
                        'PAN Number', nominee.panNumber, Icons.credit_card),
                    const SizedBox(height: 8),
                    _buildReadOnlyField(
                        'Full Name', nominee.fullName, Icons.person),
                    const SizedBox(height: 8),
                    _buildReadOnlyField(
                        'Date of Birth', nominee.dateOfBirth, Icons.cake),
                    if (nominee.isMinor) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.warningOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.child_care,
                                color: AppTheme.warningOrange, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'Minor nominee - Guardian details required',
                              style: TextStyle(
                                color: AppTheme.warningOrange,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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

  Widget _buildPersonalDetailsSection(
      BuildContext context, Nominee nominee, int index) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Personal Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Age display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.grey[600], size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Age: ${nominee.age} years',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: nominee.isMinor
                          ? AppTheme.warningOrange
                          : Colors.grey[700],
                    ),
                  ),
                  if (nominee.isMinor) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.warningOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'MINOR',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.warningOrange,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactDetailsSection(BuildContext context, Nominee nominee,
      int index, Map<String, String> validationErrors) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.contact_phone, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Contact Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Mobile number with validation
            TextFormField(
              controller: _getController(index, 'mobile'),
              decoration: InputDecoration(
                labelText: 'Mobile Number *',
                hintText: 'Enter 10-digit mobile number',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.phone),
                prefixText: '+91 ',
                errorText: validationErrors['nominee_${index}_mobile'],
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: (value) {
                context
                    .read<NomineeRegistrationCubit>()
                    .updateNomineeField(index, 'mobileNumber', value);
              },
            ),
            const SizedBox(height: 16),

            // Email address with validation
            TextFormField(
              controller: _getController(index, 'email'),
              decoration: InputDecoration(
                labelText: 'Email Address *',
                hintText: 'Enter email address',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.email),
                errorText: validationErrors['nominee_${index}_email'],
              ),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                context
                    .read<NomineeRegistrationCubit>()
                    .updateNomineeField(index, 'emailAddress', value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressSection(BuildContext context, Nominee nominee, int index,
      Map<String, String> validationErrors) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Address Details',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Same as applicant checkbox
            CheckboxListTile(
              title: const Text('Same as applicant address'),
              subtitle: Text(
                'Use the same address as the account applicant',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              value: nominee.isSameAddressAsApplicant,
              onChanged: (value) {
                context.read<NomineeRegistrationCubit>().updateNomineeField(
                    index, 'isSameAddressAsApplicant', value ?? true);
              },
              activeColor: AppTheme.primaryBlue,
              contentPadding: EdgeInsets.zero,
            ),

            // Address fields (only show if not same as applicant)
            if (!nominee.isSameAddressAsApplicant) ...[
              const SizedBox(height: 16),

              // Address line 1
              TextFormField(
                controller: _getController(index, 'address1'),
                decoration: InputDecoration(
                  labelText: 'Address Line 1 *',
                  hintText: 'Enter address line 1',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.home),
                  errorText: validationErrors['nominee_${index}_address1'],
                ),
                onChanged: (value) {
                  final newAddress =
                      nominee.address.copyWith(addressLine1: value);
                  context
                      .read<NomineeRegistrationCubit>()
                      .updateNomineeField(index, 'address', newAddress);
                },
              ),
              const SizedBox(height: 16),

              // Address line 2
              TextFormField(
                controller: _getController(index, 'address2'),
                decoration: InputDecoration(
                  labelText: 'Address Line 2 (Optional)',
                  hintText: 'Enter address line 2',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.location_city),
                ),
                onChanged: (value) {
                  final newAddress =
                      nominee.address.copyWith(addressLine2: value);
                  context
                      .read<NomineeRegistrationCubit>()
                      .updateNomineeField(index, 'address', newAddress);
                },
              ),
              const SizedBox(height: 16),

              // City and State
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _getController(index, 'city'),
                      decoration: InputDecoration(
                        labelText: 'City *',
                        hintText: 'Enter city',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        prefixIcon: const Icon(Icons.location_city),
                        errorText: validationErrors['nominee_${index}_city'],
                      ),
                      onChanged: (value) {
                        final newAddress =
                            nominee.address.copyWith(city: value);
                        context
                            .read<NomineeRegistrationCubit>()
                            .updateNomineeField(index, 'address', newAddress);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _getController(index, 'state'),
                      decoration: InputDecoration(
                        labelText: 'State *',
                        hintText: 'Enter state',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        prefixIcon: const Icon(Icons.map),
                        errorText: validationErrors['nominee_${index}_state'],
                      ),
                      onChanged: (value) {
                        final newAddress =
                            nominee.address.copyWith(state: value);
                        context
                            .read<NomineeRegistrationCubit>()
                            .updateNomineeField(index, 'address', newAddress);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Pincode
              TextFormField(
                controller: _getController(index, 'pincode'),
                decoration: InputDecoration(
                  labelText: 'Pincode *',
                  hintText: 'Enter 6-digit pincode',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.pin_drop),
                  errorText: validationErrors['nominee_${index}_pincode'],
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                onChanged: (value) {
                  final newAddress = nominee.address.copyWith(pincode: value);
                  context
                      .read<NomineeRegistrationCubit>()
                      .updateNomineeField(index, 'address', newAddress);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRelationshipAndShareSection(BuildContext context,
      Nominee nominee, int index, Map<String, String> validationErrors) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.family_restroom, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Relationship & Share',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Relationship dropdown
            DropdownButtonFormField<NomineeRelationship>(
              decoration: InputDecoration(
                labelText: 'Relationship with Applicant *',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.people),
              ),
              value: nominee.relationshipWithApplicant,
              items: NomineeRelationship.values.map((relationship) {
                return DropdownMenuItem(
                  value: relationship,
                  child: Text(relationship.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<NomineeRegistrationCubit>().updateNomineeField(
                      index, 'relationshipWithApplicant', value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Share percentage with validation
            TextFormField(
              controller: _getController(index, 'sharePercentage'),
              decoration: InputDecoration(
                labelText: 'Nomination Share (%) *',
                hintText: 'Enter percentage (1-100)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.percent),
                suffixText: '%',
                errorText: validationErrors['nominee_${index}_share'],
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              onChanged: (value) {
                final percentage = double.tryParse(value) ?? 0.0;
                context
                    .read<NomineeRegistrationCubit>()
                    .updateNomineeField(index, 'sharePercentage', percentage);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuardianSection(BuildContext context, Nominee nominee, int index,
      NomineeRegistrationState state, Map<String, String> validationErrors) {
    final guardianPanValidating = state is NomineeRegistrationPanValidating &&
        (state).currentNomineeIndex == index &&
        (state).isGuardianPan;
    final guardianPanError = state is NomineeRegistrationPanValidationError &&
        (state).currentNomineeIndex == index &&
        (state).isGuardianPan;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shield, color: AppTheme.warningOrange),
                const SizedBox(width: 8),
                Text(
                  'Guardian Details (Required for Minor)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warningOrange,
                      ),
                ),
              ],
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
              child: Text(
                'Since this nominee is a minor (under 18 years), guardian details are mandatory as per regulations.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.warningOrange,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Guardian PAN with validation
            TextFormField(
              controller: _getController(index, 'guardianPan'),
              decoration: InputDecoration(
                labelText: 'Guardian PAN *',
                hintText: 'Enter guardian PAN number',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.credit_card),
                suffixIcon: guardianPanValidating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : nominee.guardianDetails?.guardianPan.isNotEmpty == true
                        ? Icon(Icons.check_circle, color: AppTheme.successGreen)
                        : null,
                errorText: guardianPanError
                    ? (state as NomineeRegistrationPanValidationError)
                        .errorMessage
                    : validationErrors['nominee_${index}_guardian_pan'],
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                LengthLimitingTextInputFormatter(10),
                UpperCaseTextFormatter(),
              ],
              onChanged: (value) {
                if (value.length == 10) {
                  context
                      .read<NomineeRegistrationCubit>()
                      .validatePan(value, isGuardian: true);
                }
              },
              enabled: nominee.guardianDetails?.guardianPan.isEmpty ?? true,
            ),
            const SizedBox(height: 16),

            // Guardian Name
            nominee.guardianDetails?.guardianName.isNotEmpty == true
                ? Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.successGreen.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person,
                            size: 16, color: AppTheme.successGreen),
                        const SizedBox(width: 8),
                        Text(
                          'Guardian Name: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            nominee.guardianDetails!.guardianName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : TextFormField(
                    controller: _getController(index, 'guardianName'),
                    decoration: InputDecoration(
                      labelText: 'Guardian Name *',
                      hintText: 'Enter guardian full name',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      prefixIcon: const Icon(Icons.person),
                      errorText:
                          validationErrors['nominee_${index}_guardian_name'],
                    ),
                    onChanged: (value) {
                      _updateGuardianField(
                          context, nominee, index, 'guardianName', value);
                    },
                  ),
            const SizedBox(height: 16),

            // Guardian Mobile
            TextFormField(
              controller: _getController(index, 'guardianMobile'),
              decoration: InputDecoration(
                labelText: 'Guardian Mobile *',
                hintText: 'Enter guardian mobile number',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.phone),
                prefixText: '+91 ',
                errorText: validationErrors['nominee_${index}_guardian_mobile'],
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: (value) {
                _updateGuardianField(
                    context, nominee, index, 'guardianMobile', value);
              },
            ),
            const SizedBox(height: 16),

            // Guardian Email
            TextFormField(
              controller: _getController(index, 'guardianEmail'),
              decoration: InputDecoration(
                labelText: 'Guardian Email *',
                hintText: 'Enter guardian email address',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.email),
                errorText: validationErrors['nominee_${index}_guardian_email'],
              ),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                _updateGuardianField(
                    context, nominee, index, 'guardianEmail', value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, List<Nominee> nominees,
      double totalSharePercentage, bool isFormValid, bool isProcessing) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          // Summary text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${nominees.length} Nominee${nominees.length > 1 ? 's' : ''} • ${totalSharePercentage.toStringAsFixed(1)}% Total',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (totalSharePercentage > 100)
                  Text(
                    'Error: Total exceeds 100%',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.errorRed,
                    ),
                  )
                else if (totalSharePercentage < 100)
                  Text(
                    'Remaining: ${(100 - totalSharePercentage).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                if (!isFormValid)
                  Text(
                    'Please complete all required fields',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.warningOrange,
                    ),
                  ),
              ],
            ),
          ),

          // Continue to Empowered Selection button
          SizedBox(
            width: 200,
            height: 48,
            child: ElevatedButton(
              onPressed: isFormValid &&
                      !isProcessing &&
                      totalSharePercentage > 0 &&
                      totalSharePercentage <= 100
                  ? () => context
                      .read<NomineeRegistrationCubit>()
                      .proceedToEmpoweredSelection()
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Continue to Empowered Selection',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Update empowered selection controllers
  void _updateEmpoweredControllers(
      NomineeRegistrationEmpoweredSelection state) {
    if (state.empoweredPercentage > 0) {
      _empoweredPercentageController.text =
          state.empoweredPercentage.toString();
    }
    if (state.empoweredAmountRs > 0) {
      _empoweredAmountController.text = state.empoweredAmountRs.toString();
    }
  }

  // Controller management methods
  void _initializeControllersForNominee(int index, Nominee nominee) {
    final controllerKeys = [
      'nominee_${index}_pan',
      'nominee_${index}_mobile',
      'nominee_${index}_email',
      'nominee_${index}_sharePercentage',
      'nominee_${index}_address1',
      'nominee_${index}_address2',
      'nominee_${index}_city',
      'nominee_${index}_state',
      'nominee_${index}_pincode',
      'nominee_${index}_guardianName',
      'nominee_${index}_guardianPan',
      'nominee_${index}_guardianMobile',
      'nominee_${index}_guardianEmail',
    ];

    // Initialize controllers that don't exist
    for (String key in controllerKeys) {
      if (!_controllers.containsKey(key)) {
        _controllers[key] = TextEditingController();
      }
    }

    // Update controller values based on nominee data
    _updateControllerText(
        _controllers['nominee_${index}_pan']!, nominee.panNumber);
    _updateControllerText(
        _controllers['nominee_${index}_mobile']!, nominee.mobileNumber);
    _updateControllerText(
        _controllers['nominee_${index}_email']!, nominee.emailAddress);
    _updateControllerText(_controllers['nominee_${index}_sharePercentage']!,
        nominee.sharePercentage > 0 ? nominee.sharePercentage.toString() : '');

    // Address controllers
    _updateControllerText(_controllers['nominee_${index}_address1']!,
        nominee.address.addressLine1);
    _updateControllerText(_controllers['nominee_${index}_address2']!,
        nominee.address.addressLine2 ?? '');
    _updateControllerText(
        _controllers['nominee_${index}_city']!, nominee.address.city);
    _updateControllerText(
        _controllers['nominee_${index}_state']!, nominee.address.state);
    _updateControllerText(
        _controllers['nominee_${index}_pincode']!, nominee.address.pincode);

    // Guardian controllers
    final guardian = nominee.guardianDetails;
    _updateControllerText(_controllers['nominee_${index}_guardianName']!,
        guardian?.guardianName ?? '');
    _updateControllerText(_controllers['nominee_${index}_guardianPan']!,
        guardian?.guardianPan ?? '');
    _updateControllerText(_controllers['nominee_${index}_guardianMobile']!,
        guardian?.guardianMobile ?? '');
    _updateControllerText(_controllers['nominee_${index}_guardianEmail']!,
        guardian?.guardianEmail ?? '');
  }

  void _updateControllerText(TextEditingController controller, String newText) {
    if (controller.text != newText) {
      controller.text = newText;
    }
  }

  TextEditingController _getController(int nomineeIndex, String field) {
    final key = 'nominee_${nomineeIndex}_$field';

    if (!_controllers.containsKey(key)) {
      _controllers[key] = TextEditingController();
    }

    return _controllers[key]!;
  }

  void _updateGuardianField(BuildContext context, Nominee nominee, int index,
      String field, String value) {
    final currentGuardian = nominee.guardianDetails ??
        GuardianDetails(
          guardianName: '',
          guardianPan: '',
          guardianMobile: '',
          guardianEmail: '',
          guardianAddress: const NomineeAddress(
            addressLine1: '',
            city: '',
            state: '',
            pincode: '',
          ),
          relationshipWithNominee: NomineeRelationship.father,
        );

    GuardianDetails updatedGuardian;
    switch (field) {
      case 'guardianName':
        updatedGuardian = GuardianDetails(
          guardianName: value,
          guardianPan: currentGuardian.guardianPan,
          guardianMobile: currentGuardian.guardianMobile,
          guardianEmail: currentGuardian.guardianEmail,
          guardianAddress: currentGuardian.guardianAddress,
          relationshipWithNominee: currentGuardian.relationshipWithNominee,
        );
        break;
      case 'guardianMobile':
        updatedGuardian = GuardianDetails(
          guardianName: currentGuardian.guardianName,
          guardianPan: currentGuardian.guardianPan,
          guardianMobile: value,
          guardianEmail: currentGuardian.guardianEmail,
          guardianAddress: currentGuardian.guardianAddress,
          relationshipWithNominee: currentGuardian.relationshipWithNominee,
        );
        break;
      case 'guardianEmail':
        updatedGuardian = GuardianDetails(
          guardianName: currentGuardian.guardianName,
          guardianPan: currentGuardian.guardianPan,
          guardianMobile: currentGuardian.guardianMobile,
          guardianEmail: value,
          guardianAddress: currentGuardian.guardianAddress,
          relationshipWithNominee: currentGuardian.relationshipWithNominee,
        );
        break;
      default:
        return;
    }

    context
        .read<NomineeRegistrationCubit>()
        .updateNomineeField(index, 'guardianDetails', updatedGuardian);
  }

  double _calculateTotalShare(List<Nominee> nominees) {
    return nominees.fold(0.0, (sum, nominee) => sum + nominee.sharePercentage);
  }

  // FIXED: Success dialog now navigates to segment selection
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
        title: const Text('Nominees Registered'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: onOk,
            child: Text(
              'Continue to Segment Selection', // CHANGED: From "Continue to Dashboard"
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

// Helper class for uppercase text formatting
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

// Extension for copyWith on NomineeAddress
extension NomineeAddressCopyWith on NomineeAddress {
  NomineeAddress copyWith({
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? state,
    String? pincode,
    String? country,
  }) {
    return NomineeAddress(
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      country: country ?? this.country,
    );
  }
}
