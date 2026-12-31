
// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/browser_client.dart';
// import 'package:http/http.dart' as http;

// import '../core/constants/app_url.dart';
// import '../core/storage/localstorageconstants.dart';
// import '../data/models/razorpay_verify_model.dart';

// class RazorpayVerifyService {
//   RazorpayVerifyService._internal() {
//     if (kIsWeb) {
//       _client = BrowserClient()..withCredentials = true;
//     } else {
//       _client = http.Client();
//     }
//   }

//   static final RazorpayVerifyService instance =
//       RazorpayVerifyService._internal();

//   late final http.Client _client;
//   // VERIFY RAZORPAY PAYMENT
//   Future<RazorpayVerifyModel> verifyPayment({
//     required int orderId,
//     required String paymentId,
//     required String signature,
//     String? paymentType,
//   }) async {
//     final token = (await LocalStorage.getAccessToken())?.trim();

//     if (token == null || token.isEmpty) {
//       throw Exception('Please log in to continue.');
//     }

//     final uri = Uri.parse(AppUrl.verifyRazorpayPayment);

//     final headers = {
//       'Accept': 'application/json',
//       'Content-Type': 'application/json',
//       'Authorization': 'Bearer $token',
//     };

//     final requestBody = {
//       'order_id': orderId,
//       'razorpay_payment_id': paymentId,
//       'razorpay_signature': signature,
//       if (paymentType != null) 'payment_type': paymentType,
//     };

//     final response = await _client.post(
//       uri,
//       headers: headers,
//       body: jsonEncode(requestBody),
//     );

//     debugPrint('[PAYMENT VERIFY] Status Code: ${response.statusCode}');
//     debugPrint('[PAYMENT VERIFY] Response: ${response.body}');

//     dynamic decoded;

//     try {
//       decoded = jsonDecode(response.body);
//     } catch (_) {
//       throw Exception('Invalid payment verification response.');
//     }

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       if (decoded is Map && decoded['message'] != null) {
//         throw Exception(decoded['message'].toString());
//       }

//       throw Exception(
//         'Payment verification failed (${response.statusCode}).',
//       );
//     }

//     if (decoded is! Map<String, dynamic>) {
//       throw Exception('Unexpected payment verification response.');
//     }

//     final result = RazorpayVerifyModel.fromJson(decoded);

//     if (!result.isPaymentSuccessful) {
//       throw Exception(
//         result.message.isNotEmpty
//             ? result.message
//             : 'Payment could not be verified.',
//       );
//     }

//     return result;
//   }

//   void dispose() {
//     _client.close();
//   }
// }



import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cart_http_client.dart';
import '../core/constants/app_url.dart';
import '../core/storage/localstorageconstants.dart';
import '../data/models/razorpay_verify_model.dart';

class RazorpayVerifyService {
  RazorpayVerifyService._internal() {
    _client = createCartHttpClient();
  }

  static final RazorpayVerifyService instance =
      RazorpayVerifyService._internal();

  late final http.Client _client;

  // VERIFY RAZORPAY PAYMENT
  Future<RazorpayVerifyModel> verifyPayment({
    required int orderId,
    required String paymentId,
    required String signature,
    String? paymentType,
  }) async {
    final token = (await LocalStorage.getAccessToken())?.trim();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in to continue.');
    }

    final uri = Uri.parse(AppUrl.verifyRazorpayPayment);

    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    final requestBody = {
      'order_id': orderId,
      'razorpay_payment_id': paymentId,
      'razorpay_signature': signature,
      if (paymentType != null) 'payment_type': paymentType,
    };

    final response = await _client.post(
      uri,
      headers: headers,
      body: jsonEncode(requestBody),
    );

    debugPrint('[PAYMENT VERIFY] Status Code: ${response.statusCode}');
    debugPrint('[PAYMENT VERIFY] Response: ${response.body}');

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Invalid payment verification response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      if (decoded is Map && decoded['message'] != null) {
        throw Exception(decoded['message'].toString());
      }

      throw Exception(
        'Payment verification failed (${response.statusCode}).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected payment verification response.');
    }

    final result = RazorpayVerifyModel.fromJson(decoded);

    if (!result.isPaymentSuccessful) {
      throw Exception(
        result.message.isNotEmpty
            ? result.message
            : 'Payment could not be verified.',
      );
    }

    return result;
  }

  void dispose() {
    _client.close();
  }
}
