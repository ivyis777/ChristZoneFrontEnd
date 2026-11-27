
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/product_model.dart';
import '../data/models/category_model.dart';
import '../../core/constants/app_url.dart';

class ShopService {
  final http.Client _client;

  ShopService({http.Client? client})
      : _client = client ?? http.Client();

  // FETCH PRODUCTS
  Future<List<ProductModel>> fetchProducts() async {
    final uri = Uri.parse(AppUrl.products);

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to load products. Status: ${response.statusCode}',
      );
    }

    final decoded = _decodeResponse(response.body);
    final rawProducts = _extractList(
      decoded,
      keys: ['data', 'results', 'products'],
    );

    return rawProducts
        .whereType<Map>()
        .map(
          (item) => ProductModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((product) => product.isActive)
        .toList();
  }

  // FETCH CATEGORIES
  Future<List<CategoryModel>> fetchCategories() async {
    final uri = Uri.parse(AppUrl.categories);

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to load categories. Status: ${response.statusCode}',
      );
    }

    final decoded = _decodeResponse(response.body);
    final rawCategories = _extractList(
      decoded,
      keys: ['data', 'results', 'categories'],
    );

    return rawCategories
        .whereType<Map>()
        .map(
          (item) => CategoryModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((category) => category.isActive)
        .toList();
  }

  // DECODE JSON
  dynamic _decodeResponse(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw Exception('The server returned invalid JSON.');
    }
  }

  // EXTRACT LIST FROM API RESPONSE
  List<dynamic> _extractList(
    dynamic decoded, {
    required List<String> keys,
  }) {
    if (decoded is List) {
      return decoded;
    }

    if (decoded is Map) {
      dynamic data;

      for (final key in keys) {
        if (decoded.containsKey(key) && decoded[key] != null) {
          data = decoded[key];
          break;
        }
      }

      // Handle nested response objects.
      if (data is Map) {
        for (final key in keys) {
          if (data.containsKey(key) && data[key] != null) {
            data = data[key];
            break;
          }
        }
      }

      if (data is List) {
        return data;
      }
    }

    throw Exception(
      'Unexpected API response format. Expected a list.',
    );
  }

  void dispose() {
    _client.close();
  }
}
