
// import 'dart:convert';

// import 'package:http/http.dart' as http;

// import '../../core/constants/app_url.dart';
// import '../core/storage/localstorageconstants.dart';
// import '../data/models/bulk_order_model.dart';

// class BulkOrderService {
//   BulkOrderService({http.Client? client})
//       : _client = client ?? http.Client();

//   final http.Client _client;

//   Map<String, String> get _publicHeaders => const {
//         'Accept': 'application/json',
//         'Content-Type': 'application/json',
//       };

//   Future<String> get _accessToken async {
//     final token = (await LocalStorage.getAccessToken())?.trim();

//     if (token == null || token.isEmpty) {
//       throw Exception(
//         'Your login session is missing. Please log in again.',
//       );
//     }

//     return token;
//   }

//   Future<Map<String, String>> get _authHeaders async {
//     final token = await _accessToken;

//     return {
//       ..._publicHeaders,
//       'Authorization': 'Bearer $token',
//     };
//   }
//   // ENDPOINT 1: GET BULK PRODUCTS
//   Future<List<BulkOrderProductModel>> fetchBulkProducts() async {
//     final response = await _client
//         .get(
//           Uri.parse(AppUrl.products),
//           headers: _publicHeaders,
//         )
//         .timeout(const Duration(seconds: 30));

//     final decoded = _decodeResponse(response.body);

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       throw _apiError(decoded, 'Unable to load bulk products.');
//     }

//     final rawProducts = _extractProductList(decoded);

//     return rawProducts
//         .whereType<Map>()
//         .map(
//           (item) => BulkOrderProductModel.fromJson(
//             Map<String, dynamic>.from(item),
//           ),
//         )
//         .where((product) => product.id > 0)
//         .toList();
//   }

//   // ENDPOINT 2: SUBMIT BULK ENQUIRY
//   Future<BulkOrderEnquiryResponse> submitEnquiry({
//     required BulkOrderEnquiryModel enquiry,
//   }) async {
//     final response = await _client
//         .post(
//           Uri.parse(AppUrl.bulkOrderEnquiry),
//           headers: await _authHeaders,
//           body: jsonEncode(enquiry.toJson()),
//         )
//         .timeout(const Duration(seconds: 30));

//     final decoded = _decodeResponse(response.body);

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       throw _apiError(
//         decoded,
//         'Unable to submit enquiry. Please try again.',
//       );
//     }

//     if (decoded is Map<String, dynamic>) {
//       return BulkOrderEnquiryResponse.fromJson(decoded);
//     }

//     return const BulkOrderEnquiryResponse(
//       message: 'Your bulk order enquiry was submitted successfully.',
//     );
//   }
//   // ENDPOINT 3: CUSTOMER BULK ENQUIRIES
//   Future<List<MyBulkOrderEnquiryModel>> fetchMyBulkEnquiries() async {
//     final response = await _client
//         .get(
//           Uri.parse(AppUrl.myBulkOrderEnquiry),
//           headers: await _authHeaders,
//         )
//         .timeout(const Duration(seconds: 30));

//     final decoded = _decodeResponse(response.body);

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       throw _apiError(
//         decoded,
//         'Unable to load your bulk enquiries.',
//       );
//     }

//     if (decoded is! List) {
//       throw Exception(
//         'Unexpected bulk enquiries response format from server.',
//       );
//     }

//     return decoded
//         .whereType<Map>()
//         .map(
//           (item) => MyBulkOrderEnquiryModel.fromJson(
//             Map<String, dynamic>.from(item),
//           ),
//         )
//         .toList();
//   }
//   // ENDPOINT 4: ADMIN BULK ENQUIRIES
//   Future<List<AdminBulkOrderEnquiryModel>>
//       fetchAdminBulkEnquiries() async {
//     final response = await _client
//         .get(
//           Uri.parse(AppUrl.adminBulkOrderEnquiries),
//           headers: await _authHeaders,
//         )
//         .timeout(const Duration(seconds: 30));

//     final decoded = _decodeResponse(response.body);

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       throw _apiError(
//         decoded,
//         'Unable to load admin bulk enquiries.',
//       );
//     }

//     if (decoded is! List) {
//       throw Exception(
//         'Unexpected admin bulk enquiries response format.',
//       );
//     }

//     return decoded
//         .whereType<Map>()
//         .map(
//           (item) => AdminBulkOrderEnquiryModel.fromJson(
//             Map<String, dynamic>.from(item),
//           ),
//         )
//         .toList();
//   }

//   // ENDPOINT 5: ADMIN UPDATE QUOTED PRICE
//   Future<String> updateAdminBulkOrderPrice({
//     required int enquiryId,
//     required double quotedPrice,
//   }) async {
//     if (enquiryId <= 0) {
//       throw Exception('Invalid bulk enquiry ID.');
//     }

//     if (!quotedPrice.isFinite ||
//         quotedPrice <= 0 ||
//         quotedPrice > 9999999999.99) {
//       throw Exception(
//         'Enter a valid quotation amount greater than zero.',
//       );
//     }

//     final cents = quotedPrice * 100;

//     if ((cents - cents.round()).abs() > 0.000001) {
//       throw Exception(
//         'Quotation amount cannot have more than 2 decimal places.',
//       );
//     }

//     final response = await _client
//         .patch(
//           Uri.parse(AppUrl.adminBulkOrderPrice(enquiryId)),
//           headers: await _authHeaders,
//           body: jsonEncode({
//             'quoted_price': quotedPrice.toStringAsFixed(2),
//           }),
//         )
//         .timeout(const Duration(seconds: 30));

//     final decoded = _decodeResponse(response.body);

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       throw _apiError(
//         decoded,
//         'Unable to update quotation price.',
//       );
//     }

//     if (decoded is Map) {
//       return (decoded['message'] ??
//               'Quotation price updated successfully.')
//           .toString();
//     }

//     return 'Quotation price updated successfully.';
//   }
//   // ENDPOINT 6: ADMIN UPDATE NOTES
//   Future<String> updateAdminBulkOrderNotes({
//     required int enquiryId,
//     required String adminNotes,
//   }) async {
//     if (enquiryId <= 0) {
//       throw Exception('Invalid bulk enquiry ID.');
//     }

//     if (adminNotes.trim().isEmpty) {
//       throw Exception('Admin notes cannot be empty.');
//     }

//     final response = await _client
//         .patch(
//           Uri.parse(AppUrl.adminBulkOrderNotes(enquiryId)),
//           headers: await _authHeaders,
//           body: jsonEncode({
//             'admin_notes': adminNotes.trim(),
//           }),
//         )
//         .timeout(const Duration(seconds: 30));

//     final decoded = _decodeResponse(response.body);

//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       throw _apiError(
//         decoded,
//         'Unable to update admin notes.',
//       );
//     }

//     if (decoded is Map) {
//       return (decoded['message'] ??
//               'Admin notes updated successfully.')
//           .toString();
//     }

//     return 'Admin notes updated successfully.';
//   }
//   // COMMON RESPONSE HANDLING
//   dynamic _decodeResponse(String body) {
//     if (body.trim().isEmpty) {
//       return <String, dynamic>{};
//     }

//     try {
//       return jsonDecode(body);
//     } catch (_) {
//       return <String, dynamic>{'error': body};
//     }
//   }

//   List<dynamic> _extractProductList(dynamic decoded) {
//     if (decoded is List) return decoded;

//     if (decoded is Map) {
//       for (final key in ['results', 'data', 'products']) {
//         final value = decoded[key];

//         if (value is List) return value;

//         if (value is Map) {
//           for (final nestedKey in ['results', 'products']) {
//             if (value[nestedKey] is List) {
//               return value[nestedKey] as List;
//             }
//           }
//         }
//       }
//     }

//     throw Exception(
//       'Unexpected products response format from server.',
//     );
//   }

//   Exception _apiError(dynamic decoded, String fallback) {
//     if (decoded is Map) {
//       final message = decoded['error'] ??
//           decoded['detail'] ??
//           decoded['message'] ??
//           decoded['errors'];

//       if (message != null) {
//         if (message is Map || message is List) {
//           return Exception(jsonEncode(message));
//         }

//         if (message.toString().trim().isNotEmpty) {
//           return Exception(message.toString());
//         }
//       }
//     }

//     return Exception(fallback);
//   }

//   void dispose() {
//     _client.close();
//   }
// }




import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_url.dart';
import '../core/storage/localstorageconstants.dart';
import '../data/models/bulk_order_model.dart';

class BulkOrderService {
  BulkOrderService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> get _publicHeaders => const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  Future<String> get _accessToken async {
    final token = (await LocalStorage.getAccessToken())?.trim();
    if (token == null || token.isEmpty) {
      throw Exception(
        'Your login session is missing. Please log in again.',
      );
    }
    return token;
  }

  Future<Map<String, String>> get _authHeaders async {
    final token = await _accessToken;
    return {
      ..._publicHeaders,
      'Authorization': 'Bearer $token',
    };
  }

  // ENDPOINT 1: GET BULK PRODUCTS
  Future<List<BulkOrderProductModel>> fetchBulkProducts() async {
    final response = await _client
        .get(
          Uri.parse(AppUrl.products),
          headers: _publicHeaders,
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(decoded, 'Unable to load bulk products.');
    }

    final rawProducts = _extractProductList(decoded);
    return rawProducts
        .whereType<Map>()
        .map(
          (item) => BulkOrderProductModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((product) => product.id > 0)
        .toList();
  }

  // ENDPOINT 2: SUBMIT BULK ENQUIRY (same endpoint for guest and logged-in)
  Future<BulkOrderEnquiryResponse> submitEnquiry({
    required BulkOrderEnquiryModel enquiry,
    required bool isGuest,
  }) async {
    final headers = isGuest ? _publicHeaders : await _authHeaders;

    final response = await _client
        .post(
          Uri.parse(AppUrl.bulkOrderEnquiry),
          headers: headers,
          body: jsonEncode(enquiry.toJson()),
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(
        decoded,
        'Unable to submit enquiry. Please try again.',
      );
    }

    if (decoded is Map<String, dynamic>) {
      return BulkOrderEnquiryResponse.fromJson(decoded);
    }

    return const BulkOrderEnquiryResponse(
      message: 'Your bulk order enquiry was submitted successfully.',
    );
  }

  // ENDPOINT 3: CUSTOMER BULK ENQUIRIES
  Future<List<MyBulkOrderEnquiryModel>> fetchMyBulkEnquiries() async {
    final response = await _client
        .get(
          Uri.parse(AppUrl.myBulkOrderEnquiry),
          headers: await _authHeaders,
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(decoded, 'Unable to load your bulk enquiries.');
    }

    if (decoded is! List) {
      throw Exception(
        'Unexpected bulk enquiries response format from server.',
      );
    }

    return decoded
        .whereType<Map>()
        .map(
          (item) => MyBulkOrderEnquiryModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // ENDPOINT 4: ADMIN BULK ENQUIRIES
  Future<List<AdminBulkOrderEnquiryModel>> fetchAdminBulkEnquiries() async {
    final response = await _client
        .get(
          Uri.parse(AppUrl.adminBulkOrderEnquiries),
          headers: await _authHeaders,
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(decoded, 'Unable to load admin bulk enquiries.');
    }

    if (decoded is! List) {
      throw Exception('Unexpected admin bulk enquiries response format.');
    }

    return decoded
        .whereType<Map>()
        .map(
          (item) => AdminBulkOrderEnquiryModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // ENDPOINT 5: ADMIN UPDATE QUOTED PRICE
  Future<String> updateAdminBulkOrderPrice({
    required int enquiryId,
    required double quotedPrice,
  }) async {
    if (enquiryId <= 0) throw Exception('Invalid bulk enquiry ID.');
    if (!quotedPrice.isFinite ||
        quotedPrice <= 0 ||
        quotedPrice > 9999999999.99) {
      throw Exception('Enter a valid quotation amount greater than zero.');
    }

    final cents = quotedPrice * 100;
    if ((cents - cents.round()).abs() > 0.000001) {
      throw Exception(
        'Quotation amount cannot have more than 2 decimal places.',
      );
    }

    final response = await _client
        .patch(
          Uri.parse(AppUrl.adminBulkOrderPrice(enquiryId)),
          headers: await _authHeaders,
          body: jsonEncode({
            'quoted_price': quotedPrice.toStringAsFixed(2),
          }),
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(decoded, 'Unable to update quotation price.');
    }

    if (decoded is Map) {
      return (decoded['message'] ?? 'Quotation price updated successfully.')
          .toString();
    }
    return 'Quotation price updated successfully.';
  }

  // ENDPOINT 6: ADMIN UPDATE NOTES
  Future<String> updateAdminBulkOrderNotes({
    required int enquiryId,
    required String adminNotes,
  }) async {
    if (enquiryId <= 0) throw Exception('Invalid bulk enquiry ID.');
    if (adminNotes.trim().isEmpty) {
      throw Exception('Admin notes cannot be empty.');
    }

    final response = await _client
        .patch(
          Uri.parse(AppUrl.adminBulkOrderNotes(enquiryId)),
          headers: await _authHeaders,
          body: jsonEncode({'admin_notes': adminNotes.trim()}),
        )
        .timeout(const Duration(seconds: 30));

    final decoded = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _apiError(decoded, 'Unable to update admin notes.');
    }

    if (decoded is Map) {
      return (decoded['message'] ?? 'Admin notes updated successfully.')
          .toString();
    }
    return 'Admin notes updated successfully.';
  }

  // COMMON RESPONSE HANDLING
  dynamic _decodeResponse(String body) {
    if (body.trim().isEmpty) return <String, dynamic>{};
    try {
      return jsonDecode(body);
    } catch (_) {
      return <String, dynamic>{'error': body};
    }
  }

  List<dynamic> _extractProductList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map) {
      for (final key in ['results', 'data', 'products']) {
        final value = decoded[key];
        if (value is List) return value;
        if (value is Map) {
          for (final nestedKey in ['results', 'products']) {
            if (value[nestedKey] is List) return value[nestedKey] as List;
          }
        }
      }
    }
    throw Exception('Unexpected products response format from server.');
  }

  Exception _apiError(dynamic decoded, String fallback) {
    if (decoded is Map) {
      final message = decoded['error'] ??
          decoded['detail'] ??
          decoded['message'] ??
          decoded['errors'];
      if (message != null) {
        if (message is Map || message is List) {
          return Exception(jsonEncode(message));
        }
        if (message.toString().trim().isNotEmpty) {
          return Exception(message.toString());
        }
      }
    }
    return Exception(fallback);
  }

  void dispose() {
    _client.close();
  }
}
