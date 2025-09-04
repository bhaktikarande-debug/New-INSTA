// lib/services/supabase_service.dart - UPDATED WITH DP TARIFF AND SEBI MTF SUPPORT

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/nominee_model.dart';

/// Supabase Service - Handles all database operations with DP tariff and SEBI MTF support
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
  // PAN OPERATIONS WITH STAGE TRACKING AND CVL KRA MODE - FIXED DATE FORMAT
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

  /// Update lead with PAN details and CVL KRA mode - FIXED DATE FORMAT
  Future<ClientLead> updateLeadWithPanAndCvlMode(
    String leadId,
    String panNumber,
    String fullName,
    String dateOfBirth,
    String? cvlKraMode,
  ) async {
    try {
      print('💾 SupabaseService: Saving PAN details to database...');
      print('   PAN: $panNumber');
      print('   Name: $fullName');
      print('   DOB: $dateOfBirth');
      print('   CVL Mode: $cvlKraMode');

      // FIXED: Handle date format conversion from DD/MM/YYYY to YYYY-MM-DD if needed
      String formattedDateOfBirth = dateOfBirth;
      try {
        // Check if date is in DD/MM/YYYY format and convert to YYYY-MM-DD
        if (dateOfBirth.contains('/')) {
          final parts = dateOfBirth.split('/');
          if (parts.length == 3) {
            final day = parts[0].padLeft(2, '0');
            final month = parts[1].padLeft(2, '0');
            final year = parts[2];
            formattedDateOfBirth = '$year-$month-$day';
            print(
                '📅 Date format converted: $dateOfBirth → $formattedDateOfBirth');
          }
        }
        // If already in YYYY-MM-DD format, keep as is
        else if (dateOfBirth.contains('-')) {
          formattedDateOfBirth = dateOfBirth;
          print('📅 Date already in correct format: $formattedDateOfBirth');
        }
      } catch (e) {
        print('⚠️ Date format conversion error: $e');
        // Keep original format if conversion fails
      }

      final now = DateTime.now();
      final response = await _supabase
          .from('client_leads')
          .update({
            'pan_number': panNumber,
            'full_name': fullName,
            'date_of_birth':
                formattedDateOfBirth, // FIXED: Use converted date format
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

      print(
          '✅ SupabaseService: PAN details saved successfully with CVL mode: $cvlKraMode');
      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ SupabaseService: Failed to update lead with PAN details: $e');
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
  // BASIC DETAILS OPERATIONS
  // =================

  /// Update client lead with basic details and mark as basic details completed
  // lib/services/supabase_service.dart - UPDATED: Basic details method without Aadhaar

  // =================
  // BASIC DETAILS OPERATIONS - UPDATED: No Aadhaar field
  // =================

  /// Update client lead with basic details and mark as basic details completed - UPDATED: No Aadhaar
  Future<ClientLead> updateClientLeadWithBasicDetails(
    String leadId, {
    required String firstName,
    String? middleName,
    required String lastName,
    required Gender gender,
    required String motherName,
    required MaritalStatus maritalStatus,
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

      // UPDATED: Convert enum values to numeric values (no Aadhaar field)
      final response = await _supabase
          .from('client_leads')
          .update({
            'first_name': firstName,
            'middle_name': middleName,
            'last_name': lastName,
            'gender': gender.name,
            'mother_name': motherName,
            'marital_status': maritalStatus.name,
            'political_exposed': politicalExposed,
            // UPDATED: Convert enums to numbers since database columns are NUMERIC (no Aadhaar)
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

      print('✅ SupabaseService: Database update successful (without Aadhaar)');
      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ SupabaseService: Database error: $e');
      throw Exception(
          'Failed to update lead with basic details: ${e.toString()}');
    }
  }
  // =================
  // NOMINATION OPERATIONS
  // =================

  /// Update client lead with nomination details and mark as nomination completed
  Future<ClientLead> updateClientLeadWithNomination(
    String leadId, {
    required NominationStatus nominationStatus,
    DpStatementDisplay? dpStatementDisplay,
  }) async {
    try {
      final now = DateTime.now();

      print('💾 SupabaseService: Updating nomination details...');
      print('   Nomination Status: ${nominationStatus.name}');
      print('   DP Statement Display: ${dpStatementDisplay?.name ?? "null"}');

      final response = await _supabase
          .from('client_leads')
          .update({
            'nomination_status': nominationStatus.name,
            'dp_statement_display': dpStatementDisplay?.name,
            'lead_status': 'nominationCompleted',
            'updated_at': now.toIso8601String(),
            'nomination_completed_at': now.toIso8601String(),
          })
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to update lead with nomination');
      }

      print('✅ SupabaseService: Nomination update successful');
      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ SupabaseService: Nomination error: $e');
      throw Exception('Failed to update lead with nomination: ${e.toString()}');
    }
  }

  // =================
  // SEGMENT SELECTION OPERATIONS - UPDATED WITH DP TARIFF AND SEBI MTF
  // =================

  /// Update client lead with segment selection details and mark as segment selected - UPDATED
  Future<ClientLead> updateClientLeadWithSegments(
    String leadId, {
    required DpType dpType,
    String? dpTariff, // NEW
    required List<String> selectedSegments,
    required bool derivativeSegmentsSelected,
    bool? sebiMtfSelected, // NEW
    double? sebiMtfRate, // NEW
    String? aiRecommendedBrokerage,
    String? selectedBrokerage,
    required bool incomeProofRequired,
  }) async {
    try {
      final now = DateTime.now();

      print('💾 SupabaseService: Updating segment selection...');
      print('   DP Type: ${dpType.name}');
      print('   DP Tariff: ${dpTariff ?? "null"}');
      print('   Segments: $selectedSegments');
      print('   Derivatives: $derivativeSegmentsSelected');
      print('   SEBI MTF Selected: ${sebiMtfSelected ?? false}');
      print('   SEBI MTF Rate: ${sebiMtfRate ?? "null"}%');
      print('   AI Brokerage: $aiRecommendedBrokerage');
      print('   Selected Brokerage: $selectedBrokerage');
      print('   Income Proof: $incomeProofRequired');

      final response = await _supabase
          .from('client_leads')
          .update({
            'dp_type': dpType.name,
            'dp_tariff': dpTariff ?? 'T_30', // NEW with default
            'selected_segments': selectedSegments,
            'derivative_segments_selected': derivativeSegmentsSelected,
            'sebi_mtf_selected': sebiMtfSelected ?? false, // NEW
            'sebi_mtf_rate': sebiMtfRate, // NEW
            'ai_recommended_brokerage': aiRecommendedBrokerage,
            'selected_brokerage': selectedBrokerage,
            'income_proof_required': incomeProofRequired,
            'lead_status': 'segmentSelected',
            'updated_at': now.toIso8601String(),
            'segment_selected_at': now.toIso8601String(),
          })
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to update lead with segments');
      }

      print('✅ SupabaseService: Segment selection update successful');
      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ SupabaseService: Segment selection error: $e');
      throw Exception('Failed to update lead with segments: ${e.toString()}');
    }
  }

  /// Get segment selection data for lead - UPDATED
  Future<Map<String, dynamic>?> getSegmentSelectionForLead(
      String leadId) async {
    try {
      final response = await _supabase
          .from('client_leads')
          .select(
              'dp_type, dp_tariff, selected_segments, derivative_segments_selected, sebi_mtf_selected, sebi_mtf_rate, ai_recommended_brokerage, selected_brokerage, income_proof_required')
          .eq('id', leadId)
          .single();

      return response;
    } catch (e) {
      print('Error getting segment selection for lead $leadId: $e');
      return null;
    }
  }

  // =================
  // NOMINEE OPERATIONS
  // =================

  /// Save nominees to database
  Future<List<Nominee>> saveNominees(
      String clientLeadId, List<Nominee> nominees) async {
    try {
      print('💾 SupabaseService: Saving ${nominees.length} nominees...');

      // First, delete any existing nominees for this lead
      await _supabase
          .from('nominees')
          .delete()
          .eq('client_lead_id', clientLeadId);

      final savedNominees = <Nominee>[];

      // Save each nominee
      for (final nominee in nominees) {
        print('   Saving nominee ${nominee.nomineeOrder}: ${nominee.fullName}');

        final nomineeJson = nominee.toJson();

        final response = await _supabase
            .from('nominees')
            .insert(nomineeJson)
            .select()
            .single();

        savedNominees.add(Nominee.fromJson(response));
      }

      // Update client lead with nominee summary
      final totalNominees = savedNominees.length;
      final totalSharePercentage = savedNominees.fold(
          0.0, (sum, nominee) => sum + nominee.sharePercentage);

      await _supabase.from('client_leads').update({
        'total_nominees': totalNominees,
        'total_nomination_percentage': totalSharePercentage,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', clientLeadId);

      print('✅ SupabaseService: Successfully saved $totalNominees nominees');
      return savedNominees;
    } catch (e) {
      print('❌ SupabaseService: Failed to save nominees: $e');
      throw Exception('Failed to save nominees: ${e.toString()}');
    }
  }

  /// Get nominees for a client lead
  Future<List<Nominee>> getNomineesForLead(String clientLeadId) async {
    try {
      final response = await _supabase
          .from('nominees')
          .select()
          .eq('client_lead_id', clientLeadId)
          .order('nominee_order', ascending: true);

      return response.map<Nominee>((json) => Nominee.fromJson(json)).toList();
    } catch (e) {
      print('Error getting nominees for lead $clientLeadId: $e');
      return [];
    }
  }

  /// Update nominees registered status - FIXED TO AVOID ENUM CONVERSION ISSUES
  Future<ClientLead> markNomineesRegistered(
      String leadId, List<Nominee> nominees) async {
    try {
      final now = DateTime.now();
      final totalNominees = nominees.length;
      final totalSharePercentage =
          nominees.fold(0.0, (sum, nominee) => sum + nominee.sharePercentage);

      print('💾 SupabaseService: Marking nominees registered...');
      print('   Lead ID: $leadId');
      print('   Total Nominees: $totalNominees');
      print('   Total Share: ${totalSharePercentage}%');

      // FIXED: Only update fields that won't cause enum conversion issues
      final response = await _supabase
          .from('client_leads')
          .update({
            'lead_status': 'nomineesRegistered',
            'total_nominees': totalNominees,
            'total_nomination_percentage': totalSharePercentage,
            'nominees_registered_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
            // REMOVED: Don't update enum fields that might cause conversion issues
          })
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to mark nominees registered');
      }

      print('✅ SupabaseService: Nominees registered successfully');
      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ SupabaseService: Failed to mark nominees registered: $e');
      throw Exception('Failed to mark nominees registered: ${e.toString()}');
    }
  }

  /// Delete nominee
  Future<void> deleteNominee(String nomineeId) async {
    try {
      await _supabase.from('nominees').delete().eq('id', nomineeId);
    } catch (e) {
      throw Exception('Failed to delete nominee: ${e.toString()}');
    }
  }

  /// Update nominee
  Future<Nominee> updateNominee(Nominee nominee) async {
    try {
      final response = await _supabase
          .from('nominees')
          .update(nominee.toJson())
          .eq('id', nominee.id)
          .select()
          .single();

      return Nominee.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update nominee: ${e.toString()}');
    }
  }

  /// Simple status update without enum conversion issues - BACKUP METHOD
  Future<ClientLead> updateLeadStatusSimple(String leadId, String status,
      {int? totalNominees, double? totalNominationPercentage}) async {
    try {
      final now = DateTime.now();

      final updateData = <String, dynamic>{
        'lead_status': status,
        'updated_at': now.toIso8601String(),
      };

      // Add nominee-specific fields if provided
      if (totalNominees != null) {
        updateData['total_nominees'] = totalNominees;
      }
      if (totalNominationPercentage != null) {
        updateData['total_nomination_percentage'] = totalNominationPercentage;
      }

      // Add timestamp for specific statuses
      if (status == 'nomineesRegistered') {
        updateData['nominees_registered_at'] = now.toIso8601String();
      } else if (status == 'segmentSelected') {
        updateData['segment_selected_at'] = now.toIso8601String();
      } else if (status == 'previewCompleted') {
        updateData['preview_completed_at'] = now.toIso8601String();
      }

      print('💾 SupabaseService: Simple status update to: $status');

      final response = await _supabase
          .from('client_leads')
          .update(updateData)
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to update lead status');
      }

      print('✅ SupabaseService: Status updated successfully to: $status');
      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ SupabaseService: Failed to update status: $e');
      throw Exception('Failed to update lead status: ${e.toString()}');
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
  // DASHBOARD OPERATIONS - ENHANCED WITH SEGMENT SELECTION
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

      // Calculate stage completion analytics - ENHANCED WITH SEGMENT SELECTION
      final stageCompletionTimes = <String, List<Duration>>{
        'email_registration': [],
        'pan_verification': [],
        'bank_registration': [],
        'basic_details': [],
        'nomination': [],
        'nominee_registration': [],
        'segment_selection': [], // NEW
        'preview_completion': [], // NEW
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

        // Calculate stage completion times - ENHANCED WITH SEGMENT SELECTION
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
            lead.nominationCompletedAt != null) {
          final nominationDuration = lead.nominationCompletedAt!
              .difference(lead.basicDetailsCompletedAt!);
          stageCompletionTimes['nomination']!.add(nominationDuration);
        }

        if (lead.nominationCompletedAt != null &&
            lead.nomineesRegisteredAt != null) {
          final nomineesDuration = lead.nomineesRegisteredAt!
              .difference(lead.nominationCompletedAt!);
          stageCompletionTimes['nominee_registration']!.add(nomineesDuration);
        }

        // NEW: Segment selection timing
        if (lead.nomineesRegisteredAt != null &&
            lead.segmentSelectedAt != null) {
          final segmentDuration =
              lead.segmentSelectedAt!.difference(lead.nomineesRegisteredAt!);
          stageCompletionTimes['segment_selection']!.add(segmentDuration);
        }

        // NEW: Preview completion timing
        if (lead.segmentSelectedAt != null && lead.previewCompletedAt != null) {
          final previewDuration =
              lead.previewCompletedAt!.difference(lead.segmentSelectedAt!);
          stageCompletionTimes['preview_completion']!.add(previewDuration);
        }

        if (lead.previewCompletedAt != null &&
            lead.documentsUploadedAt != null) {
          final docsDuration =
              lead.documentsUploadedAt!.difference(lead.previewCompletedAt!);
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
  // ANALYTICS METHODS - ENHANCED
  // =================

  /// Get average stage completion times - ENHANCED WITH SEGMENT SELECTION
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

  /// Get leads by stage completion status - ENHANCED WITH SEGMENT SELECTION
  Future<Map<String, List<ClientLead>>> getLeadsByStageCompletion() async {
    try {
      final allLeads = await getAllClientLeads();
      final stageGroups = <String, List<ClientLead>>{
        'lead_created': [],
        'email_completed': [],
        'pan_completed': [],
        'bank_completed': [],
        'basic_details_completed': [],
        'nomination_completed': [],
        'nominees_registered': [],
        'segment_selected': [], // NEW
        'preview_completed': [], // NEW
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
        } else if (lead.previewCompletedAt != null) {
          stageGroups['preview_completed']!.add(lead);
        } else if (lead.segmentSelectedAt != null) {
          stageGroups['segment_selected']!.add(lead);
        } else if (lead.nomineesRegisteredAt != null) {
          stageGroups['nominees_registered']!.add(lead);
        } else if (lead.nominationCompletedAt != null) {
          stageGroups['nomination_completed']!.add(lead);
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
