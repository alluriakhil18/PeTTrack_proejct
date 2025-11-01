import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import '../widgets/custom_notifications.dart';
import '../services/pet_service.dart';
import '../services/user_service.dart';

class ReportSummaryScreen extends StatefulWidget {
  final String petId;
  final String petName;
  final String foundLocation;
  final String contactInfo;
  final String additionalNotes;
  final List<File> photos;
  final Map<String, dynamic> aiAnalysisResults;

  const ReportSummaryScreen({
    super.key,
    required this.petId,
    required this.petName,
    required this.foundLocation,
    required this.contactInfo,
    required this.additionalNotes,
    required this.photos,
    required this.aiAnalysisResults,
  });

  @override
  State<ReportSummaryScreen> createState() => _ReportSummaryScreenState();
}

class _ReportSummaryScreenState extends State<ReportSummaryScreen> {
  bool _isSubmitting = false;

  // --- Style Constants ---
  static const Color bgColor = Color(0xFFFCFAF8);
  static const Color primaryTextColor = Color(0xFF1C150D);
  static const Color secondaryTextColor = Color(0xFF9C7649);
  static const Color primaryButtonColor = Color(0xFFF2870C);
  static const Color cardBgColor = Color(0xFFF4EEE7);

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(
      Theme.of(context).textTheme,
    );

    return Theme(
      data: Theme.of(context).copyWith(textTheme: textTheme),
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: primaryTextColor,
              size: 24,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Report Summary',
            style: textTheme.titleLarge?.copyWith(
              color: primaryTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: const [SizedBox(width: 56)],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pet Header
              _buildPetHeader(),
              const SizedBox(height: 24),

              // Report Details Section
              _buildSectionTitle('Report Details'),
              const SizedBox(height: 12),
              _buildReportDetailsCard(),
              const SizedBox(height: 24),

              // Uploaded Photos Section
              _buildSectionTitle('Uploaded Photos (${widget.photos.length})'),
              const SizedBox(height: 12),
              _buildPhotosGallery(),
              const SizedBox(height: 24),

              // AI Analysis Results Section
              _buildSectionTitle('AI Analysis Results'),
              const SizedBox(height: 12),
              _buildAIResultsCard(),
              const SizedBox(height: 32),

              // Submit Button
              _buildSubmitButton(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPetHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.pets,
              size: 48,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Found: ${widget.petName}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'Plus Jakarta Sans',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '🎯 AI Verified Match',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: primaryButtonColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: primaryTextColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Plus Jakarta Sans',
          ),
        ),
      ],
    );
  }

  Widget _buildReportDetailsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(
            icon: Icons.location_on,
            label: 'Found Location',
            value: widget.foundLocation,
            iconColor: const Color(0xFFF44336),
          ),
          const Divider(height: 24),
          _buildDetailRow(
            icon: Icons.phone,
            label: 'Contact Information',
            value: widget.contactInfo,
            iconColor: const Color(0xFF4CAF50),
          ),
          if (widget.additionalNotes.isNotEmpty) ...[
            const Divider(height: 24),
            _buildDetailRow(
              icon: Icons.notes,
              label: 'Additional Notes',
              value: widget.additionalNotes,
              iconColor: secondaryTextColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: secondaryTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Plus Jakarta Sans',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: primaryTextColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Plus Jakarta Sans',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhotosGallery() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: widget.photos.length,
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      widget.photos[index],
                      fit: BoxFit.cover,
                    ),
                    // Photo number badge
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAIResultsCard() {
    final finderDescription =
        widget.aiAnalysisResults['finder_description'] as Map<String, dynamic>?;
    final matchResults =
        widget.aiAnalysisResults['match_results'] as List<dynamic>?;
    final aiAvailable = widget.aiAnalysisResults['ai_available'];
    final hasError = widget.aiAnalysisResults['error'] != null;

    // Show message if AI was not available
    if (aiAvailable == false ||
        (finderDescription == null &&
            (matchResults == null || matchResults.isEmpty))) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.info_outline, color: Colors.orange, size: 48),
            const SizedBox(height: 12),
            const Text(
              'AI Analysis Not Available',
              style: TextStyle(
                color: primaryTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasError
                  ? 'AI analysis failed: ${widget.aiAnalysisResults['error']}'
                  : widget.aiAnalysisResults['message']?.toString() ??
                      'The AI model was not available at the time of reporting. Your report will still be submitted.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: secondaryTextColor,
                fontSize: 13,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Finder Photo Description
        if (finderDescription != null)
          _buildFinderDescriptionCard(finderDescription),

        // Show spacing only if we have both finder description and match results
        if (finderDescription != null &&
            matchResults != null &&
            matchResults.isNotEmpty)
          const SizedBox(height: 16),

        // Match Results
        if (matchResults != null && matchResults.isNotEmpty)
          ...matchResults.asMap().entries.map((entry) {
            final index = entry.key;
            final match = entry.value as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildMatchResultCard(match, index + 1),
            );
          }).toList(),
      ],
    );
  }

  Widget _buildFinderDescriptionCard(Map<String, dynamic> description) {
    // API returns: description, detected_species, detected_breed, detected_color, match
    final caption =
        description['description'] as String? ?? 'No description available';

    // Build features map from API response
    final features = <String, String>{};
    if (description['detected_species'] != null &&
        description['detected_species'] != 'unknown') {
      features['species'] = description['detected_species'];
    }
    if (description['detected_breed'] != null &&
        description['detected_breed'] != 'unknown') {
      features['breed'] = description['detected_breed'];
    }
    if (description['detected_color'] != null &&
        description['detected_color'] != 'unknown') {
      features['color'] = description['detected_color'];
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
                child: const Icon(
                  Icons.description,
                  color: Colors.white,
                  size: 24,
                ),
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
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              caption,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.5,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ),
          if (features.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (features['species'] != null)
                  _buildFeatureChip(
                      'Species', features['species']!, Icons.pets),
                if (features['breed'] != null)
                  _buildFeatureChip(
                      'Breed', features['breed']!, Icons.category),
                if (features['color'] != null)
                  _buildFeatureChip('Color', features['color']!, Icons.palette),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeatureChip(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchResultCard(Map<String, dynamic> match, int matchNumber) {
    // API returns: similarity_percentage, match, finder_description, owner_description,
    // species, breed, color, species_match, breed_match, color_match
    final similarity = (match['similarity_percentage'] ?? 0.0) as num;
    final isMatch = (match['match'] ?? false) as bool;

    // Determine confidence based on similarity
    String confidence;
    if (similarity >= 70) {
      confidence = 'HIGH';
    } else if (similarity >= 40) {
      confidence = 'MEDIUM';
    } else {
      confidence = 'LOW';
    }

    final finderDesc =
        match['finder_description'] as String? ?? 'No description';
    final ownerDesc = match['owner_description'] as String? ?? 'No description';

    // Build features from API response
    final finderFeatures = <String, String>{};
    final ownerFeatures = <String, String>{};

    // The API returns detected features for the finder image
    if (match['species'] != null && match['species'] != 'unknown') {
      finderFeatures['species'] = match['species'];
    }
    if (match['breed'] != null && match['breed'] != 'unknown') {
      finderFeatures['breed'] = match['breed'];
    }
    if (match['color'] != null && match['color'] != 'unknown') {
      finderFeatures['color'] = match['color'];
    }

    // For owner features, we can infer from the match flags
    // (The API doesn't return separate owner features, but we have match booleans)
    if (match['species_match'] == true && finderFeatures['species'] != null) {
      ownerFeatures['species'] = finderFeatures['species']!;
    }
    if (match['breed_match'] == true && finderFeatures['breed'] != null) {
      ownerFeatures['breed'] = finderFeatures['breed']!;
    }
    if (match['color_match'] == true && finderFeatures['color'] != null) {
      ownerFeatures['color'] = finderFeatures['color']!;
    }

    // Determine color based on similarity
    Color matchColor;
    String matchStatus;
    if (similarity >= 70) {
      matchColor = const Color(0xFF4CAF50); // Green
      matchStatus = 'Strong Match';
    } else if (similarity >= 40) {
      matchColor = const Color(0xFFFF9800); // Orange
      matchStatus = 'Possible Match';
    } else {
      matchColor = const Color(0xFFF44336); // Red
      matchStatus = 'Low Match';
    }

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
                      style: const TextStyle(
                        color: primaryTextColor,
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
          const SizedBox(height: 16),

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
                  'Confidence: ${confidence.toUpperCase()}',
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
          const SizedBox(height: 16),

          // Feature Comparison
          if (finderFeatures.isNotEmpty || ownerFeatures.isNotEmpty) ...[
            const Text(
              'Feature Comparison',
              style: TextStyle(
                color: secondaryTextColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
            const SizedBox(height: 8),
            _buildFeatureComparison(
              'Species',
              finderFeatures['species'],
              ownerFeatures['species'],
            ),
            _buildFeatureComparison(
              'Breed',
              finderFeatures['breed'],
              ownerFeatures['breed'],
            ),
            _buildFeatureComparison(
              'Color',
              finderFeatures['color'],
              ownerFeatures['color'],
            ),
            const SizedBox(height: 16),
          ],

          // Descriptions
          if (finderDesc.isNotEmpty || ownerDesc.isNotEmpty) ...[
            const Text(
              'AI Descriptions',
              style: TextStyle(
                color: secondaryTextColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
            const SizedBox(height: 8),
            if (finderDesc.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBgColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📸 Found Pet:',
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      finderDesc,
                      style: const TextStyle(
                        color: primaryTextColor,
                        fontSize: 12,
                        height: 1.4,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (ownerDesc.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBgColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🏠 Owner Photo:',
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ownerDesc,
                      style: const TextStyle(
                        color: primaryTextColor,
                        fontSize: 12,
                        height: 1.4,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildFeatureComparison(
      String feature, dynamic finderValue, dynamic ownerValue) {
    final bool isMatch = finderValue != null &&
        ownerValue != null &&
        finderValue.toString().toLowerCase() ==
            ownerValue.toString().toLowerCase();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              feature,
              style: const TextStyle(
                color: secondaryTextColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    finderValue?.toString() ?? 'N/A',
                    style: const TextStyle(
                      color: primaryTextColor,
                      fontSize: 12,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Icon(
                  isMatch ? Icons.check_circle : Icons.arrow_forward,
                  color: isMatch ? const Color(0xFF4CAF50) : secondaryTextColor,
                  size: 16,
                ),
                Expanded(
                  child: Text(
                    ownerValue?.toString() ?? 'N/A',
                    style: const TextStyle(
                      color: primaryTextColor,
                      fontSize: 12,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryButtonColor,
          foregroundColor: primaryTextColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: primaryButtonColor.withValues(alpha: 0.4),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.send, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Submit Report to Owner',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _submitReport() async {
    setState(() => _isSubmitting = true);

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
        'foundLocation': widget.foundLocation,
        'contactInfo': widget.contactInfo,
        'additionalNotes': widget.additionalNotes,
        'reportDate': DateTime.now().toIso8601String(),
        'aiAnalysis': widget.aiAnalysisResults, // Include AI results
      };

      // Upload photos
      if (widget.photos.isNotEmpty) {
        final photoUrls = await petService.uploadFoundPetPhotos(
          files: widget.photos,
        );
        reportData['photoUrls'] = photoUrls;
      }

      // Submit the found pet report
      await petService.submitFoundPetReport(reportData);

      if (mounted) {
        // Pop back to home screen (pop twice - summary and report screens)
        Navigator.of(context).popUntil((route) => route.isFirst);
        CustomNotifications.showSuccess(
          context,
          'Found pet report submitted successfully! The owner will be notified.',
        );
      }
    } catch (e) {
      CustomNotifications.showError(context, 'Failed to submit report: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
