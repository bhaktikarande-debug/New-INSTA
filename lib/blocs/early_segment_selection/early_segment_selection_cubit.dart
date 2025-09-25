// lib/blocs/early_segment_selection/early_segment_selection_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Import your models with the correct constructors
import '../../models/segment_model.dart';
import '../../models/dp_configuration_model.dart';
import '../../models/brokerage_plan_model.dart';
import '../../models/early_segment_selection_model.dart';
import '../../models/user_model.dart';
import 'early_segment_selection_state.dart';

// Cubit
class EarlySegmentSelectionCubit extends Cubit<EarlySegmentSelectionState> {
  final User? currentUser;

  EarlySegmentSelectionCubit({this.currentUser}) : super(const EarlySegmentSelectionInitial());

  // Initialize early segment selection for new users
  Future<void> initializeEarlySelection({
    required UserRole userRole,
    required BusinessType businessType,
    required BranchLocation branchLocation,
    required Vertical vertical,
    Map<String, dynamic> additionalUserProfile = const {},
  }) async {
    try {
      emit(const EarlySegmentSelectionLoading());

      // Use your existing predefined segments instead of creating new ones
      final availableSegments = PredefinedSegments.getAllSegments();

      // Get default selected segments (default segments that are enabled)
      final defaultSelectedSegments = availableSegments
          .where((segment) => segment.isDefault && segment.isEnabled)
          .map((segment) => segment.segmentId)
          .toList();

      // Use your existing predefined DP configurations
      final availableDpConfigurations =
          PredefinedDpConfigurations.getAllConfigurations();

      // Get default DP configuration
      final defaultDpConfig =
          PredefinedDpConfigurations.getDefaultConfiguration();

      // Create initial selection model
      final selectionModel = EarlySegmentSelectionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: additionalUserProfile['userId'] ?? currentUser?.id ?? '',
        selectedBranch: additionalUserProfile['selectedBranch'] ?? '',
        planType: 'Fixed',
        selectedSegments: defaultSelectedSegments,
        dpType: defaultDpConfig.dpType,
        dpTariff: defaultDpConfig.dpTariff,
        sebiMtfSelected: false,
        sebiMtfRate: 18.5,
        selectedBrokeragePlans: '{}',
        createdAt: DateTime.now(),
      );

      emit(EarlySegmentSelectionLoaded(
        selectionData: selectionModel,
        availablePlans: _getAvailablePlans(),
        availableSegments: availableSegments,
        availableConfigurations: availableDpConfigurations,
        userRole: userRole.name,
        businessType: businessType.name,
        branchLocation: branchLocation.name,
      ));
    } catch (e) {
      emit(EarlySegmentSelectionError(
        errorMessage: 'Failed to initialize segment selection: $e',
        errorCode: 'INIT_ERROR',
      ));
    }
  }

  // Screen calls this but you have initializeEarlySelection()
  Future<void> initializeSegmentSelection({
    required String userId,
    required String selectedBranch,
    String planType = 'Fixed',
  }) async {
    // Call your existing method but adapt the parameters with CORRECT enum values
    await initializeEarlySelection(
      userRole: UserRole.branchDealer,
      businessType: BusinessType.branch,
      branchLocation: BranchLocation.mumbaiCentral, // FIX: Use correct enum value
      vertical: Vertical.ebg, // FIX: Use correct enum value (ebg, wealth, or pwg)
      additionalUserProfile: {
        'userId': userId,
        'selectedBranch': selectedBranch,
        'planType': planType,
      },
    );
  }

  // Toggle segment selection
  void toggleSegment(String segmentId) {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return;

    final currentModel = currentState.selectionData;
    final currentSelected = List<String>.from(currentModel.selectedSegments);

    if (currentSelected.contains(segmentId)) {
      currentSelected.remove(segmentId);
    } else {
      currentSelected.add(segmentId);
    }

    final updatedModel = currentModel.copyWith(
      selectedSegments: currentSelected,
    );

    emit(currentState.copyWithSelection(updatedModel));
  }

  // Update DP configuration - Fixed method signature
  void updateDpConfiguration({
    String? dpType,
    String? dpTariff,
  }) {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return;

    final currentModel = currentState.selectionData;
    final updatedModel = currentModel.copyWith(
      dpType: dpType ?? currentModel.dpType,
      dpTariff: dpTariff ?? currentModel.dpTariff,
    );

    emit(currentState.copyWithSelection(updatedModel));
  }

  // Toggle SEBI MTF
  void toggleSebiMtf(bool enabled, {double? rate}) {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return;

    final currentModel = currentState.selectionData;
    final updatedModel = currentModel.copyWith(
      sebiMtfSelected: enabled,
      sebiMtfRate: rate ?? currentModel.sebiMtfRate,
    );

    emit(currentState.copyWithSelection(updatedModel));
  }

  // Screen expects togglePlanType()
  void togglePlanType(bool isFixed) {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return;

    final newPlanType = isFixed ? 'Fixed' : 'Dynamic';
    final currentModel = currentState.selectionData;
    final updatedModel = currentModel.copyWith(planType: newPlanType);

    emit(currentState.copyWithSelection(updatedModel));
  }

  // Screen expects addSegment(SegmentModel segment)
  void addSegment(SegmentModel segment) {
    toggleSegment(segment.segmentId);
  }

  // Screen expects removeSegment(SegmentModel segment)
  void removeSegment(SegmentModel segment) {
    toggleSegment(segment.segmentId);
  }

  // Screen expects selectBrokeragePlan(BrokeragePlanModel plan)
  void selectBrokeragePlan(BrokeragePlanModel plan) {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return;

    final currentModel = currentState.selectionData;
    final updatedModel = currentModel.copyWith(
      selectedBrokeragePlans: plan.planId,
    );

    emit(currentState.copyWithSelection(updatedModel));
  }

  // Screen expects updateSebiMtfRate(double rate)
  void updateSebiMtfRate(double rate) {
    toggleSebiMtf(true, rate: rate);
  }

  // Screen expects saveSegmentSelection()
  Future<void> saveSegmentSelection() async {
    try {
      final currentState = state;
      if (currentState is! EarlySegmentSelectionLoaded) return;

      emit(EarlySegmentSelectionSaving(selectionData: currentState.selectionData));
      
      // Here you would normally save to database
      // For now, just emit a success state
      await Future.delayed(const Duration(milliseconds: 500));
      
      emit(EarlySegmentSelectionSaved(
        selectionData: currentState.selectionData,
        leadId: currentState.selectionData.id,
      ));
      
    } catch (e) {
      emit(EarlySegmentSelectionError(
        errorMessage: 'Failed to save segment selection: $e',
        errorCode: 'SAVE_ERROR',
      ));
    }
  }

  // Screen expects getCurrentSegmentSelection() returning EarlySegmentSelectionModel
  EarlySegmentSelectionModel? getCurrentSegmentSelection() {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return null;
    return currentState.selectionData;
  }

  // Get selected segments data
  List<SegmentModel> getSelectedSegments() {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return [];

    return currentState.availableSegments
        .where((segment) =>
            currentState.selectionData.selectedSegments.contains(segment.segmentId))
        .toList();
  }

  // Validate current selection
  bool validateSelection() {
    final currentState = state;
    if (currentState is! EarlySegmentSelectionLoaded) return false;

    final model = currentState.selectionData;
    return model.validate().isValid;
  }

  // Reset to initial state
  void reset() {
    emit(const EarlySegmentSelectionInitial());
  }

  // Private helper methods
  List<BrokeragePlanModel> _getAvailablePlans() {
    return [
      BrokeragePlanModel.fromJson({
        'plan_id': 'basic',
        'plan_name': 'Basic Plan',
        'plan_type': 'Fixed',
        'cash_brokerage': 0.1,
        'fo_brokerage': 20.0,
        'currency_brokerage': 20.0,
        'commodity_brokerage': 20.0,
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      }),
      BrokeragePlanModel.fromJson({
        'plan_id': 'standard',
        'plan_name': 'Standard Plan',
        'plan_type': 'Fixed',
        'cash_brokerage': 0.05,
        'fo_brokerage': 15.0,
        'currency_brokerage': 15.0,
        'commodity_brokerage': 15.0,
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      }),
      BrokeragePlanModel.fromJson({
        'plan_id': 'premium',
        'plan_name': 'Premium Plan',
        'plan_type': 'Fixed',
        'cash_brokerage': 0.03,
        'fo_brokerage': 10.0,
        'currency_brokerage': 10.0,
        'commodity_brokerage': 10.0,
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      }),
    ];
  }
}