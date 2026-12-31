
// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/browser_client.dart';
// import 'package:http/http.dart' as http;

// import '../core/constants/app_url.dart';
// import '../core/storage/localstorageconstants.dart';
// import '../data/models/razorpay_order_model.dart';

// class RazorpayService {
//   RazorpayService._internal() {
//     if (kIsWeb) {
//       _client = BrowserClient()..withCredentials = true;
//     } else {
//       _client = http.Client();
//     }
//   }

//   static final RazorpayService instance =
//       RazorpayService._internal();

//   late final http.Client _client;
//   // CREATE RAZORPAY ORDER
//   Future<RazorpayOrderModel> createRazorpayOrder(
//     int orderId, {
//     String? paymentType,
//   }) async {
//     final token = (await LocalStorage.getAccessToken())?.trim();

//     if (token == null || token.isEmpty) {
//       throw Exception('Please log in to continue.');
//     }

//     final uri = Uri.parse(AppUrl.createRazorpayOrder);

//     final headers = {
//       'Accept': 'application/json',
//       'Content-Type': 'application/json',
//       'Authorization': 'Bearer $token',
//     };

//     final requestBody = {
//       'order_id': orderId,
//       if (paymentType != null) 'payment_type': paymentType,
//     };

//     final response = await _client.post(
//       uri,
//       headers: headers,
//       body: jsonEncode(requestBody),
//     );

//     debugPrint('[RAZORPAY CREATE] Status: ${response.statusCode}');
//     debugPrint('[RAZORPAY CREATE] Response: ${response.body}');

//     dynamic decoded;

//     try {
//       decoded = jsonDecode(response.body);
//     } catch (_) {
//       throw Exception('Invalid Razorpay server response.');
//     }

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       if (decoded is Map && decoded['message'] != null) {
//         throw Exception(decoded['message'].toString());
//       }

//       throw Exception(
//         'Razorpay order creation failed (${response.statusCode}).',
//       );
//     }

//     if (decoded is! Map<String, dynamic>) {
//       throw Exception('Unexpected Razorpay response format.');
//     }

//     final result = RazorpayOrderModel.fromJson(decoded);

//     if (result.razorpayOrderId.isEmpty ||
//         result.razorpayKeyId.isEmpty ||
//         result.amount <= 0) {
//       throw Exception('Incomplete Razorpay order details.');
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
import '../data/models/razorpay_order_model.dart';

class RazorpayService {
  RazorpayService._internal() {
    _client = createCartHttpClient();
  }

  static final RazorpayService instance =
      RazorpayService._internal();

  late final http.Client _client;

  // CREATE RAZORPAY ORDER
  Future<RazorpayOrderModel> createRazorpayOrder(
    int orderId, {
    String? paymentType,
  }) async {
    final token = (await LocalStorage.getAccessToken())?.trim();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in to continue.');
    }

    final uri = Uri.parse(AppUrl.createRazorpayOrder);

    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    final requestBody = {
      'order_id': orderId,
      if (paymentType != null) 'payment_type': paymentType,
    };

    final response = await _client.post(
      uri,
      headers: headers,
      body: jsonEncode(requestBody),
    );

    debugPrint('[RAZORPAY CREATE] Status: ${response.statusCode}');
    debugPrint('[RAZORPAY CREATE] Response: ${response.body}');

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Invalid Razorpay server response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      if (decoded is Map && decoded['message'] != null) {
        throw Exception(decoded['message'].toString());
      }

      throw Exception(
        'Razorpay order creation failed (${response.statusCode}).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected Razorpay response format.');
    }

    final result = RazorpayOrderModel.fromJson(decoded);

    if (result.razorpayOrderId.isEmpty ||
        result.razorpayKeyId.isEmpty ||
        result.amount <= 0) {
      throw Exception('Incomplete Razorpay order details.');
    }

    return result;
  }

  void dispose() {
    _client.close();
  }
}
