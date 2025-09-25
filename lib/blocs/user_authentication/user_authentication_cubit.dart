// lib/blocs/user_authentication/user_authentication_cubit.dart - USER AUTHENTICATION LOGIC

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';
import '../../models/user_session_model.dart';
import '../../services/enhanced_supabase_service.dart';

/// User Authentication States
abstract class UserAuthenticationState extends Equatable {
  const UserAuthenticationState();

  @override
  List<Object?> get props => [];
}

class UserAuthenticationInitial extends UserAuthenticationState {}

class UserAuthenticationLoading extends UserAuthenticationState {}

class UsersLoaded extends UserAuthenticationState {
  final List<User> users;
  final List<User> filteredUsers;
  final String searchQuery;

  const UsersLoaded({
    required this.users,
    required this.filteredUsers,
    required this.searchQuery,
  });

  @override
  List<Object?> get props => [users, filteredUsers, searchQuery];
}

class UserSelected extends UserAuthenticationState {
  final User user;
  final UserSession session;

  const UserSelected({
    required this.user,
    required this.session,
  });

  @override
  List<Object?> get props => [user, session];
}

class OtpSent extends UserAuthenticationState {
  final User user;
  final UserSession session;
  final String otpCode; // For dev mode display

  const OtpSent({
    required this.user,
    required this.session,
    required this.otpCode,
  });

  @override
  List<Object?> get props => [user, session, otpCode];
}

class OtpVerifying extends UserAuthenticationState {
  final User user;
  final UserSession session;

  const OtpVerifying({
    required this.user,
    required this.session,
  });

  @override
  List<Object?> get props => [user, session];
}

class UserAuthenticated extends UserAuthenticationState {
  final User user;
  final UserSession session;

  const UserAuthenticated({
    required this.user,
    required this.session,
  });

  @override
  List<Object?> get props => [user, session];
}

class UserAuthenticationError extends UserAuthenticationState {
  final String message;
  final User? user;
  final UserSession? session;

  const UserAuthenticationError({
    required this.message,
    this.user,
    this.session,
  });

  @override
  List<Object?> get props => [message, user, session];
}

/// User Authentication Cubit
class UserAuthenticationCubit extends Cubit<UserAuthenticationState> {
  final EnhancedSupabaseService _supabaseService;

  UserAuthenticationCubit({
    required EnhancedSupabaseService supabaseService,
  })  : _supabaseService = supabaseService,
        super(UserAuthenticationInitial());

  /// Load all users
  Future<void> loadUsers() async {
    try {
      emit(UserAuthenticationLoading());

      print('🔄 UserAuthenticationCubit: Loading users...');

      final users = await _supabaseService.getAllUsers();

      print('✅ UserAuthenticationCubit: Loaded ${users.length} users');

      emit(UsersLoaded(
        users: users,
        filteredUsers: users,
        searchQuery: '',
      ));
    } catch (e) {
      print('❌ UserAuthenticationCubit: Failed to load users: $e');
      emit(UserAuthenticationError(
          message: 'Failed to load users: ${e.toString()}'));
    }
  }

  /// Search users
  void searchUsers(String query) {
    final currentState = state;
    if (currentState is UsersLoaded) {
      print('🔍 UserAuthenticationCubit: Searching users with query: "$query"');

      List<User> filteredUsers;
      if (query.isEmpty) {
        filteredUsers = currentState.users;
      } else {
        filteredUsers = currentState.users.where((user) {
          final searchLower = query.toLowerCase();
          return user.fullName.toLowerCase().contains(searchLower) ||
              user.employeeCode.toLowerCase().contains(searchLower) ||
              user.mobileNumber.contains(query) ||
              user.userRole.displayName.toLowerCase().contains(searchLower) ||
              user.branchLocation.displayName
                  .toLowerCase()
                  .contains(searchLower);
        }).toList();
      }

      print(
          '✅ UserAuthenticationCubit: Found ${filteredUsers.length} users matching "$query"');

      emit(UsersLoaded(
        users: currentState.users,
        filteredUsers: filteredUsers,
        searchQuery: query,
      ));
    }
  }

  /// Filter users by role
  void filterByRole(UserRole? role) {
    final currentState = state;
    if (currentState is UsersLoaded) {
      print(
          '🔍 UserAuthenticationCubit: Filtering by role: ${role?.displayName ?? "All"}');

      List<User> filteredUsers;
      if (role == null) {
        filteredUsers = currentState.users;
      } else {
        filteredUsers =
            currentState.users.where((user) => user.userRole == role).toList();
      }

      print(
          '✅ UserAuthenticationCubit: Found ${filteredUsers.length} users with role filter');

      emit(UsersLoaded(
        users: currentState.users,
        filteredUsers: filteredUsers,
        searchQuery: currentState.searchQuery,
      ));
    }
  }

  /// Filter users by business type
  void filterByBusinessType(BusinessType? businessType) {
    final currentState = state;
    if (currentState is UsersLoaded) {
      print(
          '🔍 UserAuthenticationCubit: Filtering by business type: ${businessType?.displayName ?? "All"}');

      List<User> filteredUsers;
      if (businessType == null) {
        filteredUsers = currentState.users;
      } else {
        filteredUsers = currentState.users
            .where((user) => user.businessType == businessType)
            .toList();
      }

      print(
          '✅ UserAuthenticationCubit: Found ${filteredUsers.length} users with business type filter');

      emit(UsersLoaded(
        users: currentState.users,
        filteredUsers: filteredUsers,
        searchQuery: currentState.searchQuery,
      ));
    }
  }

  /// Select user and create session
  Future<void> selectUser(User user) async {
    try {
      emit(UserAuthenticationLoading());

      print('👤 UserAuthenticationCubit: Selecting user: ${user.displayName}');

      // Create new session for the user
      final session = await _supabaseService.createUserSession(user.id);

      print(
          '✅ UserAuthenticationCubit: Session created for user: ${user.displayName}');

      emit(UserSelected(
        user: user,
        session: session,
      ));
    } catch (e) {
      print('❌ UserAuthenticationCubit: Failed to select user: $e');
      emit(UserAuthenticationError(
          message: 'Failed to select user: ${e.toString()}'));
    }
  }

  /// Send OTP to user
  Future<void> sendOtp(User user, UserSession session) async {
    try {
      print(
          '📱 UserAuthenticationCubit: Sending OTP to user: ${user.displayName}');

      // Send OTP
      final updatedSession = await _supabaseService.sendOtpToUser(session.id);

      print('✅ UserAuthenticationCubit: OTP sent successfully');

      emit(OtpSent(
        user: user,
        session: updatedSession,
        otpCode: updatedSession.otpCode ?? '000000', // For dev mode
      ));
    } catch (e) {
      print('❌ UserAuthenticationCubit: Failed to send OTP: $e');
      emit(UserAuthenticationError(
        message: 'Failed to send OTP: ${e.toString()}',
        user: user,
        session: session,
      ));
    }
  }

  /// Verify OTP
  Future<void> verifyOtp(
      User user, UserSession session, String enteredOtp) async {
    try {
      emit(OtpVerifying(user: user, session: session));

      print(
          '🔐 UserAuthenticationCubit: Verifying OTP for user: ${user.displayName}');

      // Verify OTP
      final verifiedSession =
          await _supabaseService.verifyOtp(session.id, enteredOtp);

      print('✅ UserAuthenticationCubit: OTP verified successfully');

      if (verifiedSession == null) {
        throw Exception('Session verification failed: No session returned');
      }

      emit(UserAuthenticated(
        user: user,
        session: verifiedSession,
      ));
    } catch (e) {
      print('❌ UserAuthenticationCubit: Failed to verify OTP: $e');
      emit(UserAuthenticationError(
        message: e.toString(),
        user: user,
        session: session,
      ));
    }
  }

  /// Resend OTP
  Future<void> resendOtp(User user, UserSession session) async {
    try {
      print(
          '🔄 UserAuthenticationCubit: Resending OTP to user: ${user.displayName}');

      // Check if we can send new OTP
      if (!session.canSendNewOtp) {
        throw Exception('Please wait before requesting another OTP');
      }

      await sendOtp(user, session);
    } catch (e) {
      print('❌ UserAuthenticationCubit: Failed to resend OTP: $e');
      emit(UserAuthenticationError(
        message: e.toString(),
        user: user,
        session: session,
      ));
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      print('🔐 UserAuthenticationCubit: Logging out user');

      // In a real app, you might want to invalidate the session
      // await _supabaseService.invalidateUserSessions(userId);

      emit(UserAuthenticationInitial());

      print('✅ UserAuthenticationCubit: User logged out successfully');
    } catch (e) {
      print('❌ UserAuthenticationCubit: Failed to logout: $e');
      emit(UserAuthenticationError(
          message: 'Failed to logout: ${e.toString()}'));
    }
  }

  /// Initialize sample users (for development)
  Future<void> initializeSampleUsers() async {
    try {
      print('🔧 UserAuthenticationCubit: Initializing sample users...');

      await _supabaseService.initializeSampleUsers();

      print('✅ UserAuthenticationCubit: Sample users initialized');

      // Reload users after initialization
      await loadUsers();
    } catch (e) {
      print('❌ UserAuthenticationCubit: Failed to initialize sample users: $e');
      // Don't emit error state for this optional operation
    }
  }

  /// Get current authenticated user
  User? get currentUser {
    final currentState = state;
    if (currentState is UserAuthenticated) {
      return currentState.user;
    }
    return null;
  }

  /// Get current session
  UserSession? get currentSession {
    final currentState = state;
    if (currentState is UserAuthenticated) {
      return currentState.session;
    }
    return null;
  }

  /// Check if user is authenticated
  bool get isAuthenticated {
    return state is UserAuthenticated;
  }
}
