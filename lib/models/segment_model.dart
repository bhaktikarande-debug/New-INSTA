// lib/models/segment_model.dart - UPDATED FOR EARLY SELECTION
import 'package:equatable/equatable.dart';

class SegmentModel extends Equatable {
  final String segmentId;
  final String segmentName;
  final String displayName;
  final String description;
  final bool isDefault;
  final bool requiresIncomeProof;
  final List<String> associatedBrokerageTypes;
  final bool isEnabled;
  final String? disabledReason;

  const SegmentModel({
    required this.segmentId,
    required this.segmentName,
    required this.displayName,
    required this.description,
    required this.isDefault,
    required this.requiresIncomeProof,
    required this.associatedBrokerageTypes,
    this.isEnabled = true,
    this.disabledReason,
  });

  // Factory constructor from JSON
  factory SegmentModel.fromJson(Map<String, dynamic> json) {
    final brokerageTypesList = json['associated_brokerage_types'] as List<dynamic>?;
    
    return SegmentModel(
      segmentId: json['segment_id'] ?? '',
      segmentName: json['segment_name'] ?? '',
      displayName: json['display_name'] ?? json['segment_name'] ?? '',
      description: json['description'] ?? '',
      isDefault: json['is_default'] ?? false,
      requiresIncomeProof: json['requires_income_proof'] ?? false,
      associatedBrokerageTypes: brokerageTypesList?.map((e) => e.toString()).toList() ?? [],
      isEnabled: json['is_enabled'] ?? true,
      disabledReason: json['disabled_reason'],
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'segment_id': segmentId,
      'segment_name': segmentName,
      'display_name': displayName,
      'description': description,
      'is_default': isDefault,
      'requires_income_proof': requiresIncomeProof,
      'associated_brokerage_types': associatedBrokerageTypes,
      'is_enabled': isEnabled,
      'disabled_reason': disabledReason,
    };
  }

  // Copy with method
  SegmentModel copyWith({
    String? segmentId,
    String? segmentName,
    String? displayName,
    String? description,
    bool? isDefault,
    bool? requiresIncomeProof,
    List<String>? associatedBrokerageTypes,
    bool? isEnabled,
    String? disabledReason,
  }) {
    return SegmentModel(
      segmentId: segmentId ?? this.segmentId,
      segmentName: segmentName ?? this.segmentName,
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      isDefault: isDefault ?? this.isDefault,
      requiresIncomeProof: requiresIncomeProof ?? this.requiresIncomeProof,
      associatedBrokerageTypes: associatedBrokerageTypes ?? this.associatedBrokerageTypes,
      isEnabled: isEnabled ?? this.isEnabled,
      disabledReason: disabledReason ?? this.disabledReason,
    );
  }

  @override
  List<Object?> get props => [
    segmentId,
    segmentName,
    displayName,
    description,
    isDefault,
    requiresIncomeProof,
    associatedBrokerageTypes,
    isEnabled,
    disabledReason,
  ];
}

// Predefined segments for early selection
class PredefinedSegments {
  static List<SegmentModel> getAllSegments() {
    return [
      // Default segments (auto-selected in fixed plan)
      SegmentModel(
        segmentId: 'nse_cash',
        segmentName: 'NSE Cash',
        displayName: 'NSE Cash (Equity)',
        description: 'National Stock Exchange equity trading with delivery and intraday options',
        isDefault: true,
        requiresIncomeProof: false,
        associatedBrokerageTypes: ['Cash Delivery', 'Cash Trading'],
      ),
      SegmentModel(
        segmentId: 'bse_cash',
        segmentName: 'BSE Cash',
        displayName: 'BSE Cash (Equity)',
        description: 'Bombay Stock Exchange equity trading with delivery and intraday options',
        isDefault: true,
        requiresIncomeProof: false,
        associatedBrokerageTypes: ['Cash Delivery', 'Cash Trading'],
      ),
      SegmentModel(
        segmentId: 'slbm',
        segmentName: 'SLBM',
        displayName: 'Securities Lending & Borrowing',
        description: 'Securities lending and borrowing mechanism for additional income',
        isDefault: true,
        requiresIncomeProof: false,
        associatedBrokerageTypes: ['SLBS'],
      ),
      SegmentModel(
        segmentId: 'mutual_fund',
        segmentName: 'MUTUAL FUND',
        displayName: 'Mutual Funds',
        description: 'Systematic and lumpsum mutual fund investments with zero charges',
        isDefault: true,
        requiresIncomeProof: false,
        associatedBrokerageTypes: ['MUTUAL FUND'],
      ),
      
      // Optional segments (require manual selection)
      SegmentModel(
        segmentId: 'equity_fo',
        segmentName: 'F&O',
        displayName: 'Futures & Options',
        description: 'Equity derivatives trading with leverage - requires income proof',
        isDefault: false,
        requiresIncomeProof: true,
        associatedBrokerageTypes: ['Equity Derivative Future'],
      ),
      SegmentModel(
        segmentId: 'commodity',
        segmentName: 'Commodity',
        displayName: 'Commodity Trading',
        description: 'Agricultural and metal commodity futures trading - requires income proof',
        isDefault: false,
        requiresIncomeProof: true,
        associatedBrokerageTypes: ['Commodity Option'],
      ),
      SegmentModel(
        segmentId: 'currency',
        segmentName: 'Currency',
        displayName: 'Currency Trading',
        description: 'Foreign exchange derivatives trading - requires income proof',
        isDefault: false,
        requiresIncomeProof: true,
        associatedBrokerageTypes: ['Currency Future'],
      ),
    ];
  }

  static List<SegmentModel> getDefaultSegments() {
    return getAllSegments().where((segment) => segment.isDefault).toList();
  }

  static List<SegmentModel> getOptionalSegments() {
    return getAllSegments().where((segment) => !segment.isDefault).toList();
  }

  static List<SegmentModel> getIncomeProofRequiredSegments() {
    return getAllSegments().where((segment) => segment.requiresIncomeProof).toList();
  }

  static SegmentModel? findSegmentById(String segmentId) {
    try {
      return getAllSegments().firstWhere((segment) => segment.segmentId == segmentId);
    } catch (e) {
      return null;
    }
  }

  static SegmentModel? findSegmentByName(String segmentName) {
    try {
      return getAllSegments().firstWhere((segment) => segment.segmentName == segmentName);
    } catch (e) {
      return null;
    }
  }
}

// Segment selection configuration
class SegmentSelectionConfig {
  final List<SegmentModel> availableSegments;
  final List<SegmentModel> selectedSegments;
  final bool allowCustomSelection;
  final int minimumSelectionCount;
  final int maximumSelectionCount;

  const SegmentSelectionConfig({
    required this.availableSegments,
    required this.selectedSegments,
    this.allowCustomSelection = true,
    this.minimumSelectionCount = 1,
    this.maximumSelectionCount = 10,
  });

  // Validate current selection
  SegmentSelectionValidationResult validate() {
    if (selectedSegments.length < minimumSelectionCount) {
      return SegmentSelectionValidationResult(
        isValid: false,
        error: 'Please select at least $minimumSelectionCount segment(s)',
      );
    }

    if (selectedSegments.length > maximumSelectionCount) {
      return SegmentSelectionValidationResult(
        isValid: false,
        error: 'Maximum $maximumSelectionCount segments allowed',
      );
    }

    // Check if income proof required segments are selected
    final incomeProofRequired = selectedSegments
        .where((segment) => segment.requiresIncomeProof)
        .toList();

    if (incomeProofRequired.isNotEmpty) {
      return SegmentSelectionValidationResult(
        isValid: true,
        requiresIncomeProof: true,
        incomeProofRequiredSegments: incomeProofRequired,
      );
    }

    return SegmentSelectionValidationResult(isValid: true);
  }

  // Get total estimated brokerage types count
  int getTotalBrokerageTypesCount() {
    final uniqueBrokerageTypes = <String>{};
    for (final segment in selectedSegments) {
      uniqueBrokerageTypes.addAll(segment.associatedBrokerageTypes);
    }
    return uniqueBrokerageTypes.length;
  }

  // Check if selection includes derivatives
  bool includesDerivatives() {
    return selectedSegments.any((segment) => 
      segment.segmentId == 'equity_fo' ||
      segment.segmentId == 'commodity' ||
      segment.segmentId == 'currency'
    );
  }

  // Copy with method
  SegmentSelectionConfig copyWith({
    List<SegmentModel>? availableSegments,
    List<SegmentModel>? selectedSegments,
    bool? allowCustomSelection,
    int? minimumSelectionCount,
    int? maximumSelectionCount,
  }) {
    return SegmentSelectionConfig(
      availableSegments: availableSegments ?? this.availableSegments,
      selectedSegments: selectedSegments ?? this.selectedSegments,
      allowCustomSelection: allowCustomSelection ?? this.allowCustomSelection,
      minimumSelectionCount: minimumSelectionCount ?? this.minimumSelectionCount,
      maximumSelectionCount: maximumSelectionCount ?? this.maximumSelectionCount,
    );
  }
}

// Segment selection validation result
class SegmentSelectionValidationResult extends Equatable {
  final bool isValid;
  final String? error;
  final bool requiresIncomeProof;
  final List<SegmentModel> incomeProofRequiredSegments;

  const SegmentSelectionValidationResult({
    required this.isValid,
    this.error,
    this.requiresIncomeProof = false,
    this.incomeProofRequiredSegments = const [],
  });

  @override
  List<Object?> get props => [
    isValid,
    error,
    requiresIncomeProof,
    incomeProofRequiredSegments,
  ];
}

// Segment group model for UI organization
class SegmentGroup extends Equatable {
  final String groupId;
  final String groupName;
  final String description;
  final List<SegmentModel> segments;
  final bool isExpanded;

  const SegmentGroup({
    required this.groupId,
    required this.groupName,
    required this.description,
    required this.segments,
    this.isExpanded = true,
  });

  @override
  List<Object?> get props => [groupId, groupName, description, segments, isExpanded];
}

// Predefined segment groups for UI
class PredefinedSegmentGroups {
  static List<SegmentGroup> getSegmentGroups() {
    return [
      SegmentGroup(
        groupId: 'default_segments',
        groupName: 'Default Segments',
        description: 'Pre-selected segments included in all plans',
        segments: PredefinedSegments.getDefaultSegments(),
        isExpanded: true,
      ),
      SegmentGroup(
        groupId: 'derivative_segments',
        groupName: 'Derivative Segments',
        description: 'Advanced trading segments requiring income proof',
        segments: PredefinedSegments.getOptionalSegments(),
        isExpanded: false,
      ),
    ];
  }
}