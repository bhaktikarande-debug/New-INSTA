// lib/services/stage_navigation_service.dart
import '../models/client_lead_model.dart';
import '../blocs/stage_navigation/stage_navigation_state.dart';

class StageNavigationService {
  static const String completedColorName = 'completed';
  static const String currentColorName = 'current';
  static const String pendingColorName = 'pending';
  static const String inaccessibleColorName = 'inaccessible';

  /// Get complete stage information list for a client lead
  static List<StageInfo> getStageInfoList(ClientLead lead) {
    return [
      _getMobileValidationStage(lead),
      _getEmailRegistrationStage(lead),
      _getPanVerificationStage(lead),
      _getBankRegistrationStage(lead),
      _getBasicDetailsStage(lead),
      _getNominationStage(lead),
      _getNomineesRegistrationStage(lead),
      _getSegmentSelectionStage(lead),
      _getPreviewStage(lead),
      _getDocumentsUploadStage(lead),
      _getClientPreviewStage(lead),
      _getEsignCompletionStage(lead),
      _getApprovalStage(lead),
      _getConversionStage(lead),
    ];
  }

  /// Get current stage based on lead status
  static KYCStage getCurrentStage(ClientLead lead) {
    switch (lead.leadStatus) {
      case LeadStatus.pending:
        if (lead.mobileNumber.isEmpty) return KYCStage.mobileValidation;
        if (lead.emailRegisteredAt == null) return KYCStage.emailRegistration;
        return KYCStage.panVerification;
      case LeadStatus.emailVerified:
        return KYCStage.panVerification;
      case LeadStatus.panVerified:
        return KYCStage.bankRegistration;
      case LeadStatus.bankRegistered:
        return KYCStage.basicDetails;
      case LeadStatus.basicDetailsCompleted:
        return KYCStage.nomination;
      case LeadStatus.nominationCompleted:
        return KYCStage.nomineesRegistration;
      case LeadStatus.nomineesRegistered:
        return KYCStage.segmentSelection;
      case LeadStatus.segmentSelected:
        return KYCStage.preview;
      case LeadStatus.previewCompleted:
        return KYCStage.documentsUpload;
      case LeadStatus.inProgress:
        return KYCStage.documentsUpload;
      case LeadStatus.documentsUploaded:
        return KYCStage.clientPreview;
      case LeadStatus.clientPreview:
        return KYCStage.esignCompletion;
      case LeadStatus.esignCompleted:
        return KYCStage.approval;
      case LeadStatus.approved:
        return KYCStage.conversion;
      case LeadStatus.converted:
        return KYCStage.conversion;
      default:
        return KYCStage.mobileValidation;
    }
  }

  /// Get next accessible stage
  static KYCStage? getNextStage(ClientLead lead) {
    final stages = getStageInfoList(lead);
    final currentStage = getCurrentStage(lead);
    
    final currentIndex = stages.indexWhere((s) => s.stage == currentStage);
    if (currentIndex == -1 || currentIndex >= stages.length - 1) return null;
    
    for (int i = currentIndex + 1; i < stages.length; i++) {
      if (stages[i].isAccessible && !stages[i].isCompleted) {
        return stages[i].stage;
      }
    }
    return null;
  }

  /// Get stage completion percentage
  static double getCompletionPercentage(ClientLead lead) {
    final stages = getStageInfoList(lead);
    final completedStages = stages.where((s) => s.isCompleted).length;
    return (completedStages / stages.length) * 100;
  }

  /// Get stage route name for navigation
  static String getStageRoute(KYCStage stage) {
    switch (stage) {
      case KYCStage.mobileValidation:
        return '/add-new-client';
      case KYCStage.emailRegistration:
        return '/email-registration';
      case KYCStage.panVerification:
        return '/pan-verification';
      case KYCStage.bankRegistration:
        return '/bank-registration';
      case KYCStage.basicDetails:
        return '/basic-details';
      case KYCStage.nomination:
        return '/nomination';
      case KYCStage.nomineesRegistration:
        return '/nominees-registration';
      case KYCStage.segmentSelection:
        return '/segment-selection';
      case KYCStage.preview:
        return '/preview';
      case KYCStage.documentsUpload:
        return '/documents-upload';
      case KYCStage.clientPreview:
        return '/client-preview';
      case KYCStage.esignCompletion:
        return '/esign-completion';
      case KYCStage.approval:
        return '/approval';
      case KYCStage.conversion:
        return '/conversion';
      default:
        return '/dashboard';
    }
  }

  /// Check if stage can be navigated to
  static bool canNavigateToStage(KYCStage stage, ClientLead lead) {
    final stageInfo = getStageInfoList(lead)
        .firstWhere((info) => info.stage == stage);
    return stageInfo.isAccessible;
  }

  /// Get stage summary for dashboard
  static Map<String, dynamic> getStageSummary(ClientLead lead) {
    final stages = getStageInfoList(lead);
    final completedStages = stages.where((s) => s.isCompleted).length;
    final currentStage = getCurrentStage(lead);
    final nextStage = getNextStage(lead);
    
    return {
      'totalStages': stages.length,
      'completedStages': completedStages,
      'completionPercentage': getCompletionPercentage(lead),
      'currentStage': currentStage,
      'nextStage': nextStage,
      'currentStageInfo': stages.firstWhere((s) => s.stage == currentStage),
    };
  }

  /// Get formatted completion time
  static String getFormattedCompletionTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  // Private helper methods for each stage
  static StageInfo _getMobileValidationStage(ClientLead lead) {
    return StageInfo(
      stage: KYCStage.mobileValidation,
      title: "Mobile & Relationship",
      description: "Mobile number validation and relationship selection",
      iconName: "phone_android",
      isCompleted: lead.mobileNumber.isNotEmpty,
      isAccessible: true,
      isCurrent: lead.leadStatus == LeadStatus.pending && lead.mobileNumber.isEmpty,
      completedAt: lead.leadCreatedAt,
      statusText: lead.mobileNumber.isNotEmpty ? "Mobile Verified" : "Pending",
      statusColorName: lead.mobileNumber.isNotEmpty ? completedColorName : pendingColorName,
    );
  }

  static StageInfo _getEmailRegistrationStage(ClientLead lead) {
    final isCompleted = lead.emailRegisteredAt != null;
    final isAccessible = lead.mobileNumber.isNotEmpty;
    
    return StageInfo(
      stage: KYCStage.emailRegistration,
      title: "Email Registration",
      description: "Email verification and registration",
      iconName: "email",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.pending && 
                 lead.mobileNumber.isNotEmpty && 
                 !isCompleted,
      completedAt: lead.emailRegisteredAt,
      statusText: isCompleted ? "Email Registered" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getPanVerificationStage(ClientLead lead) {
    final isCompleted = lead.panRegisteredAt != null;
    final isAccessible = lead.emailRegisteredAt != null;
    
    return StageInfo(
      stage: KYCStage.panVerification,
      title: "PAN Verification",
      description: "PAN validation and CVL KRA mode detection",
      iconName: "credit_card",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.emailVerified ||
                 (lead.leadStatus == LeadStatus.pending && 
                  lead.emailRegisteredAt != null && 
                  !isCompleted),
      completedAt: lead.panRegisteredAt,
      statusText: isCompleted ? "PAN Verified${lead.cvlKraMode != null ? ' (${lead.cvlKraMode!.displayName})' : ''}" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getBankRegistrationStage(ClientLead lead) {
    final isCompleted = lead.bankRegisteredAt != null;
    final isAccessible = lead.panRegisteredAt != null;
    
    return StageInfo(
      stage: KYCStage.bankRegistration,
      title: "Bank Registration",
      description: "Bank account verification and penny drop",
      iconName: "account_balance",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.panVerified,
      completedAt: lead.bankRegisteredAt,
      statusText: isCompleted ? "Bank Verified${lead.pennyDropStatus != null ? ' (${lead.pennyDropStatus!.displayName})' : ''}" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getBasicDetailsStage(ClientLead lead) {
    final isCompleted = lead.basicDetailsCompletedAt != null;
    final isAccessible = lead.bankRegisteredAt != null;
    
    return StageInfo(
      stage: KYCStage.basicDetails,
      title: "Basic Details",
      description: "Personal and financial information",
      iconName: "person",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.bankRegistered,
      completedAt: lead.basicDetailsCompletedAt,
      statusText: isCompleted ? "Details Completed" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getNominationStage(ClientLead lead) {
    final isCompleted = lead.nominationCompletedAt != null;
    final isAccessible = lead.basicDetailsCompletedAt != null;
    
    return StageInfo(
      stage: KYCStage.nomination,
      title: "Nomination",
      description: "Nominee selection and configuration",
      iconName: "people",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.basicDetailsCompleted,
      isOptional: false,
      completedAt: lead.nominationCompletedAt,
      statusText: isCompleted ? lead.nominationDisplayText : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getNomineesRegistrationStage(ClientLead lead) {
    final isCompleted = lead.nomineesRegisteredAt != null;
    final isAccessible = lead.nominationCompletedAt != null;
    final isOptional = lead.nominationStatus == NominationStatus.optedOut;
    
    return StageInfo(
      stage: KYCStage.nomineesRegistration,
      title: "Nominees Registration",
      description: "Nominee details and verification",
      iconName: "how_to_reg",
      isCompleted: isCompleted || isOptional,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.nominationCompleted && !isOptional,
      isOptional: isOptional,
      completedAt: lead.nomineesRegisteredAt,
      statusText: isOptional ? "Skipped (Opted Out)" : 
                  isCompleted ? "Nominees Registered" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted || isOptional ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getSegmentSelectionStage(ClientLead lead) {
    final isCompleted = lead.segmentSelectedAt != null;
    final isAccessible = lead.nomineesRegisteredAt != null || 
                        lead.nominationStatus == NominationStatus.optedOut;
    
    return StageInfo(
      stage: KYCStage.segmentSelection,
      title: "Segment Selection",
      description: "Trading segments and DP configuration",
      iconName: "analytics",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.nomineesRegistered,
      completedAt: lead.segmentSelectedAt,
      statusText: isCompleted ? "Segments Selected${lead.dpTariff != null ? ' (${lead.dpTariffDisplayText})' : ''}${lead.sebiMtfSelected == true ? ', MTF' : ''}" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getPreviewStage(ClientLead lead) {
    final isCompleted = lead.previewCompletedAt != null;
    final isAccessible = lead.segmentSelectedAt != null;
    
    return StageInfo(
      stage: KYCStage.preview,
      title: "Preview",
      description: "Application review and confirmation",
      iconName: "preview",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.segmentSelected,
      completedAt: lead.previewCompletedAt,
      statusText: isCompleted ? "Preview Completed" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getDocumentsUploadStage(ClientLead lead) {
    final isCompleted = lead.documentsUploadedAt != null;
    final isAccessible = lead.previewCompletedAt != null;
    
    return StageInfo(
      stage: KYCStage.documentsUpload,
      title: "Documents Upload",
      description: "Document collection and verification",
      iconName: "upload_file",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.previewCompleted ||
                 lead.leadStatus == LeadStatus.inProgress,
      completedAt: lead.documentsUploadedAt,
      statusText: isCompleted ? "Documents Uploaded" : 
                  isAccessible ? "Pending" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getClientPreviewStage(ClientLead lead) {
    final isCompleted = lead.clientPreviewAt != null;
    final isAccessible = lead.documentsUploadedAt != null;
    
    return StageInfo(
      stage: KYCStage.clientPreview,
      title: "Client Preview",
      description: "Client self-service review and confirmation",
      iconName: "preview",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.documentsUploaded,
      completedAt: lead.clientPreviewAt,
      statusText: isCompleted ? "Client Review Completed" : 
                  isAccessible ? "Pending Client Action" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getEsignCompletionStage(ClientLead lead) {
    final isCompleted = lead.esignCompletedAt != null;
    final isAccessible = lead.clientPreviewAt != null;
    
    return StageInfo(
      stage: KYCStage.esignCompletion,
      title: "E-signature",
      description: "Digital signature completion",
      iconName: "draw",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.clientPreview,
      completedAt: lead.esignCompletedAt,
      statusText: isCompleted ? "E-sign Completed" : 
                  isAccessible ? "Pending Signature" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getApprovalStage(ClientLead lead) {
    final isCompleted = lead.approvedAt != null;
    final isAccessible = lead.esignCompletedAt != null;
    
    return StageInfo(
      stage: KYCStage.approval,
      title: "Approval",
      description: "HO verification and approval",
      iconName: "check_circle",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.esignCompleted,
      completedAt: lead.approvedAt,
      statusText: isCompleted ? "Approved" : 
                  isAccessible ? "Pending Approval" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }

  static StageInfo _getConversionStage(ClientLead lead) {
    final isCompleted = lead.convertedAt != null;
    final isAccessible = lead.approvedAt != null;
    
    return StageInfo(
      stage: KYCStage.conversion,
      title: "Account Opening",
      description: "Final account activation",
      iconName: "account_box",
      isCompleted: isCompleted,
      isAccessible: isAccessible,
      isCurrent: lead.leadStatus == LeadStatus.approved,
      completedAt: lead.convertedAt,
      statusText: isCompleted ? "Account Activated" : 
                  isAccessible ? "Pending Activation" : "Locked",
      statusColorName: isCompleted ? completedColorName : 
                       isAccessible ? pendingColorName : inaccessibleColorName,
    );
  }
}