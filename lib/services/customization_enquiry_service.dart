
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_url.dart';
import '../data/models/customization_enquiry_model.dart';
import '../data/controllers/login_controller.dart';
import '../../core/storage/localstorageconstants.dart';
class CustomizationEnquiryService {
  CustomizationEnquiryService._();

  static final CustomizationEnquiryService instance =
      CustomizationEnquiryService._();

  final http.Client _client = http.Client();

  /// Get the access token from the existing LoginController.
  Future<String> _getToken() async {
  final token = (await LocalStorage.getAccessToken())?.trim();

  if (token == null || token.isEmpty) {
    throw Exception(
      'Authentication token is missing. Please login again.',
    );
  }

  return token;
}

  
  /// Common headers for authenticated API requests.
  Future<Map<String, String>> _headers() async {
  final token = await _getToken();

  return {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
}
 

  /// Submit a customization enquiry.
  Future<CustomizationEnquiryResponse> submitEnquiry(
    CustomizationEnquiryModel enquiry,
  ) async {
    final response = await _client
        .post(
          Uri.parse(AppUrl.customizationEnquiry),
          headers: await _headers(),
          body: jsonEncode(enquiry.toJson()),
        )
        .timeout(const Duration(seconds: 30));

    debugPrint(
      'Customization Enquiry Status: ${response.statusCode}',
    );
    debugPrint(
      'Customization Enquiry Response: ${response.body}',
    );

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      decoded = null;
    }

    final requestSucceeded =
        response.statusCode >= 200 &&
        response.statusCode < 300;

    if (decoded is Map) {
      final result = CustomizationEnquiryResponse.fromJson(
        Map<String, dynamic>.from(decoded),
        requestSucceeded: requestSucceeded,
      );

      if (result.success) {
        return result;
      }

      throw Exception(
        _extractError(decoded),
      );
    }

    if (requestSucceeded) {
      return const CustomizationEnquiryResponse(
        success: true,
        message:
            'Your customization enquiry was submitted successfully.',
      );
    }

    throw Exception(
      'Request failed (${response.statusCode}). ${response.body}',
    );
  }

  /// Fetch customization enquiries belonging to the logged-in customer.
  Future<List<CustomerCustomizationEnquiry>>
      fetchMyEnquiries() async {
    final response = await _client
        .get(
          Uri.parse(AppUrl.myCustomizationEnquiries),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 30));

    debugPrint(
      'My Customization Enquiries Status: ${response.statusCode}',
    );
    debugPrint(
      'My Customization Enquiries Response: ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      dynamic errorBody;

      try {
        errorBody = jsonDecode(response.body);
      } on FormatException {
        errorBody = null;
      }

      if (errorBody is Map) {
        throw Exception(_extractError(errorBody));
      }

      throw Exception(
        'Unable to fetch enquiries (${response.statusCode}).',
      );
    }

    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw Exception(
        'The server returned an invalid enquiry response.',
      );
    }

    // Expected response: a JSON array of enquiry objects.
    // Also supports common paginated response wrappers.
    dynamic enquiryData = decoded;

    if (decoded is Map) {
      enquiryData = decoded['results'] ??
          decoded['data'] ??
          decoded['enquiries'];
    }

    if (enquiryData == null) {
      return [];
    }

    if (enquiryData is! List) {
      throw Exception(
        'Unexpected response format from customization enquiries API.',
      );
    }

    return enquiryData
        .whereType<Map>()
        .map(
          (item) => CustomerCustomizationEnquiry.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  /// Extract an API error message.
  String _extractError(Map<dynamic, dynamic> body) {
    final errors = body['errors'];

    return (body['message'] ??
            body['detail'] ??
            errors ??
            'Customization enquiry failed.')
        .toString();
  }
}
