// lib/services/supabase_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/validation_result.dart';
import '../models/lead_summary.dart';

/// Mobile Dedupe Result
class MobileDedupeResult {
  final bool isValid;
  final String? errorMessage;
  final List<RelationshipType> existingRelationships;
  final List<RelationshipType> availableRelationships;
  final int totalRelationships;
  final Map<String, int> relationshipCounts;

  const MobileDedupeResult({
    required this.isValid,
    this.errorMessage,
    required this.existingRelationships,
    required this.availableRelationships,
    required this.totalRelationships,
    required this.relationshipCounts,
  });

  factory MobileDedupeResult.valid({
    required List<RelationshipType> existingRelationships,
    required List<RelationshipType> availableRelationships,
    required int totalRelationships,
    required Map<String, int> relationshipCounts,
  }) {
    return MobileDedupeResult(
      isValid: true,
      existingRelationships: existingRelationships,
      availableRelationships: availableRelationships,
      totalRelationships: totalRelationships,
      relationshipCounts: relationshipCounts,
    );
  }

  factory MobileDedupeResult.invalid(String errorMessage) {
    return MobileDedupeResult(
      isValid: false,
      errorMessage: errorMessage,
      existingRelationships: [],
      availableRelationships: [],
      totalRelationships: 0,
      relationshipCounts: {},
    );
  }
}

/// Supabase Service for Lead Management
class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();

  SupabaseService._();

  static const String _leadsTable = 'client_leads';
  final SupabaseClient _client = Supabase.instance.client;

  // =================
  // MOBILE DEDUPE VALIDATION - FIXED LOGIC
  // =================

  /// Check mobile number for relationship availability
  ///
  /// BUSINESS RULES:
  /// - Self: Max 1 per mobile
  /// - Spouse: Max 1 per mobile
  /// - Dependent Children: Max 2 per mobile (dependentChild, dependentChild2)
  /// - Dependent Parents: Max 2 per mobile (dependentParent, dependentParent2)
  /// - Total: Max 6 relationships per mobile
  Future<MobileDedupeResult> checkMobileRelationships(
      String mobileNumber) async {
    try {
      // Get all existing leads for this mobile number
      final response = await _client
          .from(_leadsTable)
          .select()
          .eq('mobile_number', mobileNumber);

      final List<ClientLead> existingLeads =
          (response as List).map((json) => ClientLead.fromJson(json)).toList();

      // Count relationship types
      final relationshipCounts = <String, int>{
        'self': 0,
        'spouse': 0,
        'dependentChild': 0,
        'dependentParent': 0,
      };

      final existingRelationships = <RelationshipType>[];

      for (final lead in existingLeads) {
        existingRelationships.add(lead.relationshipType);

        // Count by base relationship type
        switch (lead.relationshipType) {
          case RelationshipType.self:
            relationshipCounts['self'] = (relationshipCounts['self'] ?? 0) + 1;
            break;
          case RelationshipType.spouse:
            relationshipCounts['spouse'] =
                (relationshipCounts['spouse'] ?? 0) + 1;
            break;
          case RelationshipType.dependentChild:
          case RelationshipType.dependentChild2:
            relationshipCounts['dependentChild'] =
                (relationshipCounts['dependentChild'] ?? 0) + 1;
            break;
          case RelationshipType.dependentParent:
          case RelationshipType.dependentParent2:
            relationshipCounts['dependentParent'] =
                (relationshipCounts['dependentParent'] ?? 0) + 1;
            break;
        }
      }

      // Check total relationship limit (6 maximum)
      if (existingLeads.length >= 6) {
        return MobileDedupeResult.invalid(
            'Maximum 6 relationships allowed per mobile number. Current: ${existingLeads.length}');
      }

      // Determine available relationship types
      final availableRelationships = <RelationshipType>[];

      // Self - Max 1
      if ((relationshipCounts['self'] ?? 0) == 0) {
        availableRelationships.add(RelationshipType.self);
      }

      // Spouse - Max 1
      if ((relationshipCounts['spouse'] ?? 0) == 0) {
        availableRelationships.add(RelationshipType.spouse);
      }

      // Dependent Children - Max 2 (FIXED: Only allow 2, not 3)
      final childCount = relationshipCounts['dependentChild'] ?? 0;
      if (childCount == 0) {
        availableRelationships.add(RelationshipType.dependentChild);
      } else if (childCount == 1) {
        availableRelationships.add(RelationshipType.dependentChild2);
      }
      // Do NOT add dependentChild3 - limit is 2

      // Dependent Parents - Max 2
      final parentCount = relationshipCounts['dependentParent'] ?? 0;
      if (parentCount == 0) {
        availableRelationships.add(RelationshipType.dependentParent);
      } else if (parentCount == 1) {
        availableRelationships.add(RelationshipType.dependentParent2);
      }

      // If no relationships available, return error
      if (availableRelationships.isEmpty) {
        return MobileDedupeResult.invalid(
            'All relationship types exhausted for this mobile number.\n'
            'Current: Self(${relationshipCounts['self']}), Spouse(${relationshipCounts['spouse']}), '
            'Children(${relationshipCounts['dependentChild']}), Parents(${relationshipCounts['dependentParent']})');
      }

      return MobileDedupeResult.valid(
        existingRelationships: existingRelationships,
        availableRelationships: availableRelationships,
        totalRelationships: existingLeads.length,
        relationshipCounts: relationshipCounts,
      );
    } catch (e) {
      return MobileDedupeResult.invalid(
          'Failed to check mobile relationships: ${e.toString()}');
    }
  }

  // =================
  // LEAD CREATION
  // =================

  /// Create a new client lead with relationship validation
  Future<ValidationResult> createLead(ClientLead lead) async {
    try {
      // First validate the mobile-relationship combination
      final dedupeResult = await checkMobileRelationships(lead.mobileNumber);

      if (!dedupeResult.isValid) {
        return ValidationResult.invalid(dedupeResult.errorMessage!);
      }

      // Check if the specific relationship type is available
      if (!dedupeResult.availableRelationships
          .contains(lead.relationshipType)) {
        return ValidationResult.invalid(
            'Relationship "${lead.relationshipType.displayName}" is not available for mobile ${lead.mobileNumber}.\n'
            'Available: ${dedupeResult.availableRelationships.map((r) => r.displayName).join(', ')}');
      }

      // Create the lead in database
      final response = await _client
          .from(_leadsTable)
          .insert(lead.toJson())
          .select()
          .single();

      return ValidationResult.valid;
    } catch (e) {
      if (e
          .toString()
          .contains('duplicate key value violates unique constraint')) {
        return ValidationResult.invalid(
            'A lead with this mobile number and relationship type already exists.');
      }
      return ValidationResult.invalid('Failed to create lead: ${e.toString()}');
    }
  }

  // =================
  // LEAD RETRIEVAL
  // =================

  /// Get all leads
  Future<List<ClientLead>> getAllLeads() async {
    try {
      final response = await _client
          .from(_leadsTable)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch leads: ${e.toString()}');
    }
  }

  /// Get leads by mobile number
  Future<List<ClientLead>> getLeadsByMobile(String mobileNumber) async {
    try {
      final response = await _client
          .from(_leadsTable)
          .select()
          .eq('mobile_number', mobileNumber)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch leads by mobile: ${e.toString()}');
    }
  }

  /// Get lead by ID
  Future<ClientLead?> getLeadById(String leadId) async {
    try {
      final response = await _client
          .from(_leadsTable)
          .select()
          .eq('id', leadId)
          .maybeSingle();

      if (response == null) return null;

      return ClientLead.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch lead: ${e.toString()}');
    }
  }

  // =================
  // LEAD UPDATES
  // =================

  /// Update lead status
  Future<ValidationResult> updateLeadStatus(
    String leadId,
    LeadStatus newStatus, {
    String? notes,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'lead_status': newStatus.name,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (notes != null) {
        updateData['notes'] = notes;
      }

      await _client.from(_leadsTable).update(updateData).eq('id', leadId);

      return ValidationResult.valid;
    } catch (e) {
      return ValidationResult.invalid(
          'Failed to update lead status: ${e.toString()}');
    }
  }

  /// Update lead details
  Future<ValidationResult> updateLead(ClientLead lead) async {
    try {
      await _client.from(_leadsTable).update(lead.toJson()).eq('id', lead.id);

      return ValidationResult.valid;
    } catch (e) {
      return ValidationResult.invalid('Failed to update lead: ${e.toString()}');
    }
  }

  // =================
  // LEAD DELETION
  // =================

  /// Delete a lead
  Future<ValidationResult> deleteLead(String leadId) async {
    try {
      await _client.from(_leadsTable).delete().eq('id', leadId);

      return ValidationResult.valid;
    } catch (e) {
      return ValidationResult.invalid('Failed to delete lead: ${e.toString()}');
    }
  }

  // =================
  // ANALYTICS & REPORTING
  // =================

  /// Get lead summary statistics
  Future<LeadSummary> getLeadSummary() async {
    try {
      final leads = await getAllLeads();
      return LeadSummary.fromLeads(leads);
    } catch (e) {
      throw Exception('Failed to get lead summary: ${e.toString()}');
    }
  }

  /// Get leads by status
  Future<List<ClientLead>> getLeadsByStatus(LeadStatus status) async {
    try {
      final response = await _client
          .from(_leadsTable)
          .select()
          .eq('lead_status', status.name)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch leads by status: ${e.toString()}');
    }
  }

  /// Get leads by relationship type
  Future<List<ClientLead>> getLeadsByRelationship(
      RelationshipType relationship) async {
    try {
      final response = await _client
          .from(_leadsTable)
          .select()
          .eq('relationship_type', relationship.name)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch leads by relationship: ${e.toString()}');
    }
  }

  // =================
  // VALIDATION HELPERS
  // =================

  /// Validate mobile number format (Indian mobile numbers)
  ValidationResult validateMobileNumber(String mobile) {
    // Remove any formatting
    final cleanMobile = mobile.replaceAll(RegExp(r'[^\d]'), '');

    // Check length
    if (cleanMobile.length != 10) {
      return ValidationResult.invalid('Mobile number must be 10 digits');
    }

    // Check if starts with valid digits (6, 7, 8, 9)
    if (!RegExp(r'^[6-9]').hasMatch(cleanMobile)) {
      return ValidationResult.invalid(
          'Mobile number must start with 6, 7, 8, or 9');
    }

    return ValidationResult.valid;
  }

  /// Validate PAN number format
  ValidationResult validatePanNumber(String pan) {
    if (pan.length != 10) {
      return ValidationResult.invalid('PAN must be 10 characters');
    }

    if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(pan.toUpperCase())) {
      return ValidationResult.invalid('Invalid PAN format (e.g., ABCDE1234F)');
    }

    return ValidationResult.valid;
  }

  /// Validate Aadhaar number format
  ValidationResult validateAadhaarNumber(String aadhaar) {
    final cleanAadhaar = aadhaar.replaceAll(RegExp(r'[^\d]'), '');

    if (cleanAadhaar.length != 12) {
      return ValidationResult.invalid('Aadhaar must be 12 digits');
    }

    return ValidationResult.valid;
  }

  /// Validate email format
  ValidationResult validateEmail(String email) {
    if (email.isEmpty) {
      return ValidationResult.invalid('Email is required');
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return ValidationResult.invalid('Please enter a valid email address');
    }

    return ValidationResult.valid;
  }

  // =================
  // BULK OPERATIONS
  // =================

  /// Bulk update lead statuses
  Future<ValidationResult> bulkUpdateStatus(
    List<String> leadIds,
    LeadStatus newStatus,
  ) async {
    try {
      await _client.from(_leadsTable).update({
        'lead_status': newStatus.name,
        'updated_at': DateTime.now().toIso8601String(),
      }).in_('id', leadIds);

      return ValidationResult.valid;
    } catch (e) {
      return ValidationResult.invalid('Failed to bulk update: ${e.toString()}');
    }
  }

  /// Get relationship distribution for analytics
  Future<Map<RelationshipType, int>> getRelationshipDistribution() async {
    try {
      final leads = await getAllLeads();
      final distribution = <RelationshipType, int>{};

      for (final type in RelationshipType.values) {
        distribution[type] = 0;
      }

      for (final lead in leads) {
        distribution[lead.relationshipType] =
            (distribution[lead.relationshipType] ?? 0) + 1;
      }

      return distribution;
    } catch (e) {
      throw Exception(
          'Failed to get relationship distribution: ${e.toString()}');
    }
  }
}
