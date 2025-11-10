import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Web doesn't need permission checking
  Future<bool> checkAndRequestPermissions() async {
    if (kIsWeb) {
      print('ImageService (Web): Permissions not required on web');
      return true;
    }
    return true;
  }

  // Pick image from camera (web uses file input)
  Future<XFile?> pickImageFromCamera(
      {bool uploadToFirebase = false, String? firebaseFolder}) async {
    try {
      print('ImageService (Web): Attempting to pick image from camera...');

      XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image != null) {
        print('ImageService (Web): Image picked: ${image.name}');
        return image;
      }

      print('ImageService (Web): No image selected');
      return null;
    } catch (e) {
      print('ImageService (Web): Error picking image from camera: $e');
      return null;
    }
  }

  // Pick image from camera and upload to Firebase
  Future<Map<String, dynamic>?> pickImageFromCameraWithFirebaseUpload({
    required String firebaseFolder,
  }) async {
    try {
      print(
          'ImageService (Web): Attempting to pick image from camera with Firebase upload...');

      final XFile? image = await pickImageFromCamera();

      if (image != null) {
        // Upload to Firebase Storage
        final String? downloadUrl = await uploadImageToFirebase(
          imageFile: image,
          folder: firebaseFolder,
          customFileName: 'camera_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );

        if (downloadUrl != null) {
          print(
              'ImageService (Web): Image uploaded successfully: $downloadUrl');
          return {
            'file': image,
            'firebaseUrl': downloadUrl,
            'localPath': image.path,
          };
        } else {
          print('ImageService (Web): Failed to upload to Firebase');
          return {
            'file': image,
            'firebaseUrl': null,
            'localPath': image.path,
          };
        }
      }

      return null;
    } catch (e) {
      print('ImageService (Web): Error: $e');
      return null;
    }
  }

  // Pick image from gallery
  Future<XFile?> pickImageFromGallery() async {
    try {
      print('ImageService (Web): Attempting to pick image from gallery...');

      XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image != null) {
        print('ImageService (Web): Image picked: ${image.name}');
        return image;
      }

      print('ImageService (Web): No image selected');
      return null;
    } catch (e) {
      print('ImageService (Web): Error picking image from gallery: $e');
      return null;
    }
  }

  // Pick multiple images from gallery
  Future<List<XFile>> pickMultipleImagesFromGallery({int maxImages = 2}) async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (images.isNotEmpty) {
        final limitedImages = images.take(maxImages).toList();
        print('ImageService (Web): Picked ${limitedImages.length} images');
        return limitedImages;
      }
      return [];
    } catch (e) {
      print('ImageService (Web): Error picking multiple images: $e');
      return [];
    }
  }

  // Upload single image to Firebase Storage
  Future<String?> uploadImageToFirebase({
    required XFile imageFile,
    required String folder,
    String? customFileName,
    Function(double)? onProgress,
  }) async {
    try {
      print('ImageService (Web): Starting Firebase upload...');
      print('ImageService (Web): File name: ${imageFile.name}');

      // Read file as bytes
      final Uint8List bytes = await imageFile.readAsBytes();
      print('ImageService (Web): File size: ${bytes.length} bytes');

      if (bytes.isEmpty) {
        print('ImageService (Web): Error - File is empty');
        return null;
      }

      // Generate unique filename
      final String fileName = customFileName ??
          '${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}';

      print('ImageService (Web): Generated filename: $fileName');

      // Create reference to Firebase Storage
      final Reference ref = _storage.ref().child('$folder/$fileName');

      // Set metadata
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {'uploaded': 'web'},
      );

      // Upload file
      print('ImageService (Web): Starting upload task...');
      final UploadTask uploadTask = ref.putData(bytes, metadata);

      // Listen to upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final double progress = snapshot.bytesTransferred / snapshot.totalBytes;
        print(
            'ImageService (Web): Upload progress: ${(progress * 100).toStringAsFixed(1)}%');
        if (onProgress != null) {
          onProgress(progress);
        }
      });

      // Wait for upload to complete
      final TaskSnapshot snapshot = await uploadTask;
      print('ImageService (Web): Upload completed successfully');

      // Get download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      print('ImageService (Web): Download URL obtained: $downloadUrl');

      return downloadUrl;
    } catch (e) {
      print('ImageService (Web): Error uploading image to Firebase: $e');
      return null;
    }
  }

  // Upload multiple images to Firebase Storage
  Future<List<String>> uploadMultipleImagesToFirebase({
    required List<XFile> imageFiles,
    required String folder,
    Function(int, double)? onProgress,
  }) async {
    try {
      final List<String> downloadUrls = [];
      final int totalImages = imageFiles.length;
      int completedImages = 0;

      print(
          'ImageService (Web): Starting parallel upload of $totalImages images');

      final List<Future<String?>> uploadFutures =
          imageFiles.asMap().entries.map((entry) {
        final int index = entry.key;
        final XFile imageFile = entry.value;

        return uploadImageToFirebase(
          imageFile: imageFile,
          folder: folder,
          onProgress: (progress) {
            if (onProgress != null) {
              onProgress(index, progress);
            }
          },
        ).then((url) {
          completedImages++;
          print(
              'ImageService (Web): Completed $completedImages/$totalImages images');
          return url;
        });
      }).toList();

      final List<String?> results = await Future.wait(uploadFutures);

      for (final String? result in results) {
        if (result != null) {
          downloadUrls.add(result);
        }
      }

      print(
          'ImageService (Web): Successfully uploaded ${downloadUrls.length}/$totalImages images');
      return downloadUrls;
    } catch (e) {
      print('ImageService (Web): Error uploading multiple images: $e');
      return [];
    }
  }

  // Delete image from Firebase Storage
  Future<bool> deleteImageFromFirebase(String imageUrl) async {
    try {
      final Uri uri = Uri.parse(imageUrl);
      final String path = uri.pathSegments.join('/');
      final Reference ref = _storage.ref().child(path);
      await ref.delete();
      return true;
    } catch (e) {
      print('ImageService (Web): Error deleting image: $e');
      return false;
    }
  }

  // Get image size in MB (for web)
  Future<double> getImageSizeInMB(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      return bytes.length / (1024 * 1024);
    } catch (e) {
      print('ImageService (Web): Error getting image size: $e');
      return 0.0;
    }
  }

  // Validate image file
  Future<bool> isValidImageFile(XFile imageFile) async {
    try {
      final double sizeInMB = await getImageSizeInMB(imageFile);
      final String extension = imageFile.name.split('.').last.toLowerCase();

      // Check file size (max 10MB)
      if (sizeInMB > 10) {
        print(
            'ImageService (Web): File too large: ${sizeInMB.toStringAsFixed(2)}MB');
        return false;
      }

      // Check file extension
      final List<String> allowedExtensions = [
        'jpg',
        'jpeg',
        'png',
        'gif',
        'webp'
      ];
      if (!allowedExtensions.contains(extension)) {
        print('ImageService (Web): Invalid file extension: $extension');
        return false;
      }

      print('ImageService (Web): File validation passed');
      return true;
    } catch (e) {
      print('ImageService (Web): Error validating image: $e');
      return false;
    }
  }
}
