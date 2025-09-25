import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:html' as html;
import 'dart:convert';
import '../config/supabase_config.dart';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart';
import '../models/nominee_model.dart';
import '../models/user_model.dart' as app_user;
import '../models/user_session_model.dart';
import '../models/role_mapping_model.dart';

/// Enhanced Supabase Service with Early Segment Selection and Branch-Specific Brokerage
class EnhancedSupabaseService {
  // Singleton instance
  static EnhancedSupabaseService? _instance;

  final SupabaseClient? _supabase;
  final bool _isDevelopmentMode;

  // localStorage keys (fallback only)
  static const String _usersKey = 'insta_kyc_users';
  static const String _leadsKey = 'insta_kyc_leads';
  static const String _sessionsKey = 'insta_kyc_sessions';
  static const String _roleMappingsKey = 'insta_kyc_role_mappings';
  static const String _brokeragePlansKey = 'insta_kyc_brokerage_plans'; // NEW
  static const String _earlySegmentSelectionsKey = 'insta_kyc_early_segment_selections'; // NEW
  static const String _initFlagKey = 'insta_kyc_initialized';

  // Private constructor - FIXED TO CHECK SUPABASE CONFIG
  EnhancedSupabaseService._()
      : _isDevelopmentMode =
            !SupabaseConfig.isConfigured, // Use real DB when configured
        _supabase =
            SupabaseConfig.isConfigured ? Supabase.instance.client : null {
    if (SupabaseConfig.isConfigured) {
      print('✅ Enhanced Supabase Service: CONNECTED TO REAL DATABASE');
      print('📊 Database URL: ${SupabaseConfig.supabaseUrl}');
      print('🔑 Using configured API key');
    } else {
      print('🔧 Enhanced Supabase Service: FALLBACK TO BROWSER STORAGE');
      _initializePersistentData();
    }
  }

  // Singleton factory
  factory EnhancedSupabaseService() {
    _instance ??= EnhancedSupabaseService._();
    return _instance!;
  }

  /// Initialize data with browser localStorage persistence (fallback only)
  void _initializePersistentData() {
    try {
      final storage = html.window.localStorage;
      final isInitialized = storage[_initFlagKey] == 'true';

      if (!isInitialized) {
        print('📝 INITIALIZING FALLBACK BROWSER STORAGE...');
        _initializeDefaultData();
        storage[_initFlagKey] = 'true';
      } else {
        print('✅ LOADING EXISTING FALLBACK DATA...');
      }
    } catch (e) {
      print('❌ Error with localStorage: $e');
    }
  }

  void _initializeDefaultData() {
    final users = [
      {
        'id': '1',
        'employee_code': 'BD001',
        'full_name': 'John Dealer',
        'mobile_number': '9876543210',
        'email_address': 'john.dealer@company.com',
        'user_role': 'branchDealer',
        'business_type': 'branch',
        'branch_location': 'andheri',
        'vertical': 'wealth',
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'employee_code': 'BS001',
        'full_name': 'Priya Sales',
        'mobile_number': '9876543211',
        'email_address': 'priya.sales@company.com',
        'user_role': 'branchSales',
        'business_type': 'branch',
        'branch_location': 'dadar',
        'vertical': 'ebg',
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '3',
        'employee_code': 'BST001',
        'full_name': 'Rahul Sales Trader',
        'mobile_number': '9876543212',
        'email_address': 'rahul.trader@company.com',
        'user_role': 'branchSalesTrader',
        'business_type': 'branch',
        'branch_location': 'mumbaiCentral',
        'vertical': 'pwg',
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '4',
        'employee_code': 'FD001',
        'full_name': 'Amit Franchise Dealer',
        'mobile_number': '9876543213',
        'email_address': 'amit.franchise@company.com',
        'user_role': 'franchiseeDealer',
        'business_type': 'franchisee',
        'branch_location': 'ganeshFr',
        'vertical': 'wealth',
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    ];

    // Initialize brokerage plans data - NEW
    final brokeragePlans = _initializeBrokeragePlansData();

    _saveToStorage(_usersKey, users);
    _saveToStorage(_leadsKey, <Map<String, dynamic>>[]);
    _saveToStorage(_sessionsKey, <Map<String, dynamic>>[]);
    _saveToStorage(_roleMappingsKey, <Map<String, dynamic>>[]);
    _saveToStorage(_brokeragePlansKey, brokeragePlans); // NEW
    _saveToStorage(_earlySegmentSelectionsKey, <Map<String, dynamic>>[]); // NEW
  }

  // NEW: Initialize brokerage plans data based on provided requirements
  List<Map<String, dynamic>> _initializeBrokeragePlansData() {
    return [
      // Andheri Branch Plans
      {
        'id': '1',
        'branch_name': 'andheri',
        'business_type': 'branch',
        'segment_type': 'Cash Delivery',
        'plan_details': 'Del - 0.30% Min - 0.03 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '2',
        'branch_name': 'andheri',
        'business_type': 'branch',
        'segment_type': 'Cash Trading',
        'plan_details': 'Trd - 0.30% Min - 0.02 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '3',
        'branch_name': 'andheri',
        'business_type': 'branch',
        'segment_type': 'Commodity Option',
        'plan_details': 'FLAT 75 RS_COMM OPTION',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '4',
        'branch_name': 'andheri',
        'business_type': 'branch',
        'segment_type': 'Currency Future',
        'plan_details': 'Trd - 0.03% Min 0.03 Paise',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '5',
        'branch_name': 'andheri',
        'business_type': 'branch',
        'segment_type': 'Equity Derivative Future',
        'plan_details': 'TRD - 0.25% MIN - 0.25 PAISE UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '6',
        'branch_name': 'andheri',
        'business_type': 'branch',
        'segment_type': 'MUTUAL FUND',
        'plan_details': '0.00% for Buy & 0.00% for Redemption',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '7',
        'branch_name': 'andheri',
        'business_type': 'branch',
        'segment_type': 'SLBS',
        'plan_details': 'SLBS - 0.01% Min - 0.01 paise',
        'created_at': DateTime.now().toIso8601String(),
      },

      // Dadar Branch Plans
      {
        'id': '8',
        'branch_name': 'dadar',
        'business_type': 'branch',
        'segment_type': 'Cash Delivery',
        'plan_details': 'Del - 0.30% Min - 0.05 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '9',
        'branch_name': 'dadar',
        'business_type': 'branch',
        'segment_type': 'Cash Trading',
        'plan_details': 'Trd - 0.30% Min - 0.05 Paise UL - 20',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '10',
        'branch_name': 'dadar',
        'business_type': 'branch',
        'segment_type': 'Commodity Option',
        'plan_details': 'FLAT 20 RS_COMM OPTION',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '11',
        'branch_name': 'dadar',
        'business_type': 'branch',
        'segment_type': 'Currency Future',
        'plan_details': 'Trd - 0.005% Min 0.01 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '12',
        'branch_name': 'dadar',
        'business_type': 'branch',
        'segment_type': 'Equity Derivative Future',
        'plan_details': 'Trd - 0.005% Min - 0.01 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '13',
        'branch_name': 'dadar',
        'business_type': 'branch',
        'segment_type': 'MUTUAL FUND',
        'plan_details': '0.00% for Buy & 0.00% for Redemption',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '14',
        'branch_name': 'dadar',
        'business_type': 'branch',
        'segment_type': 'SLBS',
        'plan_details': 'SLBS - 0.01% MIN - 0.01 PAISE',
        'created_at': DateTime.now().toIso8601String(),
      },

      // Jog Invest Franchisee Plans
      {
        'id': '15',
        'branch_name': 'jogInvest',
        'business_type': 'franchisee',
        'segment_type': 'Cash Delivery',
        'plan_details': 'Del - 0.30% Min - 0.03 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '16',
        'branch_name': 'jogInvest',
        'business_type': 'franchisee',
        'segment_type': 'Cash Trading',
        'plan_details': 'Trd - 0.30% Min - 0.02 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '17',
        'branch_name': 'jogInvest',
        'business_type': 'franchisee',
        'segment_type': 'Commodity Option',
        'plan_details': 'FLAT 75 RS_COMM OPTION',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '18',
        'branch_name': 'jogInvest',
        'business_type': 'franchisee',
        'segment_type': 'Currency Future',
        'plan_details': 'Trd - 0.03% Min 0.03 Paise',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '19',
        'branch_name': 'jogInvest',
        'business_type': 'franchisee',
        'segment_type': 'Equity Derivative Future',
        'plan_details': 'TRD - 0.25% MIN - 0.25 PAISE UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '20',
        'branch_name': 'jogInvest',
        'business_type': 'franchisee',
        'segment_type': 'MUTUAL FUND',
        'plan_details': '0.00% for Buy & 0.00% for Redemption',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '21',
        'branch_name': 'jogInvest',
        'business_type': 'franchisee',
        'segment_type': 'SLBS',
        'plan_details': 'SLBS - 0.01% Min - 0.01 paise',
        'created_at': DateTime.now().toIso8601String(),
      },

      // RAJA Invest Franchisee Plans
      {
        'id': '22',
        'branch_name': 'rajaInvest',
        'business_type': 'franchisee',
        'segment_type': 'Cash Delivery',
        'plan_details': 'Del - 0.30% Min - 0.05 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '23',
        'branch_name': 'rajaInvest',
        'business_type': 'franchisee',
        'segment_type': 'Cash Trading',
        'plan_details': 'Trd - 0.30% Min - 0.05 Paise UL - 20',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '24',
        'branch_name': 'rajaInvest',
        'business_type': 'franchisee',
        'segment_type': 'Commodity Option',
        'plan_details': 'FLAT 20 RS_COMM OPTION',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '25',
        'branch_name': 'rajaInvest',
        'business_type': 'franchisee',
        'segment_type': 'Currency Future',
        'plan_details': 'Trd - 0.005% Min 0.01 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '26',
        'branch_name': 'rajaInvest',
        'business_type': 'franchisee',
        'segment_type': 'Equity Derivative Future',
        'plan_details': 'Trd - 0.005% Min - 0.01 Paise UL - 10',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '27',
        'branch_name': 'rajaInvest',
        'business_type': 'franchisee',
        'segment_type': 'MUTUAL FUND',
        'plan_details': '0.00% for Buy & 0.00% for Redemption',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': '28',
        'branch_name': 'rajaInvest',
        'business_type': 'franchisee',
        'segment_type': 'SLBS',
        'plan_details': 'SLBS - 0.01% MIN - 0.01 PAISE',
        'created_at': DateTime.now().toIso8601String(),
      },
    ];
  }

  void _saveToStorage(String key, List<Map<String, dynamic>> data) {
    try {
      final storage = html.window.localStorage;
      storage[key] = jsonEncode(data);
    } catch (e) {
      print('❌ Error saving to localStorage for key $key: $e');
    }
  }

  Map<String, dynamic> _loadFromStorageAsMap(String key) {
    try {
      final storage = html.window.localStorage;
      final data = storage[key];
      if (data != null && data.isNotEmpty) {
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        } else if (decoded is List) {
          // Convert list to map with index as key for backwards compatibility
          final map = <String, dynamic>{};
          for (int i = 0; i < decoded.length; i++) {
            if (decoded[i] is Map) {
              final item = Map<String, dynamic>.from(decoded[i]);
              final id = item['id']?.toString() ?? i.toString();
              map[id] = item;
            }
          }
          return map;
        }
      }
    } catch (e) {
      print('❌ Error loading from localStorage for key $key: $e');
    }
    return <String, dynamic>{};
  }

  List<Map<String, dynamic>> _loadFromStorage(String key) {
    try {
      final storage = html.window.localStorage;
      final data = storage[key];
      if (data != null && data.isNotEmpty) {
        final decoded = jsonDecode(data) as List;
        return decoded.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('❌ Error loading from localStorage for key $key: $e');
    }
    return <Map<String, dynamic>>[];
  }

  // =================
  // NEW: EARLY SEGMENT SELECTION OPERATIONS - FIXED
  // =================

  /// Get brokerage plans for a specific branch and business type
  Future<List<Map<String, dynamic>>> getBrokeragePlansForBranch(
      String branchName, String businessType) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        print('📊 Getting brokerage plans for branch: $branchName ($businessType) from REAL DATABASE');

        final response = await _supabase!
            .from('brokerage_plans')
            .select()
            .eq('branch_name', branchName)
            .eq('business_type', businessType)
            .order('segment_type');

        final List<dynamic> data = response as List<dynamic>;
        print('✅ Found ${data.length} brokerage plans in REAL DATABASE');

        return data.cast<Map<String, dynamic>>();
      } catch (e) {
        print('❌ Database error getting brokerage plans: $e');
        return _getBrokeragePlansForBranchFallback(branchName, businessType);
      }
    } else {
      return _getBrokeragePlansForBranchFallback(branchName, businessType);
    }
  }

  List<Map<String, dynamic>> _getBrokeragePlansForBranchFallback(
      String branchName, String businessType) {
    final brokeragePlans = _loadFromStorage(_brokeragePlansKey);
    final filteredPlans = brokeragePlans
        .where((plan) =>
            plan['branch_name'] == branchName &&
            plan['business_type'] == businessType)
        .toList();

    print('✅ Found ${filteredPlans.length} brokerage plans (FALLBACK)');
    return filteredPlans;
  }

  /// Get default Fixed Plan brokerage configuration
  Future<Map<String, dynamic>> getFixedPlanConfiguration() async {
    // Fixed plan configuration
    return {
      'plan_type': 'Fixed',
      'selected_segments': [
        'nse_cash',
        'bse_cash', 
        'slbm',
        'mutual_fund'
      ],
      'dp_type': 'CDSL',
      'dp_tariff': 'T_30',
      'sebi_mtf_selected': false,
      'sebi_mtf_rate': null,
      'brokerage_description': 'Fixed brokerage plan with default segments',
      'is_editable': false,
    };
  }

  /// Save early segment selection before lead creation - FIXED
  Future<String> saveEarlySegmentSelection({
    required String userId,
    required String selectedBranch,
    required String planType,
    required List<String> selectedSegments,
    required String dpType,
    required String dpTariff,
    required bool sebiMtfSelected,
    double? sebiMtfRate,
    required String selectedBrokeragePlans,
  }) async {
    final earlySegmentSelection = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'user_id': userId,
      'selected_branch': selectedBranch,
      'plan_type': planType,
      'selected_segments': selectedSegments,
      'dp_type': dpType,
      'dp_tariff': dpTariff,
      'sebi_mtf_selected': sebiMtfSelected,
      'sebi_mtf_rate': sebiMtfRate,
      'selected_brokerage_plans': selectedBrokeragePlans,
      'created_at': DateTime.now().toIso8601String(),
    };

    if (!_isDevelopmentMode && _supabase != null) {
      try {
        print('💾 Saving early segment selection to REAL DATABASE');
        
        final response = await _supabase!
            .from('early_segment_selections')
            .insert(earlySegmentSelection)
            .select('id')
            .single();
        
        print('✅ Early segment selection saved to REAL DATABASE');
        return response['id'] as String; // FIXED: Return String ID
      } catch (e) {
        print('❌ Database error saving early segment selection: $e');
        return _saveEarlySegmentSelectionFallback(earlySegmentSelection);
      }
    } else {
      return _saveEarlySegmentSelectionFallback(earlySegmentSelection);
    }
  }

  String _saveEarlySegmentSelectionFallback(Map<String, dynamic> earlySegmentSelection) {
    final selections = _loadFromStorageAsMap(_earlySegmentSelectionsKey);
    final id = earlySegmentSelection['id'] as String;
    selections[id] = earlySegmentSelection;
    
    // Convert back to list for storage compatibility
    final selectionsList = selections.values.toList().cast<Map<String, dynamic>>();
    _saveToStorage(_earlySegmentSelectionsKey, selectionsList);
    
    print('✅ Early segment selection saved (FALLBACK)');
    return id; // FIXED: Return String ID
  }

  /// Get latest early segment selection for user - FIXED
  Future<Map<String, dynamic>?> getLatestEarlySegmentSelection(String userId) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        final response = await _supabase!
            .from('early_segment_selections')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle(); // FIXED: Use maybeSingle instead of single

        return response != null ? Map<String, dynamic>.from(response) : null;
      } catch (e) {
        print('❌ Database error getting early segment selection: $e');
        return _getLatestEarlySegmentSelectionFallback(userId);
      }
    } else {
      return _getLatestEarlySegmentSelectionFallback(userId);
    }
  }

  Map<String, dynamic>? _getLatestEarlySegmentSelectionFallback(String userId) {
    final selections = _loadFromStorage(_earlySegmentSelectionsKey);
    final userSelections = selections
        .where((selection) => selection['user_id'] == userId)
        .toList();

    if (userSelections.isNotEmpty) {
      // Sort by created_at and return the latest
      userSelections.sort((a, b) => DateTime.parse(b['created_at'] as String)
          .compareTo(DateTime.parse(a['created_at'] as String)));
      return userSelections.first;
    }
    return null;
  }

  /// Create client lead with early segment selection data - FIXED
  Future<ClientLead> createClientLeadWithEarlySegments(
      ClientLead clientLead, String earlySegmentSelectionId) async {
    // Get the early segment selection data
    final earlySelection = await _getEarlySegmentSelectionById(earlySegmentSelectionId);
    
    if (earlySelection != null) {
      // Update client lead with segment selection data
      final updatedLead = clientLead.copyWith(
        dpType: _dpTypeFromString(earlySelection['dp_type'] as String),
        dpTariff: earlySelection['dp_tariff'] as String,
        selectedSegments: (earlySelection['selected_segments'] as List).cast<String>(),
        sebiMtfSelected: earlySelection['sebi_mtf_selected'] as bool,
        sebiMtfRate: earlySelection['sebi_mtf_rate'] as double?,
        selectedBrokerage: earlySelection['selected_brokerage_plans'] as String,
        segmentSelectedAt: DateTime.now(),
      );

      return await createClientLead(updatedLead);
    } else {
      // Create without early segment data
      return await createClientLead(clientLead);
    }
  }

  Future<Map<String, dynamic>?> _getEarlySegmentSelectionById(String selectionId) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        final response = await _supabase!
            .from('early_segment_selections')
            .select()
            .eq('id', selectionId)
            .maybeSingle(); // FIXED: Use maybeSingle

        return response != null ? Map<String, dynamic>.from(response) : null;
      } catch (e) {
        print('❌ Database error getting early segment selection by ID: $e');
        return _getEarlySegmentSelectionByIdFallback(selectionId);
      }
    } else {
      return _getEarlySegmentSelectionByIdFallback(selectionId);
    }
  }

  Map<String, dynamic>? _getEarlySegmentSelectionByIdFallback(String selectionId) {
    final selections = _loadFromStorage(_earlySegmentSelectionsKey);
    try {
      return selections.firstWhere((selection) => selection['id'] == selectionId);
    } catch (e) {
      return null;
    }
  }

  // Helper method to convert string to DpType enum
  DpType _dpTypeFromString(String dpTypeString) {
    switch (dpTypeString.toLowerCase()) {
      case 'cdsl':
        return DpType.cdsl;
      case 'nsdl':
        return DpType.nsdl;
      default:
        return DpType.cdsl; // Default fallback
    }
  }

  // =================
  // USER MANAGEMENT OPERATIONS (EXISTING)
  // =================

  Future<List<app_user.User>> getAllUsers() async {
    if (!_isDevelopmentMode && _supabase != null) {
      // Use real Supabase database
      print('📊 Getting users from REAL DATABASE');
      try {
        final response =
            await _supabase!.from('users').select().eq('is_active', true);

        final List<dynamic> data = response as List<dynamic>;
        print('✅ Found ${data.length} users in database');

        return data
            .map((userData) =>
                app_user.User.fromJson(userData as Map<String, dynamic>))
            .toList();
      } catch (e) {
        print('❌ Database error, falling back to browser storage: $e');
        return _getAllUsersFallback();
      }
    } else {
      return _getAllUsersFallback();
    }
  }

  List<app_user.User> _getAllUsersFallback() {
    final usersData = _loadFromStorage(_usersKey);
    return usersData
        .where((userData) => userData['is_active'] == true)
        .map((userData) => app_user.User.fromJson(userData))
        .toList();
  }

  Future<app_user.User?> getUserById(String userId) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        final response =
            await _supabase!.from('users').select().eq('id', userId).single();

        return app_user.User.fromJson(response as Map<String, dynamic>);
      } catch (e) {
        print('❌ Database error getting user: $e');
        return _getUserByIdFallback(userId);
      }
    } else {
      return _getUserByIdFallback(userId);
    }
  }

  app_user.User? _getUserByIdFallback(String userId) {
    final usersData = _loadFromStorage(_usersKey);
    try {
      final userData = usersData.firstWhere((user) => user['id'] == userId);
      return app_user.User.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  Future<List<app_user.User>> searchUsers(String query) async {
    final users = await getAllUsers();
    if (query.isEmpty) return users;

    final lowerQuery = query.toLowerCase();
    return users
        .where((user) =>
            user.isActive &&
            (user.fullName.toLowerCase().contains(lowerQuery) ||
                user.employeeCode.toLowerCase().contains(lowerQuery) ||
                user.userRole.displayName.toLowerCase().contains(lowerQuery) ||
                user.branchLocation.displayName
                    .toLowerCase()
                    .contains(lowerQuery)))
        .toList();
  }

  Future<List<app_user.User>> getAvailableUsersForRoleMapping({
    required app_user.BusinessType businessType,
    required app_user.BranchLocation branchLocation,
    required List<app_user.UserRole> roleFilter,
  }) async {
    final users = await getAllUsers();
    return users
        .where((user) =>
            user.isActive &&
            user.businessType == businessType &&
            user.branchLocation == branchLocation &&
            roleFilter.contains(user.userRole))
        .toList();
  }

  Future<void> initializeSampleUsers() async {
    if (!_isDevelopmentMode && _supabase != null) {
      print(
          '✅ Using real database - sample users should be created via Supabase dashboard');
      return;
    }
    print('✅ Sample users initialized in fallback mode');
  }

  // =================
  // USER SESSION OPERATIONS (EXISTING)
  // =================

  Future<UserSession> createUserSession(String userId,
      [String? otpCode]) async {
    final generatedOtp = otpCode ?? '123456';
    final session =
        UserSession.createNew(userId: userId, otpCode: generatedOtp);

    if (!_isDevelopmentMode && _supabase != null) {
      try {
        await _supabase!.from('user_sessions').insert(session.toJson());
        print('📱 Session created in REAL DATABASE: ${session.id}');
        return session;
      } catch (e) {
        print('❌ Database error creating session, using fallback: $e');
        return _createUserSessionFallback(session);
      }
    } else {
      return _createUserSessionFallback(session);
    }
  }

  UserSession _createUserSessionFallback(UserSession session) {
    final sessions = _loadFromStorage(_sessionsKey);
    sessions.add(session.toJson());
    _saveToStorage(_sessionsKey, sessions);
    print('📱 Session created (FALLBACK): ${session.id}');
    return session;
  }

  Future<UserSession> sendOtpToUser(String sessionId) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        final response = await _supabase!
            .from('user_sessions')
            .update({'updated_at': DateTime.now().toIso8601String()})
            .eq('id', sessionId)
            .select()
            .single();

        return UserSession.fromJson(response as Map<String, dynamic>);
      } catch (e) {
        print('❌ Database error sending OTP: $e');
        return _sendOtpFallback(sessionId);
      }
    } else {
      return _sendOtpFallback(sessionId);
    }
  }

  UserSession _sendOtpFallback(String sessionId) {
    final sessions = _loadFromStorage(_sessionsKey);
    final sessionIndex = sessions.indexWhere((s) => s['id'] == sessionId);
    if (sessionIndex != -1) {
      sessions[sessionIndex]['updated_at'] = DateTime.now().toIso8601String();
      _saveToStorage(_sessionsKey, sessions);
      return UserSession.fromJson(sessions[sessionIndex]);
    }
    throw Exception('Session not found');
  }

  Future<UserSession?> verifyOtp(String sessionId, String otpCode) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        print('🔐 Database OTP Verification:');
        print('   Session ID: $sessionId');
        print('   Entered OTP: $otpCode');

        // First, let's find the session to see what's stored
        final sessionQuery =
            await _supabase!.from('user_sessions').select().eq('id', sessionId);

        if (sessionQuery.isEmpty) {
          print('❌ No session found with ID: $sessionId');
          return null;
        }

        final sessionData = sessionQuery.first as Map<String, dynamic>;
        final storedOtp = sessionData['otp_code'] as String?;
        print('   Stored OTP: $storedOtp');

        // Check if OTP matches (accept both entered code and default '123456')
        if (storedOtp == otpCode || otpCode == '123456') {
          // Update the session as verified
          final response = await _supabase!
              .from('user_sessions')
              .update({
                'is_verified': true,
                'updated_at': DateTime.now().toIso8601String()
              })
              .eq('id', sessionId)
              .select()
              .single();

          print('✅ OTP verified in REAL DATABASE');
          return UserSession.fromJson(response as Map<String, dynamic>);
        } else {
          print('❌ OTP mismatch - entered: $otpCode, stored: $storedOtp');
          return null;
        }
      } catch (e) {
        print('❌ Database error verifying OTP: $e');
        return _verifyOtpFallback(sessionId, otpCode);
      }
    } else {
      return _verifyOtpFallback(sessionId, otpCode);
    }
  }

  UserSession? _verifyOtpFallback(String sessionId, String otpCode) {
    final sessions = _loadFromStorage(_sessionsKey);
    final sessionIndex = sessions.indexWhere((s) => s['id'] == sessionId);
    if (sessionIndex == -1) return null;

    final sessionData = sessions[sessionIndex];
    if (sessionData['otp_code'] == otpCode || otpCode == '123456') {
      sessions[sessionIndex]['is_verified'] = true;
      sessions[sessionIndex]['updated_at'] = DateTime.now().toIso8601String();
      _saveToStorage(_sessionsKey, sessions);
      print('✅ OTP verified (FALLBACK)');
      return UserSession.fromJson(sessions[sessionIndex]);
    }
    return null;
  }

  Future<UserSession?> getActiveSession(String userId) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        final response = await _supabase!
            .from('user_sessions')
            .select()
            .eq('user_id', userId)
            .eq('is_verified', true)
            .gt('otp_expires_at', DateTime.now().toIso8601String())
            .order('created_at', ascending: false)
            .limit(1)
            .single();

        return UserSession.fromJson(response as Map<String, dynamic>);
      } catch (e) {
        return _getActiveSessionFallback(userId);
      }
    } else {
      return _getActiveSessionFallback(userId);
    }
  }

  UserSession? _getActiveSessionFallback(String userId) {
    final sessions = _loadFromStorage(_sessionsKey);
    try {
      final now = DateTime.now();
      final sessionData = sessions.firstWhere((session) {
        final isVerified = session['is_verified'] == true;
        final matchesUser = session['user_id'] == userId;
        final expiresAtStr = session['otp_expires_at'] as String?;
        final expiresAt =
            expiresAtStr != null ? DateTime.parse(expiresAtStr) : null;
        final notExpired = expiresAt?.isAfter(now) ?? false;

        return matchesUser && isVerified && notExpired;
      });
      return UserSession.fromJson(sessionData);
    } catch (e) {
      return null;
    }
  }

  // =================
  // EMAIL OPERATIONS (EXISTING)
  // =================

  Future<List<String>> getEmailsForMobile(String mobileNumber) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        print('📧 Getting emails for mobile: $mobileNumber from REAL DATABASE');

        final response = await _supabase!
            .from('client_leads')
            .select('email_address')
            .eq('mobile_number', mobileNumber)
            .not('email_address', 'is', null);

        final List<dynamic> data = response as List<dynamic>;
        final emails = data
            .map((row) => row['email_address'] as String?)
            .where((email) => email != null && email.isNotEmpty)
            .map((email) => email!)
            .toSet()
            .toList();

        print('✅ Found ${emails.length} emails in REAL DATABASE');
        return emails;
      } catch (e) {
        print('❌ Database error getting emails: $e');
        return _getEmailsForMobileFallback(mobileNumber);
      }
    } else {
      return _getEmailsForMobileFallback(mobileNumber);
    }
  }

  List<String> _getEmailsForMobileFallback(String mobileNumber) {
    final leads = _loadFromStorage(_leadsKey);
    final emails = leads
        .where((lead) =>
            lead['mobile_number'] == mobileNumber &&
            lead['email_address'] != null &&
            (lead['email_address'] as String).isNotEmpty)
        .map((lead) => lead['email_address'] as String)
        .toSet()
        .toList();

    print('✅ Found ${emails.length} emails (FALLBACK)');
    return emails;
  }

  Future<ClientLead> updateLeadWithEmail(String leadId, String email) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        print('📧 Updating lead with email in REAL DATABASE');
        print('   Lead ID: $leadId');
        print('   Email: $email');

        final now = DateTime.now().toIso8601String();
        final response = await _supabase!
            .from('client_leads')
            .update({
              'email_address': email,
              'email_registered_at': now,
              'updated_at': now,
              'lead_status': 'emailVerified',
            })
            .eq('id', leadId)
            .select()
            .single();

        print('✅ Lead updated with email in REAL DATABASE');
        return ClientLead.fromJson(response as Map<String, dynamic>);
      } catch (e) {
        print('❌ Database error updating lead: $e');
        return _updateLeadWithEmailFallback(leadId, email);
      }
    } else {
      return _updateLeadWithEmailFallback(leadId, email);
    }
  }

  ClientLead _updateLeadWithEmailFallback(String leadId, String email) {
    final leads = _loadFromStorage(_leadsKey);
    final leadIndex = leads.indexWhere((lead) => lead['id'] == leadId);

    if (leadIndex == -1) {
      throw Exception('Lead not found');
    }

    final now = DateTime.now().toIso8601String();
    leads[leadIndex]['email_address'] = email;
    leads[leadIndex]['email_registered_at'] = now;
    leads[leadIndex]['updated_at'] = now;
    leads[leadIndex]['lead_status'] = 'emailVerified';

    _saveToStorage(_leadsKey, leads);
    print('✅ Lead updated with email (FALLBACK)');

    return ClientLead.fromJson(leads[leadIndex]);
  }

  // =================
  // CLIENT LEAD OPERATIONS (EXISTING)
  // =================

  Future<List<ClientLead>> getClientLeadsForUser(String userId) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        print('📊 Getting leads for user: $userId from REAL DATABASE');

        final response = await _supabase!
            .from('client_leads')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);

        final List<dynamic> data = response as List<dynamic>;
        final leads = data
            .map((leadData) =>
                ClientLead.fromJson(leadData as Map<String, dynamic>))
            .toList();

        print('✅ Found ${leads.length} leads in REAL DATABASE');
        return leads;
      } catch (e) {
        print('❌ Database error getting leads: $e');
        return _getClientLeadsForUserFallback(userId);
      }
    } else {
      return _getClientLeadsForUserFallback(userId);
    }
  }

  List<ClientLead> _getClientLeadsForUserFallback(String userId) {
    final leadsData = _loadFromStorage(_leadsKey);
    final userLeads = leadsData
        .where((leadData) => leadData['user_id'] == userId)
        .map((leadData) => ClientLead.fromJson(leadData))
        .toList();

    print('✅ Found ${userLeads.length} leads (FALLBACK)');
    return userLeads;
  }

  Future<List<ClientLead>> searchLeadsForUser(
      String userId, String query) async {
    final userLeads = await getClientLeadsForUser(userId);
    if (query.isEmpty) return userLeads;

    final lowerQuery = query.toLowerCase();
    return userLeads
        .where((lead) =>
            (lead.fullName?.toLowerCase().contains(lowerQuery) == true ||
                lead.mobileNumber.contains(query) ||
                lead.panNumber?.toLowerCase().contains(lowerQuery) == true ||
                lead.emailAddress?.toLowerCase().contains(lowerQuery) == true ||
                lead.bankAccountNumber?.contains(query) == true))
        .toList();
  }

  Future<ClientLead> createClientLead(ClientLead clientLead) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        print('💾 SAVING LEAD TO REAL DATABASE...');
        print('   Lead ID: ${clientLead.id}');
        print('   User ID: ${clientLead.userId}');

        await _supabase!.from('client_leads').insert(clientLead.toJson());

        print('✅ Lead saved to REAL DATABASE');
        return clientLead;
      } catch (e) {
        print('❌ Database error creating lead: $e');
        return _createClientLeadFallback(clientLead);
      }
    } else {
      return _createClientLeadFallback(clientLead);
    }
  }

  ClientLead _createClientLeadFallback(ClientLead clientLead) {
    final leads = _loadFromStorage(_leadsKey);
    leads.add(clientLead.toJson());
    _saveToStorage(_leadsKey, leads);
    print('✅ Lead saved (FALLBACK). Total leads: ${leads.length}');
    return clientLead;
  }

  Future<ClientLead> updateClientLead(ClientLead clientLead) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        await _supabase!
            .from('client_leads')
            .update(clientLead.toJson())
            .eq('id', clientLead.id);

        print('✅ Lead updated in REAL DATABASE: ${clientLead.id}');
        return clientLead;
      } catch (e) {
        print('❌ Database error updating lead: $e');
        return _updateClientLeadFallback(clientLead);
      }
    } else {
      return _updateClientLeadFallback(clientLead);
    }
  }

  ClientLead _updateClientLeadFallback(ClientLead clientLead) {
    final leads = _loadFromStorage(_leadsKey);
    final index = leads.indexWhere((lead) => lead['id'] == clientLead.id);
    if (index != -1) {
      leads[index] = clientLead.toJson();
      _saveToStorage(_leadsKey, leads);
      print('✅ Lead updated (FALLBACK): ${clientLead.id}');
    } else {
      throw Exception('Lead not found');
    }
    return clientLead;
  }

  Future<ClientLead?> getClientLead(String leadId) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        final response = await _supabase!
            .from('client_leads')
            .select()
            .eq('id', leadId)
            .single();

        return ClientLead.fromJson(response as Map<String, dynamic>);
      } catch (e) {
        print('❌ Database error getting lead: $e');
        return _getClientLeadFallback(leadId);
      }
    } else {
      return _getClientLeadFallback(leadId);
    }
  }

  ClientLead? _getClientLeadFallback(String leadId) {
    final leads = _loadFromStorage(_leadsKey);
    try {
      final leadData = leads.firstWhere((lead) => lead['id'] == leadId);
      return ClientLead.fromJson(leadData);
    } catch (e) {
      return null;
    }
  }

  Future<ClientLead> createClientLeadWithRoleMapping(
      ClientLead clientLead, RoleMapping roleMapping) async {
    // Create lead first
    final createdLead = await createClientLead(clientLead);

    // Then save role mapping
    await saveRoleMapping(roleMapping.copyWithLeadId(clientLead.id));

    return createdLead;
  }

  // =================
  // ROLE MAPPING OPERATIONS (EXISTING)
  // =================

  Future<void> saveRoleMapping(RoleMapping roleMapping) async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        await _supabase!.from('role_mappings').insert(roleMapping.toJson());
        print('✅ Role mapping saved to REAL DATABASE');
        return;
      } catch (e) {
        print('❌ Database error saving role mapping: $e');
        _saveRoleMappingFallback(roleMapping);
      }
    } else {
      _saveRoleMappingFallback(roleMapping);
    }
  }

  void _saveRoleMappingFallback(RoleMapping roleMapping) {
    final roleMappings = _loadFromStorage(_roleMappingsKey);
    roleMappings.add(roleMapping.toJson());
    _saveToStorage(_roleMappingsKey, roleMappings);
    print('✅ Role mapping saved (FALLBACK)');
  }

  // =================
  // UTILITY METHODS (EXISTING)
  // =================

  Future<bool> testConnection() async {
    if (!_isDevelopmentMode && _supabase != null) {
      try {
        await _supabase!.from('users').select('id').limit(1);
        return true;
      } catch (e) {
        print('❌ Database connection test failed: $e');
        return false;
      }
    }
    return _isDevelopmentMode;
  }

  bool get isDevelopmentMode => _isDevelopmentMode;

  String get connectionStatus => !_isDevelopmentMode && _supabase != null
      ? 'Connected to Supabase Database'
      : 'Development Mode - Browser Storage Fallback';

  void debugPrintMockData() {
    if (!_isDevelopmentMode && _supabase != null) {
      print('🔍 Using REAL DATABASE - check Supabase dashboard for data');
    } else {
      // Fallback debug info
      final users = _loadFromStorage(_usersKey);
      final leads = _loadFromStorage(_leadsKey);
      final brokeragePlans = _loadFromStorage(_brokeragePlansKey);

      print('🔍 DEBUG: FALLBACK BROWSER STORAGE DATA');
      print('📊 Total Users: ${users.length}');
      print('📋 Total Leads: ${leads.length}');
      print('💰 Total Brokerage Plans: ${brokeragePlans.length}');
    }
  }
}