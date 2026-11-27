
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/models/product_variant_model.dart';
import '../../core/constants/app_url.dart';

class ProductVariantService {
  final http.Client _client;

  ProductVariantService({http.Client? client})
      : _client = client ?? http.Client();

  /// Fetch all variants belonging to a particular product.
  /// GET /api/store/products/{productId}/variants/
  Future<List<ProductVariantModel>> fetchVariants(
    int productId,
  ) async {
    try {
      final url = Uri.parse(
        AppUrl.productVariants(productId),
      );

      print('Fetching product variants: $url');

      final response = await _client
          .get(
            url,
            headers: {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 20));

      print('Variant status: ${response.statusCode}');
      print('========== VARIANT API DEBUG ==========');
print('Product ID: $productId');
print('Status Code: ${response.statusCode}');
print('Raw Response: ${response.body}');
print('=======================================');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is! List) {
          throw Exception(
            'Invalid variants response: expected a list.',
          );
        }

        return decoded
            .whereType<Map<String, dynamic>>()
            .map(ProductVariantModel.fromJson)
            .where((variant) => variant.isActive)
            .toList();
      }

      throw Exception(
        'Failed to fetch variants. '
        'Status: ${response.statusCode}. '
        'Response: ${response.body}',
      );
    } catch (e) {
      throw Exception('Error fetching product variants: $e');
    }
  }

  /// Fetch one individual variant by variant ID.
  /// GET /api/store/variants/{variantId}/
  Future<ProductVariantModel> fetchVariantDetails(
    int variantId,
  ) async {
    try {
      final url = Uri.parse(
        AppUrl.variantDetails(variantId),
      );

      print('Fetching individual variant: $url');

      final response = await _client
          .get(
            url,
            headers: {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map<String, dynamic>) {
          throw Exception(
            'Invalid individual variant response.',
          );
        }

        return ProductVariantModel.fromJson(decoded);
      }

      throw Exception(
        'Failed to fetch variant details. '
        'Status: ${response.statusCode}. '
        'Response: ${response.body}',
      );
    } catch (e) {
      throw Exception('Error fetching variant details: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
