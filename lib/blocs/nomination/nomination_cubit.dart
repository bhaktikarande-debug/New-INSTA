// lib/blocs/nomination/nomination_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/client_lead_model.dart';
import '../../services/supabase_service.dart';
import 'nomination_state.dart';

/// Nomination Registration Cubit
class NominationCubit extends Cubit<NominationState> {
  final SupabaseService _supabaseService;

  NominationCubit({
    required SupabaseService supabaseService,
    required ClientLead clientLead,
  })  : _supabaseService = supabaseService,
        super(NominationInitial(clientLead: clientLead));

  /// Update nomination selection
  void updateNominationSelection({
    NominationStatus? nominationStatus,
    DpStatementDisplay? dpStatementDisplay,
  }) {
    final currentState = state;
    if (currentState is NominationInitial) {
      emit(NominationSelecting(
        clientLead: currentState.clientLead,
        selectedStatus: nominationStatus,
        selectedDpDisplay: dpStatementDisplay,
      ));
    } else if (currentState is NominationSelecting) {
      emit(NominationSelecting(
        clientLead: currentState.clientLead,
        selectedStatus: nominationStatus ?? currentState.selectedStatus,
        selectedDpDisplay: dpStatementDisplay ?? currentState.selectedDpDisplay,
      ));
    }
  }

  /// Submit nomination selection
  Future<void> submitNomination() async {
    final currentState = state;
    
    if (currentState is! NominationSelecting) return;
    if (currentState.selectedStatus == null) return;

    try {
      emit(NominationProcessing(
        clientLead: currentState.clientLead,
        selectedStatus: currentState.selectedStatus!,
        selectedDpDisplay: currentState.selectedDpDisplay,
      ));

      // Call supabase service to update nomination
      final updatedLead = await _supabaseService.updateClientLeadWithNomination(
        currentState.clientLead.id,
        nominationStatus: currentState.selectedStatus!,
        dpStatementDisplay: currentState.selectedDpDisplay,
      );

      final message = _getSuccessMessage(
        currentState.selectedStatus!,
        currentState.selectedDpDisplay,
      );

      emit(NominationCompleted(
        updatedLead: updatedLead,
        message: message,
      ));
    } catch (e) {
      emit(NominationError(
        clientLead: currentState.clientLead,
        message: 'Failed to save nomination: ${e.toString()}',
      ));
    }
  }

  /// Get success message based on selection
  String _getSuccessMessage(
    NominationStatus status,
    DpStatementDisplay? dpDisplay,
  ) {
    if (status == NominationStatus.optedOut) {
      return 'Nomination completed successfully! Client has opted out of nomination.';
    } else {
      if (dpDisplay == DpStatementDisplay.showNames) {
        return 'Nomination completed successfully! Nominee names will be shown on DP statement.';
      } else {
        return 'Nomination completed successfully! "Nominee Opt In - Yes" will be shown on DP statement.';
      }
    }
  }

  /// Reset to initial state
  void reset() {
    final currentState = state;
    if (currentState is NominationInitial) {
      emit(NominationInitial(clientLead: currentState.clientLead));
    } else if (currentState is NominationSelecting) {
      emit(NominationInitial(clientLead: currentState.clientLead));
    } else if (currentState is NominationError) {
      emit(NominationInitial(clientLead: currentState.clientLead));
    }
  }
}