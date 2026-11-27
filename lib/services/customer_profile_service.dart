
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_url.dart';
import '../data/models/customer_profile_model.dart';

class CustomerProfileService {
  CustomerProfileService._();

  static final CustomerProfileService instance =
      CustomerProfileService._();

  final http.Client _client = http.Client();

  // GET CUSTOMER PROFILE
  Future<CustomerProfileModel> getProfile({
    required String accessToken,
  }) async {
    try {
      final response = await _client.get(
        Uri.parse(AppUrl.profile),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('Profile GET Status: ${response.statusCode}');
      debugPrint('Profile GET Response: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return CustomerProfileModel.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }

      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Get Profile Error: $e');
      rethrow;
    }
  }

  // PATCH UPDATE CUSTOMER PROFILE
 
// PATCH UPDATE CUSTOMER PROFILE
Future<CustomerProfileModel> updateProfile({
  required String accessToken,
  String? firstName,
  String? lastName,
  String? mobile,
  String? gender,
  String? dateOfBirth,
}) async {
  try {
    final Map<String, dynamic> body = {};

    if (firstName != null) {
      body['first_name'] = firstName;
    }

    if (lastName != null) {
      body['last_name'] = lastName;
    }

    if (mobile != null) {
      body['mobile'] = mobile;
    }

    if (gender != null) {
      body['gender'] = gender;
    }

    if (dateOfBirth != null) {
      body['date_of_birth'] = dateOfBirth;
    }

    if (body.isEmpty) {
      throw Exception('Please provide at least one field to update.');
    }

    debugPrint('Profile PATCH Request: $body');

    final response = await _client.patch(
      Uri.parse(AppUrl.profile),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(body),
    );

    debugPrint('Profile PATCH Status: ${response.statusCode}');
    debugPrint('Profile PATCH Response: ${response.body}');

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return CustomerProfileModel.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    }

    throw Exception(_getErrorMessage(decoded));
  } catch (e) {
    debugPrint('Update Profile Error: $e');
    rethrow;
  }
}


  // PATCH UPLOAD PROFILE PICTURE - FLUTTER WEB
  Future<CustomerProfileModel> uploadProfilePicture({
    required String accessToken,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      final request = http.MultipartRequest(
        'PATCH',
        Uri.parse(AppUrl.profile),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      });

      request.files.add(
        http.MultipartFile.fromBytes(
          'profile_picture',
          imageBytes,
          filename: fileName,
        ),
      );

      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Profile Image Status: ${response.statusCode}');
      debugPrint('Profile Image Response: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return CustomerProfileModel.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }

      throw Exception(_getErrorMessage(decoded));
    } catch (e) {
      debugPrint('Upload Profile Picture Error: $e');
      rethrow;
    }
  }

  // ERROR MESSAGE
  String _getErrorMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      if (decoded['detail'] != null) {
        return decoded['detail'].toString();
      }

      if (decoded['message'] != null) {
        return decoded['message'].toString();
      }

      if (decoded['errors'] != null) {
        return decoded['errors'].toString();
      }
    }

    return 'Something went wrong. Please try again.';
  }

  void dispose() {
    _client.close();
  }
}
