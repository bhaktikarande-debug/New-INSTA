// lib/blocs/stage_navigation/stage_navigation_state.dart
import 'package:equatable/equatable.dart';
import '../../models/client_lead_model.dart';

/// KYC Stage Enumeration - Complete workflow stages
enum KYCStage {
  mobileValidation,
  emailRegistration,
  panVerification,
  bankRegistration,
  basicDetails,
  nomination,
  nomineesRegistration,
  segmentSelection,
  preview,
  documentsUpload,
  clientPreview,
  esignCompletion,
  approval,
  conversion
}

/// Stage Information Model
class StageInfo extends Equatable {
  final KYCStage stage;
  final String title;
  final String description;
  final String
      iconName; // Changed from IconData to String to avoid import issues
  final bool isCompleted;
  final bool isAccessible;
  final bool isCurrent;
  final bool isOptional;
  final DateTime? completedAt;
  final String? statusText;
  final String? statusColorName; // Changed from Color to String

  const StageInfo({
    required this.stage,
    required this.title,
    required this.description,
    required this.iconName,
    this.isCompleted = false,
    this.isAccessible = false,
    this.isCurrent = false,
    this.isOptional = false,
    this.completedAt,
    this.statusText,
    this.statusColorName,
  });

  StageInfo copyWith({
    KYCStage? stage,
    String? title,
    String? description,
    String? iconName,
    bool? isCompleted,
    bool? isAccessible,
    bool? isCurrent,
    bool? isOptional,
    DateTime? completedAt,
    String? statusText,
    String? statusColorName,
  }) {
    return StageInfo(
      stage: stage ?? this.stage,
      title: title ?? this.title,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      isCompleted: isCompleted ?? this.isCompleted,
      isAccessible: isAccessible ?? this.isAccessible,
      isCurrent: isCurrent ?? this.isCurrent,
      isOptional: isOptional ?? this.isOptional,
      completedAt: completedAt ?? this.completedAt,
      statusText: statusText ?? this.statusText,
      statusColorName: statusColorName ?? this.statusColorName,
    );
  }

  @override
  List<Object?> get props => [
        stage,
        title,
        description,
        iconName,
        isCompleted,
        isAccessible,
        isCurrent,
        isOptional,
        completedAt,
        statusText,
        statusColorName,
      ];
}

/// Stage Navigation State
abstract class StageNavigationState extends Equatable {
  const StageNavigationState();

  @override
  List<Object?> get props => [];
}

class StageNavigationInitial extends StageNavigationState {}

class StageNavigationLoaded extends StageNavigationState {
  final ClientLead lead;
  final List<StageInfo> stages;
  final KYCStage currentStage;
  final KYCStage? nextStage;
  final double completionPercentage;
  final Map<String, dynamic> summary;

  const StageNavigationLoaded({
    required this.lead,
    required this.stages,
    required this.currentStage,
    this.nextStage,
    required this.completionPercentage,
    required this.summary,
  });

  @override
  List<Object?> get props => [
        lead,
        stages,
        currentStage,
        nextStage,
        completionPercentage,
        summary,
      ];

  StageNavigationLoaded copyWith({
    ClientLead? lead,
    List<StageInfo>? stages,
    KYCStage? currentStage,
    KYCStage? nextStage,
    double? completionPercentage,
    Map<String, dynamic>? summary,
  }) {
    return StageNavigationLoaded(
      lead: lead ?? this.lead,
      stages: stages ?? this.stages,
      currentStage: currentStage ?? this.currentStage,
      nextStage: nextStage,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      summary: summary ?? this.summary,
    );
  }
}

class StageNavigationError extends StageNavigationState {
  final String message;

  const StageNavigationError(this.message);

  @override
  List<Object> get props => [message];
}
