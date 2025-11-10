import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'auth_service.dart';

class AIMatchService {
  // AI Model API endpoint - dynamically determined based on platform
  String get _aiModelUrl {
    if (kIsWeb) {
      // return 'http://127.0.0.1:8000';
      // return 'http://172.19.218.45:8000';
      return 'http://192.168.29.159:8000';
    } else {
      // For physical devices, use your computer's IP address (same as backend)
      // return 'http://172.19.218.45:8000';
      return 'http://192.168.29.159:8000';
      // return 'http://${AuthService.getPhysicalDeviceIP()}:8000';
    }
  }

  /// Check if the AI model is ready
  Future<bool> isModelReady() async {
    try {
      final response = await http.get(
        Uri.parse('$_aiModelUrl/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['model_ready'] == true;
      }
      return false;
    } catch (e) {
      print('AIMatchService: Model health check failed: $e');
      return false;
    }
  }

  /// Generate description for a single pet image
  ///
  /// Parameters:
  /// - image: The pet image file
  /// - ownerBreed: Expected breed from owner
  ///
  /// Returns: Map with description and match information
  Future<Map<String, dynamic>> generateDescription({
    required File image,
    required String ownerBreed,
  }) async {
    try {
      print('AIMatchService: Generating description for image: ${image.path}');
      print('AIMatchService: Owner breed: $ownerBreed');

      // Verify file exists
      if (!await image.exists()) {
        throw Exception('Image file does not exist');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_aiModelUrl/generate-description'),
      );

      // Add image file
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        image.path,
        contentType: MediaType('image', 'jpeg'),
      ));

      // Add owner breed as form field
      request.fields['owner_breed'] = ownerBreed;

      print('AIMatchService: Sending request to AI model...');
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);

      print('AIMatchService: Response status: ${response.statusCode}');
      print('AIMatchService: Response body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to generate description: ${response.statusCode} - ${response.body}');
      }

      final result = jsonDecode(response.body) as Map<String, dynamic>;
      return result;
    } catch (e) {
      print('AIMatchService: Error generating description: $e');
      rethrow;
    }
  }

  /// Match and describe two pet images (owner's pet vs found pet)
  ///
  /// Parameters:
  /// - ownerImage: Owner's pet image
  /// - finderImage: Found pet image
  /// - ownerBreed: Optional breed information from owner
  ///
  /// Returns: Map with match results, descriptions, and similarity
  Future<Map<String, dynamic>> matchAndDescribe({
    required File ownerImage,
    required File finderImage,
    String? ownerBreed,
  }) async {
    try {
      print('AIMatchService: Matching images...');
      print('AIMatchService: Owner image: ${ownerImage.path}');
      print('AIMatchService: Finder image: ${finderImage.path}');
      print('AIMatchService: Owner breed: $ownerBreed');

      // Verify files exist
      if (!await ownerImage.exists()) {
        throw Exception('Owner image file does not exist');
      }
      if (!await finderImage.exists()) {
        throw Exception('Finder image file does not exist');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_aiModelUrl/match-and-describe'),
      );

      // Add both image files
      request.files.add(await http.MultipartFile.fromPath(
        'owner_image',
        ownerImage.path,
        contentType: MediaType('image', 'jpeg'),
      ));

      request.files.add(await http.MultipartFile.fromPath(
        'finder_image',
        finderImage.path,
        contentType: MediaType('image', 'jpeg'),
      ));

      // Add owner breed if provided
      if (ownerBreed != null && ownerBreed.isNotEmpty) {
        request.fields['owner_breed'] = ownerBreed;
      }

      print('AIMatchService: Sending match request to AI model...');
      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 90));
      final response = await http.Response.fromStream(streamedResponse);

      print('AIMatchService: Match response status: ${response.statusCode}');
      print('AIMatchService: Match response body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to match images: ${response.statusCode} - ${response.body}');
      }

      final result = jsonDecode(response.body) as Map<String, dynamic>;
      return result;
    } catch (e) {
      print('AIMatchService: Error matching images: $e');
      rethrow;
    }
  }

  /// Batch match found pet image against multiple owner pet images
  ///
  /// Parameters:
  /// - finderImage: The found pet image
  /// - ownerImages: List of owner's pet images
  /// - ownerBreed: Optional breed information
  ///
  /// Returns: List of match results for each owner image
  Future<List<Map<String, dynamic>>> batchMatch({
    required File finderImage,
    required List<File> ownerImages,
    String? ownerBreed,
  }) async {
    List<Map<String, dynamic>> results = [];

    for (int i = 0; i < ownerImages.length; i++) {
      try {
        print(
            'AIMatchService: Batch matching image ${i + 1}/${ownerImages.length}');
        final result = await matchAndDescribe(
          ownerImage: ownerImages[i],
          finderImage: finderImage,
          ownerBreed: ownerBreed,
        );
        results.add({
          ...result,
          'imageIndex': i,
          'imagePath': ownerImages[i].path,
        });
      } catch (e) {
        print('AIMatchService: Error matching image ${i + 1}: $e');
        results.add({
          'success': false,
          'error': e.toString(),
          'imageIndex': i,
          'imagePath': ownerImages[i].path,
        });
      }
    }

    return results;
  }

  /// Get AI model information
  Future<Map<String, dynamic>> getModelInfo() async {
    try {
      final response = await http.get(
        Uri.parse('$_aiModelUrl/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      throw Exception('Failed to get model info');
    } catch (e) {
      print('AIMatchService: Error getting model info: $e');
      rethrow;
    }
  }
}
