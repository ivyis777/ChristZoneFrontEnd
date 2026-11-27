
import 'package:flutter/foundation.dart';

import '../product/product_details_page.dart';
import '/services/wishlist_service.dart';
import '../../../data/models/product_model.dart';

/// App-wide wishlist state connected to the backend.
class WishlistManager extends ChangeNotifier {
  WishlistManager._();

  static final WishlistManager instance = WishlistManager._();

  final WishlistService _service = WishlistService.instance;

  final List<ShopProduct> _items = [];

  List<ShopProduct> get items => List.unmodifiable(_items);

  int get itemCount => _items.length;

  bool isLoading = false;
  String? errorMessage;

  /// Check using both product ID and variant ID.
  bool contains(ShopProduct product) {
    if (product.productId == null) return false;

    return _items.any(
      (item) =>
          item.productId == product.productId &&
          item.variantId == product.variantId,
    );
  }

  int? _parseId(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  double? _parsePrice(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();

    return double.tryParse(
      value.toString().replaceAll(',', '').trim(),
    );
  }

  /// Convert backend wishlist entry into ShopProduct.
  ShopProduct _toShopProduct(Map<String, dynamic> entry) {
    // Authenticated response: product is nested.
    // Guest response: product fields are at the root.
    final productJson = entry['product'] is Map
        ? Map<String, dynamic>.from(entry['product'] as Map)
        : entry;

    final product = ProductModel.fromJson(productJson);

    // Variant can be null when the base product was saved.
    final variantJson = entry['variant'] is Map
        ? Map<String, dynamic>.from(entry['variant'] as Map)
        : null;

    final variantId = _parseId(variantJson?['variant_id']);
    final variantName = variantJson?['variant_name']?.toString();

    final regularPrice = _parsePrice(
      variantJson?['regular_price'],
    );

    final discountedPrice = _parsePrice(
      variantJson?['discounted_price'],
    );

    final hasVariantDiscount = regularPrice != null &&
        discountedPrice != null &&
        discountedPrice < regularPrice;

    final variantPrice = discountedPrice ?? regularPrice;

    // Prefer the selected variant's image.
    String image = product.imageUrl ?? '';

    final variantImages = variantJson?['product_images'];

    if (variantImages is List && variantImages.isNotEmpty) {
      final firstImage = variantImages.first;

      if (firstImage != null && firstImage.toString().isNotEmpty) {
        image = firstImage.toString();
      }
    }

    // Use the variant price when available.
    final price = variantPrice ?? product.displayPrice;

    return ShopProduct(
      productId: product.id,
      variantId: variantId,
      variantName: variantName,
      name: product.name,
      category: 'Category ${product.categoryId}',
      price: price.round(),
      originalPrice: hasVariantDiscount
          ? regularPrice!.round()
          : variantId == null && product.hasDiscount
              ? product.regularPrice.round()
              : null,
      image: image,
      tag: product.isFeatured ? 'FEATURED' : 'CHRIST ZONE',
      description: product.description,
      sizes: const [],
      colors: const [],
      material: 'Not specified',
      features: product.features,
      variantImages: variantName != null && image.isNotEmpty
          ? {variantName: image}
          : const {},
    );
  }

  /// GET: Load wishlist entries from backend.
  Future<void> fetchWishlist() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final entries = await _service.fetchWishlist();

      final products = entries.map(_toShopProduct).toList();

      _items
        ..clear()
        ..addAll(products);
    } catch (e) {
      errorMessage = e.toString();
      debugPrint('Wishlist Manager Fetch Error: $e');
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// POST: Add a product or selected variant.
  Future<void> add(ShopProduct product) async {
    final productId = product.productId;

    if (productId == null) {
      throw Exception(
        'Product ID is missing. Cannot add to wishlist.',
      );
    }

    if (contains(product)) return;

    await _service.addToWishlist(
      productId: productId,
      variantId: product.variantId,
    );

    _items.add(product);
    notifyListeners();
  }

  /// DELETE: Remove only the matching product or variant.
  Future<void> remove(ShopProduct product) async {
    final productId = product.productId;

    if (productId == null) {
      throw Exception(
        'Product ID is missing. Cannot remove from wishlist.',
      );
    }

    await _service.removeFromWishlist(
      productId: productId,
      variantId: product.variantId,
    );

    _items.removeWhere(
      (item) =>
          item.productId == productId &&
          item.variantId == product.variantId,
    );

    notifyListeners();
  }

  /// Add or remove depending on current state.
  Future<void> toggle(ShopProduct product) async {
    if (contains(product)) {
      await remove(product);
    } else {
      await add(product);
    }
  }

  /// Clear wishlist by deleting each entry individually.
  Future<void> clear() async {
    final products = List<ShopProduct>.from(_items);

    for (final product in products) {
      await remove(product);
    }
  }
}
