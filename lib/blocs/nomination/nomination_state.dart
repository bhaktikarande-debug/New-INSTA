// lib/blocs/nomination/nomination_state.dart

import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';

/// Base nomination state
abstract class NominationState extends Equatable {
  const NominationState();
}

/// Initial state - just created
class NominationInitial extends NominationState {
  final ClientLead clientLead;

  const NominationInitial({
    required this.clientLead,
  });

  @override
  List<Object?> get props => [clientLead];
}

/// User is making selection
class NominationSelecting extends NominationState {
  final ClientLead clientLead;
  final NominationStatus? selectedStatus;
  final DpStatementDisplay? selectedDpDisplay;

  const NominationSelecting({
    required this.clientLead,
    this.selectedStatus,
    this.selectedDpDisplay,
  });

  @override
  List<Object?> get props => [clientLead, selectedStatus, selectedDpDisplay];
}

/// Processing nomination submission
class NominationProcessing extends NominationState {
  final ClientLead clientLead;
  final NominationStatus selectedStatus;
  final DpStatementDisplay? selectedDpDisplay;

  const NominationProcessing({
    required this.clientLead,
    required this.selectedStatus,
    this.selectedDpDisplay,
  });

  @override
  List<Object?> get props => [clientLead, selectedStatus, selectedDpDisplay];
}

/// Nomination completed successfully
class NominationCompleted extends NominationState {
  final ClientLead updatedLead;
  final String message;

  const NominationCompleted({
    required this.updatedLead,
    required this.message,
  });

  @override
  List<Object?> get props => [updatedLead, message];
}

/// Error occurred during nomination
class NominationError extends NominationState {
  final ClientLead clientLead;
  final String message;

  const NominationError({
    required this.clientLead,
    required this.message,
  });

  @override
  List<Object?> get props => [clientLead, message];
}
