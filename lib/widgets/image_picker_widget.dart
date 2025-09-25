import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_service.dart';

class ImagePickerWidget extends StatelessWidget {
  final Function(List<File>)
      onImagesSelected; // Changed to handle multiple files
  final String title;
  final String? subtitle;
  final bool allowMultiple;
  final int maxImages;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;

  const ImagePickerWidget({
    Key? key,
    required this.onImagesSelected, // Updated parameter name
    this.title = 'Select Image',
    this.subtitle,
    this.allowMultiple = false,
    this.maxImages = 5,
    this.width,
    this.height,
    this.backgroundColor,
    this.textColor,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ImageService imageService = ImageService();
    final Color bgColor = backgroundColor ?? const Color(0xFFF4EEE7);
    final Color txtColor = textColor ?? const Color(0xFF1C150D);

    // Check if photo limit is reached
    final bool isLimitReached = maxImages <= 0;

    return GestureDetector(
      onTap: isLimitReached
          ? null
          : () => _showImagePickerDialog(context, imageService),
      child: Container(
        width: width ?? double.infinity,
        height: height ?? 120,
        decoration: BoxDecoration(
          color: isLimitReached ? bgColor.withOpacity(0.5) : bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF9C7649).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isLimitReached
                  ? Icons.photo_library
                  : (icon ?? Icons.add_a_photo_outlined),
              size: 32,
              color: isLimitReached ? txtColor.withOpacity(0.5) : txtColor,
            ),
            const SizedBox(height: 8),
            Text(
              isLimitReached ? 'Photo Limit Reached' : title,
              style: TextStyle(
                color: isLimitReached ? txtColor.withOpacity(0.5) : txtColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                isLimitReached ? 'Maximum 5 photos per pet' : subtitle!,
                style: TextStyle(
                  color: isLimitReached
                      ? txtColor.withOpacity(0.4)
                      : txtColor.withOpacity(0.7),
                  fontSize: 12,
                  fontFamily: 'Plus Jakarta Sans',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showImagePickerDialog(BuildContext context, ImageService imageService) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFCFAF8),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF9C7649).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                'Select Image',
                style: TextStyle(
                  color: const Color(0xFF1C150D),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Plus Jakarta Sans',
                ),
              ),

              const SizedBox(height: 20),

              // Options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Camera option
                    _buildOptionTile(
                      context,
                      icon: Icons.camera_alt_outlined,
                      title: 'Take Photo',
                      subtitle: 'Use camera to capture image',
                      onTap: () async {
                        Navigator.pop(context);
                        print('ImagePickerWidget: Camera option tapped');

                        // Use the new Firebase upload method for camera
                        final Map<String, dynamic>? result = await imageService
                            .pickImageFromCameraWithFirebaseUpload(
                          firebaseFolder: 'pet_photos',
                        );

                        if (result != null) {
                          final File image = result['file'] as File;
                          final String? firebaseUrl =
                              result['firebaseUrl'] as String?;

                          print(
                              'ImagePickerWidget: Camera result: ${image.path}');
                          print(
                              'ImagePickerWidget: Firebase URL: $firebaseUrl');

                          print(
                              'ImagePickerWidget: Showing confirmation dialog');
                          print('ImagePickerWidget: Image path: ${image.path}');
                          print(
                              'ImagePickerWidget: Image exists: ${await image.exists()}');

                          // Show confirmation dialog for camera photo
                          final bool? shouldUseImage =
                              await _showCameraConfirmationDialog(
                                  context, image);
                          print(
                              'ImagePickerWidget: User choice: $shouldUseImage');
                          if (shouldUseImage == true) {
                            print(
                                'ImagePickerWidget: Calling onImageSelected with: ${image.path}');
                            print(
                                'ImagePickerWidget: Image still exists: ${await image.exists()}');

                            // Add a small delay to ensure the file is fully written
                            await Future.delayed(
                                const Duration(milliseconds: 500));

                            // Check again if the file still exists
                            final bool stillExists = await image.exists();
                            print(
                                'ImagePickerWidget: Image still exists after delay: $stillExists');

                            if (stillExists) {
                              // Pass camera image as list to the callback
                              onImagesSelected([image]);

                              // Show success message if Firebase upload was successful
                              if (firebaseUrl != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Photo uploaded to cloud storage successfully!'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } else {
                              print(
                                  'ImagePickerWidget: ERROR - Image was deleted before upload!');
                              // Show error message to user
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Error: Photo was not saved properly. Please try again.'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          } else {
                            print('ImagePickerWidget: User rejected the photo');
                          }
                        } else {
                          print('ImagePickerWidget: Camera operation failed');
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    // Gallery option
                    _buildOptionTile(
                      context,
                      icon: Icons.photo_library_outlined,
                      title: allowMultiple ? 'Choose Photos' : 'Choose Photo',
                      subtitle: allowMultiple
                          ? 'Select multiple images from gallery'
                          : 'Select image from gallery',
                      onTap: () async {
                        Navigator.pop(context);
                        if (allowMultiple) {
                          final List<File> images =
                              await imageService.pickMultipleImagesFromGallery(
                            maxImages: maxImages > 0 ? maxImages : 5,
                          );
                          print(
                              'ImagePickerWidget: Selected ${images.length} images from gallery');
                          if (images.isNotEmpty) {
                            // Call callback with all selected images at once
                            onImagesSelected(images);
                          }
                        } else {
                          final File? image =
                              await imageService.pickImageFromGallery();
                          if (image != null) {
                            print(
                                'ImagePickerWidget: Processing single gallery image: ${image.path}');
                            // Call callback with single image as a list
                            onImagesSelected([image]);
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Cancel button
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: const Color(0xFF9C7649),
                      fontSize: 16,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF4EEE7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF9C7649).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF9C7649).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF9C7649),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF1C150D),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: const Color(0xFF1C150D).withOpacity(0.7),
                      fontSize: 12,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF9C7649),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showCameraConfirmationDialog(
      BuildContext context, File image) async {
    try {
      print(
          'ImagePickerWidget: Showing camera confirmation dialog for: ${image.path}');
      return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.camera_alt,
                  color: const Color(0xFF9C7649),
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Photo Captured',
                  style: TextStyle(
                    color: Color(0xFF1C150D),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: FutureBuilder<bool>(
                    future: image.exists(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data == true) {
                        return Image.file(
                          image,
                          width: 200,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print(
                                'ImagePickerWidget: Error displaying image: $error');
                            return Container(
                              width: 200,
                              height: 200,
                              color: Colors.grey[300],
                              child: const Icon(Icons.error, size: 50),
                            );
                          },
                        );
                      } else {
                        return Container(
                          width: 200,
                          height: 200,
                          color: Colors.grey[300],
                          child: const Icon(Icons.error, size: 50),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Would you like to use this photo?',
                  style: TextStyle(
                    color: Color(0xFF1C150D),
                    fontSize: 16,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Retake',
                  style: TextStyle(
                    color: const Color(0xFF9C7649),
                    fontSize: 16,
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9C7649),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Use Photo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      print('ImagePickerWidget: Error showing camera confirmation dialog: $e');
      return false;
    }
  }
}

// Widget for displaying selected images
class SelectedImagesWidget extends StatelessWidget {
  final List<File> images;
  final Function(File) onRemoveImage;
  final double? width;
  final double? height;

  const SelectedImagesWidget({
    Key? key,
    required this.images,
    required this.onRemoveImage,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: width ?? double.infinity,
      height: height ?? 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    images[index],
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => onRemoveImage(images[index]),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
