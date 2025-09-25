// lib/models/dp_configuration_model.dart
import 'package:equatable/equatable.dart';

class DpConfigurationModel extends Equatable {
  final String id;
  final String dpType; // 'CDSL' or 'NSDL'
  final String dpTariff; // 'T_30', 'T_120', 'T_365'
  final String displayName;
  final String description;
  final String estimatedCharges;
  final List<String> benefits;
  final bool isDefault;
  final bool isRecommended;

  const DpConfigurationModel({
    required this.id,
    required this.dpType,
    required this.dpTariff,
    required this.displayName,
    required this.description,
    required this.estimatedCharges,
    required this.benefits,
    this.isDefault = false,
    this.isRecommended = false,
  });

  // Factory constructor from JSON
  factory DpConfigurationModel.fromJson(Map<String, dynamic> json) {
    final benefitsList = json['benefits'] as List<dynamic>?;
    
    return DpConfigurationModel(
      id: json['id'] ?? '',
      dpType: json['dp_type'] ?? 'CDSL',
      dpTariff: json['dp_tariff'] ?? 'T_30',
      displayName: json['display_name'] ?? '',
      description: json['description'] ?? '',
      estimatedCharges: json['estimated_charges'] ?? '',
      benefits: benefitsList?.map((e) => e.toString()).toList() ?? [],
      isDefault: json['is_default'] ?? false,
      isRecommended: json['is_recommended'] ?? false,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dp_type': dpType,
      'dp_tariff': dpTariff,
      'display_name': displayName,
      'description': description,
      'estimated_charges': estimatedCharges,
      'benefits': benefits,
      'is_default': isDefault,
      'is_recommended': isRecommended,
    };
  }

  // Get combined display text
  String getFullDisplayName() {
    return '$dpType - $displayName';
  }

  // Get settlement description
  String getSettlementDescription() {
    switch (dpTariff) {
      case 'T_30':
        return 'Monthly settlement with lower per-transaction charges';
      case 'T_120':
        return 'Quarterly settlement with balanced charges';
      case 'T_365':
        return 'Annual settlement with upfront payment discount';
      default:
        return description;
    }
  }

  // Check if this is the optimal choice for user
  bool isOptimalFor({
    required int expectedMonthlyTransactions,
    required String userPreference, // 'low_cost', 'balanced', 'convenience'
  }) {
    if (userPreference == 'low_cost') {
      return dpTariff == 'T_365'; // Annual is usually cheapest overall
    } else if (userPreference == 'convenience') {
      return dpTariff == 'T_30'; // Monthly is most convenient
    } else {
      return dpTariff == 'T_120'; // Quarterly is balanced
    }
  }

  // Copy with method
  DpConfigurationModel copyWith({
    String? id,
    String? dpType,
    String? dpTariff,
    String? displayName,
    String? description,
    String? estimatedCharges,
    List<String>? benefits,
    bool? isDefault,
    bool? isRecommended,
  }) {
    return DpConfigurationModel(
      id: id ?? this.id,
      dpType: dpType ?? this.dpType,
      dpTariff: dpTariff ?? this.dpTariff,
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      estimatedCharges: estimatedCharges ?? this.estimatedCharges,
      benefits: benefits ?? this.benefits,
      isDefault: isDefault ?? this.isDefault,
      isRecommended: isRecommended ?? this.isRecommended,
    );
  }

  @override
  List<Object?> get props => [
    id,
    dpType,
    dpTariff,
    displayName,
    description,
    estimatedCharges,
    benefits,
    isDefault,
    isRecommended,
  ];
}

// Predefined DP configurations
class PredefinedDpConfigurations {
  static List<DpConfigurationModel> getAllConfigurations() {
    return [
      // CDSL Configurations
      DpConfigurationModel(
        id: 'cdsl_t30',
        dpType: 'CDSL',
        dpTariff: 'T_30',
        displayName: 'T+30 (Monthly Settlement)',
        description: 'Monthly settlement with pay-as-you-trade model',
        estimatedCharges: '₹15-20 per month + transaction charges',
        benefits: [
          'Lower upfront costs',
          'Pay only for actual trades',
          'Monthly statement generation',
          'Suitable for occasional traders',
        ],
        isDefault: true,
        isRecommended: true,
      ),
      DpConfigurationModel(
        id: 'cdsl_t120',
        dpType: 'CDSL',
        dpTariff: 'T_120',
        displayName: 'T+120 (Quarterly Settlement)',
        description: 'Quarterly settlement with balanced charges',
        estimatedCharges: '₹40-50 per quarter',
        benefits: [
          'Balanced cost structure',
          'Quarterly statement cycle',
          'Good for regular traders',
          'Moderate upfront payment',
        ],
        isDefault: false,
        isRecommended: false,
      ),
      DpConfigurationModel(
        id: 'cdsl_t365',
        dpType: 'CDSL',
        dpTariff: 'T_365',
        displayName: 'T+365 (Annual Settlement)',
        description: 'Annual settlement with discounted rates',
        estimatedCharges: '₹150-200 per year (discounted)',
        benefits: [
          'Best value for active traders',
          'Annual discount applied',
          'Yearly statement cycle',
          'Lowest per-transaction cost',
        ],
        isDefault: false,
        isRecommended: false,
      ),

      // NSDL Configurations
      DpConfigurationModel(
        id: 'nsdl_t30',
        dpType: 'NSDL',
        dpTariff: 'T_30',
        displayName: 'T+30 (Monthly Settlement)',
        description: 'NSDL monthly settlement option',
        estimatedCharges: '₹18-25 per month + transaction charges',
        benefits: [
          'NSDL depository benefits',
          'Monthly settlement cycle',
          'Alternative to CDSL',
          'Good for portfolio diversification',
        ],
        isDefault: false,
        isRecommended: false,
      ),
      DpConfigurationModel(
        id: 'nsdl_t120',
        dpType: 'NSDL',
        dpTariff: 'T_120',
        displayName: 'T+120 (Quarterly Settlement)',
        description: 'NSDL quarterly settlement option',
        estimatedCharges: '₹45-60 per quarter',
        benefits: [
          'NSDL depository benefits',
          'Quarterly settlement cycle',
          'Balanced payment structure',
          'Professional trading option',
        ],
        isDefault: false,
        isRecommended: false,
      ),
      DpConfigurationModel(
        id: 'nsdl_t365',
        dpType: 'NSDL',
        dpTariff: 'T_365',
        displayName: 'T+365 (Annual Settlement)',
        description: 'NSDL annual settlement with benefits',
        estimatedCharges: '₹160-220 per year',
        benefits: [
          'NSDL premium features',
          'Annual bulk discount',
          'Advanced reporting',
          'Institutional-grade service',
        ],
        isDefault: false,
        isRecommended: false,
      ),
    ];
  }

  static List<DpConfigurationModel> getCdslConfigurations() {
    return getAllConfigurations()
        .where((config) => config.dpType == 'CDSL')
        .toList();
  }

  static List<DpConfigurationModel> getNsdlConfigurations() {
    return getAllConfigurations()
        .where((config) => config.dpType == 'NSDL')
        .toList();
  }

  static DpConfigurationModel getDefaultConfiguration() {
    return getAllConfigurations()
        .firstWhere((config) => config.isDefault);
  }

  static DpConfigurationModel getRecommendedConfiguration() {
    return getAllConfigurations()
        .firstWhere((config) => config.isRecommended);
  }

  static DpConfigurationModel? findConfiguration({
    required String dpType,
    required String dpTariff,
  }) {
    try {
      return getAllConfigurations()
          .firstWhere((config) => 
              config.dpType == dpType && config.dpTariff == dpTariff);
    } catch (e) {
      return null;
    }
  }

  static List<DpConfigurationModel> getConfigurationsByType(String dpType) {
    return getAllConfigurations()
        .where((config) => config.dpType == dpType)
        .toList();
  }
}

// DP Selection helper
class DpSelectionHelper {
  // Get recommendation based on user profile
  static DpConfigurationModel getRecommendation({
    required int expectedMonthlyTrades,
    required double estimatedMonthlyValue,
    required String tradingStyle, // 'beginner', 'regular', 'active'
    String preferredDepository = 'CDSL',
  }) {
    String recommendedTariff;

    if (tradingStyle == 'beginner' || expectedMonthlyTrades < 5) {
      recommendedTariff = 'T_30'; // Monthly for beginners
    } else if (tradingStyle == 'active' || expectedMonthlyTrades > 20) {
      recommendedTariff = 'T_365'; // Annual for active traders
    } else {
      recommendedTariff = 'T_120'; // Quarterly for regular traders
    }

    return PredefinedDpConfigurations.findConfiguration(
      dpType: preferredDepository,
      dpTariff: recommendedTariff,
    ) ?? PredefinedDpConfigurations.getDefaultConfiguration();
  }

  // Compare configurations
  static DpComparisonResult compareConfigurations(
    DpConfigurationModel config1,
    DpConfigurationModel config2,
  ) {
    return DpComparisonResult(
      configuration1: config1,
      configuration2: config2,
      recommendedChoice: _getBetterChoice(config1, config2),
      comparisonPoints: _getComparisonPoints(config1, config2),
    );
  }

  static DpConfigurationModel _getBetterChoice(
    DpConfigurationModel config1,
    DpConfigurationModel config2,
  ) {
    // Logic to determine better choice based on various factors
    if (config1.isRecommended && !config2.isRecommended) {
      return config1;
    } else if (config2.isRecommended && !config1.isRecommended) {
      return config2;
    } else {
      // Default to the one with T_30 (monthly) as it's most flexible
      return config1.dpTariff == 'T_30' ? config1 : config2;
    }
  }

  static List<String> _getComparisonPoints(
    DpConfigurationModel config1,
    DpConfigurationModel config2,
  ) {
    final points = <String>[];
    
    // Compare charges
    points.add('Charges: ${config1.estimatedCharges} vs ${config2.estimatedCharges}');
    
    // Compare settlement cycles
    points.add('Settlement: ${config1.displayName} vs ${config2.displayName}');
    
    // Compare depository types
    if (config1.dpType != config2.dpType) {
      points.add('Depository: ${config1.dpType} vs ${config2.dpType}');
    }

    return points;
  }
}

// DP comparison result
class DpComparisonResult extends Equatable {
  final DpConfigurationModel configuration1;
  final DpConfigurationModel configuration2;
  final DpConfigurationModel recommendedChoice;
  final List<String> comparisonPoints;

  const DpComparisonResult({
    required this.configuration1,
    required this.configuration2,
    required this.recommendedChoice,
    required this.comparisonPoints,
  });

  @override
  List<Object?> get props => [
    configuration1,
    configuration2,
    recommendedChoice,
    comparisonPoints,
  ];
}

// DP configuration validation
class DpConfigurationValidation {
  static DpValidationResult validate(DpConfigurationModel configuration) {
    final warnings = <String>[];
    final recommendations = <String>[];

    // Add warnings for expensive options
    if (configuration.dpTariff == 'T_365') {
      warnings.add('Annual payment required upfront');
      recommendations.add('Best for active traders (20+ trades/month)');
    }

    // Add recommendations for beginners
    if (configuration.dpTariff == 'T_30') {
      recommendations.add('Perfect for beginners and occasional traders');
      recommendations.add('Pay only for actual trading activity');
    }

    return DpValidationResult(
      isValid: true,
      warnings: warnings,
      recommendations: recommendations,
    );
  }
}

// DP validation result
class DpValidationResult extends Equatable {
  final bool isValid;
  final List<String> warnings;
  final List<String> recommendations;
  final String? error;

  const DpValidationResult({
    required this.isValid,
    this.warnings = const [],
    this.recommendations = const [],
    this.error,
  });

  @override
  List<Object?> get props => [isValid, warnings, recommendations, error];
}