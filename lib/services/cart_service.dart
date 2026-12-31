
// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/browser_client.dart';
// import 'package:http/http.dart' as http;

// import '../../core/constants/app_url.dart';
// import '../core/storage/localstorageconstants.dart';
// import '../data/models/cart_model.dart';

// class CartService {
//   CartService._internal() {
//     if (kIsWeb) {
//       _client = BrowserClient()..withCredentials = true;
//     } else {
//       _client = http.Client();
//     }
//   }

//   static final CartService instance = CartService._internal();

//   late final http.Client _client;
//   Future<Map<String, String>> get _headers async {
//     final token = (await LocalStorage.getAccessToken())?.trim();
//     return {
//       'Accept': 'application/json',
//       'Content-Type': 'application/json',
//       if (token != null && token.isNotEmpty)
//         'Authorization': 'Bearer $token',
//     };
//   }

//   Future<CartItemModel> addToCart({
//     required int productId,
//     int? variantId,
//     int quantity = 1,
//   }) async {
//     final body = <String, dynamic>{
//       'store_product': productId,
//       'quantity': quantity,
//       if (variantId != null) 'store_product_variant': variantId,
//     };

//     final response = await _client.post(
//       Uri.parse(AppUrl.cartAdd),
//       headers: await _headers,
//       body: jsonEncode(body),
//     );

//     _logResponse('ADD TO CART', response);
//     final decoded = _decodeResponse(response);

//     final data = decoded['data'];
//     if (data is! Map<String, dynamic>) {
//       throw Exception(
//         decoded['message']?.toString() ??
//             'The server did not return the added cart item.',
//       );
//     }

//     return CartItemModel.fromJson(data);
//   }

//   Future<CartModel> getCart() async {
//     final response = await _client.get(
//       Uri.parse(AppUrl.cartList),
//       headers: await _headers,
//     );

//     _logResponse('GET CART', response);
//     final decoded = _decodeResponse(response);
//     return CartModel.fromJson(decoded);
//   }

//   Future<CartItemModel> updateCartQuantity({
//     required int cartId,
//     required int quantity,
//   }) async {
//     final response = await _client.put(
//       Uri.parse(AppUrl.cartUpdate(cartId)),
//       headers: await _headers,
//       body: jsonEncode({'quantity': quantity}),
//     );

//     _logResponse('UPDATE CART', response);
//     final decoded = _decodeResponse(response);

//     final data = decoded['data'];
//     if (data is! Map<String, dynamic>) {
//       throw Exception(
//         decoded['message']?.toString() ??
//             'The server did not return the updated cart item.',
//       );
//     }

//     return CartItemModel.fromJson(data);
//   }

//   Future<void> removeCartItem({required int cartId}) async {
//     final response = await _client.delete(
//       Uri.parse(AppUrl.cartRemove(cartId)),
//       headers: await _headers,
//     );

//     _logResponse('REMOVE CART ITEM', response);
//     _decodeResponse(response);
//   }

//   Map<String, dynamic> _decodeResponse(http.Response response) {
//     dynamic decoded;

//     try {
//       decoded = jsonDecode(response.body);
//     } catch (_) {
//       throw Exception(
//         'Invalid server response (${response.statusCode}).',
//       );
//     }

//     if (decoded is! Map<String, dynamic>) {
//       throw Exception('Unexpected server response format.');
//     }

//     if (response.statusCode < 200 || response.statusCode >= 300) {
//       throw Exception(_extractError(decoded, response.statusCode));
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

//     return 'Cart request failed (HTTP $statusCode).';
//   }

//   void _logResponse(String operation, http.Response response) {
//     debugPrint('[$operation] Status: ${response.statusCode}');
//     debugPrint('[$operation] Body: ${response.body}');
//   }

//   void dispose() {
//     _client.close();
//   }
// }


import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cart_http_client.dart';
import '../../core/constants/app_url.dart';
import '../core/storage/localstorageconstants.dart';
import '../data/models/cart_model.dart';

class CartService {
  CartService._internal() {
    _client = createCartHttpClient();
  }

  static final CartService instance = CartService._internal();

  late final http.Client _client;

  Future<Map<String, String>> get _headers async {
    final token = (await LocalStorage.getAccessToken())?.trim();

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  Future<CartItemModel> addToCart({
    required int productId,
    int? variantId,
    int quantity = 1,
  }) async {
    final body = <String, dynamic>{
      'store_product': productId,
      'quantity': quantity,
      if (variantId != null) 'store_product_variant': variantId,
    };

    final response = await _client.post(
      Uri.parse(AppUrl.cartAdd),
      headers: await _headers,
      body: jsonEncode(body),
    );

    _logResponse('ADD TO CART', response);
    final decoded = _decodeResponse(response);

    final data = decoded['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception(
        decoded['message']?.toString() ??
            'The server did not return the added cart item.',
      );
    }

    return CartItemModel.fromJson(data);
  }

  Future<CartModel> getCart() async {
    final response = await _client.get(
      Uri.parse(AppUrl.cartList),
      headers: await _headers,
    );

    _logResponse('GET CART', response);
    final decoded = _decodeResponse(response);

    return CartModel.fromJson(decoded);
  }

  Future<CartItemModel> updateCartQuantity({
    required int cartId,
    required int quantity,
  }) async {
    final response = await _client.put(
      Uri.parse(AppUrl.cartUpdate(cartId)),
      headers: await _headers,
      body: jsonEncode({'quantity': quantity}),
    );

    _logResponse('UPDATE CART', response);
    final decoded = _decodeResponse(response);

    final data = decoded['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception(
        decoded['message']?.toString() ??
            'The server did not return the updated cart item.',
      );
    }

    return CartItemModel.fromJson(data);
  }

  Future<void> removeCartItem({required int cartId}) async {
    final response = await _client.delete(
      Uri.parse(AppUrl.cartRemove(cartId)),
      headers: await _headers,
    );

    _logResponse('REMOVE CART ITEM', response);
    _decodeResponse(response);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Invalid server response (${response.statusCode}).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected server response format.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_extractError(decoded, response.statusCode));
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

    return 'Cart request failed (HTTP $statusCode).';
  }

  void _logResponse(String operation, http.Response response) {
    debugPrint('[$operation] Status: ${response.statusCode}');
    debugPrint('[$operation] Body: ${response.body}');
  }

  void dispose() {
    _client.close();
  }
}