import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_service.dart';

class CameraTestWidget extends StatefulWidget {
  const CameraTestWidget({Key? key}) : super(key: key);

  @override
  State<CameraTestWidget> createState() => _CameraTestWidgetState();
}

class _CameraTestWidgetState extends State<CameraTestWidget> {
  File? _testImage;
  String _status = 'Ready to test';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Status: $_status',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _testCamera,
              child: const Text('Test Camera'),
            ),
            const SizedBox(height: 20),
            if (_testImage != null) ...[
              const Text('Captured Image:'),
              const SizedBox(height: 10),
              Image.file(
                _testImage!,
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 10),
              Text('Path: ${_testImage!.path}'),
              Text('Size: ${_testImage!.lengthSync()} bytes'),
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
      final File? image = await imageService.pickImageFromCamera();

      if (image != null) {
        setState(() {
          _testImage = image;
          _status = 'Camera test successful!';
        });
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
}
