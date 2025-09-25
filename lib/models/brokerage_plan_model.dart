// lib/models/brokerage_plan_model.dart
import 'package:equatable/equatable.dart';

class BrokeragePlanModel extends Equatable {
  final String id;
  final String branchName;
  final String businessType; // 'Branch' or 'Franchisee'
  final String segmentType;
  final String planDetails;
  final DateTime createdAt;
  final String planName;                      // FIXED: Moved to correct position
  final Map<String, String> brokerageRates;  // FIXED: Moved to correct position

  // Parsed plan details
  final String? deliveryRate;
  final String? tradingRate;
  final String? minimumCharge;
  final String? upperLimit;
  final String? flatRate;

  const BrokeragePlanModel({
    required this.id,
    required this.branchName,
    required this.businessType,
    required this.segmentType,
    required this.planDetails,
    required this.createdAt,
    required this.planName,           // FIXED: Moved to required section
    required this.brokerageRates,     // FIXED: Moved to required section
    this.deliveryRate,
    this.tradingRate,
    this.minimumCharge,
    this.upperLimit,
    this.flatRate,
  });

  // Factory constructor from JSON
  factory BrokeragePlanModel.fromJson(Map<String, dynamic> json) {
    final parsedDetails = _parsePlanDetails(json['plan_details'] ?? '');

    return BrokeragePlanModel(
      id: json['id'] ?? '',
      branchName: json['branch_name'] ?? '',
      businessType: json['business_type'] ?? '',
      segmentType: json['segment_type'] ?? '',
      planDetails: json['plan_details'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      planName: json['plan_name'] ?? '${json['segment_type'] ?? 'Standard'} Plan',  // FIXED: Provide value
      brokerageRates: Map<String, String>.from(json['brokerage_rates'] ?? {}),      // FIXED: Provide value
      deliveryRate: parsedDetails['deliveryRate'],
      tradingRate: parsedDetails['tradingRate'],
      minimumCharge: parsedDetails['minimumCharge'],
      upperLimit: parsedDetails['upperLimit'],
      flatRate: parsedDetails['flatRate'],
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'branch_name': branchName,
      'business_type': businessType,
      'segment_type': segmentType,
      'plan_details': planDetails,
      'plan_name': planName,
      'brokerage_rates': brokerageRates,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Parse plan details string into structured data
  static Map<String, String?> _parsePlanDetails(String planDetails) {
    final result = <String, String?>{};

    try {
      // Examples to parse:
      // "Del - 0.30% Min - 0.05 Paise UL - 10"
      // "Trd - 0.30% Min - 0.02 Paise UL - 10"
      // "FLAT 75 RS_COMM OPTION"
      // "0.00% for Buy & 0.00% for Redemption"

      if (planDetails.contains('FLAT')) {
        // Handle flat rate: "FLAT 75 RS_COMM OPTION"
        final flatMatch = RegExp(r'FLAT (\d+)').firstMatch(planDetails);
        if (flatMatch != null) {
          result['flatRate'] = '₹${flatMatch.group(1)}';
        }
      } else if (planDetails.contains('Del -')) {
        // Handle delivery rate: "Del - 0.30% Min - 0.05 Paise UL - 10"
        final delMatch = RegExp(r'Del - ([\d.]+)%').firstMatch(planDetails);
        if (delMatch != null) {
          result['deliveryRate'] = '${delMatch.group(1)}%';
        }
      } else if (planDetails.contains('Trd -')) {
        // Handle trading rate: "Trd - 0.30% Min - 0.02 Paise UL - 10"
        final trdMatch = RegExp(r'Trd - ([\d.]+)%').firstMatch(planDetails);
        if (trdMatch != null) {
          result['tradingRate'] = '${trdMatch.group(1)}%';
        }
      }

      // Parse minimum charge
      final minMatch = RegExp(r'Min - ([\d.]+) Paise').firstMatch(planDetails);
      if (minMatch != null) {
        result['minimumCharge'] = '₹${minMatch.group(1)} Paise';
      }

      // Parse upper limit
      final ulMatch = RegExp(r'UL - (\d+)').firstMatch(planDetails);
      if (ulMatch != null) {
        result['upperLimit'] = '₹${ulMatch.group(1)}';
      }

      // Handle special cases like Mutual Fund
      if (planDetails.contains('0.00% for Buy & 0.00% for Redemption')) {
        result['tradingRate'] = 'Free';
        result['deliveryRate'] = 'Free';
      }
    } catch (e) {
      print('Error parsing plan details: $e');
    }

    return result;
  }

  // Get display rate for UI
  String getDisplayRate() {
    if (flatRate != null) {
      return flatRate!;
    } else if (deliveryRate != null) {
      return deliveryRate!;
    } else if (tradingRate != null) {
      return tradingRate!;
    } else {
      return 'Contact RM';
    }
  }

  // Get full display text for UI
  String getFullDisplayText() {
    if (planDetails.contains('0.00% for Buy & 0.00% for Redemption')) {
      return 'Free - No charges for Buy & Redemption';
    } else if (flatRate != null) {
      return 'Flat Rate: $flatRate per transaction';
    } else {
      return planDetails;
    }
  }

  // Copy with method
  BrokeragePlanModel copyWith({
    String? id,
    String? branchName,
    String? businessType,
    String? segmentType,
    String? planDetails,
    String? planName,
    Map<String, String>? brokerageRates,
    DateTime? createdAt,
    String? deliveryRate,
    String? tradingRate,
    String? minimumCharge,
    String? upperLimit,
    String? flatRate,
  }) {
    return BrokeragePlanModel(
      id: id ?? this.id,
      branchName: branchName ?? this.branchName,
      businessType: businessType ?? this.businessType,
      segmentType: segmentType ?? this.segmentType,
      planDetails: planDetails ?? this.planDetails,
      planName: planName ?? this.planName,
      brokerageRates: brokerageRates ?? this.brokerageRates,
      createdAt: createdAt ?? this.createdAt,
      deliveryRate: deliveryRate ?? this.deliveryRate,
      tradingRate: tradingRate ?? this.tradingRate,
      minimumCharge: minimumCharge ?? this.minimumCharge,
      upperLimit: upperLimit ?? this.upperLimit,
      flatRate: flatRate ?? this.flatRate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        branchName,
        businessType,
        segmentType,
        planDetails,
        planName,
        brokerageRates,
        createdAt,
        deliveryRate,
        tradingRate,
        minimumCharge,
        upperLimit,
        flatRate,
      ];
}

// Type alias to match what the screen expects
typedef BrokeragePlan = BrokeragePlanModel;

// Extension to add convenient getters
extension BrokeragePlanExtension on BrokeragePlanModel {
  // Screen expects these properties - now they just return the actual fields
  String get planId => id;
}