// lib/screens/user_selection_screen.dart - USER SELECTION SCREEN WITH OTP AUTHENTICATION - FIXED WITH APP THEME

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../config/app_theme.dart';
import '../models/user_model.dart';
import '../models/user_session_model.dart';
import '../blocs/user_authentication/user_authentication_cubit.dart';

class UserSelectionScreen extends StatefulWidget {
  const UserSelectionScreen({super.key});

  @override
  State<UserSelectionScreen> createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  UserRole? _selectedRole;
  BusinessType? _selectedBusinessType;

  @override
  void initState() {
    super.initState();
    // Load users when screen initializes
    context.read<UserAuthenticationCubit>().loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select User'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<UserAuthenticationCubit>().loadUsers();
            },
          ),
        ],
      ),
      body: BlocConsumer<UserAuthenticationCubit, UserAuthenticationState>(
        listener: (context, state) {
          if (state is UserAuthenticationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorRed,
              ),
            );
          } else if (state is UserAuthenticated) {
            // Let the router handle navigation automatically
            // The redirect logic will send users to role mapping
          }
        },
        builder: (context, state) {
          if (state is UserAuthenticationLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is UsersLoaded) {
            return _buildUserSelectionView(state);
          }

          if (state is UserSelected) {
            return _buildOtpRequestView(state.user, state.session);
          }

          if (state is OtpSent) {
            return _buildOtpVerificationView(
                state.user, state.session, state.otpCode);
          }

          if (state is OtpVerifying) {
            return _buildOtpVerifyingView(state.user);
          }

          if (state is UserAuthenticationError && state.user != null) {
            return _buildOtpVerificationView(state.user!, state.session!, '');
          }

          return _buildInitialView();
        },
      ),
    );
  }

  Widget _buildInitialView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Initializing...'),
        ],
      ),
    );
  }

  Widget _buildUserSelectionView(UsersLoaded state) {
    return Column(
      children: [
        // Search and filter section
        Container(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          color: Colors.grey[50],
          child: Column(
            children: [
              // Search bar
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search by name, employee code, or mobile',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (query) {
                  context.read<UserAuthenticationCubit>().searchUsers(query);
                },
              ),
              const SizedBox(height: AppTheme.spacing12),
              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Role filter
                    FilterChip(
                      label: Text(_selectedRole?.displayName ?? 'All Roles'),
                      selected: _selectedRole != null,
                      onSelected: (selected) {
                        setState(() {
                          _selectedRole =
                              selected ? null : UserRole.branchSales;
                        });
                        context
                            .read<UserAuthenticationCubit>()
                            .filterByRole(_selectedRole);
                      },
                    ),
                    const SizedBox(width: AppTheme.spacing8),
                    // Business type filter
                    FilterChip(
                      label: Text(
                          _selectedBusinessType?.displayName ?? 'All Types'),
                      selected: _selectedBusinessType != null,
                      onSelected: (selected) {
                        setState(() {
                          _selectedBusinessType =
                              selected ? null : BusinessType.branch;
                        });
                        context
                            .read<UserAuthenticationCubit>()
                            .filterByBusinessType(_selectedBusinessType);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Users list
        Expanded(
          child: state.filteredUsers.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_search, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No users found'),
                      Text('Try adjusting your search or filters'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppTheme.spacing16),
                  itemCount: state.filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = state.filteredUsers[index];
                    return _buildUserCard(user);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildUserCard(User user) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              Color(int.parse('0xFF${user.userRole.colorCode.substring(1)}')),
          child: Text(
            user.initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          user.fullName,
          style: AppTheme.bodyText.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${user.employeeCode} | ${user.formattedMobileNumber}'),
            const SizedBox(height: AppTheme.spacing4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing8,
                      vertical: AppTheme.spacing2),
                  decoration: BoxDecoration(
                    color: Color(int.parse(
                        '0xFF${user.businessType.colorCode.substring(1)}')),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  ),
                  child: Text(
                    user.businessType.displayName,
                    style: AppTheme.labelText.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing8),
                Text(
                  '${user.branchLocation.displayName} | ${user.vertical.displayName}',
                  style: AppTheme.labelText
                      .copyWith(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing4),
            Text(
              user.userRole.displayName,
              style: AppTheme.labelText.copyWith(
                fontSize: 12,
                color: Color(
                    int.parse('0xFF${user.userRole.colorCode.substring(1)}')),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          context.read<UserAuthenticationCubit>().selectUser(user);
        },
      ),
    );
  }

  Widget _buildOtpRequestView(User user, UserSession session) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor:
                Color(int.parse('0xFF${user.userRole.colorCode.substring(1)}')),
            child: Text(
              user.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacing24),
          Text(
            'Welcome, ${user.fullName}!',
            style: AppTheme.sectionTitle.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            '${user.employeeCode} | ${user.userRole.displayName}',
            style: AppTheme.bodyText.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            user.contextDisplay,
            style: AppTheme.labelText.copyWith(
              color: AppTheme.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing32),
          const Icon(
            Icons.security,
            size: 48,
            color: AppTheme.primaryBlue,
          ),
          const SizedBox(height: AppTheme.spacing16),
          Text(
            'Secure Authentication Required',
            style: AppTheme.sectionTitle.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            'We\'ll send a verification code to your registered mobile number ${user.formattedMobileNumber}',
            style: AppTheme.bodyText,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.read<UserAuthenticationCubit>().sendOtp(user, session);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(vertical: AppTheme.spacing16),
              ),
              child: Text(
                'Send Verification Code',
                style: AppTheme.bodyText.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacing16),
          TextButton(
            onPressed: () {
              context.read<UserAuthenticationCubit>().loadUsers();
            },
            child: const Text('Change User'),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpVerificationView(
      User user, UserSession session, String otpCode) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.message,
            size: 64,
            color: AppTheme.primaryBlue,
          ),
          const SizedBox(height: AppTheme.spacing24),
          Text(
            'Verification Code Sent',
            style: AppTheme.sectionTitle.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            'Please enter the 6-digit code sent to\n${user.formattedMobileNumber}',
            style: AppTheme.bodyText,
            textAlign: TextAlign.center,
          ),

          // Dev mode: Show OTP code
          if (otpCode.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacing16),
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing12),
              decoration: BoxDecoration(
                color: AppTheme.warningOrange.withOpacity(0.1),
                border: Border.all(color: AppTheme.warningOrange),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.developer_mode,
                      color: AppTheme.warningOrange),
                  const SizedBox(width: AppTheme.spacing8),
                  Text(
                    'Dev Mode: OTP is $otpCode',
                    style: AppTheme.bodyText.copyWith(
                      color: AppTheme.warningOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppTheme.spacing32),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: AppTheme.bodyText.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
            ),
            maxLength: 6,
            decoration: const InputDecoration(
              hintText: '000000',
              border: OutlineInputBorder(),
              counterText: '',
            ),
            onChanged: (value) {
              if (value.length == 6) {
                context
                    .read<UserAuthenticationCubit>()
                    .verifyOtp(user, session, value);
              }
            },
          ),
          const SizedBox(height: AppTheme.spacing24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _otpController.text.length == 6
                  ? () {
                      context
                          .read<UserAuthenticationCubit>()
                          .verifyOtp(user, session, _otpController.text);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(vertical: AppTheme.spacing16),
              ),
              child: Text(
                'Verify Code',
                style: AppTheme.bodyText.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacing16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: session.canSendNewOtp
                    ? () {
                        _otpController.clear();
                        context
                            .read<UserAuthenticationCubit>()
                            .resendOtp(user, session);
                      }
                    : null,
                child: Text(
                  session.canSendNewOtp
                      ? 'Resend Code'
                      : 'Wait ${session.remainingOtpMinutes}m',
                ),
              ),
              TextButton(
                onPressed: () {
                  _otpController.clear();
                  context.read<UserAuthenticationCubit>().loadUsers();
                },
                child: const Text('Change User'),
              ),
            ],
          ),
          if (session.remainingAttempts < 3) ...[
            const SizedBox(height: AppTheme.spacing16),
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing12),
              decoration: BoxDecoration(
                color: AppTheme.errorRed.withOpacity(0.1),
                border: Border.all(color: AppTheme.errorRed),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning, color: AppTheme.errorRed),
                  const SizedBox(width: AppTheme.spacing8),
                  Text(
                    '${session.remainingAttempts} attempts remaining',
                    style: AppTheme.bodyText.copyWith(color: AppTheme.errorRed),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOtpVerifyingView(User user) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppTheme.spacing24),
          Text(
            'Verifying Code...',
            style: AppTheme.sectionTitle.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            'Please wait while we verify your code',
            style: AppTheme.bodyText.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
