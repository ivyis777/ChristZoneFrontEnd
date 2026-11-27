


import 'package:get/get.dart';

import '../models/product_variant_model.dart';
  import 'package:christzone/services/product_varient_service.dart';

class ProductVariantController extends GetxController {
  final ProductVariantService _service;

  ProductVariantController({
    ProductVariantService? service,
  }) : _service = service ?? ProductVariantService();

  // Variant list
  final RxList<ProductVariantModel> variants =
      <ProductVariantModel>[].obs;

  // Selected variant
  final Rxn<ProductVariantModel> selectedVariant =
      Rxn<ProductVariantModel>();

  // Loading state
  final RxBool isLoading = false.obs;

  // Error message
  final RxString errorMessage = ''.obs;

  // Currently loaded product ID
  int? _currentProductId;

  // Convenient getters
  int? get selectedVariantId =>
      selectedVariant.value?.variantId;

  double get selectedPrice =>
      selectedVariant.value?.displayPrice ?? 0.0;

  String? get selectedVariantName =>
      selectedVariant.value?.variantName;

  List<String> get selectedImages =>
      selectedVariant.value?.productImages ?? [];

  /// Fetch variants for a particular product.
  Future<void> fetchVariants(int productId) async {
    if (isLoading.value && _currentProductId == productId) {
      return;
    }

    _currentProductId = productId;
    isLoading.value = true;
    errorMessage.value = '';

    variants.clear();
    selectedVariant.value = null;

    try {
      final result = await _service.fetchVariants(productId);
      print('========== CONTROLLER DEBUG ==========');

for (final variant in result) {
  print('Variant ID: ${variant.variantId}');
  print('Variant Name: ${variant.variantName}');
  print('Regular Price: ${variant.regularPrice}');
  print('Discounted Price: ${variant.discountedPrice}');
  print('Display Price: ${variant.displayPrice}');
}

print('======================================');

      variants.assignAll(result);

      // Automatically select the first available variant.
      if (variants.isNotEmpty) {
        selectVariant(variants.first.variantId);
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Select a variant using its variant ID.
  void selectVariant(int variantId) {
    final variant = variants.firstWhereOrNull(
      (item) => item.variantId == variantId,
    );

    if (variant != null) {
      selectedVariant.value = variant;
    }
  }

  /// Clear the selected variant.
  void clearSelection() {
    selectedVariant.value = null;
  }

  /// Retry loading variants for the current product.
  Future<void> retry() async {
    final productId = _currentProductId;

    if (productId != null) {
      await fetchVariants(productId);
    }
  }

  @override
  void onClose() {
    _service.dispose();
    super.onClose();
  }
}
