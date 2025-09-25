// lib/main.dart - FIXED WITH AUTHENTICATION REACTIVE ROUTER

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'blocs/user_authentication/user_authentication_cubit.dart';
import 'blocs/dashboard/dashboard_bloc.dart';
import 'blocs/early_segment_selection/early_segment_selection_cubit.dart';
import 'config/app_theme.dart';
import 'config/app_router.dart';
import 'config/supabase_config.dart';
import 'services/enhanced_supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const InstaKycApp());
}

/// Custom ChangeNotifier that listens to UserAuthenticationCubit
/// and notifies GoRouter when authentication state changes
class AuthenticationChangeNotifier extends ChangeNotifier {
  final UserAuthenticationCubit _authCubit;
  
  AuthenticationChangeNotifier(this._authCubit) {
    _authCubit.stream.listen((state) {
      print('🔔 AuthenticationChangeNotifier: State changed to ${state.runtimeType}');
      notifyListeners(); // This tells GoRouter to re-evaluate routes
    });
  }
}

class InstaKycApp extends StatelessWidget {
  const InstaKycApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create the authentication cubit
    final authCubit = UserAuthenticationCubit(
      supabaseService: EnhancedSupabaseService(),
    );
    
    // Create the change notifier that watches auth state
    final authChangeNotifier = AuthenticationChangeNotifier(authCubit);

    return MultiBlocProvider(
      providers: [
        // User Authentication (Global) - using the same instance
        BlocProvider<UserAuthenticationCubit>.value(
          value: authCubit,
        ),
        
        // Dashboard (Global)
        BlocProvider<DashboardBloc>(
          create: (context) => DashboardBloc(
            supabaseService: EnhancedSupabaseService(),
          ),
        ),

        // Early Segment Selection (Global for reuse across screens)
        BlocProvider<EarlySegmentSelectionCubit>(
          create: (context) => EarlySegmentSelectionCubit(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Insta KYC',
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.createReactiveRouter(authChangeNotifier), // FIXED: Use reactive router
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}