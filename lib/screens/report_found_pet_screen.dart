import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../services/user_service.dart';
import '../services/ai_match_service.dart';
import '../widgets/image_picker_widget.dart';
import '../widgets/custom_notifications.dart';
import 'report_summary_screen.dart';
import 'dart:io';

class ReportFoundPetScreen extends StatefulWidget {
  final String petId;
  final String petName;
  final Map<String, dynamic>?
      petData; // Made optional for backward compatibility

  const ReportFoundPetScreen({
    super.key,
    required this.petId,
    required this.petName,
    this.petData, // Optional parameter
  });

  @override
  State<ReportFoundPetScreen> createState() => _ReportFoundPetScreenState();
}

class _ReportFoundPetScreenState extends State<ReportFoundPetScreen> {
  final List<File> _pickedPhotos = [];
  bool _isReporting = false;
  bool _isAnalyzing = false;
  bool _aiModelReady = false;

  // AI Analysis Results
  Map<String, dynamic>? _finderDescription;
  List<Map<String, dynamic>> _matchResults = [];
  bool _aiAnalysisComplete = false;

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
      if (mounted) {
        setState(() {
          _aiModelReady = isReady;
        });
        if (!isReady) {
          CustomNotifications.showWarning(
            context,
            'AI model is not available. You can still submit the report without AI analysis.',
          );
        }
      }
    } catch (e) {
      print('Error checking AI model status: $e');
      if (mounted) {
        setState(() {
          _aiModelReady = false;
        });
      }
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
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colorScheme.surfaceContainerHighest,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.pets,
                        size: 48,
                        color: Color(0xFF9C7649),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You found ${widget.petName}!',
                        style: const TextStyle(
                          color: Color(0xFF1C150D),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Please provide details about where you found this pet',
                        style: TextStyle(
                          color: Color(0xFF9C7649),
                          fontSize: 14,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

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

                // --- Photo Upload Section ---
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

                // --- AI Analysis Results ---
                if (_isAnalyzing) _buildAnalyzingIndicator(),
                if (_aiAnalysisComplete && _finderDescription != null)
                  _buildAIResults(),

                const SizedBox(height: 24),

                // --- AI Status Banner ---
                if (!_aiAnalysisComplete) _buildAIStatusBanner(),

                // --- Report Button ---
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isReporting ? null : _reportFoundPet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      textStyle: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: _isReporting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Report Found Pet'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A reusable widget for text fields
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

  // Widget for the dashed border photo uploader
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
                // Check if adding these images would exceed the 5-photo limit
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

                // Trigger AI analysis immediately after photo upload
                if (_aiModelReady && _pickedPhotos.isNotEmpty) {
                  _analyzePhotos();
                }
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
                            print(
                              'ReportFoundPetScreen: Error displaying image: $error',
                            );
                            return Container(
                              width: 64,
                              height: 64,
                              color: Colors.grey[300],
                              child: const Icon(Icons.error, size: 24),
                            );
                          },
                        ),
                      ),
                      // Remove button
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
              ),
            ],
          ],
        ),
      ),
    );
  }

  // AI Analysis Methods
  Future<List<File>> _getOwnerPetImages() async {
    if (widget.petData == null) return [];

    // Build list of photo URLs from pet data
    // Pet schema has: profileImage (String?) and additionalPhotos (List<String>)
    List<String> photoUrls = [];

    // Add profile image if it exists
    final profileImage = widget.petData!['profileImage'] as String?;
    if (profileImage != null && profileImage.isNotEmpty) {
      photoUrls.add(profileImage);
    }

    // Add additional photos if they exist
    final additionalPhotos =
        widget.petData!['additionalPhotos'] as List<dynamic>?;
    if (additionalPhotos != null && additionalPhotos.isNotEmpty) {
      for (var photo in additionalPhotos) {
        if (photo is String && photo.isNotEmpty) {
          photoUrls.add(photo);
        }
      }
    }

    if (photoUrls.isEmpty) {
      return [];
    }

    List<File> downloadedImages = [];

    for (int i = 0; i < photoUrls.length; i++) {
      final photoUrl = photoUrls[i];

      try {
        // Download image from URL
        final response = await http.get(Uri.parse(photoUrl));

        if (response.statusCode == 200) {
          // Get temporary directory
          final tempDir = await getTemporaryDirectory();

          // Create file with unique name
          final file = File('${tempDir.path}/owner_pet_${widget.petId}_$i.jpg');

          // Write image bytes to file
          await file.writeAsBytes(response.bodyBytes);

          downloadedImages.add(file);
        }
      } catch (e) {
        // Continue with next image even if one fails
      }
    }

    return downloadedImages;
  }

  Future<void> _analyzePhotos() async {
    if (!_aiModelReady || _pickedPhotos.isEmpty) {
      print(
          'AI analysis skipped: model ready: $_aiModelReady, photos: ${_pickedPhotos.length}');
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _aiAnalysisComplete = false;
      _finderDescription = null;
      _matchResults = [];
    });

    try {
      // Use the first uploaded photo for AI analysis
      final finderImage = _pickedPhotos.first;

      // Get owner breed if available
      String ownerBreed = 'unknown';
      if (widget.petData != null) {
        ownerBreed = widget.petData!['breed']?.toString() ?? 'unknown';
      }

      // 1. Generate description for finder's photo
      final finderDescription = await _aiMatchService.generateDescription(
        image: finderImage,
        ownerBreed: ownerBreed,
      );

      // 2. Get owner's pet images and match
      List<Map<String, dynamic>> matchResults = [];

      if (widget.petData != null) {
        final ownerImages = await _getOwnerPetImages();

        if (ownerImages.isNotEmpty) {
          for (int i = 0; i < ownerImages.length; i++) {
            try {
              final matchResult = await _aiMatchService.matchAndDescribe(
                finderImage: finderImage,
                ownerImage: ownerImages[i],
                ownerBreed: ownerBreed,
              );

              matchResult['owner_image_index'] = i;
              matchResults.add(matchResult);
            } catch (e) {
              matchResults.add({
                'error': true,
                'error_message': e.toString(),
                'owner_image_index': i,
                'similarity_percentage': 0.0,
              });
            }
          }

          // Sort by similarity (highest first)
          matchResults.sort(
            (a, b) => (b['similarity_percentage'] as num).compareTo(
              a['similarity_percentage'] as num,
            ),
          );
        }
      }

      // Update state with results
      if (mounted) {
        setState(() {
          _finderDescription = finderDescription;
          _matchResults = matchResults;
          _aiAnalysisComplete = true;
          _isAnalyzing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _aiAnalysisComplete = false;
        });
        CustomNotifications.showWarning(
          context,
          'AI analysis failed: ${e.toString()}',
        );
      }
    }
  }

  Widget _buildAIStatusBanner() {
    if (!_aiModelReady) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90E2).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.psychology, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Analysis Available',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Verify this pet using AI image matching',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzingIndicator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90E2).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'AI Analysis in Progress...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Analyzing your photo and comparing with owner\'s images',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontFamily: 'Plus Jakarta Sans',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAIResults() {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Header
        Text(
          'AI Analysis Results',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Plus Jakarta Sans',
          ),
        ),
        const SizedBox(height: 20),

        // ========================================
        // API ENDPOINT 1: GENERATE-DESCRIPTION
        // ========================================
        if (_finderDescription != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: colorScheme.primary,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '1',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'API Endpoint 1: Generate Description',
                        style: TextStyle(
                          color: Color(0xFF6A11CB),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'AI analysis of your uploaded photo',
                        style: TextStyle(
                          color: Color(0xFF6A11CB),
                          fontSize: 11,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF6A11CB),
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildFinderDescriptionCard(),
          const SizedBox(height: 24),
        ],

        // ========================================
        // API ENDPOINT 2: MATCH-AND-DESCRIBE
        // ========================================
        if (_aiAnalysisComplete &&
            _matchResults.isEmpty &&
            widget.petData != null) ...[
          // Show info message when no owner photos are available
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF9800).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFFF9800),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'API Endpoint 2: Match and Describe',
                        style: TextStyle(
                          color: Color(0xFFFF9800),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'No owner photos available for comparison',
                        style: TextStyle(
                          color: Color(0xFFFF9800),
                          fontSize: 11,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.info_outline,
                  color: Color(0xFFFF9800),
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFFF9800).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Color(0xFFFF9800),
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Owner Photos Not Available',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  'The owner has not uploaded any photos of this pet yet. The AI comparison feature (Endpoint 2) requires owner photos to perform a match analysis.',
                  style: TextStyle(
                    color: colorScheme.secondary,
                    fontSize: 14,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'You can still proceed with submitting your report based on the AI description above.',
                  style: TextStyle(
                    color: colorScheme.secondary,
                    fontSize: 13,
                    fontFamily: 'Plus Jakarta Sans',
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],

        if (_matchResults.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF4CAF50),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'API Endpoint 2: Match and Describe',
                        style: TextStyle(
                          color: Color(0xFF4CAF50),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Comparison with ${_matchResults.length} owner photo${_matchResults.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                          color: Color(0xFF4CAF50),
                          fontSize: 11,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF4CAF50),
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ..._matchResults.asMap().entries.map((entry) {
            final index = entry.key;
            final match = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildMatchResultCard(match, index + 1),
            );
          }).toList(),
        ],
      ],
    );
  }

  Widget _buildFinderDescriptionCard() {
    final description = _finderDescription!;
    final caption =
        description['description'] as String? ?? 'No description available';

    // Build features map from API response
    final features = <String, String>{};
    if (description['detected_species'] != null &&
        description['detected_species'] != 'unknown') {
      features['Species'] = description['detected_species'];
    }
    if (description['detected_breed'] != null &&
        description['detected_breed'] != 'unknown') {
      features['Breed'] = description['detected_breed'];
    }
    if (description['detected_color'] != null &&
        description['detected_color'] != 'unknown') {
      features['Color'] = description['detected_color'];
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A11CB).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.description,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'AI-Generated Description',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              caption,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ),
          if (features.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: features.entries.map((entry) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${entry.key}: ',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                      Text(
                        entry.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMatchResultCard(Map<String, dynamic> match, int matchNumber) {
    final colorScheme = Theme.of(context).colorScheme;
    final similarity = (match['similarity_percentage'] ?? 0.0) as num;
    final isMatch = (match['match'] ?? false) as bool;
    final matchReason = match['match_reason'] as String? ?? 'N/A';
    final matchType = match['match_type'] as String? ?? 'N/A';

    // Determine confidence and color
    String confidence;
    Color matchColor;
    String matchStatus;

    if (similarity >= 70) {
      confidence = 'HIGH';
      matchColor = const Color(0xFF4CAF50); // Green
      matchStatus = 'Strong Match';
    } else if (similarity >= 40) {
      confidence = 'MEDIUM';
      matchColor = const Color(0xFFFF9800); // Orange
      matchStatus = 'Possible Match';
    } else {
      confidence = 'LOW';
      matchColor = const Color(0xFFF44336); // Red
      matchStatus = 'Low Match';
    }

    final finderDesc =
        match['finder_description'] as String? ?? 'No description';
    final ownerDesc = match['owner_description'] as String? ?? 'No description';

    // Get feature data from API
    final species = match['species'] as String? ?? 'unknown';
    final breed = match['breed'] as String? ?? 'unknown';
    final color = match['color'] as String? ?? 'unknown';

    final speciesMatch = match['species_match'] as bool? ?? false;
    final breedMatch = match['breed_match'] as bool? ?? false;
    final colorMatch = match['color_match'] as bool? ?? false;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: matchColor.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: matchColor.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Match Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: matchColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isMatch ? Icons.check_circle : Icons.info,
                  color: matchColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Owner Photo #$matchNumber',
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                    Text(
                      matchStatus,
                      style: TextStyle(
                        color: matchColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                  ],
                ),
              ),
              // Similarity Circle
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: matchColor, width: 3),
                ),
                child: Center(
                  child: Text(
                    '${similarity.toInt()}%',
                    style: TextStyle(
                      color: matchColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Confidence Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: matchColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield, color: matchColor, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Confidence: $confidence',
                  style: TextStyle(
                    color: matchColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Feature Comparison Section
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE8DCCE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.compare_arrows, color: matchColor, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Feature Comparison',
                      style: TextStyle(
                        color: colorScheme.secondary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Species Match
                _buildFeatureRow(
                  'Species',
                  species,
                  speciesMatch,
                  matchColor,
                ),
                const Divider(height: 16),

                // Breed Match
                _buildFeatureRow(
                  'Breed',
                  breed,
                  breedMatch,
                  matchColor,
                ),
                const Divider(height: 16),

                // Color Match
                _buildFeatureRow(
                  'Color',
                  color,
                  colorMatch,
                  matchColor,
                ),

                // Match Reason
                if (matchReason != 'N/A') ...[
                  const Divider(height: 16),
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 14, color: colorScheme.secondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Reason: $matchReason',
                          style: TextStyle(
                            color: colorScheme.secondary,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            fontFamily: 'Plus Jakarta Sans',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // Match Type
                if (matchType != 'N/A') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.category_outlined,
                          size: 14, color: colorScheme.secondary),
                      const SizedBox(width: 6),
                      Text(
                        'Type: ${matchType.replaceAll('_', ' ')}',
                        style: TextStyle(
                          color: colorScheme.secondary,
                          fontSize: 11,
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // AI Descriptions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Descriptions',
                  style: TextStyle(
                    color: colorScheme.secondary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📸 ',
                      style: TextStyle(fontSize: 16),
                    ),
                    Expanded(
                      child: Text(
                        'Found Pet: $finderDesc',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 12,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🏠 ',
                      style: TextStyle(fontSize: 16),
                    ),
                    Expanded(
                      child: Text(
                        'Owner Photo: $ownerDesc',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 12,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(
    String featureName,
    String featureValue,
    bool isMatch,
    Color matchColor,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            featureName,
            style: TextStyle(
              color: colorScheme.secondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            featureValue != 'unknown' ? featureValue : 'Not detected',
            style: TextStyle(
              color: featureValue != 'unknown'
                  ? colorScheme.onSurface
                  : colorScheme.secondary,
              fontSize: 12,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
        ),
        Icon(
          isMatch ? Icons.check_circle : Icons.cancel,
          color: isMatch ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
          size: 18,
        ),
        const SizedBox(width: 4),
        Text(
          isMatch ? 'Match' : 'No Match',
          style: TextStyle(
            color: isMatch ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            fontFamily: 'Plus Jakarta Sans',
          ),
        ),
      ],
    );
  }

  Future<void> _reportFoundPet() async {
    // Validation
    if (_foundLocationController.text.trim().isEmpty ||
        _contactInfoController.text.trim().isEmpty) {
      CustomNotifications.showError(
        context,
        'Please complete all required fields',
      );
      return;
    }

    if (_pickedPhotos.isEmpty) {
      CustomNotifications.showError(
        context,
        'Please upload at least one photo of the found pet',
      );
      return;
    }

    setState(() => _isReporting = true);

    try {
      // Step 1: Check user session
      final userService = UserService();
      final hasValidSession = await userService.hasValidBackendSession();

      if (!hasValidSession) {
        CustomNotifications.showError(context, 'Please login first');
        setState(() => _isReporting = false);
        return;
      }

      String? reporterId = await userService.getUserId();
      if (reporterId == null) {
        CustomNotifications.showError(
          context,
          'Unable to get user ID. Please try logging in again.',
        );
        setState(() => _isReporting = false);
        return;
      }

      // Step 2: Run AI Analysis
      Map<String, dynamic> aiAnalysisResults = {};

      if (_aiModelReady) {
        try {
          print('Starting AI analysis...');

          // Use the first uploaded photo for AI analysis
          final finderImage = _pickedPhotos.first;

          // Get owner breed if available
          String ownerBreed = 'unknown';
          if (widget.petData != null) {
            ownerBreed = widget.petData!['breed']?.toString() ?? 'unknown';
          }

          // 2a. Generate description for finder's photo
          print('Generating description for finder photo...');
          final finderDescription = await _aiMatchService.generateDescription(
            image: finderImage,
            ownerBreed: ownerBreed,
          );
          aiAnalysisResults['finder_description'] = finderDescription;

          print('Finder description: $finderDescription');

          // 2b. Get owner's pet images and match
          if (widget.petData != null) {
            print('=== STARTING MATCH AND DESCRIBE ===');
            print('Pet data available: ${widget.petData != null}');
            print('Pet ID: ${widget.petId}');

            final ownerImages = await _getOwnerPetImages();
            print('Owner images downloaded: ${ownerImages.length}');

            if (ownerImages.isNotEmpty) {
              print('Matching with ${ownerImages.length} owner images...');

              // Match with each owner photo
              List<Map<String, dynamic>> matchResults = [];

              for (int i = 0; i < ownerImages.length; i++) {
                print('=== MATCHING PHOTO ${i + 1}/${ownerImages.length} ===');
                print('Finder image path: ${finderImage.path}');
                print('Owner image path: ${ownerImages[i].path}');
                print('Owner breed: $ownerBreed');

                try {
                  final matchResult = await _aiMatchService.matchAndDescribe(
                    finderImage: finderImage,
                    ownerImage: ownerImages[i],
                    ownerBreed: ownerBreed,
                  );

                  print('Match result received: $matchResult');

                  // Add index for reference
                  matchResult['owner_image_index'] = i;
                  matchResults.add(matchResult);

                  print(
                    'Match ${i + 1} similarity: ${matchResult['similarity_percentage']}%',
                  );
                  print(
                      'Finder description: ${matchResult['finder_description']}');
                  print(
                      'Owner description: ${matchResult['owner_description']}');
                } catch (e) {
                  print('ERROR matching photo ${i + 1}: $e');
                  // Add error result so we can display it
                  matchResults.add({
                    'error': true,
                    'error_message': e.toString(),
                    'owner_image_index': i,
                    'similarity_percentage': 0.0,
                  });
                }
              }

              // Sort by similarity (highest first)
              matchResults.sort(
                (a, b) => (b['similarity_percentage'] as num).compareTo(
                  a['similarity_percentage'] as num,
                ),
              );

              print('=== MATCH RESULTS SORTED ===');
              for (int i = 0; i < matchResults.length; i++) {
                print(
                    'Match ${i + 1}: ${matchResults[i]['similarity_percentage']}%');
              }

              aiAnalysisResults['match_results'] = matchResults;
              print('=== AI ANALYSIS COMPLETE ===');
              print('Total matches: ${matchResults.length}');
              print(
                  'aiAnalysisResults keys: ${aiAnalysisResults.keys.toList()}');
              print(
                  'finder_description present: ${aiAnalysisResults.containsKey('finder_description')}');
              print(
                  'match_results present: ${aiAnalysisResults.containsKey('match_results')}');
              print(
                  'match_results length: ${(aiAnalysisResults['match_results'] as List).length}');
            } else {
              print('No owner images available for matching');
              aiAnalysisResults['match_results'] = [];
            }
          } else {
            print('No pet data available for AI matching');
            aiAnalysisResults['match_results'] = [];
          }
        } catch (e) {
          print('AI Analysis error: $e');
          CustomNotifications.showWarning(
            context,
            'AI analysis failed, continuing without AI results',
          );
          // Continue without AI results
          aiAnalysisResults = {
            'error': e.toString(),
            'finder_description': null,
            'match_results': [],
          };
        }
      } else {
        print('AI model not ready, skipping AI analysis');
        aiAnalysisResults = {
          'ai_available': false,
          'message': 'AI model was not available at the time of reporting',
        };
      }

      setState(() => _isReporting = false);

      // Step 3: Navigate to summary screen
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReportSummaryScreen(
              petId: widget.petId,
              petName: widget.petName,
              foundLocation: _foundLocationController.text.trim(),
              contactInfo: _contactInfoController.text.trim(),
              additionalNotes: _additionalNotesController.text.trim(),
              photos: _pickedPhotos,
              aiAnalysisResults: aiAnalysisResults,
            ),
          ),
        );
      }
    } catch (e) {
      print('Error in report process: $e');
      CustomNotifications.showError(context, 'Failed to process report: $e');
      setState(() => _isReporting = false);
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
