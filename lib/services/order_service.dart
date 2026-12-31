// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/browser_client.dart';
// import 'package:http/http.dart' as http;

// import '../core/constants/app_url.dart';
// import '../data/models/order_model.dart';
// import '../core/storage/localstorageconstants.dart';

// class OrderService {
//   OrderService._internal() {
//     if (kIsWeb) {
//       _client = BrowserClient()..withCredentials = true;
//     } else {
//       _client = http.Client();
//     }
//   }

//   static final OrderService instance = OrderService._internal();

//   late final http.Client _client;

//   Future<Map<String, String>> get _headers async {
//     final token = (await LocalStorage.getAccessToken())?.trim();

//     if (token == null || token.isEmpty) {
//       throw Exception('Please log in to continue.');
//     }

//     return {
//       'Accept': 'application/json',
//       'Content-Type': 'application/json',
//       'Authorization': 'Bearer $token',
//     };
//   }

//   // ============================================
//   // GET CUSTOMER ORDERS
//   // ============================================

//   Future<List<OrderModel>> getOrders() async {
//     final response = await _client.get(
//       Uri.parse(AppUrl.myOrders),
//       headers: await _headers,
//     );

//     _logResponse('GET ORDERS', response);
//     final decoded = _decodeResponse(response);

//     if (decoded is! List) {
//       throw Exception('Unexpected orders response format.');
//     }

//     return decoded
//         .whereType<Map>()
//         .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item)))
//         .toList();
//   }

//   // ============================================
//   // GET SINGLE ORDER DETAILS
//   // ============================================

//   Future<OrderModel> getOrderDetails(int orderId) async {
//     final response = await _client.get(
//       Uri.parse(AppUrl.orderDetails(orderId)),
//       headers: await _headers,
//     );

//     _logResponse('GET ORDER DETAILS', response);
//     final decoded = _decodeResponse(response);

//     if (decoded is! Map<String, dynamic>) {
//       throw Exception('Unexpected order details response format.');
//     }

//     // Support either a direct order object or {message, data: {...}}.
//     final orderJson = decoded['data'] is Map<String, dynamic>
//         ? decoded['data'] as Map<String, dynamic>
//         : decoded;

//     return OrderModel.fromJson(orderJson);
//   }
//   Future<OrderModel> createOrder(CreateOrderRequest request) async {
//     final uri = Uri.parse(AppUrl.createOrder);
//     final headers = await _headers;

//     final requestBody = request.toJson();
//     final response = await _client.post(
//       uri,
//       headers: headers,
//       body: jsonEncode(requestBody),
//     );

//     _logResponse('CREATE ORDER', response);

//     final decoded = _decodeResponse(response);

//     if (decoded is! Map<String, dynamic>) {
//       debugPrint('[CREATE ORDER] ERROR: Response root is not a JSON object.');
//       throw Exception('Unexpected create order response format.');
//     }
//     final dynamic rawData = decoded['data'];
//     if (rawData is! Map) {
//       debugPrint('[CREATE ORDER] ERROR: "data" is missing or is not an object.');
//       throw Exception(
//         decoded['message']?.toString() ??
//             'Create order response does not contain order data.',
//       );
//     }

//     final orderJson = Map<String, dynamic>.from(rawData);

//     debugPrint('========== CREATE ORDER PARSED DATA ==========');
//     debugPrint('[CREATE ORDER] order_id: ${orderJson['order_id']}');
//     debugPrint('[CREATE ORDER] order_number: ${orderJson['order_number']}');
//     debugPrint('[CREATE ORDER] total_amount: ${orderJson['total_amount']}');
//     debugPrint('[CREATE ORDER] final_amount: ${orderJson['final_amount']}');
//     debugPrint('[CREATE ORDER] order_status: ${orderJson['order_status']}');
//     debugPrint('[CREATE ORDER] razorpay_order_id: ${orderJson['razorpay_order_id']}');
//     debugPrint('[CREATE ORDER] razorpay_payment_id: ${orderJson['razorpay_payment_id']}');
//     debugPrint('[CREATE ORDER] items count: ${(orderJson['items'] is List) ? (orderJson['items'] as List).length : 'not provided'}');
//     debugPrint('==============================================');

//     final order = OrderModel.fromJson(orderJson);

//     debugPrint('[CREATE ORDER] Model parsing completed successfully.');
//     debugPrint('[CREATE ORDER] Parsed model orderId: ${order.orderId}');

//     return order;
//   }
//   Future<CancelOrderResponse> cancelOrder(int orderId) async {
//     final response = await _client.patch(
//       Uri.parse(AppUrl.cancelOrder(orderId)),
//       headers: await _headers,
//     );

//     _logResponse('CANCEL ORDER', response);
//     final decoded = _decodeResponse(response);

//     if (decoded is! Map<String, dynamic>) {
//       throw Exception('Unexpected cancel order response format.');
//     }

//     return CancelOrderResponse.fromJson(decoded);
//   }
//   dynamic _decodeResponse(http.Response response) {
//     dynamic decoded;

//     try {
//       decoded = jsonDecode(response.body);
//     } catch (error) {
//       debugPrint('[ORDER API] JSON decode failed: $error');
//       throw Exception('Invalid server response (${response.statusCode}).');
//     }

//     if (response.statusCode < 200 || response.statusCode >= 300) {
//       if (decoded is Map<String, dynamic>) {
//         throw Exception(_extractError(decoded, response.statusCode));
//       }

//       throw Exception('Order request failed (HTTP ${response.statusCode}).');
//     }

//     return decoded;
//   }

//   String _extractError(Map<String, dynamic> decoded, int statusCode) {
//     final message = decoded['message'] ?? decoded['detail'];

//     if (message != null && message.toString().trim().isNotEmpty) {
//       return message.toString();
//     }

//     final errors = decoded['errors'] ?? decoded;
//     if (errors is Map) {
//       final parts = <String>[];
//       errors.forEach((key, value) {
//         if (value is List) {
//           parts.add('$key: ${value.join(', ')}');
//         } else if (value != null) {
//           parts.add('$key: $value');
//         }
//       });

//       if (parts.isNotEmpty) return parts.join('\n');
//     }

//     return 'Order request failed (HTTP $statusCode).';
//   }

//   Map<String, String> _safeHeaders(Map<String, String> headers) {
//     return {
//       for (final entry in headers.entries)
//         entry.key: entry.key.toLowerCase() == 'authorization'
//             ? 'Bearer ***MASKED***'
//             : entry.value,
//     };
//   }

//   void _logResponse(String operation, http.Response response) {
//     debugPrint('[$operation] HTTP Status: ${response.statusCode}');
//     debugPrint('[$operation] Response headers: ${response.headers}');
//     debugPrint('[$operation] Raw response body: ${response.body}');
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
import '../data/models/order_model.dart';
import '../core/storage/localstorageconstants.dart';

class OrderService {
  OrderService._internal() {
    _client = createCartHttpClient();
  }

  static final OrderService instance = OrderService._internal();

  late final http.Client _client;

  Future<Map<String, String>> get _headers async {
    final token = (await LocalStorage.getAccessToken())?.trim();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in to continue.');
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // GET CUSTOMER ORDERS
  Future<List<OrderModel>> getOrders() async {
    final response = await _client.get(
      Uri.parse(AppUrl.myOrders),
      headers: await _headers,
    );

    _logResponse('GET ORDERS', response);
    final decoded = _decodeResponse(response);

    if (decoded is! List) {
      throw Exception('Unexpected orders response format.');
    }

    return decoded
        .whereType<Map>()
        .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  // GET SINGLE ORDER DETAILS
  Future<OrderModel> getOrderDetails(int orderId) async {
    final response = await _client.get(
      Uri.parse(AppUrl.orderDetails(orderId)),
      headers: await _headers,
    );

    _logResponse('GET ORDER DETAILS', response);
    final decoded = _decodeResponse(response);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected order details response format.');
    }

    final orderJson = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;

    return OrderModel.fromJson(orderJson);
  }

  // CREATE ORDER
  Future<OrderModel> createOrder(CreateOrderRequest request) async {
    final uri = Uri.parse(AppUrl.createOrder);
    final headers = await _headers;

    final requestBody = request.toJson();
    final response = await _client.post(
      uri,
      headers: headers,
      body: jsonEncode(requestBody),
    );

    _logResponse('CREATE ORDER', response);

    final decoded = _decodeResponse(response);

    if (decoded is! Map<String, dynamic>) {
      debugPrint('[CREATE ORDER] ERROR: Response root is not a JSON object.');
      throw Exception('Unexpected create order response format.');
    }

    final dynamic rawData = decoded['data'];
    if (rawData is! Map) {
      debugPrint('[CREATE ORDER] ERROR: "data" is missing or is not an object.');
      throw Exception(
        decoded['message']?.toString() ??
            'Create order response does not contain order data.',
      );
    }

    final orderJson = Map<String, dynamic>.from(rawData);

    debugPrint('========== CREATE ORDER PARSED DATA ==========');
    debugPrint('[CREATE ORDER] order_id: ${orderJson['order_id']}');
    debugPrint('[CREATE ORDER] order_number: ${orderJson['order_number']}');
    debugPrint('[CREATE ORDER] total_amount: ${orderJson['total_amount']}');
    debugPrint('[CREATE ORDER] final_amount: ${orderJson['final_amount']}');
    debugPrint('[CREATE ORDER] order_status: ${orderJson['order_status']}');
    debugPrint(
      '[CREATE ORDER] razorpay_order_id: ${orderJson['razorpay_order_id']}',
    );
    debugPrint(
      '[CREATE ORDER] razorpay_payment_id: ${orderJson['razorpay_payment_id']}',
    );
    debugPrint(
      '[CREATE ORDER] items count: '
      '${(orderJson['items'] is List) ? (orderJson['items'] as List).length : 'not provided'}',
    );
    debugPrint('==============================================');

    final order = OrderModel.fromJson(orderJson);

    debugPrint('[CREATE ORDER] Model parsing completed successfully.');
    debugPrint('[CREATE ORDER] Parsed model orderId: ${order.orderId}');

    return order;
  }

  // CANCEL ORDER
  Future<CancelOrderResponse> cancelOrder(int orderId) async {
    final response = await _client.patch(
      Uri.parse(AppUrl.cancelOrder(orderId)),
      headers: await _headers,
    );

    _logResponse('CANCEL ORDER', response);
    final decoded = _decodeResponse(response);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected cancel order response format.');
    }

    return CancelOrderResponse.fromJson(decoded);
  }

  // DECODE RESPONSE
  dynamic _decodeResponse(http.Response response) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (error) {
      debugPrint('[ORDER API] JSON decode failed: $error');
      throw Exception('Invalid server response (${response.statusCode}).');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (decoded is Map<String, dynamic>) {
        throw Exception(_extractError(decoded, response.statusCode));
      }

      throw Exception('Order request failed (HTTP ${response.statusCode}).');
    }

    return decoded;
  }

  String _extractError(Map<String, dynamic> decoded, int statusCode) {
    final message = decoded['message'] ?? decoded['detail'];

    if (message != null && message.toString().trim().isNotEmpty) {
      return message.toString();
    }

    final errors = decoded['errors'] ?? decoded;
    if (errors is Map) {
      final parts = <String>[];
      errors.forEach((key, value) {
        if (value is List) {
          parts.add('$key: ${value.join(', ')}');
        } else if (value != null) {
          parts.add('$key: $value');
        }
      });

      if (parts.isNotEmpty) return parts.join('\n');
    }

    return 'Order request failed (HTTP $statusCode).';
  }

  Map<String, String> _safeHeaders(Map<String, String> headers) {
    return {
      for (final entry in headers.entries)
        entry.key: entry.key.toLowerCase() == 'authorization'
            ? 'Bearer ***MASKED***'
            : entry.value,
    };
  }

  void _logResponse(String operation, http.Response response) {
    debugPrint('[$operation] HTTP Status: ${response.statusCode}');
    debugPrint('[$operation] Response headers: ${response.headers}');
    debugPrint('[$operation] Raw response body: ${response.body}');
  }

  void dispose() {
    _client.close();
  }
}
