// lib/blocs/role_mapping/role_mapping_state.dart - ROLE MAPPING STATES

part of 'role_mapping_cubit.dart';

/// Base state for Role Mapping
abstract class RoleMappingState extends Equatable {
  const RoleMappingState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class RoleMappingInitial extends RoleMappingState {
  const RoleMappingInitial();
}

/// Loading state
class RoleMappingLoading extends RoleMappingState {
  const RoleMappingLoading();
}

/// Loaded state with role mapping data
class RoleMappingLoaded extends RoleMappingState {
  final RoleMapping roleMapping;
  final List<User> availableUsers;

  const RoleMappingLoaded({
    required this.roleMapping,
    required this.availableUsers,
  });

  /// Copy with method for updates
  RoleMappingLoaded copyWith({
    RoleMapping? roleMapping,
    List<User>? availableUsers,
  }) {
    return RoleMappingLoaded(
      roleMapping: roleMapping ?? this.roleMapping,
      availableUsers: availableUsers ?? this.availableUsers,
    );
  }

  @override
  List<Object?> get props => [roleMapping, availableUsers];
}

/// Error state
class RoleMappingError extends RoleMappingState {
  final String message;

  const RoleMappingError(this.message);

  @override
  List<Object?> get props => [message];
}