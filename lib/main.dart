// lib/main.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/enhanced_rm_dashboard_screen.dart';
import 'config/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase - YOUR REAL CREDENTIALS
  await Supabase.initialize(
    url: 'https://zhochqkfphvvvvgiffzl.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inpob2NocWtmcGh2dnZ2Z2lmZnpsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTMwODQ3ODAsImV4cCI6MjA2ODY2MDc4MH0.nythnJlWDsJ2WTHWs9ySKBOMuDD5FuStaD_BXeLkcwE',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Insta KYC Prototype',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const EnhancedRMDashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}