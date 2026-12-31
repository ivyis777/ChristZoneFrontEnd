
// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/browser_client.dart';

// import '../../core/constants/app_url.dart';

// class WishlistService {
//   WishlistService._();

//   static final WishlistService instance = WishlistService._();
//   final BrowserClient _client = BrowserClient()
//     ..withCredentials = true;
//   Future<List<Map<String, dynamic>>> fetchWishlist() async {
//     try {
//       final response = await _client.get(
//         Uri.parse(AppUrl.wishlist),
//         headers: {
//           'Accept': 'application/json',
//         },
//       );

//       debugPrint('Wishlist GET Status: ${response.statusCode}');
//       debugPrint('Wishlist GET Response: ${response.body}');

//       if (response.statusCode == 200) {
//         final decoded = jsonDecode(response.body);

//         if (decoded is! List) {
//           throw Exception('Invalid wishlist response format');
//         }

//         return decoded.map<Map<String, dynamic>>((item) {
//           if (item is! Map) {
//             throw Exception('Invalid wishlist item format');
//           }

//           return Map<String, dynamic>.from(item);
//         }).toList();
//       }

//       throw Exception(
//         'Failed to fetch wishlist: '
//         '${response.statusCode} ${response.body}',
//       );
//     } catch (e) {
//       debugPrint('Fetch Wishlist Error: $e');
//       rethrow;
//     }
//   }
//   Future<bool> addToWishlist({
//     required int productId,
//     int? variantId,
//   }) async {
//     try {
//       final Map<String, dynamic> requestBody = {
//         'product_id': productId,
//       };

//       if (variantId != null) {
//         requestBody['variant_id'] = variantId;
//       }

//       final response = await _client.post(
//         Uri.parse(AppUrl.addToWishlist),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode(requestBody),
//       );

//       debugPrint('Wishlist POST Status: ${response.statusCode}');
//       debugPrint('Wishlist POST Response: ${response.body}');

//       if (response.statusCode == 200 ||
//           response.statusCode == 201) {
//         return true;
//       }

//       throw Exception(
//         'Failed to add product to wishlist: '
//         '${response.statusCode} ${response.body}',
//       );
//     } catch (e) {
//       debugPrint('Add Wishlist Error: $e');
//       rethrow;
//     }
//   }

//   Future<bool> removeFromWishlist({
//     required int productId,
//     int? variantId,
//   }) async {
//     try {
//       final baseUri = Uri.parse(
//         AppUrl.removeFromWishlist(productId),
//       );

//       final uri = variantId != null
//           ? baseUri.replace(
//               queryParameters: {
//                 ...baseUri.queryParameters,
//                 'variant_id': variantId.toString(),
//               },
//             )
//           : baseUri;

//       final response = await _client.delete(
//         uri,
//         headers: {
//           'Accept': 'application/json',
//         },
//       );

//       debugPrint('Wishlist DELETE URL: $uri');
//       debugPrint('Wishlist DELETE Status: ${response.statusCode}');
//       debugPrint('Wishlist DELETE Response: ${response.body}');

//       if (response.statusCode == 200) {
//         return true;
//       }

//       throw Exception(
//         'Failed to remove product from wishlist: '
//         '${response.statusCode} ${response.body}',
//       );
//     } catch (e) {
//       debugPrint('Remove Wishlist Error: $e');
//       rethrow;
//     }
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

class WishlistService {
  WishlistService._() {
    _client = createCartHttpClient();
  }

  static final WishlistService instance = WishlistService._();

  late final http.Client _client;

  Future<List<Map<String, dynamic>>> fetchWishlist() async {
    try {
      final response = await _client.get(
        Uri.parse(AppUrl.wishlist),
        headers: {
          'Accept': 'application/json',
        },
      );

      debugPrint('Wishlist GET Status: ${response.statusCode}');
      debugPrint('Wishlist GET Response: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is! List) {
          throw Exception('Invalid wishlist response format');
        }

        return decoded.map<Map<String, dynamic>>((item) {
          if (item is! Map) {
            throw Exception('Invalid wishlist item format');
          }

          return Map<String, dynamic>.from(item);
        }).toList();
      }

      throw Exception(
        'Failed to fetch wishlist: '
        '${response.statusCode} ${response.body}',
      );
    } catch (e) {
      debugPrint('Fetch Wishlist Error: $e');
      rethrow;
    }
  }

  Future<bool> addToWishlist({
    required int productId,
    int? variantId,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'product_id': productId,
      };

      if (variantId != null) {
        requestBody['variant_id'] = variantId;
      }

      final response = await _client.post(
        Uri.parse(AppUrl.addToWishlist),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('Wishlist POST Status: ${response.statusCode}');
      debugPrint('Wishlist POST Response: ${response.body}');

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        return true;
      }

      throw Exception(
        'Failed to add product to wishlist: '
        '${response.statusCode} ${response.body}',
      );
    } catch (e) {
      debugPrint('Add Wishlist Error: $e');
      rethrow;
    }
  }

  Future<bool> removeFromWishlist({
    required int productId,
    int? variantId,
  }) async {
    try {
      final baseUri = Uri.parse(
        AppUrl.removeFromWishlist(productId),
      );

      final uri = variantId != null
          ? baseUri.replace(
              queryParameters: {
                ...baseUri.queryParameters,
                'variant_id': variantId.toString(),
              },
            )
          : baseUri;

      final response = await _client.delete(
        uri,
        headers: {
          'Accept': 'application/json',
        },
      );

      debugPrint('Wishlist DELETE URL: $uri');
      debugPrint('Wishlist DELETE Status: ${response.statusCode}');
      debugPrint('Wishlist DELETE Response: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      }

      throw Exception(
        'Failed to remove product from wishlist: '
        '${response.statusCode} ${response.body}',
      );
    } catch (e) {
      debugPrint('Remove Wishlist Error: $e');
      rethrow;
    }
  }

  void dispose() {
    _client.close();
  }
}
