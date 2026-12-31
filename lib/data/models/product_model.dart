
class ProductModel {
  final int id;
  final String name;
  final int categoryId;
  final double regularPrice;
  final double? discountedPrice;
  final String description;
  final String shortDescription;
  final String? imageUrl;
  final List<String> images;
  final List<String> features;
  final bool isActive;
  final bool isFeatured;
  final bool? isBulk;
  final bool? isShop;
  final bool? isCustomizable;

  const ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.regularPrice,
    this.discountedPrice,
    required this.description,
    required this.shortDescription,
    this.imageUrl,
    this.images = const [],
    this.features = const [],
    required this.isActive,
    required this.isFeatured,
    this.isBulk,
    this.isShop,
    this.isCustomizable,
  });

  double get displayPrice => discountedPrice ?? regularPrice;

  bool get hasDiscount =>
      discountedPrice != null && discountedPrice! < regularPrice;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Product images
    final rawImages =
        json['product_images'] ?? json['images'];

    final imageList = <String>[];

    if (rawImages is List) {
      for (final item in rawImages) {
        String? url;

        if (item is String) {
          url = _stringValue(item);
        } else if (item is Map) {
          url = _stringValue(
            item['image_url'] ??
                item['image'] ??
                item['url'],
          );
        }

        if (url != null && !imageList.contains(url)) {
          imageList.add(url);
        }
      }
    }

    // Primary image
    final primaryImage = _stringValue(
      json['product_image'] ?? json['image_url'],
    );

    if (primaryImage != null &&
        !imageList.contains(primaryImage)) {
      imageList.insert(0, primaryImage);
    }

    // Product features
    final rawFeatures =
        json['product_features'] ?? json['features'];

    final featureList = rawFeatures is List
        ? rawFeatures
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList()
        : <String>[];

    return ProductModel(
      id: _toInt(
        json['storeproduct_id'] ??
            json['store_product_id'] ??
            json['product_id'] ??
            json['id'],
      ),

      name: (
        json['product_name'] ?? json['name'] ?? ''
      ).toString(),

      categoryId: _toCategoryId(
        json['store_category'],
      ),

      regularPrice: _toDouble(
        json['regular_price'] ?? json['price'],
      ),

      discountedPrice: _toNullableDouble(
        json['discounted_price'] ?? json['sale_price'],
      ),

      description: (
        json['product_description'] ??
            json['description'] ??
            ''
      ).toString(),

      shortDescription: (
        json['product_short_description'] ??
            json['short_description'] ??
            ''
      ).toString(),


      imageUrl: primaryImage ??
          (imageList.isNotEmpty ? imageList.first : null),

      images: imageList,
      features: featureList,

      isActive: _toBool(json['is_active']),

      isFeatured: _toBool(
        json['is_featured'] ?? json['featured'],
      ),

      isBulk: _toNullableBool(json['is_bulk']),
      isShop: _toNullableBool(json['is_shop']),
      isCustomizable: _toNullableBool(
        json['is_customizable'],
      ),
    );
  }

  static int _toCategoryId(dynamic value) {
    if (value is Map) {
      return _toInt(
        value['store_category_id'] ?? value['id'],
      );
    }

    return _toInt(value);
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null ||
        value.toString().trim().isEmpty) {
      return null;
    }

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString());
  }

  static String? _stringValue(dynamic value) {
    if (value == null) return null;

    final result = value.toString().trim();

    if (result.isEmpty ||
        result.toLowerCase() == 'null') {
      return null;
    }

    return result;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;

    final text = value?.toString().toLowerCase();

    return text == 'true' || text == '1';
  }

  static bool? _toNullableBool(dynamic value) {
    if (value == null) return null;
    return _toBool(value);
  }
}
