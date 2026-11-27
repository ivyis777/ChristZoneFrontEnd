
class ProductVariantModel {
  final int variantId;
  final int productId;
  final String variantName;
  final String? variantSku;
  final double regularPrice;
  final double? discountedPrice;
  final double? productWeightKg;
  final String? productDimensionsCm;
  final List<String> productImages;
  final bool isActive;

  const ProductVariantModel({
    required this.variantId,
    required this.productId,
    required this.variantName,
    this.variantSku,
    required this.regularPrice,
    this.discountedPrice,
    this.productWeightKg,
    this.productDimensionsCm,
    this.productImages = const [],
    required this.isActive,
  });

  // Final price displayed to the customer
  double get displayPrice {
    return discountedPrice != null &&
            discountedPrice! < regularPrice
        ? discountedPrice!
        : regularPrice;
  }

  bool get hasDiscount {
    return discountedPrice != null &&
        discountedPrice! < regularPrice;
  }

  factory ProductVariantModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawImages = json['product_images'];

    final images = rawImages is List
        ? rawImages
            .map((item) => item.toString().trim())
            .where((url) => url.isNotEmpty)
            .toList()
        : <String>[];

    return ProductVariantModel(
      variantId: _toInt(json['variant_id']),
      productId: _toInt(json['storeproduct']),
      variantName: (json['variant_name'] ?? '').toString(),
      variantSku: _toNullableString(json['variant_sku']),
      regularPrice: _toDouble(json['regular_price']),
      discountedPrice: _toNullableDouble(
        json['discounted_price'],
      ),
      productWeightKg: _toNullableDouble(
        json['product_weight_kg'],
      ),
      productDimensionsCm: _toNullableString(
        json['product_dimensions_cm'],
      ),
      productImages: images,
      isActive: _toBool(json['is_active']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is String && value.trim().isEmpty) return null;
    return double.tryParse(value.toString());
  }

  static String? _toNullableString(dynamic value) {
    if (value == null) return null;

    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;

    final normalized = value?.toString().toLowerCase();
    return normalized == 'true' || normalized == '1';
  }
}
