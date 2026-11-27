import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_url.dart';
import '../core/storage/localstorageconstants.dart';
import '../data/controllers/login_controller.dart';

/// Handles the admin customisation-enquiry APIs.
///
/// Expected location:
/// lib/data/services/admin_customization_service.dart
///
/// The admin list and quotation-update endpoints are proposed in the
/// backend API reference. Confirm they are deployed before live testing.
class AdminCustomizationService {
  AdminCustomizationService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
Future<Map<String, String>> get _authHeaders async {
  final token = (await LocalStorage.getAccessToken())?.trim();

  if (token == null || token.isEmpty) {
    throw Exception('You are not logged in. Please log in again.');
  }

  return {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
}

  /// GET /admin/customization-enquiries/
  /// Expected response: a JSON array of enquiry objects.
  Future<List<Map<String, dynamic>>> fetchEnquiries() async {
    final response = await _client
        .get(
          Uri.parse(AppUrl.adminCustomizationEnquiries),
          headers:await _authHeaders,
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(
        decoded,
        'Unable to load customised product enquiries.',
        response.statusCode,
      );
    }

    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception(
      'Unexpected admin enquiries response. Expected a JSON array.',
    );
  }

  /// PATCH /admin/customization-enquiries/{enquiryId}/price/
  ///
  /// quotedPrice is the total quotation for the entire enquiry,
  /// not a per-unit price. Example: "42500.00".
  Future<Map<String, dynamic>> updateQuotationPrice({
    required int enquiryId,
    required String quotedPrice,
    required String adminNotes,
  }) async {
    if (enquiryId <= 0) {
      throw Exception('Invalid enquiry ID.');
    }

    final normalizedPrice = quotedPrice.trim();
    final parsedPrice = double.tryParse(normalizedPrice);

    if (parsedPrice == null || !parsedPrice.isFinite || parsedPrice <= 0) {
      throw Exception('Enter a valid quotation amount greater than zero.');
    }

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalizedPrice)) {
      throw Exception(
        'Enter the quotation amount with up to two decimal places.',
      );
    }

    final response = await _client
        .patch(
          Uri.parse(AppUrl.adminCustomizationPrice(enquiryId)),
          headers: await _authHeaders,
          body: jsonEncode({'quoted_price': normalizedPrice,
          'admin_notes': adminNotes.trim(),}),
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(
        decoded,
        'Unable to update the quotation price.',
        response.statusCode,
      );
    }

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return {
      'message': 'Quotation price updated successfully.',
      'enquiry_id': enquiryId,
      'quoted_price': normalizedPrice,
    };
  }

  dynamic _decodeResponse(String body) {
    if (body.trim().isEmpty) return <String, dynamic>{};

    try {
      return jsonDecode(body);
    } catch (_) {
      return <String, dynamic>{'error': body};
    }
  }

  Exception _apiError(
    dynamic decoded,
    String fallback,
    int statusCode,
  ) {
    if (decoded is Map) {
      final message =
          decoded['error'] ?? decoded['detail'] ?? decoded['message'];

      if (message != null && message.toString().trim().isNotEmpty) {
        return Exception(message.toString());
      }
    }

    switch (statusCode) {
      case 401:
        return Exception('Session expired. Please log in again.');
      case 403:
        return Exception('You do not have permission to manage enquiries.');
      case 404:
        return Exception('The requested customisation API was not found.');
      case 500:
      case 502:
      case 503:
        return Exception('Server error. Please try again later.');
      default:
        return Exception(fallback);
    }
  }

  void dispose() {
    _client.close();
  }
}
