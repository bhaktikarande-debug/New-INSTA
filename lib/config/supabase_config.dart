// lib/config/supabase_config.dart

/// Supabase Configuration
/// 
/// Store your Supabase project credentials here.
/// Get these values from your Supabase project dashboard.
class SupabaseConfig {
  // =================
  // SUPABASE CREDENTIALS
  // =================
  
  /// Your Supabase project URL
  /// Get this from: Supabase Dashboard → Settings → API → Project URL
  static const String supabaseUrl = 'https://your-project-ref.supabase.co';
  
  /// Your Supabase anon/public key  
  /// Get this from: Supabase Dashboard → Settings → API → Project API keys → anon public
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';

  // =================
  // CONNECTION SETTINGS
  // =================
  
  /// Connection timeout in seconds
  static const int connectionTimeout = 10;
  
  /// Retry attempts for failed connections
  static const int retryAttempts = 3;
  
  /// Enable debug logging for Supabase operations
  static const bool enableDebugLogging = true;

  // =================
  // VALIDATION
  // =================
  
  /// Check if credentials are configured (not placeholder values)
  static bool get isConfigured {
    return supabaseUrl != 'https://your-project-ref.supabase.co' &&
           supabaseAnonKey != 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...' &&
           supabaseUrl.isNotEmpty &&
           supabaseAnonKey.isNotEmpty;
  }
  
  /// Get configuration status for debugging
  static Map<String, dynamic> get status {
    return {
      'configured': isConfigured,
      'url_set': supabaseUrl.isNotEmpty && supabaseUrl != 'https://your-project-ref.supabase.co',
      'key_set': supabaseAnonKey.isNotEmpty && supabaseAnonKey != 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
      'url_length': supabaseUrl.length,
      'key_length': supabaseAnonKey.length,
    };
  }
}