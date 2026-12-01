
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_url.dart';
import '../data/models/contact_us_model.dart';

class ContactUsService {
  ContactUsService._();

  static final ContactUsService instance = ContactUsService._();

  Future<ContactUsResponse> submitContactUs(
    ContactUsRequest request,
  ) async {
    try {
      final url = Uri.parse(AppUrl.contactUs);

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      dynamic decodedData;

      try {
        decodedData = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid server response. HTTP Status: ${response.statusCode}',
        );
      }

      if (response.statusCode == 200) {
        return ContactUsResponse.fromJson(
          Map<String, dynamic>.from(decodedData),
        );
      }

      throw Exception(_extractErrorMessage(decodedData));
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception(
        'Unable to submit your message. Please try again.',
      );
    }
  }

  String _extractErrorMessage(dynamic data) {
    if (data is Map) {
      if (data['error'] != null) {
        return data['error'].toString();
      }

      final validationErrors = <String>[];

      data.forEach((key, value) {
        if (value is List) {
          validationErrors.addAll(
            value.map((error) => error.toString()),
          );
        } else if (value is String) {
          validationErrors.add(value);
        }
      });

      if (validationErrors.isNotEmpty) {
        return validationErrors.join('\n');
      }
    }

    return 'Unable to submit your message. Please try again.';
  }
}
