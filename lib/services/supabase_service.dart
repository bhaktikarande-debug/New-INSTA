// lib/services/supabase_service.dart - FIXED WITH ENUM CONVERSION

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';

/// Supabase Service - Handles all database operations with stage timestamps and basic details
class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // =================
  // CLIENT LEAD OPERATIONS
  // =================

  /// Create a new client lead
  Future<ClientLead> createClientLead(ClientLead clientLead) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .insert(clientLead.toJson())
          .select()
          .single();

      return ClientLead.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create client lead: ${e.toString()}');
    }
  }

  /// Update client lead with stage timestamp tracking
  Future<ClientLead> updateClientLeadWithStage(
    String leadId,
    LeadStatus newStatus, {
    String? emailAddress,
    String? fullName,
    String? panNumber,
    String? dateOfBirth,
    String? notes,
    String? cvlKraMode,
  }) async {
    try {
      // Get current lead first
      final currentLead = await getClientLeadById(leadId);
      if (currentLead == null) {
        throw Exception('Lead not found');
      }

      // Create updated lead with stage timestamp
      final updatedLead = currentLead.copyWithStageUpdate(
        newStatus: newStatus,
        emailAddress: emailAddress,
        fullName: fullName,
        panNumber: panNumber,
        dateOfBirth: dateOfBirth,
        notes: notes,
      );

      // Prepare update data
      final updateData = updatedLead.toJson();
      if (cvlKraMode != null) {
        updateData['cvl_kra_mode'] = cvlKraMode;
      }

      // Update in database
      final response = await _supabase
          .from('client_leads')
          .update(updateData)
          .eq('id', leadId)
          .select()
          .single();

      return ClientLead.fromJson(response);
    } catch (e) {
      throw Exception(
          'Failed to update client lead with stage: ${e.toString()}');
    }
  }

  /// Update client lead (legacy method - still works)
  Future<void> updateClientLead(
      String leadId, Map<String, dynamic> updates) async {
    try {
      // Add updated_at timestamp
      updates['updated_at'] = DateTime.now().toIso8601String();

      await _supabase.from('client_leads').update(updates).eq('id', leadId);
    } catch (e) {
      throw Exception('Failed to update client lead: ${e.toString()}');
    }
  }

  /// Get all client leads
  Future<List<ClientLead>> getAllClientLeads() async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select()
          .order('updated_at', ascending: false);

      return response
          .map<ClientLead>((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get client leads: ${e.toString()}');
    }
  }

  /// Get client lead by ID
  Future<ClientLead?> getClientLeadById(String leadId) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select()
          .eq('id', leadId)
          .single();

      return ClientLead.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  // =================
  // SEARCH OPERATIONS
  // =================

  /// Search leads by mobile, name, or PAN
  Future<List<ClientLead>> searchLeads(String query) async {
    try {
      if (query.isEmpty) {
        return getAllClientLeads();
      }

      final response = await _supabase
          .from('client_leads')
          .select()
          .or('mobile_number.ilike.%$query%,full_name.ilike.%$query%,pan_number.ilike.%$query%,email_address.ilike.%$query%')
          .order('updated_at', ascending: false);

      return response
          .map<ClientLead>((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search leads: ${e.toString()}');
    }
  }

  /// Filter leads by status
  Future<List<ClientLead>> getLeadsByStatus(LeadStatus status) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select()
          .eq('lead_status', status.name)
          .order('updated_at', ascending: false);

      return response
          .map<ClientLead>((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get leads by status: ${e.toString()}');
    }
  }

  /// Filter leads by relationship type
  Future<List<ClientLead>> getLeadsByRelationship(
      RelationshipType relationship) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select()
          .eq('relationship_type', relationship.name)
          .order('updated_at', ascending: false);

      return response
          .map<ClientLead>((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get leads by relationship: ${e.toString()}');
    }
  }

  // =================
  // RELATIONSHIP OPERATIONS
  // =================

  /// Get existing relationships for mobile number
  Future<List<RelationshipType>> getExistingRelationships(
      String mobileNumber) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select('relationship_type')
          .eq('mobile_number', mobileNumber)
          .neq('lead_status', 'deleted');

      return response
          .map<RelationshipType>((record) => RelationshipType.fromString(
              record['relationship_type'] as String))
          .toList();
    } catch (e) {
      return []; // Return empty list on error
    }
  }

  /// Check if mobile-relationship combination exists
  Future<bool> checkMobileRelationshipExists(
      String mobileNumber, RelationshipType relationshipType) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select('id')
          .eq('mobile_number', mobileNumber)
          .eq('relationship_type', relationshipType.name)
          .neq('lead_status', 'deleted');

      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // =================
  // EMAIL OPERATIONS WITH STAGE TRACKING
  // =================

  /// Get existing emails for a mobile number
  Future<List<String>> getEmailsForMobile(String mobileNumber) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select('email_address')
          .eq('mobile_number', mobileNumber)
          .not('email_address', 'is', null)
          .neq('email_address', '')
          .neq('lead_status', 'deleted');

      final emails = <String>{};
      for (final record in response) {
        final email = record['email_address'] as String?;
        if (email != null && email.isNotEmpty) {
          emails.add(email.toLowerCase().trim());
        }
      }

      return emails.toList();
    } catch (e) {
      print('Error getting emails for mobile $mobileNumber: $e');
      return [];
    }
  }

  /// Update lead with email and mark as email verified
  Future<ClientLead> updateLeadWithEmail(
      String leadId, String emailAddress) async {
    try {
      return await updateClientLeadWithStage(
        leadId,
        LeadStatus.emailVerified,
        emailAddress: emailAddress,
      );
    } catch (e) {
      throw Exception('Failed to update lead with email: ${e.toString()}');
    }
  }

  /// Check if email exists for mobile number
  Future<bool> emailExistsForMobile(String email, String mobileNumber) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select('id')
          .eq('mobile_number', mobileNumber)
          .eq('email_address', email.toLowerCase().trim())
          .neq('lead_status', 'deleted');

      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // =================
  // PAN OPERATIONS WITH STAGE TRACKING AND CVL KRA MODE
  // =================

  /// Check if PAN already exists in the system
  Future<List<Map<String, dynamic>>> checkPanExists(String panNumber) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select('pan_number, mobile_number, relationship_type, full_name')
          .eq('pan_number', panNumber.toUpperCase())
          .neq('lead_status', 'deleted');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  /// Update lead with PAN details and mark as PAN verified (legacy method)
  Future<ClientLead> updateLeadWithPan(String leadId, String panNumber,
      String fullName, String dateOfBirth) async {
    try {
      return await updateClientLeadWithStage(
        leadId,
        LeadStatus.panVerified,
        panNumber: panNumber,
        fullName: fullName,
        dateOfBirth: dateOfBirth,
      );
    } catch (e) {
      throw Exception('Failed to update lead with PAN: ${e.toString()}');
    }
  }

  /// Update lead with PAN details and CVL KRA mode
  Future<ClientLead> updateLeadWithPanAndCvlMode(
    String leadId,
    String panNumber,
    String fullName,
    String dateOfBirth,
    String? cvlKraMode,
  ) async {
    try {
      final now = DateTime.now();

      final response = await _supabase
          .from('client_leads')
          .update({
            'pan_number': panNumber,
            'full_name': fullName,
            'date_of_birth': dateOfBirth,
            'lead_status': 'panVerified',
            'cvl_kra_mode': cvlKraMode,
            'updated_at': now.toIso8601String(),
            'pan_registered_at': now.toIso8601String(),
          })
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to update lead');
      }

      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception(
          'Failed to update lead with PAN details: ${e.toString()}');
    }
  }

  /// Get existing PANs for a mobile number
  Future<List<String>> getExistingPans(String mobileNumber) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select('pan_number')
          .eq('mobile_number', mobileNumber)
          .not('pan_number', 'is', null)
          .neq('lead_status', 'deleted');

      return response
          .map<String>((record) => record['pan_number'] as String)
          .where((pan) => pan.isNotEmpty)
          .toSet()
          .toList();
    } catch (e) {
      return [];
    }
  }

  // =================
  // BASIC DETAILS OPERATIONS - FIXED WITH ENUM CONVERSION
  // =================

  /// Update client lead with basic details and mark as basic details completed
  Future<ClientLead> updateClientLeadWithBasicDetails(
    String leadId, {
    required String firstName,
    String? middleName,
    required String lastName,
    required Gender gender,
    required String motherName,
    required MaritalStatus maritalStatus,
    required String aadhaarLast4,
    required bool politicalExposed,
    required TradingExperience tradingExperience,
    required AnnualIncome annualIncome,
    required SourceOfIncome sourceOfIncome,
    required Education education,
  }) async {
    try {
      final now = DateTime.now();

      print(
          '💾 SupabaseService: Converting enums to numeric values for database...');
      print(
          '   Trading Experience: ${tradingExperience.name} → ${_convertTradingExperienceToDb(tradingExperience)}');
      print(
          '   Annual Income: ${annualIncome.name} → ${_convertAnnualIncomeToDb(annualIncome)}');
      print(
          '   Source of Income: ${sourceOfIncome.name} → ${_convertSourceOfIncomeToDb(sourceOfIncome)}');
      print(
          '   Education: ${education.name} → ${_convertEducationToDb(education)}');

      // FIXED: Convert enum values to numeric values (database columns are NUMERIC type)
      final response = await _supabase
          .from('client_leads')
          .update({
            'first_name': firstName,
            'middle_name': middleName,
            'last_name': lastName,
            'gender': gender.name,
            'mother_name': motherName,
            'marital_status': maritalStatus.name,
            'aadhaar_last_4': aadhaarLast4,
            'political_exposed': politicalExposed,
            // FIXED: Convert enums to numbers since database columns are NUMERIC
            'trading_experience':
                _convertTradingExperienceToDb(tradingExperience),
            'annual_income': _convertAnnualIncomeToDb(annualIncome),
            'source_of_income': _convertSourceOfIncomeToDb(sourceOfIncome),
            'education': _convertEducationToDb(education),
            'lead_status': 'basicDetailsCompleted',
            'updated_at': now.toIso8601String(),
            'basic_details_completed_at': now.toIso8601String(),
          })
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to update lead with basic details');
      }

      print('✅ SupabaseService: Database update successful');
      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ SupabaseService: Database error: $e');
      throw Exception(
          'Failed to update lead with basic details: ${e.toString()}');
    }
  }

  // =================
  // ENUM TO NUMBER CONVERSION - CORRECT ENUM VALUES
  // =================

  /// Convert TradingExperience enum to database numeric value
  int _convertTradingExperienceToDb(TradingExperience experience) {
    switch (experience) {
      case TradingExperience.none:
        return 0;
      case TradingExperience.beginner:
        return 1;
      case TradingExperience.intermediate:
        return 2;
      case TradingExperience.experienced:
        return 3;
      case TradingExperience.expert:
        return 4;
      default:
        return 0; // Default to none
    }
  }

  /// Convert AnnualIncome enum to database numeric value
  int _convertAnnualIncomeToDb(AnnualIncome income) {
    switch (income) {
      case AnnualIncome.below1lakh:
        return 1;
      case AnnualIncome.oneToThree:
        return 2;
      case AnnualIncome.threeToFive:
        return 3;
      case AnnualIncome.fiveToTen:
        return 4;
      case AnnualIncome.tenToTwenty:
        return 5;
      case AnnualIncome.twentyToFifty:
        return 6;
      case AnnualIncome.aboveFifty:
        return 7;
      default:
        return 1; // Default to lowest bracket
    }
  }

  /// Convert SourceOfIncome enum to database numeric value
  int _convertSourceOfIncomeToDb(SourceOfIncome source) {
    switch (source) {
      case SourceOfIncome.salaried:
        return 1;
      case SourceOfIncome.business:
        return 2;
      case SourceOfIncome.professional:
        return 3;
      case SourceOfIncome.agriculture:
        return 4;
      case SourceOfIncome.housewife:
        return 5;
      case SourceOfIncome.student:
        return 6;
      case SourceOfIncome.retired:
        return 7;
      case SourceOfIncome.other:
        return 8;
      default:
        return 1; // Default to salaried
    }
  }

  /// Convert Education enum to database numeric value
  int _convertEducationToDb(Education education) {
    switch (education) {
      case Education.highSchool:
        return 1;
      case Education.graduate:
        return 2;
      case Education.postGraduate:
        return 3;
      case Education.professional:
        return 4;
      case Education.doctorate:
        return 5;
      case Education.other:
        return 6;
      default:
        return 2; // Default to graduate
    }
  }

  // =================
  // STAGE-SPECIFIC UPDATE METHODS
  // =================

  /// Mark lead as documents uploaded
  Future<ClientLead> markDocumentsUploaded(String leadId) async {
    try {
      return await updateClientLeadWithStage(
          leadId, LeadStatus.documentsUploaded);
    } catch (e) {
      throw Exception('Failed to mark documents uploaded: ${e.toString()}');
    }
  }

  /// Mark lead as e-sign completed
  Future<ClientLead> markEsignCompleted(String leadId) async {
    try {
      return await updateClientLeadWithStage(leadId, LeadStatus.esignCompleted);
    } catch (e) {
      throw Exception('Failed to mark e-sign completed: ${e.toString()}');
    }
  }

  /// Mark lead as approved
  Future<ClientLead> markLeadApproved(String leadId) async {
    try {
      return await updateClientLeadWithStage(leadId, LeadStatus.approved);
    } catch (e) {
      throw Exception('Failed to mark lead approved: ${e.toString()}');
    }
  }

  /// Mark lead as converted
  Future<ClientLead> markLeadConverted(String leadId) async {
    try {
      return await updateClientLeadWithStage(leadId, LeadStatus.converted);
    } catch (e) {
      throw Exception('Failed to mark lead converted: ${e.toString()}');
    }
  }

  /// Mark lead as in progress (for legacy compatibility)
  Future<ClientLead> markLeadInProgress(String leadId) async {
    try {
      return await updateClientLeadWithStage(leadId, LeadStatus.inProgress);
    } catch (e) {
      throw Exception('Failed to mark lead in progress: ${e.toString()}');
    }
  }

  // =================
  // DASHBOARD OPERATIONS
  // =================

  /// Get dashboard statistics with stage timestamp analytics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select('*')
          .neq('lead_status', 'deleted');

      final stats = <String, dynamic>{
        'total_leads': response.length,
        'unique_mobiles': <String>{},
        'relationship_distribution': <String, int>{},
        'status_distribution': <String, int>{},
        'stage_completion_times': <String, List<Duration>>{},
      };

      // Calculate stage completion analytics
      final stageCompletionTimes = <String, List<Duration>>{
        'email_registration': [],
        'pan_verification': [],
        'bank_registration': [],
        'basic_details': [],
        'documents_upload': [],
        'esign_completion': [],
        'approval': [],
        'conversion': [],
      };

      for (final record in response) {
        final lead = ClientLead.fromJson(record);

        // Count unique mobiles
        (stats['unique_mobiles'] as Set<String>).add(record['mobile_number']);

        // Count relationships
        final relationshipType = record['relationship_type'] as String;
        final relationshipCounts =
            stats['relationship_distribution'] as Map<String, int>;
        relationshipCounts[relationshipType] =
            (relationshipCounts[relationshipType] ?? 0) + 1;

        // Count statuses
        final leadStatus = record['lead_status'] as String;
        final statusCounts = stats['status_distribution'] as Map<String, int>;
        statusCounts[leadStatus] = (statusCounts[leadStatus] ?? 0) + 1;

        // Calculate stage completion times
        if (lead.leadCreatedAt != null && lead.emailRegisteredAt != null) {
          final emailDuration =
              lead.emailRegisteredAt!.difference(lead.leadCreatedAt!);
          stageCompletionTimes['email_registration']!.add(emailDuration);
        }

        if (lead.emailRegisteredAt != null && lead.panRegisteredAt != null) {
          final panDuration =
              lead.panRegisteredAt!.difference(lead.emailRegisteredAt!);
          stageCompletionTimes['pan_verification']!.add(panDuration);
        }

        if (lead.panRegisteredAt != null && lead.bankRegisteredAt != null) {
          final bankDuration =
              lead.bankRegisteredAt!.difference(lead.panRegisteredAt!);
          stageCompletionTimes['bank_registration']!.add(bankDuration);
        }

        if (lead.bankRegisteredAt != null &&
            lead.basicDetailsCompletedAt != null) {
          final basicDetailsDuration =
              lead.basicDetailsCompletedAt!.difference(lead.bankRegisteredAt!);
          stageCompletionTimes['basic_details']!.add(basicDetailsDuration);
        }

        if (lead.basicDetailsCompletedAt != null &&
            lead.documentsUploadedAt != null) {
          final docsDuration = lead.documentsUploadedAt!
              .difference(lead.basicDetailsCompletedAt!);
          stageCompletionTimes['documents_upload']!.add(docsDuration);
        }

        if (lead.documentsUploadedAt != null && lead.esignCompletedAt != null) {
          final esignDuration =
              lead.esignCompletedAt!.difference(lead.documentsUploadedAt!);
          stageCompletionTimes['esign_completion']!.add(esignDuration);
        }

        if (lead.esignCompletedAt != null && lead.approvedAt != null) {
          final approvalDuration =
              lead.approvedAt!.difference(lead.esignCompletedAt!);
          stageCompletionTimes['approval']!.add(approvalDuration);
        }

        if (lead.approvedAt != null && lead.convertedAt != null) {
          final conversionDuration =
              lead.convertedAt!.difference(lead.approvedAt!);
          stageCompletionTimes['conversion']!.add(conversionDuration);
        }
      }

      stats['unique_mobile_count'] = (stats['unique_mobiles'] as Set).length;
      stats['all_leads'] =
          response.map((json) => ClientLead.fromJson(json)).toList();
      stats['stage_completion_times'] = stageCompletionTimes;

      return stats;
    } catch (e) {
      return {
        'total_leads': 0,
        'unique_mobile_count': 0,
        'relationship_distribution': <String, int>{},
        'status_distribution': <String, int>{},
        'all_leads': <ClientLead>[],
        'stage_completion_times': <String, List<Duration>>{},
      };
    }
  }

  // =================
  // ANALYTICS METHODS
  // =================

  /// Get average stage completion times
  Future<Map<String, Duration>> getAverageStageCompletionTimes() async {
    try {
      final stats = await getDashboardStats();
      final stageCompletionTimes =
          stats['stage_completion_times'] as Map<String, List<Duration>>;
      final averages = <String, Duration>{};

      for (final entry in stageCompletionTimes.entries) {
        if (entry.value.isNotEmpty) {
          final totalMilliseconds = entry.value
              .map((duration) => duration.inMilliseconds)
              .reduce((a, b) => a + b);
          final averageMilliseconds = totalMilliseconds ~/ entry.value.length;
          averages[entry.key] = Duration(milliseconds: averageMilliseconds);
        }
      }

      return averages;
    } catch (e) {
      return {};
    }
  }

  /// Get leads by stage completion status
  Future<Map<String, List<ClientLead>>> getLeadsByStageCompletion() async {
    try {
      final allLeads = await getAllClientLeads();
      final stageGroups = <String, List<ClientLead>>{
        'lead_created': [],
        'email_completed': [],
        'pan_completed': [],
        'bank_completed': [],
        'basic_details_completed': [],
        'documents_completed': [],
        'esign_completed': [],
        'approved': [],
        'converted': [],
      };

      for (final lead in allLeads) {
        if (lead.convertedAt != null) {
          stageGroups['converted']!.add(lead);
        } else if (lead.approvedAt != null) {
          stageGroups['approved']!.add(lead);
        } else if (lead.esignCompletedAt != null) {
          stageGroups['esign_completed']!.add(lead);
        } else if (lead.documentsUploadedAt != null) {
          stageGroups['documents_completed']!.add(lead);
        } else if (lead.basicDetailsCompletedAt != null) {
          stageGroups['basic_details_completed']!.add(lead);
        } else if (lead.bankRegisteredAt != null) {
          stageGroups['bank_completed']!.add(lead);
        } else if (lead.panRegisteredAt != null) {
          stageGroups['pan_completed']!.add(lead);
        } else if (lead.emailRegisteredAt != null) {
          stageGroups['email_completed']!.add(lead);
        } else {
          stageGroups['lead_created']!.add(lead);
        }
      }

      return stageGroups;
    } catch (e) {
      return {};
    }
  }

  // =================
  // UTILITY METHODS
  // =================

  /// Test database connection
  Future<bool> testConnection() async {
    try {
      await _supabase.from('client_leads').select('id').limit(1);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Batch update multiple leads (for data migration or bulk operations)
  Future<void> batchUpdateLeads(List<ClientLead> leads) async {
    try {
      final updates = leads.map((lead) => lead.toJson()).toList();
      await _supabase.from('client_leads').upsert(updates);
    } catch (e) {
      throw Exception('Failed to batch update leads: ${e.toString()}');
    }
  }
}
