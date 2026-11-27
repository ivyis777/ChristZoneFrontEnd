
class CartModel {
  final String message;
  final int totalItems;
  final int totalQuantity;
  final double totalAmount;
  final List<CartItemModel> items;

  CartModel({
    required this.message,
    required this.totalItems,
    required this.totalQuantity,
    required this.totalAmount,
    required this.items,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return CartModel(
      message: json['message']?.toString() ?? '',
      totalItems: _toInt(json['total_items']),
      totalQuantity: _toInt(json['total_quantity']),
      totalAmount: _toDouble(json['total_amount']),
      items: rawData is List
          ? rawData
              .whereType<Map>()
              .map(
                (item) => CartItemModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
    );
  }
}

class CartItemModel {
  final int cartId;
  final int productId;
  final String productName;
  final String productSlug;

  final String? productImage;
  final List<String> productImages;
  final List<String> variantImages;

  final int? variantId;
  final String? variantName;

  final double? priceAtAdded;
  final double appliedDiscount;
  final int quantity;
  final double subtotal;

  final bool isCheckedOut;
  final bool isActive;
  final String? addedAt;
  final String? updatedAt;

  final Map<String, dynamic> productDetails;
  final Map<String, dynamic> variantDetails;

  CartItemModel({
    required this.cartId,
    required this.productId,
    required this.productName,
    required this.productSlug,
    this.productImage,
    required this.productImages,
    required this.variantImages,
    this.variantId,
    this.variantName,
    this.priceAtAdded,
    required this.appliedDiscount,
    required this.quantity,
    required this.subtotal,
    required this.isCheckedOut,
    required this.isActive,
    this.addedAt,
    this.updatedAt,
    required this.productDetails,
    required this.variantDetails,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      cartId: _toInt(json['cart_id']),
      productId: _toInt(json['store_product']),
      productName: json['store_product_name']?.toString() ?? '',
      productSlug: json['product_slug']?.toString() ?? '',

      productImage: json['product_image']?.toString(),

      productImages: _toStringList(json['product_images']),
      variantImages: _toStringList(json['variant_images']),

      variantId: _toNullableInt(json['store_product_variant']),
      variantName: json['variant_name']?.toString(),

      priceAtAdded: _toNullableDouble(json['price_at_added']),
      appliedDiscount: _toDouble(json['applied_discount']),
      quantity: _toInt(json['quantity']),
      subtotal: _toDouble(json['subtotal']),

      isCheckedOut: json['is_checked_out'] == true,
      isActive: json['is_active'] == true,

      addedAt: json['added_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),

      productDetails: _toMap(json['store_product_details']),
      variantDetails: _toMap(json['variant_details']),
    );
  }

  // Display price per unit
  double get displayPrice => priceAtAdded ?? 0.0;

  // Display line total
  double get lineTotal => subtotal;

  // First available product image
  String? get displayImage {
    if (variantImages.isNotEmpty && variantImages.first.isNotEmpty) {
      return variantImages.first;
    }

    if (productImages.isNotEmpty && productImages.first.isNotEmpty) {
      return productImages.first;
    }

    if (productImage != null && productImage!.isNotEmpty) {
      return productImage;
    }

    return null;
  }
}

// Helper functions

int _toInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _toNullableInt(dynamic value) {
  if (value == null) return null;
  return int.tryParse(value.toString());
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}

double? _toNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

List<String> _toStringList(dynamic value) {
  if (value is! List) return [];

  return value
      .map((item) {
        if (item is String) return item;
        if (item is Map) {
          return (item['image'] ??
                  item['image_url'] ??
                  item['url'] ??
                  '')
              .toString();
        }
        return '';
      })
      .where((image) => image.isNotEmpty)
      .toList();
}

Map<String, dynamic> _toMap(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return {};
}
