// lib/config/app_router.dart - FIXED WITH REACTIVE ROUTER AND PROPER FLOW

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/user_authentication/user_authentication_cubit.dart';
import '../blocs/role_mapping/role_mapping_cubit.dart';
import '../blocs/early_segment_selection/early_segment_selection_cubit.dart';
import '../screens/user_selection_screen.dart';
import '../screens/enhanced_rm_dashboard_screen.dart';
import '../screens/role_mapping_screen.dart';
import '../screens/early_segment_selection_screen.dart';
import '../screens/add_new_client_screen.dart';

/// App Router Configuration with Authentication Guard and User Context
/// FIXED: Now follows proper flow - Authentication → Role Mapping → Early Segment Selection → Dashboard
class AppRouter {
  static const String userSelection = '/';
  static const String dashboard = '/dashboard';
  static const String roleMapping = '/role-mapping';
  static const String earlySegmentSelection = '/early-segment-selection';
  static const String addClient = '/add-client';

  /// Create the GoRouter configuration (Legacy method)
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: userSelection,
      debugLogDiagnostics: true,
      redirect: _handleRedirect,
      routes: _buildRoutes(),
      errorBuilder: _buildErrorPage,
    );
  }

  /// Create reactive GoRouter that listens to authentication changes - NEW METHOD
  static GoRouter createReactiveRouter(ChangeNotifier authNotifier) {
    return GoRouter(
      initialLocation: userSelection,
      debugLogDiagnostics: true,
      redirect: _handleRedirect,
      refreshListenable:
          authNotifier, // THIS IS THE KEY FIX - Router will re-evaluate when auth state changes
      routes: _buildRoutes(),
      errorBuilder: _buildErrorPage,
    );
  }

  /// Build all routes (extracted to avoid duplication)
  static List<RouteBase> _buildRoutes() {
    return [
      // User Selection Route (Landing/Login)
      GoRoute(
        path: userSelection,
        name: 'user-selection',
        builder: (context, state) => const UserSelectionScreen(),
      ),

      // Role Mapping Route (FIRST step after authentication)
      GoRoute(
        path: roleMapping,
        name: 'role-mapping',
        builder: (context, state) {
          // Get authenticated user for role mapping
          final authCubit = context.read<UserAuthenticationCubit>();
          final currentUser = authCubit.currentUser;

          if (currentUser == null) {
            return const Scaffold(
              body: Center(
                child: Text('Authentication required'),
              ),
            );
          }

          return BlocProvider(
            create: (context) => RoleMappingCubit(),
            child: const RoleMappingScreen(),
          );
        },
      ),

      // Early Segment Selection Route (SECOND step - Configure segments)
      GoRoute(
        path: earlySegmentSelection,
        name: 'early-segment-selection',
        builder: (context, state) {
          final authCubit = context.read<UserAuthenticationCubit>();
          final currentUser = authCubit.currentUser;
          final extra = state.extra as Map<String, dynamic>?;

          if (currentUser == null) {
            return const Scaffold(
              body: Center(
                child: Text('Authentication required'),
              ),
            );
          }

          if (extra == null || extra['roleMapping'] == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Error')),
              body: const Center(
                child: Text(
                    'Role mapping required. Please start from role mapping screen.'),
              ),
            );
          }

          return BlocProvider(
            create: (context) => EarlySegmentSelectionCubit(),
            child: EarlySegmentSelectionScreen(
              currentUser: currentUser,
              roleMapping: extra['roleMapping'],
            ),
          );
        },
      ),

      // Dashboard Route (FINAL step - Main App Entry)
      GoRoute(
        path: dashboard,
        name: 'dashboard',
        builder: (context, state) {
          final authCubit = context.read<UserAuthenticationCubit>();
          final currentUser = authCubit.currentUser;

          if (currentUser == null) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          return const EnhancedRmDashboardScreen();
        },
      ),

      // Client Registration Route (Accessed from dashboard)
      GoRoute(
        path: addClient,
        name: 'add-client',
        builder: (context, state) {
          final authCubit = context.read<UserAuthenticationCubit>();
          final currentUser = authCubit.currentUser;
          final extra = state.extra as Map<String, dynamic>?;

          if (currentUser == null) {
            return const Scaffold(
              body: Center(
                child: Text('Authentication required'),
              ),
            );
          }

          return AddNewClientScreen(
            currentUser: currentUser,
            roleMapping: extra?['roleMapping'],
          );
        },
      ),
    ];
  }

  /// Build error page (extracted to avoid duplication)
  static Widget _buildErrorPage(BuildContext context, GoRouterState state) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Page not found'),
            const SizedBox(height: 8),
            Text('Error: ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(userSelection),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }

  /// FIXED: Handle authentication redirects with proper flow + DEBUG LOGS
  static String? _handleRedirect(BuildContext context, GoRouterState state) {
    final authCubit = context.read<UserAuthenticationCubit>();
    final isAuthenticated = authCubit.isAuthenticated;
    final isOnUserSelectionPage = state.matchedLocation == userSelection;
    final currentPath = state.matchedLocation;

    // ADD THESE DEBUG LOGS
    print('🔍 DEBUG: _handleRedirect called with location: $currentPath');
    print(
        '🔍 DEBUG: isAuthenticated: $isAuthenticated, isOnUserSelectionPage: $isOnUserSelectionPage');

    print(
        '🔄 AppRouter: Redirect check - isAuthenticated: $isAuthenticated, location: $currentPath');

    // If user is not authenticated and not on user selection page, redirect to user selection
    if (!isAuthenticated && !isOnUserSelectionPage) {
      print('↩️ AppRouter: Redirecting to user selection (not authenticated)');
      return userSelection;
    }

    // FIXED: If user is authenticated and on user selection page, redirect to ROLE MAPPING (not dashboard)
    if (isAuthenticated && isOnUserSelectionPage) {
      print(
          '➡️ AppRouter: Redirecting to role mapping (authenticated - starting proper flow)');
      return roleMapping; // ← FIXED: Start proper flow
    }

    // If user is authenticated but tries to access user selection directly, redirect to dashboard
    if (isAuthenticated && currentPath == userSelection) {
      print('➡️ AppRouter: Already authenticated, redirecting to dashboard');
      return dashboard;
    }

    // No redirect needed
    return null;
  }

  /// Navigation helper methods
  static void goToUserSelection(BuildContext context) {
    context.go(userSelection);
  }

  static void goToDashboard(BuildContext context) {
    context.go(dashboard);
  }

  /// Navigate to Role Mapping Screen (first step in client creation)
  static void goToRoleMapping(BuildContext context) {
    context.go(roleMapping);
  }

  /// Navigate to Early Segment Selection with role mapping context
  static void goToEarlySegmentSelection(BuildContext context,
      {required Map<String, dynamic> extra}) {
    context.go(earlySegmentSelection, extra: extra);
  }

  /// Navigate to Add Client with context (role mapping and segment selection)
  static void goToAddClient(BuildContext context,
      {Map<String, dynamic>? extra}) {
    if (extra != null) {
      context.go(addClient, extra: extra);
    } else {
      context.go(addClient);
    }
  }

  /// Smart navigation based on lead status
  static void navigateToLeadStage(
      BuildContext context, String leadId, String leadStatus) {
    print(
        '🧭 AppRouter: Lead $leadId with status: $leadStatus - staying on dashboard for now');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lead $leadId - Status: $leadStatus'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Get route name from path
  static String? getRouteName(String path) {
    switch (path) {
      case userSelection:
        return 'User Selection';
      case dashboard:
        return 'Dashboard';
      case roleMapping:
        return 'Role Mapping';
      case earlySegmentSelection:
        return 'Segment Selection';
      case addClient:
        return 'Add Client';
      default:
        return null;
    }
  }

  /// Check if current route requires authentication
  static bool requiresAuth(String path) {
    return path != userSelection;
  }

  /// Check if current route is part of client creation flow
  static bool isClientCreationFlow(String path) {
    return [roleMapping, earlySegmentSelection, addClient].contains(path);
  }

  /// Get the next route in client creation flow
  static String? getNextRouteInFlow(String currentPath) {
    switch (currentPath) {
      case roleMapping:
        return earlySegmentSelection;
      case earlySegmentSelection:
        return dashboard; // After segment selection, go to dashboard
      case addClient:
        return null; // Goes to email registration (not in router)
      default:
        return null;
    }
  }

  /// Check if route requires role mapping context
  static bool requiresRoleMapping(String path) {
    return [earlySegmentSelection, addClient].contains(path);
  }
}
