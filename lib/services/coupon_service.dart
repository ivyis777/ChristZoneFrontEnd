// import 'dart:convert';

// import 'package:flutter/foundation.dart';
// import 'package:http/browser_client.dart';
// import 'package:http/http.dart' as http;

// import '../core/constants/app_url.dart';
// import '../core/storage/localstorageconstants.dart';
// import '../data/models/coupon_model.dart';
// import '../data/models/coupon_response_model.dart';

// class CouponService {
//   CouponService._internal() {
//     if (kIsWeb) {
//       _client = BrowserClient()..withCredentials = true;
//     } else {
//       _client = http.Client();
//     }
//   }

//   static final CouponService instance = CouponService._internal();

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

//   dynamic _decodeResponse(http.Response response) {
//     dynamic decoded;

//     try {
//       decoded = jsonDecode(response.body);
//     } catch (_) {
//       throw Exception(
//         'Invalid server response (${response.statusCode}).',
//       );
//     }

//     if (response.statusCode < 200 || response.statusCode >= 300) {
//       if (decoded is Map) {
//         throw Exception(
//           decoded['message']?.toString() ??
//               decoded['detail']?.toString() ??
//               'Coupon request failed.',
//         );
//       }

//       throw Exception('Coupon request failed (${response.statusCode}).');
//     }

//     return decoded;
//   }
//   Future<List<CouponModel>> getAvailableCoupons() async {
//     final response = await _client.get(
//       Uri.parse(AppUrl.availableCoupons),
//       headers: await _headers,
//     );

//     final decoded = _decodeResponse(response);

//     if (decoded is! Map || decoded['data'] is! List) {
//       throw Exception('Unexpected available coupons response.');
//     }

//     return (decoded['data'] as List)
//         .whereType<Map>()
//         .map(
//           (item) => CouponModel.fromJson(
//             Map<String, dynamic>.from(item),
//           ),
//         )
//         .toList();
//   }

//   // GET COUPON DETAILS BY CODE
//   Future<CouponModel> getCouponByCode(String code) async {
//     final uri = Uri.parse(AppUrl.couponDetails).replace(
//       queryParameters: {'code': code.trim()},
//     );

//     final response = await _client.get(
//       uri,
//       headers: await _headers,
//     );

//     final decoded = _decodeResponse(response);

//     if (decoded is! Map || decoded['data'] is! Map) {
//       throw Exception('Invalid coupon response.');
//     }

//     return CouponModel.fromJson(
//       Map<String, dynamic>.from(decoded['data']),
//     );
//   }
//   Future<CouponApplyResponse> applyCoupon(String code) async {
//     final response = await _client.post(
//       Uri.parse(AppUrl.applyCoupon),
//       headers: await _headers,
//       body: jsonEncode({
//         'coupon_code': code.trim(),
//       }),
//     );

//     final decoded = _decodeResponse(response);

//     if (decoded is! Map) {
//       throw Exception('Unexpected apply coupon response.');
//     }

//     final result = CouponApplyResponse.fromJson(
//       Map<String, dynamic>.from(decoded),
//     );

//     if (!result.success) {
//       throw Exception(
//         result.message.isNotEmpty
//             ? result.message
//             : 'Unable to apply coupon.',
//       );
//     }

//     return result;
//   }
//   Future<CouponApplyResponse> removeCoupon() async {
//     final response = await _client.post(
//       Uri.parse(AppUrl.removeCoupon),
//       headers: await _headers,
//       body: jsonEncode({}),
//     );

//     final decoded = _decodeResponse(response);

//     if (decoded is! Map) {
//       throw Exception('Unexpected remove coupon response.');
//     }

//     final result = CouponApplyResponse.fromJson(
//       Map<String, dynamic>.from(decoded),
//     );

//     if (!result.success) {
//       throw Exception(
//         result.message.isNotEmpty
//             ? result.message
//             : 'Unable to remove coupon.',
//       );
//     }

//     return result;
//   }

//   void dispose() {
//     _client.close();
//   }
// }


import 'dart:convert';

import 'package:http/http.dart' as http;

import 'cart_http_client.dart';
import '../core/constants/app_url.dart';
import '../core/storage/localstorageconstants.dart';
import '../data/models/coupon_model.dart';
import '../data/models/coupon_response_model.dart';

class CouponService {
  CouponService._internal() {
    _client = createCartHttpClient();
  }

  static final CouponService instance = CouponService._internal();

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

  dynamic _decodeResponse(http.Response response) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Invalid server response (${response.statusCode}).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (decoded is Map) {
        throw Exception(
          decoded['message']?.toString() ??
              decoded['detail']?.toString() ??
              'Coupon request failed.',
        );
      }

      throw Exception('Coupon request failed (${response.statusCode}).');
    }

    return decoded;
  }

  Future<List<CouponModel>> getAvailableCoupons() async {
    final response = await _client.get(
      Uri.parse(AppUrl.availableCoupons),
      headers: await _headers,
    );

    final decoded = _decodeResponse(response);

    if (decoded is! Map || decoded['data'] is! List) {
      throw Exception('Unexpected available coupons response.');
    }

    return (decoded['data'] as List)
        .whereType<Map>()
        .map(
          (item) => CouponModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<CouponModel> getCouponByCode(String code) async {
    final uri = Uri.parse(AppUrl.couponDetails).replace(
      queryParameters: {'code': code.trim()},
    );

    final response = await _client.get(
      uri,
      headers: await _headers,
    );

    final decoded = _decodeResponse(response);

    if (decoded is! Map || decoded['data'] is! Map) {
      throw Exception('Invalid coupon response.');
    }

    return CouponModel.fromJson(
      Map<String, dynamic>.from(decoded['data']),
    );
  }

  Future<CouponApplyResponse> applyCoupon(String code) async {
    final response = await _client.post(
      Uri.parse(AppUrl.applyCoupon),
      headers: await _headers,
      body: jsonEncode({
        'coupon_code': code.trim(),
      }),
    );

    final decoded = _decodeResponse(response);

    if (decoded is! Map) {
      throw Exception('Unexpected apply coupon response.');
    }

    final result = CouponApplyResponse.fromJson(
      Map<String, dynamic>.from(decoded),
    );

    if (!result.success) {
      throw Exception(
        result.message.isNotEmpty
            ? result.message
            : 'Unable to apply coupon.',
      );
    }

    return result;
  }

  Future<CouponApplyResponse> removeCoupon() async {
    final response = await _client.post(
      Uri.parse(AppUrl.removeCoupon),
      headers: await _headers,
      body: jsonEncode({}),
    );

    final decoded = _decodeResponse(response);

    if (decoded is! Map) {
      throw Exception('Unexpected remove coupon response.');
    }

    final result = CouponApplyResponse.fromJson(
      Map<String, dynamic>.from(decoded),
    );

    if (!result.success) {
      throw Exception(
        result.message.isNotEmpty
            ? result.message
            : 'Unable to remove coupon.',
      );
    }

    return result;
  }

  void dispose() {
    _client.close();
  }
}