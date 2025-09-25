// pet_details_screen.dart
// New screen: PetDetailsScreen and PetDetailsWidget
// This re-uses the visual layout from `my_pet_screen.dart` but reads from a passed `pet` Map.
// Place this file next to your other screens (same folder as pets_screen.dart).

import 'package:flutter/material.dart';
import 'pet_profile_screen.dart';
import 'pet_photos_screen.dart';
import '../services/pet_service.dart';
import '../services/user_service.dart';
import '../services/session_service.dart';
import '../widgets/custom_notifications.dart';

class PetDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> pet;
  final VoidCallback? onPetStatusChanged; // Add callback for status changes
  const PetDetailsScreen({Key? key, required this.pet, this.onPetStatusChanged})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      body: SafeArea(
        child:
            PetDetailsWidget(pet: pet, onPetStatusChanged: onPetStatusChanged),
      ),
    );
  }
}

class PetDetailsWidget extends StatefulWidget {
  final Map<String, dynamic> pet;
  final VoidCallback? onPetStatusChanged; // Add callback for status changes
  const PetDetailsWidget({Key? key, required this.pet, this.onPetStatusChanged})
      : super(key: key);

  @override
  State<PetDetailsWidget> createState() => _PetDetailsWidgetState();
}

class _PetDetailsWidgetState extends State<PetDetailsWidget> {
  final PetService _petService = PetService();
  final UserService _userService = UserService();
  final SessionService _sessionService = SessionService();
  bool _isUpdatingStatus = false;
  bool _isOwner = false;
  bool _isCheckingOwnership = true;

  @override
  void initState() {
    super.initState();
    _checkOwnership();
  }

  Future<void> _checkOwnership() async {
    try {
      print('=== PetDetailsScreen: OWNERSHIP CHECK START ===');
      print('PetDetailsScreen: Pet ID: ${widget.pet['_id']}');
      print('PetDetailsScreen: Pet Name: ${widget.pet['petName']}');
      print(
          'PetDetailsScreen: Registration Type: ${widget.pet['registrationType']}');

      // Ensure we have a valid backend session first
      final hasValidSession = await _userService.hasValidBackendSession();
      print('PetDetailsScreen: Has valid backend session: $hasValidSession');

      if (!hasValidSession) {
        print(
            'PetDetailsScreen: No valid session, attempting to establish one...');
        // Try to force refresh the session
        final sessionRefreshed =
            await _userService.forceRefreshBackendSession();
        print('PetDetailsScreen: Session refresh result: $sessionRefreshed');
      }

      // Get current user ID using multiple methods for comparison
      final currentUserId1 = await _userService.getUserId();
      final currentUserId2 = await _sessionService.getBackendUserId();

      print(
          'PetDetailsScreen: UserService.getUserId() returned: "$currentUserId1"');
      print(
          'PetDetailsScreen: SessionService.getBackendUserId() returned: "$currentUserId2"');

      // Use the UserService method as it has more robust session handling
      final currentUserId = currentUserId1;

      if (currentUserId1 != currentUserId2) {
        print(
            'PetDetailsScreen: ⚠️  WARNING - UserService and SessionService returned different user IDs!');
        print(
            'PetDetailsScreen: This might indicate a session synchronization issue');
      }

      // Get pet owner ID and handle different data formats
      final ownerData = widget.pet['ownerId'];
      print('PetDetailsScreen: Raw owner data: $ownerData');
      print('PetDetailsScreen: Owner data type: ${ownerData.runtimeType}');

      String? actualPetOwnerId;
      if (ownerData is String) {
        actualPetOwnerId = ownerData;
      } else if (ownerData is Map && ownerData['_id'] != null) {
        actualPetOwnerId = ownerData['_id'] as String?;
        print(
            'PetDetailsScreen: Extracted _id from populated owner: "$actualPetOwnerId"');
      } else {
        actualPetOwnerId = widget.pet['ownerId'] as String?;
      }

      print('PetDetailsScreen: Final pet owner ID: "$actualPetOwnerId"');

      // Perform ownership check
      final isOwner = currentUserId != null &&
          actualPetOwnerId != null &&
          currentUserId == actualPetOwnerId;

      print('PetDetailsScreen: Current user ID: "$currentUserId"');
      print('PetDetailsScreen: Pet owner ID: "$actualPetOwnerId"');
      print(
          'PetDetailsScreen: IDs match: ${currentUserId == actualPetOwnerId}');
      print('PetDetailsScreen: Is owner result: $isOwner');

      // Special handling for debugging registered pets
      if (widget.pet['registrationType'] == 'registered') {
        print(
            'PetDetailsScreen: This is a REGISTERED pet - should have proper ownership');
        if (!isOwner) {
          print(
              'PetDetailsScreen: ⚠️  WARNING - Registered pet but user is not detected as owner!');
          print(
              'PetDetailsScreen: This suggests a session/user ID mismatch issue');

          // Try to refresh and check again
          print('PetDetailsScreen: Attempting session refresh and retry...');
          await _userService.forceRefreshBackendSession();
          final retryUserId = await _userService.getUserId();
          print(
              'PetDetailsScreen: After session refresh, user ID: "$retryUserId"');

          final retryIsOwner = retryUserId != null &&
              actualPetOwnerId != null &&
              retryUserId == actualPetOwnerId;
          print('PetDetailsScreen: After retry, is owner: $retryIsOwner');

          setState(() {
            _isOwner = retryIsOwner;
            _isCheckingOwnership = false;
          });

          print('=== PetDetailsScreen: OWNERSHIP CHECK END (RETRY) ===');
          return;
        }
      }

      setState(() {
        _isOwner = isOwner;
        _isCheckingOwnership = false;
      });

      print('=== PetDetailsScreen: OWNERSHIP CHECK END ===');
    } catch (e, stackTrace) {
      print('PetDetailsScreen: ❌ ERROR checking ownership: $e');
      print('PetDetailsScreen: Stack trace: $stackTrace');
      setState(() {
        _isOwner = false;
        _isCheckingOwnership = false;
      });
    }
  }

  Future<void> _markPetAsLost() async {
    if (_isUpdatingStatus) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      await _petService.markPetAsLost(widget.pet['_id']);

      if (mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(
        //     content: Text('Pet marked as lost successfully'),
        //     backgroundColor: Colors.orange,
        //   ),
        // );
        CustomNotifications.showSuccess(
            context, 'Pet marked as lost successfully');
        // Update the local pet data
        setState(() {
          widget.pet['isLost'] = true;
          widget.pet['isFound'] = false;
        });
        widget.onPetStatusChanged?.call(); // Call the callback
      }
    } catch (e) {
      if (mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text('Failed to mark pet as lost: $e'),
        //     backgroundColor: Colors.red,
        //   ),
        // );
        CustomNotifications.showError(
          context,
          'Failed to mark pet as lost: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
      }
    }
  }

  Future<void> _markPetAsFound() async {
    if (_isUpdatingStatus) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      await _petService.markPetAsFound(widget.pet['_id']);

      if (mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(
        //     content: Text('Pet marked as found successfully'),
        //     backgroundColor: Colors.green,
        //   ),
        // );
        CustomNotifications.showSuccess(
            context, 'Pet marked as found successfully');
        // Update the local pet data
        setState(() {
          widget.pet['isFound'] = true;
          widget.pet['isLost'] = false;
        });
        widget.onPetStatusChanged?.call(); // Call the callback
      }
    } catch (e) {
      if (mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text('Failed to mark pet as found: $e'),
        //     backgroundColor: Colors.red,
        //   ),
        // );
        CustomNotifications.showError(
            context, 'Failed to mark pet as found: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
      }
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF4EEE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF1C150D)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                      color: Color(0xFF1C150D),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Plus Jakarta Sans',
                    )),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                      color: Color(0xFF9C7649),
                      fontSize: 14,
                      fontFamily: 'Plus Jakarta Sans',
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.pet['petName'] ?? 'Unknown Pet';
    final profileImage = widget.pet['profileImage'] as String?;
    final petType = widget.pet['petType'] ?? 'Unknown';
    final breed = widget.pet['breed'] ?? 'Unknown breed';
    final color = widget.pet['color'] ?? 'Unknown';
    // final age = widget.pet['age']?.toString() ?? 'Unknown';
    final gender = widget.pet['gender'] ?? 'Unknown';
    // final isVaccinated = widget.pet['isVaccinated'] == true ? 'Yes' : 'No';
    final description = widget.pet['description'] ?? '';
    final homeLocation =
        widget.pet['homeLocation'] ?? 'No home location provided';
    final isLost = widget.pet['isLost'] == true;

    return Column(
      children: [
        // Header with back button
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  child: const Icon(Icons.arrow_back, color: Color(0xFF1C150D)),
                ),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'Pet Details',
                    style: TextStyle(
                      color: Color(0xFF1C150D),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),
              ),
              Container(width: 48, height: 48), // placeholder to center title
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Pet Profile section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Pet image and name - centered
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 128,
                            height: 128,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFF4EEE7),
                              border: Border.all(
                                color: const Color(0xFFF4EEE7),
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: profileImage != null &&
                                      profileImage.isNotEmpty
                                  ? Image.network(profileImage,
                                      fit: BoxFit.cover,
                                      width: 128,
                                      height: 128,
                                      errorBuilder: (context, error, stack) {
                                      return const Icon(Icons.pets,
                                          size: 56, color: Color(0xFF9C7649));
                                    })
                                  : const Icon(Icons.pets,
                                      size: 56, color: Color(0xFF9C7649)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Color(0xFF1C150D),
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Plus Jakarta Sans',
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (isLost)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'LOST',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Plus Jakarta Sans',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              description.isNotEmpty
                                  ? description
                                  : 'No description available',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: description.isNotEmpty
                                    ? const Color(0xFF9C7649)
                                    : const Color(0xFF9C7649).withOpacity(0.6),
                                fontSize: 14,
                                fontStyle: description.isNotEmpty
                                    ? FontStyle.normal
                                    : FontStyle.italic,
                                fontFamily: 'Plus Jakarta Sans',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Pet Information section
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Pet Information',
                    style: TextStyle(
                      color: Color(0xFF1C150D),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),

                _infoRow(Icons.pets, 'Type', '$petType • $breed'),
                _infoRow(Icons.palette_outlined, 'Color', color),
                // _infoRow(Icons.calendar_today, 'Age', age),
                _infoRow(Icons.male, 'Gender', gender),
                // _infoRow(Icons.health_and_safety, 'Vaccinated', isVaccinated),

                // Location / Owner info
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Location',
                    style: TextStyle(
                      color: Color(0xFF1C150D),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),
                _infoRow(Icons.location_on, 'Home Location', homeLocation),

                // Description section
                if (description.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'About This Pet',
                      style: TextStyle(
                        color: Color(0xFF1C150D),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4EEE7).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFF4EEE7),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF1C150D),
                        fontSize: 14,
                        height: 1.5,
                        fontFamily: 'Plus Jakarta Sans',
                      ),
                    ),
                  ),
                ],

                // Pet Actions section (partial parity with My Pet screen)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Pet Actions',
                    style: TextStyle(
                      color: Color(0xFF1C150D),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),

                // Show loading while checking ownership
                if (_isCheckingOwnership)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(
                        color: Color(0xFF9C7649),
                      ),
                    ),
                  ),

                // Show message for non-owners
                if (!_isCheckingOwnership && !_isOwner)
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4EEE7).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFF4EEE7),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Color(0xFF9C7649),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Only the pet owner can edit pet details and change status.',
                            style: TextStyle(
                              color: Color(0xFF9C7649),
                              fontSize: 14,
                              fontFamily: 'Plus Jakarta Sans',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Edit Pet Profile item - only show for owners
                if (_isOwner)
                  GestureDetector(
                    onTap: () {
                      // Navigate to existing PetProfileScreen for editing (keeps original functionality)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PetProfileScreen(petId: widget.pet['_id']),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4EEE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF1C150D),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Edit Pet Profile',
                              style: TextStyle(
                                color: Color(0xFF1C150D),
                                fontSize: 16,
                                fontFamily: 'Plus Jakarta Sans',
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios,
                              color: Color(0xFF9C7649), size: 16),
                        ],
                      ),
                    ),
                  ),

                // Report Lost button - only show for owners
                if (_isOwner)
                  GestureDetector(
                    onTap: _markPetAsLost,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4EEE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.warning_amber_outlined,
                              color: Colors.red,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Report Lost',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                                fontFamily: 'Plus Jakarta Sans',
                              ),
                            ),
                          ),
                          if (_isUpdatingStatus)
                            const SizedBox(
                                width: 16,
                                child: CircularProgressIndicator(
                                    color: Colors.red)),
                          const Icon(Icons.arrow_forward_ios,
                              color: Colors.red, size: 16),
                        ],
                      ),
                    ),
                  ),

                // Report Found button - only show for owners
                if (_isOwner)
                  GestureDetector(
                    onTap: _markPetAsFound,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4EEE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.check_circle_outline,
                              color: Colors.green,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Report Found',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 16,
                                fontFamily: 'Plus Jakarta Sans',
                              ),
                            ),
                          ),
                          if (_isUpdatingStatus)
                            const SizedBox(
                                width: 16,
                                child: CircularProgressIndicator(
                                    color: Colors.green)),
                          const Icon(Icons.arrow_forward_ios,
                              color: Colors.green, size: 16),
                        ],
                      ),
                    ),
                  ),

                // Pet Photos - navigate to photos screen
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PetPhotosScreen(
                          petId: widget.pet['_id'],
                          petName: widget.pet['petName'] ?? 'Pet',
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4EEE7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.photo_library_outlined,
                            color: Color(0xFF1C150D),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Text(
                            'Pet Photos',
                            style: TextStyle(
                              color: Color(0xFF1C150D),
                              fontSize: 16,
                              fontFamily: 'Plus Jakarta Sans',
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios,
                            color: Color(0xFF9C7649), size: 16),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
