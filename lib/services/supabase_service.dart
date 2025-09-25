// lib/services/supabase_service.dart - COMPLETE FIXED VERSION WITH MISSING METHOD

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/nominee_model.dart';

/// Supabase Service - Handles all database operations with user context and role mapping
class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // =================
  // USER MANAGEMENT OPERATIONS
  // =================

  /// Get all users for selection screen
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('is_active', true)
          .order('full_name', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to get users: ${e.toString()}');
    }
  }

  /// Search users by name, role, or location
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      if (query.isEmpty) {
        return getAllUsers();
      }

      final response = await _supabase
          .from('users')
          .select()
          .eq('is_active', true)
          .or('full_name.ilike.%$query%,user_role.ilike.%$query%,branch_location.ilike.%$query%,employee_code.ilike.%$query%')
          .order('full_name', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to search users: ${e.toString()}');
    }
  }

  /// Get user by ID
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    try {
      final response =
          await _supabase.from('users').select().eq('id', userId).single();

      return response;
    } catch (e) {
      return null;
    }
  }

  /// Create user session
  Future<Map<String, dynamic>> createUserSession(String userId) async {
    try {
      final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      final response = await _supabase
          .from('user_sessions')
          .insert({
            'id': sessionId,
            'user_id': userId,
            'session_token': sessionId,
            'is_verified': false,
            'otp_attempts': 0,
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to create user session: ${e.toString()}');
    }
  }

  /// Update session with OTP
  Future<void> updateSessionWithOtp(String sessionId, String otpCode) async {
    try {
      await _supabase.from('user_sessions').update({
        'otp_code': otpCode,
        'otp_expires_at':
            DateTime.now().add(Duration(minutes: 10)).toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', sessionId);
    } catch (e) {
      throw Exception('Failed to update session with OTP: ${e.toString()}');
    }
  }

  /// Verify OTP and mark session as verified
  Future<bool> verifyOtp(String sessionId, String enteredOtp) async {
    try {
      final session = await _supabase
          .from('user_sessions')
          .select()
          .eq('id', sessionId)
          .single();

      if (session['otp_code'] == enteredOtp) {
        await _supabase.from('user_sessions').update({
          'is_verified': true,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', sessionId);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // =================
  // CLIENT LEAD OPERATIONS - UPDATED WITH USER CONTEXT
  // =================

  /// Create a new client lead with user context - FIXED FOR NEW DATABASE STRUCTURE
  Future<ClientLead> createClientLead(
    ClientLead clientLead, {
    required String currentUserId,
    required String currentUserName,
    required String currentUserEmployeeCode,
    required String currentUserRole,
    required String currentBusinessType,
    required String currentBranchLocation,
    required String currentVertical,
  }) async {
    try {
      print('🏗️ Creating lead with user context...');
      print('   User: $currentUserName ($currentUserEmployeeCode)');
      print('   Role: $currentUserRole');
      print('   Business: $currentBusinessType');
      print('   Branch: $currentBranchLocation');

      // Prepare lead data with user context
      final leadData = clientLead.toJson();

      // Add user context fields
      leadData['user_id'] = currentUserId;
      leadData['employee_code'] = currentUserEmployeeCode;
      leadData['rm_name'] = currentUserName;
      leadData['rm_role'] = currentUserRole;
      leadData['business_type'] = currentBusinessType;
      leadData['branch_location'] = currentBranchLocation;
      leadData['vertical'] = currentVertical;

      // Set default values for required fields
      leadData['relationship_manager_id'] = currentUserId;
      leadData['relationship_manager_name'] = currentUserName;

      // Remove any null or problematic fields
      leadData.removeWhere((key, value) => value == null);

      final response = await _supabase
          .from('client_leads')
          .insert(leadData)
          .select()
          .single();

      print('✅ Lead created successfully with ID: ${response['id']}');
      return ClientLead.fromJson(response);
    } catch (e) {
      print('❌ Failed to create client lead: $e');
      throw Exception('Failed to create client lead: ${e.toString()}');
    }
  }

  /// Get all client leads for current user - UPDATED WITH USER FILTER
  Future<List<ClientLead>> getAllClientLeads({String? currentUserId}) async {
    try {
      var query = _supabase.from('client_leads').select();

      // Filter by user if provided
      if (currentUserId != null) {
        query = query.eq('user_id', currentUserId);
      }

      final response = await query.order('updated_at', ascending: false);

      return response
          .map<ClientLead>((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get client leads: ${e.toString()}');
    }
  }

  /// Search leads by mobile, name, or PAN for current user - UPDATED WITH USER FILTER
  Future<List<ClientLead>> searchLeads(String query,
      {String? currentUserId}) async {
    try {
      if (query.isEmpty) {
        return getAllClientLeads(currentUserId: currentUserId);
      }

      var searchQuery = _supabase.from('client_leads').select().or(
          'mobile_number.ilike.%$query%,full_name.ilike.%$query%,pan_number.ilike.%$query%,email_address.ilike.%$query%');

      // Filter by user if provided
      if (currentUserId != null) {
        searchQuery = searchQuery.eq('user_id', currentUserId);
      }

      final response = await searchQuery.order('updated_at', ascending: false);

      return response
          .map<ClientLead>((json) => ClientLead.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search leads: ${e.toString()}');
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
  // RELATIONSHIP OPERATIONS - UPDATED WITH USER FILTER
  // =================

  /// Get existing relationships for mobile number for current user
  Future<List<RelationshipType>> getExistingRelationships(String mobileNumber,
      {String? currentUserId}) async {
    try {
      var query = _supabase
          .from('client_leads')
          .select('relationship_type')
          .eq('mobile_number', mobileNumber)
          .neq('lead_status', 'deleted');

      // Filter by user if provided
      if (currentUserId != null) {
        query = query.eq('user_id', currentUserId);
      }

      final response = await query;

      return response
          .map<RelationshipType>((record) => RelationshipType.fromString(
              record['relationship_type'] as String))
          .toList();
    } catch (e) {
      return []; // Return empty list on error
    }
  }

  /// Check if mobile-relationship combination exists for current user
  Future<bool> checkMobileRelationshipExists(
      String mobileNumber, RelationshipType relationshipType,
      {String? currentUserId}) async {
    try {
      var query = _supabase
          .from('client_leads')
          .select('id')
          .eq('mobile_number', mobileNumber)
          .eq('relationship_type', relationshipType.name)
          .neq('lead_status', 'deleted');

      // Filter by user if provided
      if (currentUserId != null) {
        query = query.eq('user_id', currentUserId);
      }

      final response = await query;
      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // =================
  // EMAIL OPERATIONS - UPDATED WITH USER FILTER
  // =================

  /// Get existing emails for a mobile number for current user
  Future<List<String>> getEmailsForMobile(String mobileNumber,
      {String? currentUserId}) async {
    try {
      var query = _supabase
          .from('client_leads')
          .select('email_address')
          .eq('mobile_number', mobileNumber)
          .not('email_address', 'is', null)
          .neq('email_address', '')
          .neq('lead_status', 'deleted');

      // Filter by user if provided
      if (currentUserId != null) {
        query = query.eq('user_id', currentUserId);
      }

      final response = await query;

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

  /// Check if email exists for mobile number for current user
  Future<bool> emailExistsForMobile(String email, String mobileNumber,
      {String? currentUserId}) async {
    try {
      var query = _supabase
          .from('client_leads')
          .select('id')
          .eq('mobile_number', mobileNumber)
          .eq('email_address', email.toLowerCase().trim())
          .neq('lead_status', 'deleted');

      // Filter by user if provided
      if (currentUserId != null) {
        query = query.eq('user_id', currentUserId);
      }

      final response = await query;
      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // =================
  // PAN OPERATIONS - UPDATED WITH USER FILTER
  // =================

  /// Check if PAN already exists in the system for current user
  Future<List<Map<String, dynamic>>> checkPanExists(String panNumber,
      {String? currentUserId}) async {
    try {
      var query = _supabase
          .from('client_leads')
          .select('pan_number, mobile_number, relationship_type, full_name')
          .eq('pan_number', panNumber.toUpperCase())
          .neq('lead_status', 'deleted');

      // Filter by user if provided
      if (currentUserId != null) {
        query = query.eq('user_id', currentUserId);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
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
      print('💾 SupabaseService: Saving PAN details to database...');
      print('   PAN: $panNumber');
      print('   Name: $fullName');
      print('   DOB: $dateOfBirth');
      print('   CVL Mode: $cvlKraMode');

      // Handle date format conversion from DD/MM/YYYY to YYYY-MM-DD if needed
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
            'date_of_birth': formattedDateOfBirth,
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

  // =================
  // STAGE-SPECIFIC UPDATE METHODS - ADDED MISSING METHOD
  // =================

  /// Mark lead as in progress (for legacy compatibility) - MISSING METHOD ADDED
  Future<ClientLead> markLeadInProgress(String leadId) async {
    try {
      return await updateLeadStatusSimple(leadId, 'inProgress');
    } catch (e) {
      throw Exception('Failed to mark lead in progress: ${e.toString()}');
    }
  }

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

  // =================
  // DASHBOARD OPERATIONS - UPDATED WITH USER FILTER
  // =================

  /// Get dashboard statistics for current user
  Future<Map<String, dynamic>> getDashboardStats(
      {String? currentUserId}) async {
    try {
      var query = _supabase
          .from('client_leads')
          .select('*')
          .neq('lead_status', 'deleted');

      // Filter by user if provided
      if (currentUserId != null) {
        query = query.eq('user_id', currentUserId);
      }

      final response = await query;

      final stats = <String, dynamic>{
        'total_leads': response.length,
        'unique_mobiles': <String>{},
        'relationship_distribution': <String, int>{},
        'status_distribution': <String, int>{},
        'stage_completion_times': <String, List<Duration>>{},
      };

      // Process statistics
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
      }

      stats['unique_mobile_count'] = (stats['unique_mobiles'] as Set).length;
      stats['all_leads'] =
          response.map((json) => ClientLead.fromJson(json)).toList();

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
  // BASIC DETAILS OPERATIONS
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
  // NOMINATION OPERATIONS
  // =================

  /// Update client lead with nomination details
  Future<ClientLead> updateClientLeadWithNomination(
    String leadId, {
    required NominationStatus nominationStatus,
    DpStatementDisplay? dpStatementDisplay,
  }) async {
    try {
      final now = DateTime.now();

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

      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to update lead with nomination: ${e.toString()}');
    }
  }

  // =================
  // SEGMENT SELECTION OPERATIONS
  // =================

  /// Update client lead with segment selection details
  Future<ClientLead> updateClientLeadWithSegments(
    String leadId, {
    required DpType dpType,
    String? dpTariff,
    required List<String> selectedSegments,
    required bool derivativeSegmentsSelected,
    bool? sebiMtfSelected,
    double? sebiMtfRate,
    String? aiRecommendedBrokerage,
    String? selectedBrokerage,
    required bool incomeProofRequired,
  }) async {
    try {
      final now = DateTime.now();

      final response = await _supabase
          .from('client_leads')
          .update({
            'dp_type': dpType.name,
            'dp_tariff': dpTariff ?? 'T_30',
            'selected_segments': selectedSegments,
            'derivative_segments_selected': derivativeSegmentsSelected,
            'sebi_mtf_selected': sebiMtfSelected ?? false,
            'sebi_mtf_rate': sebiMtfRate,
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

      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to update lead with segments: ${e.toString()}');
    }
  }

  // =================
  // NOMINEE OPERATIONS
  // =================

  /// Save nominees to database
  Future<List<Nominee>> saveNominees(
      String clientLeadId, List<Nominee> nominees) async {
    try {
      await _supabase
          .from('nominees')
          .delete()
          .eq('client_lead_id', clientLeadId);

      final savedNominees = <Nominee>[];
      for (final nominee in nominees) {
        final nomineeJson = nominee.toJson();
        final response = await _supabase
            .from('nominees')
            .insert(nomineeJson)
            .select()
            .single();
        savedNominees.add(Nominee.fromJson(response));
      }

      final totalNominees = savedNominees.length;
      final totalSharePercentage = savedNominees.fold(
          0.0, (sum, nominee) => sum + nominee.sharePercentage);

      await _supabase.from('client_leads').update({
        'total_nominees': totalNominees,
        'total_nomination_percentage': totalSharePercentage,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', clientLeadId);

      return savedNominees;
    } catch (e) {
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
      return [];
    }
  }

  /// Mark nominees registered
  Future<ClientLead> markNomineesRegistered(
      String leadId, List<Nominee> nominees) async {
    try {
      final now = DateTime.now();
      final totalNominees = nominees.length;
      final totalSharePercentage =
          nominees.fold(0.0, (sum, nominee) => sum + nominee.sharePercentage);

      final response = await _supabase
          .from('client_leads')
          .update({
            'lead_status': 'nomineesRegistered',
            'total_nominees': totalNominees,
            'total_nomination_percentage': totalSharePercentage,
            'nominees_registered_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          })
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to mark nominees registered');
      }

      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to mark nominees registered: ${e.toString()}');
    }
  }

  /// Simple status update method
  Future<ClientLead> updateLeadStatusSimple(String leadId, String status,
      {int? totalNominees, double? totalNominationPercentage}) async {
    try {
      final now = DateTime.now();

      final updateData = <String, dynamic>{
        'lead_status': status,
        'updated_at': now.toIso8601String(),
      };

      if (totalNominees != null) {
        updateData['total_nominees'] = totalNominees;
      }
      if (totalNominationPercentage != null) {
        updateData['total_nomination_percentage'] = totalNominationPercentage;
      }

      if (status == 'nomineesRegistered') {
        updateData['nominees_registered_at'] = now.toIso8601String();
      } else if (status == 'segmentSelected') {
        updateData['segment_selected_at'] = now.toIso8601String();
      } else if (status == 'previewCompleted') {
        updateData['preview_completed_at'] = now.toIso8601String();
      } else if (status == 'inProgress') {
        updateData['updated_at'] = now.toIso8601String();
      }

      final response = await _supabase
          .from('client_leads')
          .update(updateData)
          .eq('id', leadId)
          .select()
          .single();

      if (response == null) {
        throw Exception('Failed to update lead status');
      }

      return ClientLead.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to update lead status: ${e.toString()}');
    }
  }

  // =================
  // ENUM CONVERSION HELPERS
  // =================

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
        return 0;
    }
  }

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
        return 1;
    }
  }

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
        return 1;
    }
  }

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
        return 2;
    }
  }

  /// Test database connection
  Future<bool> testConnection() async {
    try {
      await _supabase.from('client_leads').select('id').limit(1);
      return true;
    } catch (e) {
      return false;
    }
  }
}
