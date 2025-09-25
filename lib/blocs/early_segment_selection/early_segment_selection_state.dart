// lib/blocs/early_segment_selection/early_segment_selection_state.dart

import 'package:equatable/equatable.dart';
import '../../models/brokerage_plan_model.dart';
import '../../models/early_segment_selection_model.dart';
import '../../models/segment_model.dart';
import '../../models/dp_configuration_model.dart';

/// Base state for early segment selection
abstract class EarlySegmentSelectionState extends Equatable {
  const EarlySegmentSelectionState();

  @override
  List<Object?> get props => [];
}

/// Initial state when the screen loads
class EarlySegmentSelectionInitial extends EarlySegmentSelectionState {
  const EarlySegmentSelectionInitial();
}

/// Loading state when fetching data
class EarlySegmentSelectionLoading extends EarlySegmentSelectionState {
  final String message;

  const EarlySegmentSelectionLoading({
    this.message = 'Loading segment options...',
  });

  @override
  List<Object?> get props => [message];
}

/// State when data is successfully loaded
class EarlySegmentSelectionLoaded extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final List<BrokeragePlanModel> availablePlans;
  final List<SegmentModel> availableSegments;
  final List<DpConfigurationModel> availableConfigurations;
  final String userRole;
  final String businessType;
  final String branchLocation;

  const EarlySegmentSelectionLoaded({
    required this.selectionData,
    required this.availablePlans,
    required this.availableSegments,
    required this.availableConfigurations,
    required this.userRole,
    required this.businessType,
    required this.branchLocation,
  });

  @override
  List<Object?> get props => [
        selectionData,
        availablePlans,
        availableSegments,
        availableConfigurations,
        userRole,
        businessType,
        branchLocation,
      ];

  /// Create a copy with updated selection data
  EarlySegmentSelectionLoaded copyWithSelection(
    EarlySegmentSelectionModel newSelectionData,
  ) {
    return EarlySegmentSelectionLoaded(
      selectionData: newSelectionData,
      availablePlans: availablePlans,
      availableSegments: availableSegments,
      availableConfigurations: availableConfigurations,
      userRole: userRole,
      businessType: businessType,
      branchLocation: branchLocation,
    );
  }
}

/// State when plan type is being switched (Fixed to Dynamic or vice versa)
class EarlySegmentSelectionSwitchingPlan extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel currentData;
  final String newPlanType; // 'Fixed' or 'Dynamic'

  const EarlySegmentSelectionSwitchingPlan({
    required this.currentData,
    required this.newPlanType,
  });

  @override
  List<Object?> get props => [currentData, newPlanType];
}

/// State when brokerage calculation is in progress
class EarlySegmentSelectionCalculating extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final String calculationType; // 'brokerage', 'dp_charges', 'total_cost'

  const EarlySegmentSelectionCalculating({
    required this.selectionData,
    required this.calculationType,
  });

  @override
  List<Object?> get props => [selectionData, calculationType];
}

/// State when validation is in progress
class EarlySegmentSelectionValidating extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final String validationType; // 'segments', 'income_proof', 'mtf_eligibility'

  const EarlySegmentSelectionValidating({
    required this.selectionData,
    required this.validationType,
  });

  @override
  List<Object?> get props => [selectionData, validationType];
}

/// State when validation passes and selection is ready
class EarlySegmentSelectionValid extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final double totalBrokerageCost;
  final double totalDpCharges;
  final double totalEstimatedCost;
  final bool requiresIncomeProof;
  final String validationMessage;

  const EarlySegmentSelectionValid({
    required this.selectionData,
    required this.totalBrokerageCost,
    required this.totalDpCharges,
    required this.totalEstimatedCost,
    required this.requiresIncomeProof,
    this.validationMessage = 'Selection is valid and ready to proceed',
  });

  @override
  List<Object?> get props => [
        selectionData,
        totalBrokerageCost,
        totalDpCharges,
        totalEstimatedCost,
        requiresIncomeProof,
        validationMessage,
      ];
}

/// State when validation fails
class EarlySegmentSelectionInvalid extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final String errorMessage;
  final Map<String, String> validationErrors;
  final String errorType; // 'validation', 'business_rule', 'requirement'

  const EarlySegmentSelectionInvalid({
    required this.selectionData,
    required this.errorMessage,
    this.validationErrors = const {},
    this.errorType = 'validation',
  });

  @override
  List<Object?> get props => [
        selectionData,
        errorMessage,
        validationErrors,
        errorType,
      ];
}

/// State when save operation is in progress
class EarlySegmentSelectionSaving extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;

  const EarlySegmentSelectionSaving({
    required this.selectionData,
  });

  @override
  List<Object?> get props => [selectionData];
}

/// State when selection is successfully saved
class EarlySegmentSelectionSaved extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final String leadId;
  final String successMessage;

  const EarlySegmentSelectionSaved({
    required this.selectionData,
    required this.leadId,
    this.successMessage = 'Segment selection saved successfully',
  });

  @override
  List<Object?> get props => [selectionData, leadId, successMessage];
}

/// State when an error occurs
class EarlySegmentSelectionError extends EarlySegmentSelectionState {
  final String errorMessage;
  final String errorCode;
  final dynamic error;
  final StackTrace? stackTrace;
  final bool isRetryable;

  const EarlySegmentSelectionError({
    required this.errorMessage,
    this.errorCode = 'UNKNOWN_ERROR',
    this.error,
    this.stackTrace,
    this.isRetryable = true,
  });

  @override
  List<Object?> get props => [
        errorMessage,
        errorCode,
        error,
        stackTrace,
        isRetryable,
      ];
}

/// State for SEBI MTF specific operations
class EarlySegmentSelectionMTFState extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final double selectedMtfRate;
  final bool isMtfEligible;
  final String mtfEligibilityMessage;
  final double minimumIncomeRequired;

  const EarlySegmentSelectionMTFState({
    required this.selectionData,
    required this.selectedMtfRate,
    required this.isMtfEligible,
    required this.mtfEligibilityMessage,
    this.minimumIncomeRequired = 0.0,
  });

  @override
  List<Object?> get props => [
        selectionData,
        selectedMtfRate,
        isMtfEligible,
        mtfEligibilityMessage,
        minimumIncomeRequired,
      ];
}

/// State for DP configuration operations
class EarlySegmentSelectionDPState extends EarlySegmentSelectionState {
  final EarlySegmentSelectionModel selectionData;
  final DpConfigurationModel selectedConfiguration;
  final double estimatedDpCharges;
  final List<String> dpBenefits;

  const EarlySegmentSelectionDPState({
    required this.selectionData,
    required this.selectedConfiguration,
    required this.estimatedDpCharges,
    required this.dpBenefits,
  });

  @override
  List<Object?> get props => [
        selectionData,
        selectedConfiguration,
        estimatedDpCharges,
        dpBenefits,
      ];
}

/// State when showing plan comparison
class EarlySegmentSelectionComparison extends EarlySegmentSelectionState {
  final List<BrokeragePlanModel> plansToCompare;
  final EarlySegmentSelectionModel currentSelection;
  final Map<String, double> comparisonData;

  const EarlySegmentSelectionComparison({
    required this.plansToCompare,
    required this.currentSelection,
    required this.comparisonData,
  });

  @override
  List<Object?> get props => [plansToCompare, currentSelection, comparisonData];
}

/// Union type for all segment selection states
class EarlySegmentSelectionStateUnion extends EarlySegmentSelectionState {
  final EarlySegmentSelectionState currentState;

  const EarlySegmentSelectionStateUnion(this.currentState);

  @override
  List<Object?> get props => [currentState];

  // Helper methods to check state type
  bool get isInitial => currentState is EarlySegmentSelectionInitial;
  bool get isLoading => currentState is EarlySegmentSelectionLoading;
  bool get isLoaded => currentState is EarlySegmentSelectionLoaded;
  bool get isSwitchingPlan => currentState is EarlySegmentSelectionSwitchingPlan;
  bool get isCalculating => currentState is EarlySegmentSelectionCalculating;
  bool get isValidating => currentState is EarlySegmentSelectionValidating;
  bool get isValid => currentState is EarlySegmentSelectionValid;
  bool get isInvalid => currentState is EarlySegmentSelectionInvalid;
  bool get isSaving => currentState is EarlySegmentSelectionSaving;
  bool get isSaved => currentState is EarlySegmentSelectionSaved;
  bool get isError => currentState is EarlySegmentSelectionError;
  bool get isMTFState => currentState is EarlySegmentSelectionMTFState;
  bool get isDPState => currentState is EarlySegmentSelectionDPState;
  bool get isComparison => currentState is EarlySegmentSelectionComparison;

  // Helper getters for common state data
  EarlySegmentSelectionLoaded? get loadedState =>
      currentState is EarlySegmentSelectionLoaded
          ? currentState as EarlySegmentSelectionLoaded
          : null;

  EarlySegmentSelectionError? get errorState =>
      currentState is EarlySegmentSelectionError
          ? currentState as EarlySegmentSelectionError
          : null;

  EarlySegmentSelectionValid? get validState =>
      currentState is EarlySegmentSelectionValid
          ? currentState as EarlySegmentSelectionValid
          : null;

  EarlySegmentSelectionSaved? get savedState =>
      currentState is EarlySegmentSelectionSaved
          ? currentState as EarlySegmentSelectionSaved
          : null;
}