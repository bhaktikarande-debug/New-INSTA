// lib/blocs/stage_navigation/stage_navigation_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/client_lead_model.dart';
import '../../services/stage_navigation_service.dart';
import 'stage_navigation_state.dart';

/// Stage Navigation Cubit
class StageNavigationCubit extends Cubit<StageNavigationState> {
  StageNavigationCubit() : super(StageNavigationInitial());

  /// Load stage information for a client lead
  void loadStageNavigation(ClientLead lead) {
    try {
      final stages = StageNavigationService.getStageInfoList(lead);
      final currentStage = StageNavigationService.getCurrentStage(lead);
      final nextStage = StageNavigationService.getNextStage(lead);
      final completionPercentage = StageNavigationService.getCompletionPercentage(lead);
      final summary = StageNavigationService.getStageSummary(lead);

      emit(StageNavigationLoaded(
        lead: lead,
        stages: stages,
        currentStage: currentStage,
        nextStage: nextStage,
        completionPercentage: completionPercentage,
        summary: summary,
      ));
    } catch (e) {
      emit(StageNavigationError('Failed to load stage navigation: $e'));
    }
  }

  /// Update stage navigation when lead changes
  void updateStageNavigation(ClientLead updatedLead) {
    loadStageNavigation(updatedLead);
  }

  /// Check if a stage can be navigated to
  bool canNavigateToStage(KYCStage stage) {
    final currentState = state;
    if (currentState is StageNavigationLoaded) {
      return StageNavigationService.canNavigateToStage(stage, currentState.lead);
    }
    return false;
  }

  /// Get stage route for navigation
  String getStageRoute(KYCStage stage) {
    return StageNavigationService.getStageRoute(stage);
  }
}