// lib/models/relationship_type.dart

/// Enum representing different relationship types for mobile number
///
/// Updated to 6 relationships only:
/// - Self/Spouse: Unique per mobile
/// - Dependents: Use sequence numbers (2 children max, 2 parents max)
enum RelationshipType {
  self('Self', 'Primary account holder - the person using this mobile number',
      1),
  spouse('Spouse', 'Husband/Wife of the primary mobile number holder', 2),
  dependentChild('Dependent Child 1',
      'First child dependent on the primary mobile number holder', 3),
  dependentChild2('Dependent Child 2',
      'Second child dependent on the primary mobile number holder', 4),
  dependentParent('Dependent Parent 1',
      'First parent dependent on the primary mobile number holder', 5),
  dependentParent2('Dependent Parent 2',
      'Second parent dependent on the primary mobile number holder', 6);

  // Constructor
  const RelationshipType(this.displayName, this.description, this.priority);

  // Properties
  final String displayName;
  final String description;
  final int priority;

  // Static methods and getters

  /// Get all relationship types as a list (6 relationships only)
  static List<RelationshipType> get allTypes => RelationshipType.values;

  /// Get all types sorted by priority
  static List<RelationshipType> get sortedTypes {
    final types = List<RelationshipType>.from(RelationshipType.values);
    types.sort((a, b) => a.priority.compareTo(b.priority));
    return types;
  }

  /// Get relationship types available for new clients
  static List<RelationshipType> get newClientTypes => RelationshipType.values;

  /// Parse from string value (for database storage)
  static RelationshipType fromString(String value) {
    return RelationshipType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => RelationshipType.self, // Default to 'Self'
    );
  }

  /// Convert to string (for database storage)
  String toJson() => name;

  /// Get icon for each relationship type
  String get iconName {
    switch (this) {
      case RelationshipType.self:
        return 'person';
      case RelationshipType.spouse:
        return 'favorite';
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return 'child_care';
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return 'elderly';
    }
  }

  /// Get color for each relationship type
  String get colorHex {
    switch (this) {
      case RelationshipType.self:
        return '#4CAF50'; // Green - Primary
      case RelationshipType.spouse:
        return '#E91E63'; // Pink - Spouse
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return '#FF9800'; // Orange - Child
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return '#9C27B0'; // Purple - Parent
    }
  }

  /// Check if this relationship type requires guardian consent
  bool get requiresGuardianConsent {
    switch (this) {
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return true;
      default:
        return false;
    }
  }

  /// Check if this relationship type can be primary account holder
  bool get canBePrimaryHolder {
    switch (this) {
      case RelationshipType.self:
      case RelationshipType.spouse:
        return true;
      default:
        return false;
    }
  }

  /// Get minimum age requirement for this relationship type
  int get minimumAge {
    switch (this) {
      case RelationshipType.self:
      case RelationshipType.spouse:
        return 18;
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return 0; // Can be any age as dependent
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return 18;
    }
  }

  /// Get maximum age requirement for this relationship type
  int? get maximumAge {
    switch (this) {
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return 25; // Dependent child up to 25 years
      default:
        return null; // No maximum age limit
    }
  }

  /// Get account type for this relationship - ALL GET TRADING + DP
  String get accountType {
    return 'Trading + DP';
  }

  /// Check if relationship requires additional KYC documentation
  bool get requiresAdditionalKyc {
    return requiresGuardianConsent;
  }

  /// Generate lead ID suffix for this relationship
  String get leadIdSuffix {
    switch (this) {
      case RelationshipType.self:
        return 'SELF';
      case RelationshipType.spouse:
        return 'SPOU';
      case RelationshipType.dependentChild:
        return 'CHLD1';
      case RelationshipType.dependentChild2:
        return 'CHLD2';
      case RelationshipType.dependentParent:
        return 'PRNT1';
      case RelationshipType.dependentParent2:
        return 'PRNT2';
    }
  }

  /// Check if this is a dependent child type
  bool get isDependentChild {
    return this == RelationshipType.dependentChild ||
        this == RelationshipType.dependentChild2;
  }

  /// Check if this is a dependent parent type
  bool get isDependentParent {
    return this == RelationshipType.dependentParent ||
        this == RelationshipType.dependentParent2;
  }

  /// Check if this is any dependent type
  bool get isDependent {
    return isDependentChild || isDependentParent;
  }

  /// Get base relationship type (without sequence number)
  RelationshipType get baseType {
    switch (this) {
      case RelationshipType.dependentChild:
      case RelationshipType.dependentChild2:
        return RelationshipType.dependentChild;
      case RelationshipType.dependentParent:
      case RelationshipType.dependentParent2:
        return RelationshipType.dependentParent;
      default:
        return this;
    }
  }

  @override
  String toString() => displayName;
}
