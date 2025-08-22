// lib/screens/client_document_collection_screen.dart - Client Document Collection with Enhanced Signature Upload

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:io';
import '../models/client_lead_model.dart';
import '../models/relationship_type.dart'; // ADD THIS LINE
import '../services/supabase_service.dart';
import '../config/app_theme.dart';
import 'client_preview_screen.dart';

/// Client Document Collection Screen - Card-based step selection
class ClientDocumentCollectionScreen extends StatefulWidget {
  final ClientLead clientLead;
  final String clientLink;
  final String shortCode;

  const ClientDocumentCollectionScreen({
    super.key,
    required this.clientLead,
    required this.clientLink,
    required this.shortCode,
  });

  @override
  State<ClientDocumentCollectionScreen> createState() =>
      _ClientDocumentCollectionScreenState();
}

class _ClientDocumentCollectionScreenState
    extends State<ClientDocumentCollectionScreen> {
  final SupabaseService _supabaseService = SupabaseService();

  // Document Collection State
  bool _isLoading = false;
  int? _activeStep; // Changed to nullable - no step active by default

  // Step 1: DIGILOCKER Integration
  bool _digilockerConnected = false;
  bool _isConnectingDigilocker = false;
  Map<String, dynamic>? _digilockerData;

  // Step 2: Signature Upload - ENHANCED WITH COMPLETE FLOW
  bool _signatureUploaded = false;
  String? _signatureImagePath;
  bool _isUploadingSignature = false;
  bool _isDrawingSignature = false;
  String _signatureMethod = ''; // 'upload' or 'draw'
  bool _showSignaturePreview = false;
  String? _signatureValidationError;

  // Step 3: Selfie with Geo-location
  bool _selfieUploaded = false;
  String? _selfieImagePath;
  bool _isUploadingSelfie = false;
  Map<String, dynamic>? _geoLocation;
  DateTime? _selfieCaptureTime;

  // Step 4: Bank Proof Upload
  bool _bankProofUploaded = false;
  String? _bankProofPath;
  bool _isUploadingBankProof = false;
  bool _isBankProofRequired = false;

  // Step 5: Income Documents
  bool _incomeDocumentsRequired = false;
  bool _incomeDocumentsUploaded = false;
  List<String> _incomeDocumentPaths = [];
  bool _isUploadingIncomeDocuments = false;

  // Step definitions with metadata - REMOVED ADDRESS SELECTION
  final List<Map<String, dynamic>> _steps = [
    {
      'id': 0,
      'title': 'DIGILOCKER Integration',
      'subtitle': 'Connect and extract PAN & address',
      'icon': Icons.cloud_download,
      'requiredSteps': <int>[], // No dependencies
    },
    {
      'id': 1,
      'title': 'Signature Upload',
      'subtitle': 'Upload or draw your signature',
      'icon': Icons.draw,
      'requiredSteps': <int>[], // Independent step
    },
    {
      'id': 2,
      'title': 'Selfie & Location',
      'subtitle': 'Take selfie with geo-location',
      'icon': Icons.camera_front,
      'requiredSteps': <int>[], // Independent step
    },
    {
      'id': 3,
      'title': 'Bank Proof Upload',
      'subtitle': 'Upload bank verification document',
      'icon': Icons.account_balance,
      'requiredSteps': <int>[], // Independent step
    },
    {
      'id': 4,
      'title': 'Income Documents',
      'subtitle': 'Upload income verification documents',
      'icon': Icons.receipt_long,
      'requiredSteps': <int>[], // Independent step
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkRequirements();
    _initializeDocumentCollection();
  }

  void _checkRequirements() {
    // Check if derivative segments are selected for income documents
    final selectedSegments = widget.clientLead.selectedSegments ?? [];
    _incomeDocumentsRequired = selectedSegments.any((segment) =>
        segment == 'equityFno' ||
        segment == 'commodity' ||
        segment == 'currency');

    // Check if bank proof is required (only if penny drop failed)
    final pennyDropStatus =
        widget.clientLead.pennyDropStatus?.name ?? 'success';
    _isBankProofRequired = (pennyDropStatus == 'failed' ||
        pennyDropStatus == 'maxAttemptsReached');

    print('📋 Requirements check:');
    print('   Selected segments: $selectedSegments');
    print('   Income documents required: $_incomeDocumentsRequired');
    print('   Penny drop status: $pennyDropStatus');
    print('   Bank proof required: $_isBankProofRequired');
  }

  Future<void> _initializeDocumentCollection() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print(
          '📄 Initializing document collection for client: ${widget.clientLead.id}');

      // Simulate initialization
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _isLoading = false;
      });

      print('✅ Document collection initialized');
    } catch (e) {
      print('❌ Error initializing document collection: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Helper methods to check step status
  bool _isStepCompleted(int stepId) {
    switch (stepId) {
      case 0:
        return _digilockerConnected;
      case 1:
        return _signatureUploaded;
      case 2:
        return _selfieUploaded;
      case 3:
        return !_isBankProofRequired || _bankProofUploaded;
      case 4:
        return !_incomeDocumentsRequired || _incomeDocumentsUploaded;
      default:
        return false;
    }
  }

  bool _isStepAvailable(int stepId) {
    // Special logic for optional steps
    if (stepId == 3) {
      return _isBankProofRequired; // Only available if bank proof is required
    }
    if (stepId == 4) {
      return _incomeDocumentsRequired; // Only available if income docs are required
    }

    return true;
  }

  String _getStepStatus(int stepId) {
    if (_isStepCompleted(stepId)) return 'completed';
    if (!_isStepAvailable(stepId)) return 'disabled';
    return 'available';
  }

  void _selectStep(int stepId) {
    if (!_isStepAvailable(stepId)) {
      _showStepNotAvailableDialog(stepId);
      return;
    }

    setState(() {
      _activeStep = stepId;
    });
  }

  void _showStepNotAvailableDialog(int stepId) {
    String message = '';

    if (stepId == 3 && !_isBankProofRequired) {
      message =
          'Bank proof upload is not required as penny drop verification was successful.';
    } else if (stepId == 4 && !_incomeDocumentsRequired) {
      message =
          'Income documents are not required for your selected trading segments.';
    } else {
      message =
          'This step is not available yet. Please complete the required steps first.';
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Step Not Available'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _backToOverview() {
    setState(() {
      _activeStep = null;
    });
  }

  bool get _isAllDocumentsComplete {
    return _digilockerConnected &&
        _signatureUploaded &&
        _selfieUploaded &&
        (!_isBankProofRequired || _bankProofUploaded) &&
        (!_incomeDocumentsRequired || _incomeDocumentsUploaded);
  }

  // =================
  // STEP 1: DIGILOCKER INTEGRATION
  // =================

  Future<void> _connectDigilocker() async {
    setState(() {
      _isConnectingDigilocker = true;
    });

    try {
      print('🔗 Connecting to DIGILOCKER...');
      await Future.delayed(const Duration(seconds: 3));

      final Map<String, dynamic> mockDigilockerData = {
        'pan_number': widget.clientLead.panNumber,
        'full_name': widget.clientLead.fullName,
        'date_of_birth': widget.clientLead.dateOfBirth,
        'address': {
          'line1': '123 Digital Street',
          'line2': 'Tech Park Area',
          'city': 'Bangalore',
          'state': 'Karnataka',
          'pincode': '560001',
          'country': 'India',
        },
        'aadhaar_last_4': '1234',
        'mobile_verified': true,
      };

      setState(() {
        _digilockerConnected = true;
        _digilockerData = mockDigilockerData;
        _isConnectingDigilocker = false;
      });

      print('✅ DIGILOCKER connected successfully');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'DIGILOCKER connected! Address and PAN data extracted.'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      print('❌ Error connecting DIGILOCKER: $e');
      setState(() {
        _isConnectingDigilocker = false;
      });
    }
  }

  // =================
  // STEP 2: ENHANCED SIGNATURE UPLOAD WITH COMPLETE FLOW
  // =================

  void _selectSignatureMethod(String method) {
    setState(() {
      _signatureMethod = method;
      _signatureValidationError = null;
    });
  }

  Future<void> _uploadSignatureFromFile() async {
    setState(() {
      _isUploadingSignature = true;
      _signatureValidationError = null;
    });

    try {
      print('📁 Opening file picker for signature...');

      // Simulate file picker - In real implementation, use image_picker or file_picker
      await Future.delayed(const Duration(seconds: 2));

      // Mock file validation
      final mockFileName = 'signature.png';
      final mockFileSize = 245760; // 240 KB

      // Validate file
      if (!_validateSignatureFile(mockFileName, mockFileSize)) {
        return;
      }

      // Simulate file upload processing
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _signatureUploaded = true;
        _signatureImagePath = 'path/to/uploaded_signature.png';
        _isUploadingSignature = false;
        _showSignaturePreview = true;
      });

      print('✅ Signature uploaded successfully from file');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Signature uploaded successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      print('❌ Error uploading signature: $e');
      setState(() {
        _isUploadingSignature = false;
        _signatureValidationError =
            'Failed to upload signature. Please try again.';
      });
    }
  }

  bool _validateSignatureFile(String fileName, int fileSize) {
    // File extension validation
    final allowedExtensions = ['png', 'jpg', 'jpeg'];
    final extension = fileName.split('.').last.toLowerCase();

    if (!allowedExtensions.contains(extension)) {
      setState(() {
        _signatureValidationError =
            'Invalid file format. Please upload PNG, JPG, or JPEG files only.';
        _isUploadingSignature = false;
      });
      return false;
    }

    // File size validation (max 5MB)
    if (fileSize > 5 * 1024 * 1024) {
      setState(() {
        _signatureValidationError =
            'File size too large. Please upload a file smaller than 5MB.';
        _isUploadingSignature = false;
      });
      return false;
    }

    // Minimum file size validation (min 10KB)
    if (fileSize < 10 * 1024) {
      setState(() {
        _signatureValidationError =
            'File size too small. Please upload a clearer signature image.';
        _isUploadingSignature = false;
      });
      return false;
    }

    return true;
  }

  Future<void> _drawSignature() async {
    setState(() {
      _isDrawingSignature = true;
      _signatureValidationError = null;
    });

    try {
      print('🖊️ Opening signature drawing pad...');

      // Simulate opening drawing interface
      await Future.delayed(const Duration(seconds: 1));

      // Show drawing dialog
      final drawnSignature = await _showSignatureDrawingDialog();

      if (drawnSignature == null) {
        setState(() {
          _isDrawingSignature = false;
        });
        return;
      }

      // Validate drawn signature
      if (!_validateDrawnSignature(drawnSignature)) {
        return;
      }

      // Simulate signature processing
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _signatureUploaded = true;
        _signatureImagePath = 'path/to/drawn_signature.png';
        _isDrawingSignature = false;
        _showSignaturePreview = true;
      });

      print('✅ Signature drawn successfully');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Signature drawn and saved successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      print('❌ Error drawing signature: $e');
      setState(() {
        _isDrawingSignature = false;
        _signatureValidationError =
            'Failed to save drawn signature. Please try again.';
      });
    }
  }

  Future<Map<String, dynamic>?> _showSignatureDrawingDialog() async {
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Draw Your Signature'),
          content: Container(
            width: 300,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Stack(
              children: [
                // Drawing area placeholder
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'Draw your signature here',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Use your finger or stylus',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                // Mock signature stroke for demo
                Positioned(
                  bottom: 60,
                  left: 50,
                  right: 50,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    // Clear signature
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Signature cleared')),
                    );
                  },
                  child: const Text('Clear'),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    // Return mock signature data
                    Navigator.of(context).pop({
                      'strokeCount': 15, // Mock stroke count
                      'hasContent': true,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  bool _validateDrawnSignature(Map<String, dynamic> signatureData) {
    // Check if signature has enough content
    final strokeCount = signatureData['strokeCount'] as int? ?? 0;
    final hasContent = signatureData['hasContent'] as bool? ?? false;

    if (!hasContent || strokeCount < 5) {
      setState(() {
        _signatureValidationError =
            'Signature appears to be too simple. Please draw a more detailed signature.';
        _isDrawingSignature = false;
      });
      return false;
    }

    return true;
  }

  void _retrySignature() {
    setState(() {
      _signatureUploaded = false;
      _signatureImagePath = null;
      _signatureMethod = '';
      _showSignaturePreview = false;
      _signatureValidationError = null;
    });
  }

  // =================
  // OTHER STEPS (UNCHANGED LOGIC)
  // =================

  Future<void> _captureSelfieWithLocation() async {
    setState(() {
      _isUploadingSelfie = true;
    });
    try {
      print('📸 Capturing selfie with geo-location...');
      await Future.delayed(const Duration(seconds: 1));
      final captureTime = DateTime.now();
      final location = {
        'latitude': 12.9716,
        'longitude': 77.5946,
        'address': 'Bangalore, Karnataka, India',
        'accuracy': 5.0,
      };
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _selfieUploaded = true;
        _selfieImagePath = 'path/to/selfie.jpg';
        _geoLocation = location;
        _selfieCaptureTime = captureTime;
        _isUploadingSelfie = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Selfie captured with location data!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploadingSelfie = false;
      });
    }
  }

  Future<void> _uploadBankProof() async {
    setState(() {
      _isUploadingBankProof = true;
    });
    try {
      print('🏦 Uploading bank proof...');
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _bankProofUploaded = true;
        _bankProofPath = 'path/to/cancelled_cheque.pdf';
        _isUploadingBankProof = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Bank proof uploaded successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploadingBankProof = false;
      });
    }
  }

  Future<void> _uploadIncomeDocuments() async {
    if (!_incomeDocumentsRequired) return;
    setState(() {
      _isUploadingIncomeDocuments = true;
    });
    try {
      print('💰 Uploading income documents...');
      await Future.delayed(const Duration(seconds: 3));
      setState(() {
        _incomeDocumentsUploaded = true;
        _incomeDocumentPaths = [
          'path/to/itr.pdf',
          'path/to/form16.pdf',
          'path/to/salary_slip.pdf',
        ];
        _isUploadingIncomeDocuments = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Income documents uploaded successfully!'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploadingIncomeDocuments = false;
      });
    }
  }

  // =================
  // FIXED: COMPLETE DOCUMENT COLLECTION - NOW NAVIGATES TO CLIENT PREVIEW
  // =================

  Future<void> _completeDocumentCollection() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('✅ Completing document collection...');

      // Update database with document completion
      await _supabaseService.updateClientLead(widget.clientLead.id, {
        'lead_status': 'documentsUploaded',
        'updated_at': DateTime.now().toIso8601String(),
        'documents_uploaded_at': DateTime.now().toIso8601String(),
      });

      setState(() {
        _isLoading = false;
      });

      print('📋 Document collection completed, navigating to Client Preview');

      // CORRECTED: Navigate to Client Preview Screen instead of E-signature
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ClientPreviewScreen(
              clientLead: widget.clientLead,
              mobileNumber: widget.clientLead.mobileNumber ?? '',
              relationshipType:
                  widget.clientLead.relationshipType ?? RelationshipType.self,
              email: widget.clientLead.emailAddress ?? '',
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ Error completing document collection: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing documents: ${e.toString()}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_activeStep != null
            ? _steps[_activeStep!]['title']
            : 'Document Collection'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: _activeStep != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _backToOverview,
              )
            : null,
      ),
      body: _activeStep != null
          ? _buildStepContent(_activeStep!)
          : _buildOverviewScreen(),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Collection'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            ),
            const SizedBox(height: 24),
            Text(
              'Initializing Document Collection...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewScreen() {
    return Column(
      children: [
        // Progress Summary
        _buildProgressSummary(),

        // Step Cards
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                ..._steps.map((step) => _buildStepCard(step)).toList(),
                const SizedBox(height: 24),

                // Complete Button
                if (_isAllDocumentsComplete) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _completeDocumentCollection,
                      icon: const Icon(Icons.check_circle, size: 24),
                      label: const Text(
                        'Complete Document Collection',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSummary() {
    final completedSteps =
        _steps.where((step) => _isStepCompleted(step['id'])).length;
    final totalSteps = _steps.length;
    final progress = completedSteps / totalSteps;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryBlue,
            AppTheme.primaryBlue.withOpacity(0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Document Collection Progress',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$completedSteps of $totalSteps steps completed',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              CircularProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withOpacity(0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 6,
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(Map<String, dynamic> step) {
    final stepId = step['id'] as int;
    final status = _getStepStatus(stepId);
    final isCompleted = status == 'completed';
    final isAvailable = status == 'available';
    final isDisabled = status == 'disabled';

    Color cardColor;
    Color borderColor;
    Color iconColor;
    Color textColor;
    IconData statusIcon;

    if (isCompleted) {
      cardColor = AppTheme.successGreen.withOpacity(0.1);
      borderColor = AppTheme.successGreen;
      iconColor = AppTheme.successGreen;
      textColor = AppTheme.successGreen;
      statusIcon = Icons.check_circle;
    } else if (isAvailable) {
      cardColor = Colors.white;
      borderColor = AppTheme.primaryBlue;
      iconColor = AppTheme.primaryBlue;
      textColor = AppTheme.primaryBlue;
      statusIcon = Icons.play_circle_outline;
    } else {
      cardColor = Colors.grey[50]!;
      borderColor = Colors.grey[300]!;
      iconColor = Colors.grey[400]!;
      textColor = Colors.grey[500]!;
      statusIcon = Icons.lock;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: isAvailable || isCompleted
              ? () => _selectStep(stepId)
              : () => _showStepNotAvailableDialog(stepId),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // Step Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    step['icon'] as IconData,
                    color: iconColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // Step Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step['title'] as String,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step['subtitle'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          color: textColor.withOpacity(0.7),
                        ),
                      ),

                      // Special requirement notes
                      if (stepId == 3 && !_isBankProofRequired) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Not required - Penny drop successful',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.successGreen,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      if (stepId == 4 && !_incomeDocumentsRequired) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Not required - No derivative segments',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.successGreen,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Status Icon
                Icon(
                  statusIcon,
                  color: iconColor,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(int stepId) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: _getStepContent(stepId),
          ),
        ),
        _buildStepActionButton(stepId),
      ],
    );
  }

  Widget _getStepContent(int stepId) {
    switch (stepId) {
      case 0:
        return _buildDigilockerContent();
      case 1:
        return _buildSignatureUploadContent();
      case 2:
        return _buildSelfieContent();
      case 3:
        return _buildBankProofContent();
      case 4:
        return _buildIncomeDocumentsContent();
      default:
        return Container();
    }
  }

  Widget _buildStepActionButton(int stepId) {
    if (_isStepCompleted(stepId)) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.successGreen),
            const SizedBox(width: 8),
            Text(
              'Step Completed',
              style: TextStyle(
                color: AppTheme.successGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: _backToOverview,
              child: const Text('Back to Overview'),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _backToOverview,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                side: BorderSide(color: AppTheme.primaryBlue),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Back to Overview'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _getStepAction(stepId),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(_getStepActionText(stepId)),
            ),
          ),
        ],
      ),
    );
  }

  VoidCallback? _getStepAction(int stepId) {
    switch (stepId) {
      case 0:
        return _isConnectingDigilocker ? null : _connectDigilocker;
      case 1:
        return null; // Signature has multiple options, handled in content
      case 2:
        return _isUploadingSelfie ? null : _captureSelfieWithLocation;
      case 3:
        return _isUploadingBankProof ? null : _uploadBankProof;
      case 4:
        return _isUploadingIncomeDocuments ? null : _uploadIncomeDocuments;
      default:
        return null;
    }
  }

  String _getStepActionText(int stepId) {
    switch (stepId) {
      case 0:
        return _isConnectingDigilocker ? 'Connecting...' : 'Connect DIGILOCKER';
      case 1:
        return 'Choose Method';
      case 2:
        return _isUploadingSelfie ? 'Capturing...' : 'Take Selfie';
      case 3:
        return _isUploadingBankProof ? 'Uploading...' : 'Upload Bank Proof';
      case 4:
        return _isUploadingIncomeDocuments
            ? 'Uploading...'
            : 'Upload Documents';
      default:
        return 'Continue';
    }
  }

  // Content builders for each step
  Widget _buildDigilockerContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.cloud_download,
          title: 'Connect DIGILOCKER',
          subtitle: 'Automatically extract your PAN and address details',
        ),
        const SizedBox(height: 24),
        if (!_digilockerConnected) ...[
          _buildFeatureList([
            'Automatic PAN verification',
            'Address extraction from Aadhaar',
            'Secure government database access',
            'No manual data entry required',
          ]),
        ] else ...[
          _buildSuccessCard(
            title: 'DIGILOCKER Connected Successfully!',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDataRow('PAN Number', _digilockerData!['pan_number']),
                _buildDataRow('Full Name', _digilockerData!['full_name']),
                _buildDataRow(
                    'Date of Birth', _digilockerData!['date_of_birth']),
                _buildDataRow(
                    'Aadhaar Last 4', _digilockerData!['aadhaar_last_4']),
                const SizedBox(height: 8),
                Text(
                  'Address Details:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Builder(
                  builder: (context) {
                    final address =
                        _digilockerData!['address'] as Map<String, dynamic>;
                    return Text(
                      '${address['line1']}, ${address['line2']}\n'
                      '${address['city']}, ${address['state']} - ${address['pincode']}',
                      style: TextStyle(color: Colors.grey[700]),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSignatureUploadContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.draw,
          title: 'Upload Your Signature',
          subtitle: 'Provide your signature by upload or drawing',
        ),
        const SizedBox(height: 24),

        // Show validation error if any
        if (_signatureValidationError != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.errorRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.error, color: AppTheme.errorRed, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _signatureValidationError!,
                    style: TextStyle(
                      color: AppTheme.errorRed,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (!_signatureUploaded) ...[
          // Method selection
          if (_signatureMethod.isEmpty) ...[
            Text(
              'Choose how you want to provide your signature:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 16),

            // Upload from file option
            _buildSignatureMethodCard(
              icon: Icons.upload_file,
              title: 'Upload from File',
              subtitle: 'Choose a signature image from your device',
              method: 'upload',
              requirements: [
                'PNG, JPG, or JPEG format',
                'File size: 10KB - 5MB',
                'Clear, dark signature on white background',
                'Good lighting and focus',
              ],
            ),

            const SizedBox(height: 16),

            // Draw signature option
            _buildSignatureMethodCard(
              icon: Icons.edit,
              title: 'Draw Signature',
              subtitle: 'Draw your signature using touch or stylus',
              method: 'draw',
              requirements: [
                'Use finger or stylus to draw',
                'Draw slowly and clearly',
                'Match your official signature',
                'Sufficient detail required',
              ],
            ),
          ],

          // Show selected method interface
          if (_signatureMethod == 'upload') ...[
            const SizedBox(height: 24),
            _buildFileUploadInterface(),
          ],

          if (_signatureMethod == 'draw') ...[
            const SizedBox(height: 24),
            _buildDrawSignatureInterface(),
          ],
        ] else ...[
          // Show signature preview and success
          _buildSignatureSuccessPreview(),
        ],
      ],
    );
  }

  Widget _buildSignatureMethodCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String method,
    required List<String> requirements,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => _selectSignatureMethod(method),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: AppTheme.primaryBlue, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppTheme.primaryBlue,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Requirements:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              ...requirements.map((req) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle,
                            size: 12, color: AppTheme.successGreen),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            req,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileUploadInterface() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => _selectSignatureMethod(''),
              icon: Icon(Icons.arrow_back, color: AppTheme.primaryBlue),
            ),
            Text(
              'Upload Signature File',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Upload area
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppTheme.primaryBlue.withOpacity(0.3),
              style: BorderStyle.solid,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
            color: AppTheme.primaryBlue.withOpacity(0.05),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_upload,
                size: 48,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(height: 12),
              Text(
                'Tap to select signature file',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'PNG, JPG, JPEG • Max 5MB',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Upload button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _isUploadingSignature ? null : _uploadSignatureFromFile,
            icon: _isUploadingSignature
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.file_upload),
            label: Text(_isUploadingSignature
                ? 'Uploading...'
                : 'Select & Upload File'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawSignatureInterface() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => _selectSignatureMethod(''),
              icon: Icon(Icons.arrow_back, color: AppTheme.primaryBlue),
            ),
            Text(
              'Draw Your Signature',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Drawing instructions
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info, size: 16, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    'Drawing Instructions:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '• Sign as you normally would on paper\n'
                '• Use your finger or stylus\n'
                '• Draw slowly and clearly\n'
                '• Make sure signature is detailed enough',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Draw button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _isDrawingSignature ? null : _drawSignature,
            icon: _isDrawingSignature
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.edit),
            label: Text(_isDrawingSignature
                ? 'Opening Drawing Pad...'
                : 'Open Drawing Pad'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignatureSuccessPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSuccessCard(
          title: 'Signature Uploaded Successfully!',
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: AppTheme.successGreen),
                  const SizedBox(width: 8),
                  Text(
                    'Your signature has been uploaded and verified.',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Signature preview placeholder
              Container(
                width: double.infinity,
                height: 120,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.draw, size: 32, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      'Signature Preview',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Method: ${_signatureMethod == 'upload' ? 'File Upload' : 'Hand Drawn'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Retry option
              TextButton.icon(
                onPressed: _retrySignature,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Upload Different Signature'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSelfieContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.camera_front,
          title: 'Selfie with Geo-location',
          subtitle: 'Take a selfie for identity verification',
        ),
        const SizedBox(height: 24),
        if (!_selfieUploaded) ...[
          _buildFeatureList([
            'Look directly at the camera',
            'Good lighting on your face',
            'Remove glasses and hat if possible',
            'Location services will be used for verification',
          ]),
        ] else ...[
          _buildSuccessCard(
            title: 'Selfie Captured Successfully!',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.successGreen),
                    const SizedBox(width: 8),
                    Text(
                      'Selfie captured with location data',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
                if (_geoLocation != null && _selfieCaptureTime != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Location Details:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryBlue,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Address: ${_geoLocation!['address']}',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                        Text(
                          'Captured: ${_selfieCaptureTime!.day.toString().padLeft(2, '0')}/${_selfieCaptureTime!.month.toString().padLeft(2, '0')}/${_selfieCaptureTime!.year} at ${_selfieCaptureTime!.hour.toString().padLeft(2, '0')}:${_selfieCaptureTime!.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBankProofContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.account_balance,
          title: 'Bank Proof Upload',
          subtitle: _isBankProofRequired
              ? 'Required due to penny drop failure'
              : 'Not required - penny drop was successful',
        ),
        const SizedBox(height: 24),
        if (!_isBankProofRequired) ...[
          _buildSuccessCard(
            title: 'Bank Proof Not Required',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.successGreen),
                    const SizedBox(width: 8),
                    Text(
                      'Penny drop verification was successful',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'No additional bank verification documents are required.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ] else if (!_bankProofUploaded) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning, color: AppTheme.warningOrange),
                    const SizedBox(width: 8),
                    Text(
                      'Bank Proof Required',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warningOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Penny drop verification failed. Please upload cancelled cheque or bank statement.',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildFeatureList([
            'Cancelled cheque with account details',
            'Recent bank statement (last 3 months)',
            'Clear and readable document',
            'PDF or image format accepted',
          ]),
        ] else ...[
          _buildSuccessCard(
            title: 'Bank Proof Uploaded Successfully!',
            content: Row(
              children: [
                Icon(Icons.check_circle, color: AppTheme.successGreen),
                const SizedBox(width: 8),
                Text(
                  'Cancelled cheque uploaded and verified.',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIncomeDocumentsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          icon: Icons.receipt_long,
          title: 'Income Documents',
          subtitle: _incomeDocumentsRequired
              ? 'Required for derivative trading segments'
              : 'Not required for your selected segments',
        ),
        const SizedBox(height: 24),
        if (!_incomeDocumentsRequired) ...[
          _buildSuccessCard(
            title: 'Income Documents Not Required',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info, color: AppTheme.primaryBlue),
                    const SizedBox(width: 8),
                    Text(
                      'Your selected segments do not require income proof',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Selected segments: ${widget.clientLead.segmentsDisplayText}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Text(
                  'Derivative segments (Equity F&O, Commodity, Currency) not selected.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ] else if (!_incomeDocumentsUploaded) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning, color: AppTheme.warningOrange),
                    const SizedBox(width: 8),
                    Text(
                      'Income Documents Required',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warningOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'You have selected derivative segments (Equity F&O, Commodity, Currency) that require income verification.',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildFeatureList([
            'Income Tax Return (ITR) - Last 2 years',
            'Form 16 or salary certificate',
            'Bank statements showing salary credits',
            'Net worth certificate (if applicable)',
          ]),
        ] else ...[
          _buildSuccessCard(
            title: 'Income Documents Uploaded Successfully!',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.successGreen),
                    const SizedBox(width: 8),
                    Text(
                      '${_incomeDocumentPaths.length} documents uploaded',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'All required income verification documents have been submitted.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // Helper widgets
  Widget _buildStepHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.primaryBlue, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureList(List<String> features) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: features
            .map((feature) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle,
                          size: 16, color: AppTheme.primaryBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          feature,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildSuccessCard({required String title, required Widget content}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.successGreen,
            ),
          ),
          const SizedBox(height: 8),
          content,
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ),
          Text(
            ': ${value ?? "Not available"}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
