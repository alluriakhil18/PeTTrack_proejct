import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_service.dart';
import '../services/pet_service.dart';
import '../services/session_service.dart';

class CameraTestScreen extends StatefulWidget {
  const CameraTestScreen({Key? key}) : super(key: key);

  @override
  State<CameraTestScreen> createState() => _CameraTestScreenState();
}

class _CameraTestScreenState extends State<CameraTestScreen> {
  File? _testImage;
  String? _firebaseUrl;
  String _status = 'Ready to test';
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera Test'),
        backgroundColor: const Color(0xFFFCFAF8),
        foregroundColor: const Color(0xFF1C150D),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Status: $_status',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _testCamera,
                            child: const Text('Test Camera'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _testGallery,
                            child: const Text('Test Gallery'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_testImage != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Captured Image:',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Image.file(
                          _testImage!,
                          width: 200,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 200,
                              height: 200,
                              color: Colors.grey[300],
                              child: const Icon(Icons.error, size: 50),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text('Path: ${_testImage!.path}'),
                      Text('Size: ${_testImage!.lengthSync()} bytes'),
                      Text('Exists: ${_testImage!.existsSync()}'),
                      if (_firebaseUrl != null) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Firebase Storage:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('URL: ${_firebaseUrl!.substring(0, 50)}...'),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isUploading ? null : _testUpload,
                          child: _isUploading
                              ? const CircularProgressIndicator()
                              : const Text('Test Upload'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _testCamera() async {
    setState(() {
      _status = 'Testing camera...';
    });

    try {
      final ImageService imageService = ImageService();
      final Map<String, dynamic>? result =
          await imageService.pickImageFromCameraWithFirebaseUpload(
        firebaseFolder: 'test_photos',
      );

      if (result != null) {
        final File image = result['file'] as File;
        final String? firebaseUrl = result['firebaseUrl'] as String?;

        setState(() {
          _testImage = image;
          _firebaseUrl = firebaseUrl;
          _status = firebaseUrl != null
              ? 'Camera test successful! Photo uploaded to Firebase.'
              : 'Camera test successful! (Firebase upload failed)';
        });

        print('Camera Test: Firebase URL: $firebaseUrl');
      } else {
        setState(() {
          _status = 'Camera test failed - no image returned';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Camera test error: $e';
      });
    }
  }

  Future<void> _testGallery() async {
    setState(() {
      _status = 'Testing gallery...';
    });

    try {
      final ImageService imageService = ImageService();
      final File? image = await imageService.pickImageFromGallery();

      if (image != null) {
        setState(() {
          _testImage = image;
          _status = 'Gallery test successful!';
        });
      } else {
        setState(() {
          _status = 'Gallery test failed - no image returned';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Gallery test error: $e';
      });
    }
  }

  Future<void> _testUpload() async {
    if (_testImage == null) return;

    setState(() {
      _isUploading = true;
      _status = 'Testing upload...';
    });

    try {
      // Check if user has a valid backend session
      final hasValidSession = await SessionService().getBackendUserId() != null;

      if (!hasValidSession) {
        setState(() {
          _status = 'No valid session - cannot test upload';
          _isUploading = false;
        });
        return;
      }

      // Create a test pet for upload
      final petService = PetService();
      final created = await petService.createPet(
        petName: 'Test Pet',
        petType: 'Dog',
        breed: 'Test Breed',
        gender: 'Male',
        color: 'Test Color',
        homeLocation: 'Test Location',
        ownerId: await SessionService().getBackendUserId()!,
        registrationType: 'test',
      );

      final petId = (created['data'] as Map)['_id'] as String;

      // Upload the test image
      await petService.uploadAdditionalPhotos(
        petId: petId,
        files: [_testImage!],
      );

      setState(() {
        _status = 'Upload test successful!';
        _isUploading = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Upload test failed: $e';
        _isUploading = false;
      });
    }
  }
}
