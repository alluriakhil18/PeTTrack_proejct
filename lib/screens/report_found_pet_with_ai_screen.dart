import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dotted_border/dotted_border.dart';
import '../services/pet_service.dart';
import '../services/user_service.dart';
import '../services/ai_match_service.dart';
import '../widgets/image_picker_widget.dart';
import '../widgets/custom_notifications.dart';
import 'ai_match_results_screen.dart';
import 'dart:io';

class ReportFoundPetWithAIScreen extends StatefulWidget {
  final String petId;
  final String petName;
  final Map<String, dynamic> petData;

  const ReportFoundPetWithAIScreen({
    super.key,
    required this.petId,
    required this.petName,
    required this.petData,
  });

  @override
  State<ReportFoundPetWithAIScreen> createState() =>
      _ReportFoundPetWithAIScreenState();
}

class _ReportFoundPetWithAIScreenState
    extends State<ReportFoundPetWithAIScreen> {
  final List<File> _pickedPhotos = [];
  bool _isReporting = false;
  bool _isAnalyzing = false;
  bool _aiModelReady = false;

  // Form controllers
  final TextEditingController _foundLocationController =
      TextEditingController();
  final TextEditingController _contactInfoController = TextEditingController();
  final TextEditingController _additionalNotesController =
      TextEditingController();

  // Services
  final AIMatchService _aiMatchService = AIMatchService();

  @override
  void initState() {
    super.initState();
    _checkAIModelStatus();
  }

  Future<void> _checkAIModelStatus() async {
    try {
      final isReady = await _aiMatchService.isModelReady();
      setState(() {
        _aiModelReady = isReady;
      });
      if (!isReady) {
        if (mounted) {
          CustomNotifications.showWarning(
            context,
            'AI model is not available. You can still submit the report without AI analysis.',
          );
        }
      }
    } catch (e) {
      setState(() {
        _aiModelReady = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(
      Theme.of(context).textTheme,
    );

    return Theme(
      data: Theme.of(context).copyWith(textTheme: textTheme),
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: AppBar(
          backgroundColor: colorScheme.surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: colorScheme.onSurface,
              size: 24,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            'Report Found Pet',
            style: textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: const [SizedBox(width: 56)],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pet info header
                _buildPetInfoHeader(textTheme),

                // AI Status Banner
                if (_aiModelReady) _buildAIStatusBanner(textTheme),

                // Form Fields
                _buildTextField(
                  label: 'Found Location *',
                  hint: 'Enter the exact location where you found the pet',
                  controller: _foundLocationController,
                  isRequired: true,
                ),
                _buildTextField(
                  label: 'Your Contact Information *',
                  hint: 'Phone number or email where the owner can reach you',
                  controller: _contactInfoController,
                  isRequired: true,
                ),
                _buildTextField(
                  label: 'Additional Notes',
                  hint:
                      'Any additional information about the pet\'s condition, behavior, etc.',
                  controller: _additionalNotesController,
                  maxLines: 3,
                ),

                // Photo Upload Section
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                  child: Text(
                    'Photos of Found Pet',
                    style: textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildPhotoUploader(),

                const SizedBox(height: 24),

                // AI Analysis Button (if photos uploaded and AI ready)
                if (_pickedPhotos.isNotEmpty && _aiModelReady)
                  _buildAIAnalysisButton(textTheme),

                const SizedBox(height: 16),

                // Report Button
                _buildReportButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPetInfoHeader(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.surfaceContainerHighest,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.pets,
            size: 48,
            color: colorScheme.secondary,
          ),
          const SizedBox(height: 8),
          Text(
            'Reporting Found Pet',
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pet: ${widget.petName}',
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Help reunite this pet with their owner by providing details about where you found them.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.secondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAIStatusBanner(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withOpacity(0.1),
            Colors.blue.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.blue.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.psychology,
              color: Colors.blue,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Analysis Available',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Upload photos to verify with AI matching',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    TextEditingController? controller,
    bool isRequired = false,
    int maxLines = 1,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isRequired)
                const Text(
                  ' *',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: colorScheme.secondary,
                fontSize: 16,
              ),
              filled: true,
              fillColor: colorScheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            style: TextStyle(color: colorScheme.onSurface, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoUploader() {
    final colorScheme = Theme.of(context).colorScheme;

    return DottedBorder(
      color: colorScheme.outlineVariant,
      strokeWidth: 2,
      dashPattern: const [6, 6],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
        width: double.infinity,
        child: Column(
          children: [
            Text(
              'Upload Photos',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add photos of the found pet to help with identification.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurface, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ImagePickerWidget(
              onImagesSelected: (List<File> images) {
                if (_pickedPhotos.length + images.length > 5) {
                  final availableSlots = 5 - _pickedPhotos.length;
                  CustomNotifications.showError(
                    context,
                    'Cannot add ${images.length} photos. Only $availableSlots slots remaining (maximum 5 photos)',
                  );
                  return;
                }

                setState(() {
                  _pickedPhotos.addAll(images);
                });
              },
              title: 'Upload Photos (${_pickedPhotos.length}/5)',
              subtitle:
                  'Add photos of the found pet - ${5 - _pickedPhotos.length} slots remaining',
              allowMultiple: true,
              maxImages: 5 - _pickedPhotos.length,
            ),
            if (_pickedPhotos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _pickedPhotos.asMap().entries.map((entry) {
                  final index = entry.key;
                  final file = entry.value;
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          file,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 64,
                              height: 64,
                              color: Colors.grey[300],
                              child: const Icon(Icons.error, size: 24),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _pickedPhotos.removeAt(index);
                            });
                          },
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildAIAnalysisButton(TextTheme textTheme) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withOpacity(0.1),
            colorScheme.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.psychology,
                color: colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'AI-Powered Verification',
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Verify this is the correct pet using our AI matching system before submitting your report.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.secondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isAnalyzing ? null : _runAIAnalysis,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              icon: _isAnalyzing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.analytics),
              label: Text(
                _isAnalyzing ? 'Analyzing...' : 'Run AI Analysis',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportButton() {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isReporting ? null : _reportFoundPet,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onSurface,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        child: _isReporting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text(
                'Report Found Pet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Future<void> _runAIAnalysis() async {
    if (_pickedPhotos.isEmpty) {
      CustomNotifications.showError(
        context,
        'Please upload at least one photo of the found pet',
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      // Get owner's pet photos
      final ownerImages = await _getOwnerPetImages();

      if (ownerImages.isEmpty) {
        CustomNotifications.showWarning(
          context,
          'No owner photos available for comparison. Proceeding without AI verification.',
        );
        setState(() => _isAnalyzing = false);
        return;
      }

      // Use the first uploaded found pet photo for analysis
      final finderImage = _pickedPhotos.first;

      // Get breed information
      final ownerBreed = widget.petData['breed'] as String?;

      // Run AI matching with the first owner image
      final matchResult = await _aiMatchService.matchAndDescribe(
        ownerImage: ownerImages.first,
        finderImage: finderImage,
        ownerBreed: ownerBreed,
      );

      setState(() => _isAnalyzing = false);

      // Navigate to results screen
      if (mounted) {
        final shouldContinue = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => AIMatchResultsScreen(
              matchResult: matchResult,
              finderImage: finderImage,
              ownerImage: ownerImages.first,
            ),
          ),
        );

        // If user confirms, proceed with report
        if (shouldContinue == true) {
          _reportFoundPet();
        }
      }
    } catch (e) {
      setState(() => _isAnalyzing = false);
      if (mounted) {
        CustomNotifications.showError(
          context,
          'AI analysis failed: ${e.toString()}. You can still submit the report manually.',
        );
      }
    }
  }

  Future<List<File>> _getOwnerPetImages() async {
    try {
      List<File> localImages = [];

      // For now, we'll use the uploaded photos as a fallback
      // In a production app, you'd want to download the owner's images from URLs
      // and cache them locally

      // For demonstration, we'll show a warning that we need downloaded images
      // In production, implement proper image download logic here

      return localImages;
    } catch (e) {
      return [];
    }
  }

  Future<void> _reportFoundPet() async {
    if (_foundLocationController.text.trim().isEmpty ||
        _contactInfoController.text.trim().isEmpty) {
      CustomNotifications.showError(
          context, 'Please complete all required fields');
      return;
    }

    setState(() => _isReporting = true);

    try {
      // Check if user has a valid backend session
      final userService = UserService();
      final hasValidSession = await userService.hasValidBackendSession();

      if (!hasValidSession) {
        CustomNotifications.showError(context, 'Please login first');
        return;
      }

      String? reporterId = await userService.getUserId();

      if (reporterId == null) {
        CustomNotifications.showError(
            context, 'Unable to get user ID. Please try logging in again.');
        return;
      }

      final petService = PetService();

      // Create a found pet report
      final Map<String, dynamic> reportData = {
        'petId': widget.petId,
        'reporterId': reporterId,
        'foundLocation': _foundLocationController.text.trim(),
        'contactInfo': _contactInfoController.text.trim(),
        'additionalNotes': _additionalNotesController.text.trim(),
        'reportDate': DateTime.now().toIso8601String(),
      };

      // Upload photos if any
      if (_pickedPhotos.isNotEmpty) {
        final photoUrls = await petService.uploadFoundPetPhotos(
          files: _pickedPhotos,
        );
        reportData['photoUrls'] = photoUrls;
      }

      // Submit the found pet report
      await petService.submitFoundPetReport(reportData);

      if (mounted) {
        Navigator.pop(context);
        CustomNotifications.showSuccess(context,
            'Found pet report submitted successfully! The owner will be notified.');
      }
    } catch (e) {
      CustomNotifications.showError(context, 'Failed to submit report: $e');
    } finally {
      if (mounted) setState(() => _isReporting = false);
    }
  }

  @override
  void dispose() {
    _foundLocationController.dispose();
    _contactInfoController.dispose();
    _additionalNotesController.dispose();
    super.dispose();
  }
}
