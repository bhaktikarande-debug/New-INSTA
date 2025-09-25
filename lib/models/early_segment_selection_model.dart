// lib/models/early_segment_selection_model.dart
import 'package:equatable/equatable.dart';
import 'segment_model.dart';
import 'dp_configuration_model.dart';
import 'brokerage_plan_model.dart';

class EarlySegmentSelectionModel extends Equatable {
  final String id;
  final String userId;
  final String selectedBranch;
  final String planType; // 'Fixed' or 'Dynamic'
  final List<String> selectedSegments;
  final String dpType; // 'CDSL' or 'NSDL'
  final String dpTariff; // 'T_30', 'T_120', 'T_365'
  final bool sebiMtfSelected;
  final double? sebiMtfRate;
  final String selectedBrokeragePlans; // JSON string of selected plans
  final DateTime createdAt;

  const EarlySegmentSelectionModel({
    required this.id,
    required this.userId,
    required this.selectedBranch,
    required this.planType,
    required this.selectedSegments,
    required this.dpType,
    required this.dpTariff,
    required this.sebiMtfSelected,
    this.sebiMtfRate,
    required this.selectedBrokeragePlans,
    required this.createdAt,
  });

  // MISSING PROPERTIES THAT THE SCREEN EXPECTS
  bool get isSebiMtfEnabled => sebiMtfSelected;
  bool get isFixedPlan => planType == 'Fixed';

  List<SegmentModel> get optionalSegments {
    try {
      final availableSegments = PredefinedSegments.getAllSegments();
      return availableSegments
          .where((segment) =>
              !segment.isDefault &&
              selectedSegments.contains(segment.segmentId))
          .toList();
    } catch (e) {
      return [];
    }
  }

  List<String> get defaultSegments =>
      const ['NSE Cash', 'BSE Cash', 'SLBM', 'MUTUAL FUND'];

  List<String> get allSelectedSegments => selectedSegments;

  bool get incomeProofRequired => _checkIncomeProofRequired();

  DpConfigurationModel? get dpConfiguration => _getDpConfiguration();

  BrokeragePlanModel? get selectedBrokeragePlan => _getSelectedBrokeragePlan();

  bool get isValid => validate().isValid;

  // Private helper methods
  bool _checkIncomeProofRequired() {
    return selectedSegments.any((segment) =>
            segment == 'F&O' ||
            segment == 'Commodity' ||
            segment == 'Currency') ||
        sebiMtfSelected;
  }

  DpConfigurationModel? _getDpConfiguration() {
    try {
      return PredefinedDpConfigurations.findConfiguration(
        dpType: dpType,
        dpTariff: dpTariff,
      );
    } catch (e) {
      return null;
    }
  }

  BrokeragePlanModel? _getSelectedBrokeragePlan() {
    if (selectedBrokeragePlans.isEmpty || selectedBrokeragePlans == '{}') {
      return null;
    }

    try {
      return BrokeragePlanModel.fromJson({
        'plan_id': selectedBrokeragePlans,
        'plan_name': _getPlanDisplayName(selectedBrokeragePlans),
        'plan_type': 'Fixed',
        'cash_brokerage': 0.1,
        'fo_brokerage': 20.0,
        'currency_brokerage': 20.0,
        'commodity_brokerage': 20.0,
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      return null;
    }
  }

  String _getPlanDisplayName(String planId) {
    switch (planId) {
      case 'basic':
        return 'Basic Plan';
      case 'standard':
        return 'Standard Plan';
      case 'premium':
        return 'Premium Plan';
      default:
        return planId;
    }
  }

  // Factory constructor from JSON
  factory EarlySegmentSelectionModel.fromJson(Map<String, dynamic> json) {
    final segmentsList = json['selected_segments'] as List<dynamic>?;

    return EarlySegmentSelectionModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      selectedBranch: json['selected_branch'] ?? '',
      planType: json['plan_type'] ?? 'Fixed',
      selectedSegments: segmentsList?.map((e) => e.toString()).toList() ?? [],
      dpType: json['dp_type'] ?? 'CDSL',
      dpTariff: json['dp_tariff'] ?? 'T_30',
      sebiMtfSelected: json['sebi_mtf_selected'] ?? false,
      sebiMtfRate: json['sebi_mtf_rate']?.toDouble(),
      selectedBrokeragePlans:
          json['selected_brokerage_plans']?.toString() ?? '{}',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'selected_branch': selectedBranch,
      'plan_type': planType,
      'selected_segments': selectedSegments,
      'dp_type': dpType,
      'dp_tariff': dpTariff,
      'sebi_mtf_selected': sebiMtfSelected,
      'sebi_mtf_rate': sebiMtfRate,
      'selected_brokerage_plans': selectedBrokeragePlans,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create default fixed plan
  factory EarlySegmentSelectionModel.createFixedPlan({
    required String userId,
    required String selectedBranch,
    String dpType = 'CDSL',
    String dpTariff = 'T_30',
  }) {
    return EarlySegmentSelectionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      selectedBranch: selectedBranch,
      planType: 'Fixed',
      selectedSegments: const ['NSE Cash', 'BSE Cash', 'SLBM', 'MUTUAL FUND'],
      dpType: dpType,
      dpTariff: dpTariff,
      sebiMtfSelected: false,
      selectedBrokeragePlans: '{}',
      createdAt: DateTime.now(),
    );
  }

  // Validate selection
  ValidationResult validate() {
    if (selectedSegments.isEmpty) {
      return const ValidationResult(
          isValid: false, error: 'Please select at least one trading segment');
    }

    if (sebiMtfSelected && sebiMtfRate == null) {
      return const ValidationResult(
          isValid: false, error: 'Please select SEBI MTF rate');
    }

    if (planType == 'Dynamic' && selectedSegments.length < 2) {
      return const ValidationResult(
          isValid: false, error: 'Dynamic plan requires at least 2 segments');
    }

    return const ValidationResult(isValid: true);
  }

  // Copy with method
  EarlySegmentSelectionModel copyWith({
    String? id,
    String? userId,
    String? selectedBranch,
    String? planType,
    List<String>? selectedSegments,
    String? dpType,
    String? dpTariff,
    bool? sebiMtfSelected,
    double? sebiMtfRate,
    String? selectedBrokeragePlans,
    DateTime? createdAt,
  }) {
    return EarlySegmentSelectionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      selectedBranch: selectedBranch ?? this.selectedBranch,
      planType: planType ?? this.planType,
      selectedSegments: selectedSegments ?? this.selectedSegments,
      dpType: dpType ?? this.dpType,
      dpTariff: dpTariff ?? this.dpTariff,
      sebiMtfSelected: sebiMtfSelected ?? this.sebiMtfSelected,
      sebiMtfRate: sebiMtfRate ?? this.sebiMtfRate,
      selectedBrokeragePlans:
          selectedBrokeragePlans ?? this.selectedBrokeragePlans,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        selectedBranch,
        planType,
        selectedSegments,
        dpType,
        dpTariff,
        sebiMtfSelected,
        sebiMtfRate,
        selectedBrokeragePlans,
        createdAt,
      ];
}

// Validation result class
class ValidationResult extends Equatable {
  final bool isValid;
  final String? error;

  const ValidationResult({
    required this.isValid,
    this.error,
  });

  @override
  List<Object?> get props => [isValid, error];
}
