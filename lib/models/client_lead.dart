class ClientLead {
  final String id;
  final String mobileNumber;
  final String relationship;
  final String? emailAddress;
  final String? fullName;
  final String? panNumber;
  final String? dateOfBirth;
  final bool isPanVerified;
  final String leadStatus;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClientLead({
    required this.id,
    required this.mobileNumber,
    required this.relationship,
    this.emailAddress,
    this.fullName,
    this.panNumber,
    this.dateOfBirth,
    this.isPanVerified = false,
    required this.leadStatus,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClientLead.fromJson(Map<String, dynamic> json) {
    return ClientLead(
      id: json['id'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      relationship: json['relationship'] ?? '',
      emailAddress: json['email_address'],
      fullName: json['full_name'],
      panNumber: json['pan_number'],
      dateOfBirth: json['date_of_birth'],
      isPanVerified: json['is_pan_verified'] ?? false,
      leadStatus: json['lead_status'] ?? 'pending',
      notes: json['notes'],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(
          json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  String get displayStatus {
    switch (leadStatus.toLowerCase()) {
      case 'pending':
        return 'Lead Created';
      case 'emailverified':
        return 'Email Verified';
      case 'inprogress':
        if (isPanVerified) {
          return 'PAN Verified';
        }
        return 'In Progress';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return leadStatus;
    }
  }

  String get statusColor {
    switch (leadStatus.toLowerCase()) {
      case 'pending':
        return '0xFFFF9800';
      case 'emailverified':
        return '0xFF2196F3';
      case 'inprogress':
        if (isPanVerified) {
          return '0xFF9C27B0';
        }
        return '0xFF607D8B';
      case 'approved':
        return '0xFF4CAF50';
      case 'rejected':
        return '0xFFF44336';
      default:
        return '0xFF9E9E9E';
    }
  }

  String get relationshipDisplay {
    switch (relationship.toLowerCase()) {
      case 'self':
        return 'Self';
      case 'spouse':
        return 'Spouse';
      case 'dependent_child':
        return 'Dependent Child';
      default:
        return relationship;
    }
  }

  String getTimelineFor(String status) {
    if (status == 'created') {
      return _formatTimestamp(createdAt);
    } else {
      return _formatTimestamp(updatedAt);
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  String get absoluteTimestamp {
    return '${_getMonthName(createdAt.month)} ${createdAt.day}, ${_formatTime(createdAt)}';
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month];
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
