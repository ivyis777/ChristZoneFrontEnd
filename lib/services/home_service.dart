
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/models/category_model.dart';
import '../data/models/product_model.dart';
import '../data/models/promotion_model.dart';
import '../../core/constants/app_url.dart';
class HomeService {


  final http.Client _client;

  HomeService({http.Client? client})
      : _client = client ?? http.Client();

  // --------------------------------------------------
  // FETCH CATEGORIES
  // --------------------------------------------------

  Future<List<CategoryModel>> fetchCategories() async {
    final uri = Uri.parse(AppUrl.categories);

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw HomeApiException(
        'Unable to load categories. Status: ${response.statusCode}',
      );
    }

    final decoded = _decodeResponse(response.body);
    final jsonList = _extractList(decoded);

    final categories = jsonList
        .whereType<Map>()
        .map(
          (item) => CategoryModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((category) => category.isActive)
        .where((category) => !{1, 2, 3}.contains(category.id))
        .toList();

    return categories;
  }

  // --------------------------------------------------
  // FETCH FEATURED PRODUCTS
  // --------------------------------------------------

  Future<List<ProductModel>> fetchFeaturedProducts() async {
    final uri = Uri.parse(AppUrl.products);

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw HomeApiException(
        'Unable to load products. Status: ${response.statusCode}',
      );
    }

    final decoded = _decodeResponse(response.body);
    final jsonList = _extractList(decoded);

    final products = jsonList
        .whereType<Map>()
        .map(
          (item) => ProductModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((product) => product.isActive && product.isFeatured)
        .toList();

    return products;
  }

  // --------------------------------------------------
  // FETCH PROMOTIONS
  // --------------------------------------------------

  Future<List<PromotionModel>> fetchPromotions() async {
    final uri = Uri.parse(AppUrl.promotions);

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw HomeApiException(
        'Unable to load promotions. Status: ${response.statusCode}',
      );
    }

    final decoded = _decodeResponse(response.body);
    final jsonList = _extractList(decoded);

    final promotions = jsonList
        .whereType<Map>()
        .map(
          (item) => PromotionModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((promotion) => promotion.status)
        .where((promotion) => promotion.hasImage)
        .toList();

    return promotions;
  }

  // --------------------------------------------------
  // JSON RESPONSE HELPERS
  // --------------------------------------------------

  dynamic _decodeResponse(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw HomeApiException(
        'The server returned invalid JSON.',
      );
    }
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) {
      return decoded;
    }

    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'] ?? decoded['results'];

      if (data is List) {
        return data;
      }
    }

    throw HomeApiException(
      'Unexpected API response format. Expected a list of records.',
    );
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  void dispose() {
    _client.close();
  }
}

// --------------------------------------------------
// API EXCEPTION
// --------------------------------------------------

class HomeApiException implements Exception {
  final String message;

  const HomeApiException(this.message);

  @override
  String toString() => message;
}
