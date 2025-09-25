// lib/models/user_session_model.dart - USER SESSION MODEL WITH OTP MANAGEMENT

import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';

/// User Session Model for Authentication
class UserSession extends Equatable {
  final String id;
  final String userId;
  final String sessionToken;
  final String? otpCode;
  final DateTime? otpExpiresAt;
  final int otpAttempts;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserSession({
    required this.id,
    required this.userId,
    required this.sessionToken,
    this.otpCode,
    this.otpExpiresAt,
    this.otpAttempts = 0,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create new session
  factory UserSession.createNew({
    required String userId, required String otpCode,
  }) {
    final now = DateTime.now();
    return UserSession(
      id: const Uuid().v4(),
      userId: userId,
      sessionToken: _generateSessionToken(),
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Generate a secure session token
  static String _generateSessionToken() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return List.generate(32, (index) => chars[random.nextInt(chars.length)])
        .join();
  }

  /// Generate OTP
  static String generateOtp() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString(); // 6-digit OTP
  }

  /// Check if OTP is valid (not expired and within attempts limit)
  bool get isOtpValid {
    if (otpCode == null || otpExpiresAt == null) return false;
    if (otpAttempts >= 3) return false; // Max 3 attempts
    return DateTime.now().isBefore(otpExpiresAt!);
  }

  /// Check if session is still active (within 24 hours)
  bool get isSessionActive {
    if (!isVerified) return false;
    final sessionDuration = DateTime.now().difference(updatedAt);
    return sessionDuration.inHours < 24; // Session valid for 24 hours
  }

  /// Check if we can send a new OTP (rate limiting)
  bool get canSendNewOtp {
    if (otpExpiresAt == null) return true;
    final timeSinceLastOtp = DateTime.now()
        .difference(otpExpiresAt!.subtract(const Duration(minutes: 5)));
    return timeSinceLastOtp.inMinutes >= 1; // Can send new OTP after 1 minute
  }

  /// Get remaining OTP time in minutes
  int get remainingOtpMinutes {
    if (otpExpiresAt == null) return 0;
    final remaining = otpExpiresAt!.difference(DateTime.now());
    return remaining.inMinutes.clamp(0, 5);
  }

  /// Get remaining attempts
  int get remainingAttempts {
    return (3 - otpAttempts).clamp(0, 3);
  }

  /// Copy with OTP details
  UserSession copyWithOtp({
    required String otpCode,
    required DateTime otpExpiresAt,
  }) {
    return copyWith(
      otpCode: otpCode,
      otpExpiresAt: otpExpiresAt,
      otpAttempts: 0, // Reset attempts when new OTP is sent
      updatedAt: DateTime.now(),
    );
  }

  /// Copy with failed attempt
  UserSession copyWithFailedAttempt() {
    return copyWith(
      otpAttempts: otpAttempts + 1,
      updatedAt: DateTime.now(),
    );
  }

  /// Copy with verification success
  UserSession copyWithVerification() {
    return copyWith(
      isVerified: true,
      otpCode: null, // Clear OTP after successful verification
      otpExpiresAt: null,
      otpAttempts: 0,
      updatedAt: DateTime.now(),
    );
  }

  /// Copy with method
  UserSession copyWith({
    String? id,
    String? userId,
    String? sessionToken,
    String? otpCode,
    DateTime? otpExpiresAt,
    int? otpAttempts,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sessionToken: sessionToken ?? this.sessionToken,
      otpCode: otpCode ?? this.otpCode,
      otpExpiresAt: otpExpiresAt ?? this.otpExpiresAt,
      otpAttempts: otpAttempts ?? this.otpAttempts,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'session_token': sessionToken,
      'otp_code': otpCode,
      'otp_expires_at': otpExpiresAt?.toIso8601String(),
      'otp_attempts': otpAttempts,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON (database response)
  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sessionToken: json['session_token'] as String,
      otpCode: json['otp_code'] as String?,
      otpExpiresAt: json['otp_expires_at'] != null
          ? DateTime.parse(json['otp_expires_at'] as String)
          : null,
      otpAttempts: json['otp_attempts'] as int? ?? 0,
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        sessionToken,
        otpCode,
        otpExpiresAt,
        otpAttempts,
        isVerified,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'UserSession{id: $id, userId: $userId, isVerified: $isVerified, otpAttempts: $otpAttempts}';
  }
}
