import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/models/product_variant_model.dart';
import '../../../data/controllers/product_varient_controller.dart';
import '../../../data/controllers/cart_controller.dart';
import '../widgets/footer.dart';
import '../cart/cart_screen.dart';
import '../wishlist/wishlist_page.dart';
import '../wishlist/wishlist_manager.dart';
import '../widgets/appbar.dart';
import '../shop/shop_page.dart';
import '../customized/customized_requirement_page.dart';
import '../bulkOrders/bulk_order_page.dart';

class ShopProduct {
  const ShopProduct({
    
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    required this.tag,
    required this.description,
    required this.sizes,
    required this.colors,
    required this.material,
    required this.features,
    this.originalPrice,
    this.productId,
    this.variantId,
    this.variantName,
    this.variantImages = const {},
  });

  final String name;
  final String category;
  final int price;
  final int? originalPrice;
  final String image;
  final String tag;
  final String description;
  final List<String> sizes;
  final List<String> colors;
  final String material;
  final List<String> features;
  final int? variantId;
  final String? variantName;
  final int? productId;
  final Map<String, String> variantImages;
}

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({
    super.key,
    required this.product,
    this.allProducts = const [],
  });

  final ProductModel product;
  final List<ProductModel> allProducts;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  static const Color burgundy = Color(0xFF50172D);
  static const Color deepBurgundy = Color(0xFF32101F);
  static const Color gold = Color(0xFFC9A15B);
  static const Color cream = Color(0xFFFCF9F5);
  static const Color softCream = Color(0xFFF2E8DF);
  static const Color muted = Color(0xFF81777B);

  late final ProductVariantController variantController;
  int quantity = 1;
  int _selectedImageIndex = 0;
  bool isWishlisted = false;
  bool isAddingToCart = false;

  String get _controllerTag => 'product_variants_${widget.product.id}';

  @override
  void initState() {
    super.initState();
    variantController = Get.put(ProductVariantController(), tag: _controllerTag);
    WishlistManager.instance.addListener(_onWishlistChanged);
    isWishlisted = WishlistManager.instance.contains(_legacyProduct());
    variantController.fetchVariants(widget.product.id);
  }

  @override
  void dispose() {
    WishlistManager.instance.removeListener(_onWishlistChanged);
    Get.delete<ProductVariantController>(tag: _controllerTag);
    super.dispose();
  }

  void _onWishlistChanged() {
    if (!mounted) return;
    setState(() {
      isWishlisted = WishlistManager.instance.contains(_legacyProduct());
    });
  }

  ShopProduct _legacyProduct({ProductVariantModel? variant}) {
    final product = widget.product;
    final variantImage = variant?.productImages.isNotEmpty == true
        ? variant!.productImages.first
        : null;

    return ShopProduct(
      productId: product.id,
      name: product.name,
      category: 'Category ${product.categoryId}',
      price: (variant?.displayPrice ?? product.displayPrice).round(),
      originalPrice: variant != null
          ? (variant.hasDiscount ? variant.regularPrice.round() : null)
          : (product.hasDiscount ? product.regularPrice.round() : null),
      image: variantImage ?? (_baseImages.isNotEmpty ? _baseImages.first : ''),
      tag: product.isFeatured ? 'FEATURED' : 'CHRIST ZONE',
      description: product.description,
      sizes: const [],
      colors: const [],
      material: 'Not specified',
      features: product.features,
      variantId: variant?.variantId,
      variantImages: variantImage != null
          ? {variant!.variantName: variantImage}
          : const {},
    );
  }

  List<String> get _baseImages {
    final images = <String>[];
    if (widget.product.imageUrl != null && widget.product.imageUrl!.isNotEmpty) {
      images.add(widget.product.imageUrl!);
    }
    for (final image in widget.product.images) {
      if (image.isNotEmpty && !images.contains(image)) images.add(image);
    }
    return images;
  }

  List<String> _currentImages(ProductVariantModel? variant) {
    if (variant != null && variant.productImages.isNotEmpty) {
      return variant.productImages;
    }
    return _baseImages;
  }

  String _money(double amount) => '₹${amount.toStringAsFixed(0)}';

void _message(String message, {bool success = false}) {
  if (!mounted) return;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                color: success
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFF9D3030),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
        padding: EdgeInsets.zero,
      ),
    );
}
  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 820;

    return Scaffold(
      backgroundColor: cream,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ChristZoneAppBar(
              activePage: 'Shop',
              onHomeTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
              onShopTap: () => Navigator.pop(context),
              onCartTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              ),
              onWishlistTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistPage()),
              ),
              onSearchSubmitted: (query) {
                final value = query.trim();
                if (value.isEmpty) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ShopPage(initialSearch: value)),
                );
              },
              onBulkOrdersTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ChristZoneBulkOrdersPage(),
                  ),
                );
              },
              onAboutUsTap: () => _message('About Us page will be connected later.'),
              onContactUsTap: () => _message('Contact Us page will be connected later.'),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1340),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 18 : 52,
                    vertical: compact ? 22 : 32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _breadcrumb(),
                      const SizedBox(height: 24),
                      compact
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _imageGallery(),
                                const SizedBox(height: 28),
                                _productInformation(),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 11, child: _imageGallery()),
                                const SizedBox(width: 54),
                                Expanded(flex: 9, child: _productInformation()),
                              ],
                            ),
                      const SizedBox(height: 42),
                      _trustPanel(compact),
                      const SizedBox(height: 42),
                      _featuresPanel(compact),
                      const SizedBox(height: 48),
                      _relatedProductsSection(compact),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ChristZoneFooter(
              onLinkTap: (label) => _message('$label page will be connected later.'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _breadcrumb() {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Text('Shop', style: TextStyle(color: muted, fontSize: 12)),
        ),
        const Icon(Icons.chevron_right_rounded, color: gold, size: 18),
        Expanded(
          child: Text(
            widget.product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: burgundy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _imageGallery() {
    return Obx(() {
      final selected = variantController.selectedVariant.value;
      final images = _currentImages(selected);
      if (_selectedImageIndex >= images.length) {
        _selectedImageIndex = 0;
      }
      final currentImage =
          images.isNotEmpty ? images[_selectedImageIndex] : null;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.08,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF8F1EA), Color(0xFFECE0D6)],
                ),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: const Color(0xFFE8DCD2)),
                boxShadow: [
                  BoxShadow(
                    color: burgundy.withOpacity(.09),
                    blurRadius: 26,
                    offset: const Offset(0, 13),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Positioned(
                      top: -48,
                      right: -40,
                      child: Container(
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(.25),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: currentImage == null
                            ? const Icon(
                                Icons.image_not_supported_outlined,
                                size: 72,
                                color: gold,
                              )
                            : Tooltip(
                                message: 'Click to view and zoom',
                                child: InkWell(
                                  onTap: () => _openImageViewer(
                                    images,
                                    _selectedImageIndex,
                                  ),
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.zoomIn,
                                    child: AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 450),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      transitionBuilder: (child, animation) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: ScaleTransition(
                                            scale: Tween<double>(
                                              begin: .96,
                                              end: 1,
                                            ).animate(animation),
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: Image.network(
                                        currentImage,
                                        key: ValueKey(currentImage),
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => const Icon(
                                          Icons.image_not_supported_outlined,
                                          size: 72,
                                          color: gold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      top: 18,
                      left: 18,
                      child: _tagPill(widget.product.isFeatured ? 'FEATURED' : 'CHRIST ZONE'),
                    ),
                    Positioned(
                      top: 15,
                      right: 15,
                      child: Material(
                        color: Colors.white.withOpacity(.94),
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Add to wishlist',
                          onPressed: _toggleWishlist,
                          icon: Icon(
                            isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: isWishlisted ? Colors.redAccent : burgundy,
                          ),
                        ),
                      ),
                    ),
                    if (selected != null)
                      Positioned(
                        left: 18,
                        bottom: 18,
                        child: _tagPill(selected.variantName, light: true),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (images.length > 1)
            SizedBox(
              height: 75,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, index) => _thumbnail(
                  images[index],
                  isSelected: index == _selectedImageIndex,
                  onTap: () => setState(() => _selectedImageIndex = index),
                ),
              ),
            )
          else if (selected != null)
            Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFE8DCD2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_rounded, color: gold, size: 18),
                  const SizedBox(width: 9),
                  Text(
                    selected.variantName,
                    style: const TextStyle(
                      color: burgundy,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 11),
          const Text(
            'Product appearance may vary slightly depending on lighting and screen settings.',
            style: TextStyle(color: muted, fontSize: 10, height: 1.5),
          ),
        ],
      );
    });
  }

  Widget _thumbnail(
    String image, {
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 72,
      height: 72,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: softCream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? burgundy : gold.withOpacity(.65),
          width: isSelected ? 2 : 1.2,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: burgundy.withOpacity(.12),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.network(
              image,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_outlined, color: gold),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openImageViewer(
    List<String> images,
    int initialIndex,
  ) async {
    if (images.isEmpty) return;

    final transformController = TransformationController();
    var activeIndex = initialIndex;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(.88),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void changePage(int nextIndex) {
              if (nextIndex < 0 || nextIndex >= images.length) return;
              setDialogState(() => activeIndex = nextIndex);
              transformController.value = Matrix4.identity();
            }

            void zoom(double factor) {
              final next = transformController.value.clone()..scale(factor);
              transformController.value = next;
            }

            return Dialog(
              insetPadding: const EdgeInsets.all(14),
              backgroundColor: const Color(0xFF1D1016),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SizedBox(
                width: 1100,
                height: MediaQuery.sizeOf(context).height * .88,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.zoom_in_rounded,
                            color: Color(0xFFE8D2A5),
                          ),
                          const SizedBox(width: 9),
                          const Expanded(
                            child: Text(
                              'PRODUCT IMAGE',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Text(
                            '${activeIndex + 1} / ${images.length}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            tooltip: 'Zoom out',
                            onPressed: () => zoom(.8),
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Reset zoom',
                            onPressed: () {
                              transformController.value = Matrix4.identity();
                            },
                            icon: const Icon(
                              Icons.center_focus_strong,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Zoom in',
                            onPressed: () => zoom(1.25),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Colors.white24),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: InteractiveViewer(
                              transformationController: transformController,
                              minScale: 1,
                              maxScale: 5,
                              panEnabled: true,
                              scaleEnabled: true,
                              boundaryMargin: const EdgeInsets.all(80),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                switchInCurve: Curves.easeOutCubic,
                                child: Image.network(
                                  images[activeIndex],
                                  key: ValueKey(images[activeIndex]),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.broken_image_outlined,
                                    color: Colors.white70,
                                    size: 64,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (images.length > 1) ...[
                            Positioned(
                              left: 12,
                              child: _viewerArrow(
                                icon: Icons.chevron_left_rounded,
                                onTap: () => changePage(activeIndex - 1),
                              ),
                            ),
                            Positioned(
                              right: 12,
                              child: _viewerArrow(
                                icon: Icons.chevron_right_rounded,
                                onTap: () => changePage(activeIndex + 1),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (images.length > 1)
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          scrollDirection: Axis.horizontal,
                          itemCount: images.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final selected = index == activeIndex;
                            return GestureDetector(
                              onTap: () => changePage(index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 62,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFE8D2A5)
                                        : Colors.white24,
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: Image.network(
                                  images[index],
                                  fit: BoxFit.contain,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12, top: 2),
                      child: Text(
                        'Pinch to zoom on touch screens • Use the zoom controls',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    transformController.dispose();
  }

  Widget _viewerArrow({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withOpacity(.45),
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 30),
      ),
    );
  }

  Widget _tagPill(String text, {bool light = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: light ? Colors.white.withOpacity(.92) : burgundy,
        borderRadius: BorderRadius.circular(30),
        border: light ? Border.all(color: gold.withOpacity(.6)) : null,
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: light ? burgundy : Colors.white,
          fontSize: 9,
          letterSpacing: 1,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _productInformation() {
    final product = widget.product;

    return Obx(() {
      final variants = variantController.variants;
      final selected = variantController.selectedVariant.value;
      final price = selected?.displayPrice ?? product.displayPrice;
      final originalPrice = selected?.regularPrice ?? product.regularPrice;
      final hasDiscount = selected?.hasDiscount ?? product.hasDiscount;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tagPill(product.isFeatured ? 'FEATURED PRODUCT' : 'CHRIST ZONE', light: true),
          const SizedBox(height: 15),
          // Text(
          //   product.name,
          //   style: const TextStyle(
          //     color: deepBurgundy,
          //     fontSize: 32,
          //     height: 1.13,
          //     fontWeight: FontWeight.w900,
          //     letterSpacing: -.5,
          //   ),
          // ),
          // const SizedBox(height: 13),


          Text(
  product.name,
  style: const TextStyle(
    color: deepBurgundy,
    fontSize: 32,
    height: 1.13,
    fontWeight: FontWeight.w900,
    letterSpacing: -.5,
  ),
),

const SizedBox(height: 8),

const Text(
  'Bible Verse',
  style: TextStyle(
    color: burgundy,
    fontSize: 13,
    fontWeight: FontWeight.w700,
  ),
),

const SizedBox(height: 13),
        
if (product.isCustomizable == true)
  const Text(
    'PRICE WILL BE CONFIRMED AFTER NEGOTIATION',
    style: TextStyle(
      color: gold,
      fontSize: 12,
      fontWeight: FontWeight.w800,
      letterSpacing: .5,
    ),
  )
else
  Row(
    children: [
      Text(
        _money(price),
        style: const TextStyle(
          color: burgundy,
          fontSize: 28,
          fontWeight: FontWeight.w900,
        ),
      ),
      if (hasDiscount) ...[
        const SizedBox(width: 11),
        Text(
          _money(originalPrice),
          style: const TextStyle(
            color: muted,
            fontSize: 15,
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ],
    ],
  ),

          const SizedBox(height: 19),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [gold.withOpacity(.8), gold.withOpacity(.08)]),
            ),
          ),
          const SizedBox(height: 19),
          Text(
            product.shortDescription.isNotEmpty ? product.shortDescription : product.description,
            style: const TextStyle(color: muted, fontSize: 13, height: 1.85),
          ),
          const SizedBox(height: 26),

          if (product.isCustomizable != true) ...[
            _sectionTitle('AVAILABLE VARIANTS', 'Choose your variant'),
            const SizedBox(height: 13),
            if (variantController.isLoading.value)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: burgundy),
                ),
              )
            else if (variantController.errorMessage.isNotEmpty)
              _errorWidget()
            else if (variants.isEmpty)
              const Text(
                'No variants are currently available.',
                style: TextStyle(color: muted, fontSize: 12),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 11,
                children: variants.map((variant) {
                  final isSelected = selected?.variantId == variant.variantId;
                  return InkWell(
                    onTap: () {
                       setState(() => _selectedImageIndex = 0);
                       variantController.selectVariant(variant.variantId);
                     },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: isSelected ? burgundy : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? gold : const Color(0xFFE3D6CC),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected) ...[
                            const Icon(Icons.check_circle_rounded, color: gold, size: 15),
                            const SizedBox(width: 7),
                          ],
                          Text(
                            variant.variantName,
                            style: TextStyle(
                              color: isSelected ? Colors.white : burgundy,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            if (selected != null) ...[
              const SizedBox(height: 12),
              Text(
                'Selected: ${selected.variantName}',
                style: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 25),
            _sectionTitle('QUANTITY', 'Choose quantity'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: const Color(0xFFE8DCD2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: quantity > 1 ? () => setState(() => quantity--) : null,
                    icon: const Icon(Icons.remove_rounded, size: 17),
                    color: burgundy,
                  ),
                  SizedBox(
                    width: 30,
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: burgundy, fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => quantity++),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    color: burgundy,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: product.isCustomizable == true
                        ? _openCustomizationEnquiry
                        : (selected == null || isAddingToCart
                            ? null
                            : () => _addToCart(selected)),
                    icon: isAddingToCart
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            product.isCustomizable == true
                                ? Icons.edit_note_rounded
                                : Icons.shopping_bag_outlined,
                            size: 20,
                          ),
                    label: Text(
                      product.isCustomizable == true
                          ? 'SUBMIT YOUR REQUIREMENTS'
                          : (isAddingToCart ? 'ADDING...' : 'ADD TO BAG'),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: burgundy,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: muted,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .6,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              SizedBox(
                height: 56,
                width: 58,
                child: OutlinedButton(
                  onPressed: _toggleWishlist,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: burgundy,
                    side: const BorderSide(color: gold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Icon(
                    isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isWishlisted ? Colors.redAccent : burgundy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          _detailLine(
            Icons.local_shipping_outlined,
            'Delivery',
            'Delivery options will be available at checkout.',
          ),
          const SizedBox(height: 14),
          _detailLine(
            Icons.verified_outlined,
            'Quality',
            'Product information is loaded from the catalogue.',
          ),
          const SizedBox(height: 14),
          _detailLine(
            Icons.assignment_return_outlined,
            'Returns',
            'Return and exchange policy will be connected later.',
          ),
        ],
      );
    });
  }

  Widget _errorWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          variantController.errorMessage.value,
          style: const TextStyle(color: Colors.red, fontSize: 12),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: variantController.retry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    );
  }

  void _openCustomizationEnquiry() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomizedRequirementPage(
          productId: widget.product.id,
          productName: widget.product.name,
        ),
      ),
    );
  }
  
Future<void> _addToCart(ProductVariantModel selected) async {
  if (isAddingToCart) return;

  setState(() => isAddingToCart = true);

  final success = await CartController.instance.addToCart(
    productId: widget.product.id,
    variantId: selected.variantId,
    quantity: quantity,
  );

  if (!mounted) return;

  setState(() => isAddingToCart = false);

  if (!success) {
    final error = CartController.instance.errorMessage ??
        'Unable to add this product to your bag. Please try again.';
    _message(error);
    return;
  }

  _message(
    '${widget.product.name} (${selected.variantName}) added to your bag.',
    success: true,
  );

  // Stay on the Product Details page.
}

 
Future<void> _toggleWishlist() async {
  final selected = variantController.selectedVariant.value;
  final product = _legacyProduct(variant: selected);

  try {
    // Wait for the backend API response.
    await WishlistManager.instance.toggle(product);

    if (!mounted) return;

    // Update heart icon only after successful API response.
    setState(() {
      isWishlisted = WishlistManager.instance.contains(product);
    });

    _message(
      isWishlisted
          ? '${widget.product.name} added to wishlist.'
          : '${widget.product.name} removed from wishlist.',
      success: true,
    );
  } catch (e) {
    if (!mounted) return;

    _message('Wishlist update failed. Please try again.');
    debugPrint('Wishlist Toggle Error: $e');
  }
}


  Widget _sectionTitle(String eyebrow, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: gold,
            fontSize: 9,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: const TextStyle(color: burgundy, fontSize: 15, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  Widget _detailLine(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: softCream, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: gold, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: burgundy, fontSize: 11, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(color: muted, fontSize: 10, height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _trustPanel(bool compact) {
    final items = [
      _trustItem(Icons.workspace_premium_outlined, 'Curated quality', 'Thoughtful product selection'),
      _trustItem(Icons.favorite_border_rounded, 'Made with meaning', 'Faith-inspired collections'),
      _trustItem(Icons.support_agent_rounded, 'Customer care', 'We are here to help'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE9DDD3)),
      ),
      child: compact
          ? Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  items[i],
                  if (i != items.length - 1)
                    const Divider(height: 22, color: Color(0xFFEFE5DD)),
                ],
              ],
            )
          : Row(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  Expanded(child: items[i]),
                  if (i != items.length - 1)
                    Container(
                      height: 38,
                      width: 1,
                      color: const Color(0xFFEFE5DD),
                      margin: const EdgeInsets.symmetric(horizontal: 15),
                    ),
                ],
              ],
            ),
    );
  }

  Widget _trustItem(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, color: gold, size: 23),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: burgundy, fontSize: 11, fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(color: muted, fontSize: 9)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _featuresPanel(bool compact) {
    final features = widget.product.features;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 20 : 28),
      decoration: BoxDecoration(
        color: const Color(0xFFF4ECE5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8D9CD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PRODUCT DETAILS',
            style: TextStyle(
              color: gold,
              fontSize: 9,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'The details that matter',
            style: TextStyle(color: burgundy, fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 22),
          const Text(
            'FEATURES',
            style: TextStyle(
              color: burgundy,
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 13),
          if (features.isEmpty)
            const Text(
              'No additional features available.',
              style: TextStyle(color: muted, fontSize: 11),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: features.map((feature) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: const Color(0xFFE7D9CE)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, color: gold, size: 14),
                      const SizedBox(width: 7),
                      Text(
                        feature,
                        style: const TextStyle(color: burgundy, fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }



List<ProductModel> _getRelatedProducts() {
  final current = widget.product;

  final related = widget.allProducts.where((product) {
    return product.isActive &&
        product.isShop == true &&
        product.id != current.id &&
        product.categoryId == current.categoryId;
  }).toList();

  return related.take(4).toList();
   }


   Widget _relatedProductsSection(bool compact) {
    final related = _getRelatedProducts();
    if (related.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1100 ? 4 : (width >= 700 ? 3 : 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('DISCOVER MORE', 'You May Also Like'),
        const SizedBox(height: 7),
        const Text(
          'Explore more pieces from the CHRIST ZONE collection.',
          style: TextStyle(color: muted, fontSize: 11, height: 1.5),
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: related.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            childAspectRatio: compact ? .66 : .72,
          ),
          itemBuilder: (context, index) => _relatedProductCard(related[index]),
        ),
      ],
    );
   }

   Widget _relatedProductCard(ProductModel product) {
    final image = product.imageUrl;
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsPage(
              product: product,
              allProducts: widget.allProducts,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(17),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE9DDD3)),
          boxShadow: [
            BoxShadow(
              color: burgundy.withOpacity(.045),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color(0xFFF5EEE8),
                padding: const EdgeInsets.all(12),
                child: image == null || image.isEmpty
                    ? const Icon(Icons.image_not_supported_outlined, color: gold, size: 38)
                    : Image.network(
                        image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_not_supported_outlined,
                          color: gold,
                          size: 38,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: deepBurgundy,
                      fontSize: 12,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                 
          if (product.isCustomizable == true)
           const Text(
          'PRICE AFTER QUOTATION',
         style: TextStyle(
           color: gold,
           fontSize: 10,
           fontWeight: FontWeight.w800,
            ),
          )
       else
      Row(
       children: [
      Flexible(
        child: Text(
          _money(product.displayPrice),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: burgundy,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      if (product.hasDiscount) ...[
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            _money(product.regularPrice),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 10,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ),
      ],
    ],
   ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../../../data/models/product_model.dart';
// import '../../../data/models/product_variant_model.dart';
// import '../../../data/controllers/product_varient_controller.dart';
// import '../../../data/controllers/cart_controller.dart';
// import '../../../data/controllers/login_controller.dart';
// import '../widgets/footer.dart';
// import '../cart/cart_screen.dart';
// import '../cart/cart_manager.dart';
// import '../wishlist/wishlist_page.dart';
// import '../wishlist/wishlist_manager.dart';
// import '../widgets/appbar.dart';
// import '../shop/shop_page.dart';
// import '../customized/customized_requirement_page.dart';
// import '../bulkOrders/bulk_order_page.dart' show ChristZoneBulkOrdersPage;

// class ShopProduct {
//   const ShopProduct({
    
//     required this.name,
//     required this.category,
//     required this.price,
//     required this.image,
//     required this.tag,
//     required this.description,
//     required this.sizes,
//     required this.colors,
//     required this.material,
//     required this.features,
//     this.originalPrice,
//     this.productId,
//     this.variantId,
//     this.variantName,
//     this.variantImages = const {},
//   });

//   final String name;
//   final String category;
//   final int price;
//   final int? originalPrice;
//   final String image;
//   final String tag;
//   final String description;
//   final List<String> sizes;
//   final List<String> colors;
//   final String material;
//   final List<String> features;
//   final int? variantId;
//   final String? variantName;
//   final int? productId;
//   final Map<String, String> variantImages;
// }

// class ProductDetailsPage extends StatefulWidget {
//   const ProductDetailsPage({
//     super.key,
//     required this.product,
//     this.allProducts = const [],
//   });

//   final ProductModel product;
//   final List<ProductModel> allProducts;

//   @override
//   State<ProductDetailsPage> createState() => _ProductDetailsPageState();
// }

// class _ProductDetailsPageState extends State<ProductDetailsPage> {
//   static const Color burgundy = Color(0xFF50172D);
//   static const Color deepBurgundy = Color(0xFF32101F);
//   static const Color gold = Color(0xFFC9A15B);
//   static const Color cream = Color(0xFFFCF9F5);
//   static const Color softCream = Color(0xFFF2E8DF);
//   static const Color muted = Color(0xFF81777B);

//   late final ProductVariantController variantController;
//   int quantity = 1;
//   int _selectedImageIndex = 0;
//   bool isWishlisted = false;
//   bool isAddingToCart = false;

//   String get _controllerTag => 'product_variants_${widget.product.id}';

//   @override
//   void initState() {
//     super.initState();
//     variantController = Get.put(ProductVariantController(), tag: _controllerTag);
//     WishlistManager.instance.addListener(_onWishlistChanged);
//     isWishlisted = WishlistManager.instance.contains(_legacyProduct());
//     variantController.fetchVariants(widget.product.id);
//   }

//   @override
//   void dispose() {
//     WishlistManager.instance.removeListener(_onWishlistChanged);
//     Get.delete<ProductVariantController>(tag: _controllerTag);
//     super.dispose();
//   }

//   void _onWishlistChanged() {
//     if (!mounted) return;
//     setState(() {
//       isWishlisted = WishlistManager.instance.contains(_legacyProduct());
//     });
//   }

//   ShopProduct _legacyProduct({ProductVariantModel? variant}) {
//     final product = widget.product;
//     final variantImage = variant?.productImages.isNotEmpty == true
//         ? variant!.productImages.first
//         : null;

//     return ShopProduct(
//       productId: product.id,
//       name: product.name,
//       category: 'Category ${product.categoryId}',
//       price: (variant?.displayPrice ?? product.displayPrice).round(),
//       originalPrice: variant != null
//           ? (variant.hasDiscount ? variant.regularPrice.round() : null)
//           : (product.hasDiscount ? product.regularPrice.round() : null),
//       image: variantImage ?? (_baseImages.isNotEmpty ? _baseImages.first : ''),
//       tag: product.isFeatured ? 'FEATURED' : 'CHRIST ZONE',
//       description: product.description,
//       sizes: const [],
//       colors: const [],
//       material: 'Not specified',
//       features: product.features,
//       variantId: variant?.variantId,
//       variantImages: variantImage != null
//           ? {variant!.variantName: variantImage}
//           : const {},
//     );
//   }

//   List<String> get _baseImages {
//     final images = <String>[];
//     if (widget.product.imageUrl != null && widget.product.imageUrl!.isNotEmpty) {
//       images.add(widget.product.imageUrl!);
//     }
//     for (final image in widget.product.images) {
//       if (image.isNotEmpty && !images.contains(image)) images.add(image);
//     }
//     return images;
//   }

//   List<String> _currentImages(ProductVariantModel? variant) {
//     if (variant != null && variant.productImages.isNotEmpty) {
//       return variant.productImages;
//     }
//     return _baseImages;
//   }

//   String _money(double amount) => '₹${amount.toStringAsFixed(0)}';

//   void _message(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: deepBurgundy,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final compact = MediaQuery.sizeOf(context).width < 820;

//     return Scaffold(
//       backgroundColor: cream,
//       body: CustomScrollView(
//         slivers: [
//           SliverToBoxAdapter(
//             child: ChristZoneAppBar(
//               activePage: 'Shop',
//               onHomeTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
//               onShopTap: () => Navigator.pop(context),
//               onCartTap: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => const CartScreen()),
//               ),
//               onWishlistTap: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => const WishlistPage()),
//               ),
//               onSearchSubmitted: (query) {
//                 final value = query.trim();
//                 if (value.isEmpty) return;
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => ShopPage(initialSearch: value)),
//                 );
//               },
//               onBulkOrdersTap: () {
//                 Navigator.of(context).push(
//                   MaterialPageRoute<void>(
//                     builder: (_) => const ChristZoneBulkOrdersPage(),
//                   ),
//                 );
//               },
//               onAboutUsTap: () => _message('About Us page will be connected later.'),
//               onContactUsTap: () => _message('Contact Us page will be connected later.'),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Center(
//               child: ConstrainedBox(
//                 constraints: const BoxConstraints(maxWidth: 1340),
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: compact ? 18 : 52,
//                     vertical: compact ? 22 : 32,
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _breadcrumb(),
//                       const SizedBox(height: 24),
//                       compact
//                           ? Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 _imageGallery(),
//                                 const SizedBox(height: 28),
//                                 _productInformation(),
//                               ],
//                             )
//                           : Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Expanded(flex: 11, child: _imageGallery()),
//                                 const SizedBox(width: 54),
//                                 Expanded(flex: 9, child: _productInformation()),
//                               ],
//                             ),
//                       const SizedBox(height: 42),
//                       _trustPanel(compact),
//                       const SizedBox(height: 42),
//                       _featuresPanel(compact),
//                       const SizedBox(height: 48),
//                       _relatedProductsSection(compact),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: ChristZoneFooter(
//               onLinkTap: (label) => _message('$label page will be connected later.'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _breadcrumb() {
//     return Row(
//       children: [
//         InkWell(
//           onTap: () => Navigator.pop(context),
//           child: const Text('Shop', style: TextStyle(color: muted, fontSize: 12)),
//         ),
//         const Icon(Icons.chevron_right_rounded, color: gold, size: 18),
//         Expanded(
//           child: Text(
//             widget.product.name,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(
//               color: burgundy,
//               fontSize: 12,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _imageGallery() {
//     return Obx(() {
//       final selected = variantController.selectedVariant.value;
//       final images = _currentImages(selected);
//       if (_selectedImageIndex >= images.length) {
//         _selectedImageIndex = 0;
//       }
//       final currentImage =
//           images.isNotEmpty ? images[_selectedImageIndex] : null;

//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           AspectRatio(
//             aspectRatio: 1.08,
//             child: Container(
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [Color(0xFFF8F1EA), Color(0xFFECE0D6)],
//                 ),
//                 borderRadius: BorderRadius.circular(25),
//                 border: Border.all(color: const Color(0xFFE8DCD2)),
//                 boxShadow: [
//                   BoxShadow(
//                     color: burgundy.withOpacity(.09),
//                     blurRadius: 26,
//                     offset: const Offset(0, 13),
//                   ),
//                 ],
//               ),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(24),
//                 child: Stack(
//                   children: [
//                     Positioned(
//                       top: -48,
//                       right: -40,
//                       child: Container(
//                         width: 190,
//                         height: 190,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: Colors.white.withOpacity(.25),
//                         ),
//                       ),
//                     ),
//                     Positioned.fill(
//                       child: Padding(
//                         padding: const EdgeInsets.all(28),
//                         child: currentImage == null
//                             ? const Icon(
//                                 Icons.image_not_supported_outlined,
//                                 size: 72,
//                                 color: gold,
//                               )
//                             : Tooltip(
//                                 message: 'Click to view and zoom',
//                                 child: InkWell(
//                                   onTap: () => _openImageViewer(
//                                     images,
//                                     _selectedImageIndex,
//                                   ),
//                                   child: MouseRegion(
//                                     cursor: SystemMouseCursors.zoomIn,
//                                     child: AnimatedSwitcher(
//                                       duration: const Duration(milliseconds: 450),
//                                       switchInCurve: Curves.easeOutCubic,
//                                       switchOutCurve: Curves.easeInCubic,
//                                       transitionBuilder: (child, animation) {
//                                         return FadeTransition(
//                                           opacity: animation,
//                                           child: ScaleTransition(
//                                             scale: Tween<double>(
//                                               begin: .96,
//                                               end: 1,
//                                             ).animate(animation),
//                                             child: child,
//                                           ),
//                                         );
//                                       },
//                                       child: Image.network(
//                                         currentImage,
//                                         key: ValueKey(currentImage),
//                                         fit: BoxFit.contain,
//                                         errorBuilder: (_, __, ___) => const Icon(
//                                           Icons.image_not_supported_outlined,
//                                           size: 72,
//                                           color: gold,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                       ),
//                     ),
//                     Positioned(
//                       top: 18,
//                       left: 18,
//                       child: _tagPill(widget.product.isFeatured ? 'FEATURED' : 'CHRIST ZONE'),
//                     ),
//                     Positioned(
//                       top: 15,
//                       right: 15,
//                       child: Material(
//                         color: Colors.white.withOpacity(.94),
//                         shape: const CircleBorder(),
//                         child: IconButton(
//                           tooltip: 'Add to wishlist',
//                           onPressed: _toggleWishlist,
//                           icon: Icon(
//                             isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
//                             color: isWishlisted ? Colors.redAccent : burgundy,
//                           ),
//                         ),
//                       ),
//                     ),
//                     if (selected != null)
//                       Positioned(
//                         left: 18,
//                         bottom: 18,
//                         child: _tagPill(selected.variantName, light: true),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 14),
//           if (images.length > 1)
//             SizedBox(
//               height: 75,
//               child: ListView.separated(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: images.length,
//                 separatorBuilder: (_, __) => const SizedBox(width: 10),
//                 itemBuilder: (_, index) => _thumbnail(
//                   images[index],
//                   isSelected: index == _selectedImageIndex,
//                   onTap: () => setState(() => _selectedImageIndex = index),
//                 ),
//               ),
//             )
//           else if (selected != null)
//             Container(
//               height: 66,
//               padding: const EdgeInsets.symmetric(horizontal: 15),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: const Color(0xFFE8DCD2)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(Icons.check_circle_rounded, color: gold, size: 18),
//                   const SizedBox(width: 9),
//                   Text(
//                     selected.variantName,
//                     style: const TextStyle(
//                       color: burgundy,
//                       fontSize: 11,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           const SizedBox(height: 11),
//           const Text(
//             'Product appearance may vary slightly depending on lighting and screen settings.',
//             style: TextStyle(color: muted, fontSize: 10, height: 1.5),
//           ),
//         ],
//       );
//     });
//   }

//   Widget _thumbnail(
//     String image, {
//     required bool isSelected,
//     required VoidCallback onTap,
//   }) {
//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 220),
//       width: 72,
//       height: 72,
//       padding: const EdgeInsets.all(5),
//       decoration: BoxDecoration(
//         color: softCream,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isSelected ? burgundy : gold.withOpacity(.65),
//           width: isSelected ? 2 : 1.2,
//         ),
//         boxShadow: isSelected
//             ? [
//                 BoxShadow(
//                   color: burgundy.withOpacity(.12),
//                   blurRadius: 10,
//                   offset: const Offset(0, 3),
//                 ),
//               ]
//             : null,
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(10),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(9),
//             child: Image.network(
//               image,
//               fit: BoxFit.contain,
//               errorBuilder: (_, __, ___) =>
//                   const Icon(Icons.image_outlined, color: gold),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _openImageViewer(
//     List<String> images,
//     int initialIndex,
//   ) async {
//     if (images.isEmpty) return;

//     final transformController = TransformationController();
//     var activeIndex = initialIndex;

//     await showDialog<void>(
//       context: context,
//       barrierColor: Colors.black.withOpacity(.88),
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             void changePage(int nextIndex) {
//               if (nextIndex < 0 || nextIndex >= images.length) return;
//               setDialogState(() => activeIndex = nextIndex);
//               transformController.value = Matrix4.identity();
//             }

//             void zoom(double factor) {
//               final next = transformController.value.clone()..scale(factor);
//               transformController.value = next;
//             }

//             return Dialog(
//               insetPadding: const EdgeInsets.all(14),
//               backgroundColor: const Color(0xFF1D1016),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: SizedBox(
//                 width: 1100,
//                 height: MediaQuery.sizeOf(context).height * .88,
//                 child: Column(
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
//                       child: Row(
//                         children: [
//                           const Icon(
//                             Icons.zoom_in_rounded,
//                             color: Color(0xFFE8D2A5),
//                           ),
//                           const SizedBox(width: 9),
//                           const Expanded(
//                             child: Text(
//                               'PRODUCT IMAGE',
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w800,
//                                 letterSpacing: 1.4,
//                                 fontSize: 11,
//                               ),
//                             ),
//                           ),
//                           Text(
//                             '${activeIndex + 1} / ${images.length}',
//                             style: const TextStyle(
//                               color: Colors.white70,
//                               fontSize: 12,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           IconButton(
//                             tooltip: 'Zoom out',
//                             onPressed: () => zoom(.8),
//                             icon: const Icon(
//                               Icons.remove_circle_outline,
//                               color: Colors.white,
//                             ),
//                           ),
//                           IconButton(
//                             tooltip: 'Reset zoom',
//                             onPressed: () {
//                               transformController.value = Matrix4.identity();
//                             },
//                             icon: const Icon(
//                               Icons.center_focus_strong,
//                               color: Colors.white,
//                             ),
//                           ),
//                           IconButton(
//                             tooltip: 'Zoom in',
//                             onPressed: () => zoom(1.25),
//                             icon: const Icon(
//                               Icons.add_circle_outline,
//                               color: Colors.white,
//                             ),
//                           ),
//                           IconButton(
//                             tooltip: 'Close',
//                             onPressed: () => Navigator.of(dialogContext).pop(),
//                             icon: const Icon(
//                               Icons.close_rounded,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const Divider(height: 1, color: Colors.white24),
//                     Expanded(
//                       child: Stack(
//                         alignment: Alignment.center,
//                         children: [
//                           Center(
//                             child: InteractiveViewer(
//                               transformationController: transformController,
//                               minScale: 1,
//                               maxScale: 5,
//                               panEnabled: true,
//                               scaleEnabled: true,
//                               boundaryMargin: const EdgeInsets.all(80),
//                               child: AnimatedSwitcher(
//                                 duration: const Duration(milliseconds: 280),
//                                 switchInCurve: Curves.easeOutCubic,
//                                 child: Image.network(
//                                   images[activeIndex],
//                                   key: ValueKey(images[activeIndex]),
//                                   fit: BoxFit.contain,
//                                   errorBuilder: (_, __, ___) => const Icon(
//                                     Icons.broken_image_outlined,
//                                     color: Colors.white70,
//                                     size: 64,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           if (images.length > 1) ...[
//                             Positioned(
//                               left: 12,
//                               child: _viewerArrow(
//                                 icon: Icons.chevron_left_rounded,
//                                 onTap: () => changePage(activeIndex - 1),
//                               ),
//                             ),
//                             Positioned(
//                               right: 12,
//                               child: _viewerArrow(
//                                 icon: Icons.chevron_right_rounded,
//                                 onTap: () => changePage(activeIndex + 1),
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                     if (images.length > 1)
//                       SizedBox(
//                         height: 82,
//                         child: ListView.separated(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 16,
//                             vertical: 9,
//                           ),
//                           scrollDirection: Axis.horizontal,
//                           itemCount: images.length,
//                           separatorBuilder: (_, __) =>
//                               const SizedBox(width: 10),
//                           itemBuilder: (context, index) {
//                             final selected = index == activeIndex;
//                             return GestureDetector(
//                               onTap: () => changePage(index),
//                               child: AnimatedContainer(
//                                 duration: const Duration(milliseconds: 180),
//                                 width: 62,
//                                 padding: const EdgeInsets.all(4),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(9),
//                                   border: Border.all(
//                                     color: selected
//                                         ? const Color(0xFFE8D2A5)
//                                         : Colors.white24,
//                                     width: selected ? 2 : 1,
//                                   ),
//                                 ),
//                                 child: Image.network(
//                                   images[index],
//                                   fit: BoxFit.contain,
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                     const Padding(
//                       padding: EdgeInsets.only(bottom: 12, top: 2),
//                       child: Text(
//                         'Pinch to zoom on touch screens • Use the zoom controls',
//                         style: TextStyle(
//                           color: Colors.white60,
//                           fontSize: 10,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );

//     transformController.dispose();
//   }

//   Widget _viewerArrow({
//     required IconData icon,
//     required VoidCallback onTap,
//   }) {
//     return Material(
//       color: Colors.black.withOpacity(.45),
//       shape: const CircleBorder(),
//       child: IconButton(
//         onPressed: onTap,
//         icon: Icon(icon, color: Colors.white, size: 30),
//       ),
//     );
//   }

//   Widget _tagPill(String text, {bool light = false}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
//       decoration: BoxDecoration(
//         color: light ? Colors.white.withOpacity(.92) : burgundy,
//         borderRadius: BorderRadius.circular(30),
//         border: light ? Border.all(color: gold.withOpacity(.6)) : null,
//       ),
//       child: Text(
//         text.toUpperCase(),
//         style: TextStyle(
//           color: light ? burgundy : Colors.white,
//           fontSize: 9,
//           letterSpacing: 1,
//           fontWeight: FontWeight.w900,
//         ),
//       ),
//     );
//   }

//   Widget _productInformation() {
//     final product = widget.product;

//     return Obx(() {
//       final variants = variantController.variants;
//       final selected = variantController.selectedVariant.value;
//       final price = selected?.displayPrice ?? product.displayPrice;
//       final originalPrice = selected?.regularPrice ?? product.regularPrice;
//       final hasDiscount = selected?.hasDiscount ?? product.hasDiscount;

//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _tagPill(product.isFeatured ? 'FEATURED PRODUCT' : 'CHRIST ZONE', light: true),
//           const SizedBox(height: 15),
//           Text(
//             product.name,
//             style: const TextStyle(
//               color: deepBurgundy,
//               fontSize: 32,
//               height: 1.13,
//               fontWeight: FontWeight.w900,
//               letterSpacing: -.5,
//             ),
//           ),
//           const SizedBox(height: 13),
        
// if (product.isCustomizable == true)
//   const Text(
//     'PRICE WILL BE CONFIRMED AFTER NEGOTIATION',
//     style: TextStyle(
//       color: gold,
//       fontSize: 12,
//       fontWeight: FontWeight.w800,
//       letterSpacing: .5,
//     ),
//   )
// else
//   Row(
//     children: [
//       Text(
//         _money(price),
//         style: const TextStyle(
//           color: burgundy,
//           fontSize: 28,
//           fontWeight: FontWeight.w900,
//         ),
//       ),
//       if (hasDiscount) ...[
//         const SizedBox(width: 11),
//         Text(
//           _money(originalPrice),
//           style: const TextStyle(
//             color: muted,
//             fontSize: 15,
//             decoration: TextDecoration.lineThrough,
//           ),
//         ),
//       ],
//     ],
//   ),

//           const SizedBox(height: 19),
//           Container(
//             height: 1,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(colors: [gold.withOpacity(.8), gold.withOpacity(.08)]),
//             ),
//           ),
//           const SizedBox(height: 19),
//           Text(
//             product.shortDescription.isNotEmpty ? product.shortDescription : product.description,
//             style: const TextStyle(color: muted, fontSize: 13, height: 1.85),
//           ),
//           const SizedBox(height: 26),
//           if (product.isCustomizable != true) ...[
//             _sectionTitle('AVAILABLE VARIANTS', 'Choose your variant'),
//             const SizedBox(height: 13),
//             if (variantController.isLoading.value)
//               const Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(20),
//                   child: CircularProgressIndicator(color: burgundy),
//                 ),
//               )
//             else if (variantController.errorMessage.isNotEmpty)
//               _errorWidget()
//             else if (variants.isEmpty)
//               const Text(
//                 'No variants are currently available.',
//                 style: TextStyle(color: muted, fontSize: 12),
//               )
//             else
//               Wrap(
//                 spacing: 10,
//                 runSpacing: 11,
//                 children: variants.map((variant) {
//                   final isSelected = selected?.variantId == variant.variantId;
//                   return InkWell(
//                     onTap: () {
//                        setState(() => _selectedImageIndex = 0);
//                        variantController.selectVariant(variant.variantId);
//                      },
//                     borderRadius: BorderRadius.circular(12),
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 220),
//                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
//                       decoration: BoxDecoration(
//                         color: isSelected ? burgundy : Colors.white,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: isSelected ? gold : const Color(0xFFE3D6CC),
//                           width: isSelected ? 1.5 : 1,
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           if (isSelected) ...[
//                             const Icon(Icons.check_circle_rounded, color: gold, size: 15),
//                             const SizedBox(width: 7),
//                           ],
//                           Text(
//                             variant.variantName,
//                             style: TextStyle(
//                               color: isSelected ? Colors.white : burgundy,
//                               fontSize: 11,
//                               fontWeight: FontWeight.w800,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             if (selected != null) ...[
//               const SizedBox(height: 12),
//               Text(
//                 'Selected: ${selected.variantName}',
//                 style: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w600),
//               ),
//             ],
//             const SizedBox(height: 25),
//             _sectionTitle('QUANTITY', 'Choose quantity'),
//             const SizedBox(height: 12),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(13),
//                 border: Border.all(color: const Color(0xFFE8DCD2)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   IconButton(
//                     onPressed: quantity > 1 ? () => setState(() => quantity--) : null,
//                     icon: const Icon(Icons.remove_rounded, size: 17),
//                     color: burgundy,
//                   ),
//                   SizedBox(
//                     width: 30,
//                     child: Text(
//                       '$quantity',
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(color: burgundy, fontWeight: FontWeight.w900),
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () => setState(() => quantity++),
//                     icon: const Icon(Icons.add_rounded, size: 17),
//                     color: burgundy,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//           const SizedBox(height: 24),
//           Row(
//             children: [
//               Expanded(
//                 child: SizedBox(
//                   height: 56,
//                   child: ElevatedButton.icon(
//                     onPressed: product.isCustomizable == true
//                         ? _openCustomizationEnquiry
//                         : (selected == null || isAddingToCart
//                             ? null
//                             : () => _addToCart(selected)),
//                     icon: isAddingToCart
//                         ? const SizedBox(
//                             width: 18,
//                             height: 18,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               color: Colors.white,
//                             ),
//                           )
//                         : Icon(
//                             product.isCustomizable == true
//                                 ? Icons.edit_note_rounded
//                                 : Icons.shopping_bag_outlined,
//                             size: 20,
//                           ),
//                     label: Text(
//                       product.isCustomizable == true
//                           ? 'SUBMIT YOUR REQUIREMENTS'
//                           : (isAddingToCart ? 'ADDING...' : 'ADD TO BAG'),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: burgundy,
//                       foregroundColor: Colors.white,
//                       disabledBackgroundColor: muted,
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//                       textStyle: const TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w900,
//                         letterSpacing: .6,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 11),
//               SizedBox(
//                 height: 56,
//                 width: 58,
//                 child: OutlinedButton(
//                   onPressed: _toggleWishlist,
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: burgundy,
//                     side: const BorderSide(color: gold),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//                   ),
//                   child: Icon(
//                     isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
//                     color: isWishlisted ? Colors.redAccent : burgundy,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 25),
//           _detailLine(
//             Icons.local_shipping_outlined,
//             'Delivery',
//             'Delivery options will be available at checkout.',
//           ),
//           const SizedBox(height: 14),
//           _detailLine(
//             Icons.verified_outlined,
//             'Quality',
//             'Product information is loaded from the catalogue.',
//           ),
//           const SizedBox(height: 14),
//           _detailLine(
//             Icons.assignment_return_outlined,
//             'Returns',
//             'Return and exchange policy will be connected later.',
//           ),
//         ],
//       );
//     });
//   }

//   Widget _errorWidget() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           variantController.errorMessage.value,
//           style: const TextStyle(color: Colors.red, fontSize: 12),
//         ),
//         const SizedBox(height: 10),
//         TextButton.icon(
//           onPressed: variantController.retry,
//           icon: const Icon(Icons.refresh),
//           label: const Text('Retry'),
//         ),
//       ],
//     );
//   }

//   void _openCustomizationEnquiry() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => CustomizedRequirementPage(
//           productId: widget.product.id,
//           productName: widget.product.name,
//         ),
//       ),
//     );
//   }
  
// Future<void> _addToCart(ProductVariantModel selected) async {
//   if (isAddingToCart) return;

//   setState(() => isAddingToCart = true);

//   try {
//     if (LoginController.instance.isLoggedIn) {
//       // Logged-in users continue using the existing backend cart API.
//       final success = await CartController.instance.addToCart(
//         productId: widget.product.id,
//         variantId: selected.variantId,
//         quantity: quantity,
//       );

//       if (!mounted) return;

//       if (!success) {
//         final error = CartController.instance.errorMessage ??
//             'Unable to add this product to your bag. Please try again.';
//         _message(error);
//         return;
//       }
//     } else {
//       // Guests use the locally persisted cart.
//       await CartManager.instance.initialize();

//       if (!mounted) return;

//       CartManager.instance.addProduct(
//         product: _legacyProduct(variant: selected),
//         selectedColor: '',
//         selectedSize: '',
//         quantity: quantity,
//       );
//     }

//     if (!mounted) return;

//     _message(
//       '${widget.product.name} (${selected.variantName}) added to your bag.',
//     );

//     // Stay on the Product Details page.
//   } catch (error, stackTrace) {
//     debugPrint('Add to cart error: $error');
//     debugPrintStack(stackTrace: stackTrace);

//     if (mounted) {
//       _message('Unable to add this product to your bag. Please try again.');
//     }
//   } finally {
//     if (mounted) {
//       setState(() => isAddingToCart = false);
//     }
//   }
// }

 
// Future<void> _toggleWishlist() async {
//   final selected = variantController.selectedVariant.value;
//   final product = _legacyProduct(variant: selected);

//   try {
//     // Wait for the backend API response.
//     await WishlistManager.instance.toggle(product);

//     if (!mounted) return;

//     // Update heart icon only after successful API response.
//     setState(() {
//       isWishlisted = WishlistManager.instance.contains(product);
//     });

//     _message(
//       isWishlisted
//           ? '${widget.product.name} added to wishlist.'
//           : '${widget.product.name} removed from wishlist.',
//     );
//   } catch (e) {
//     if (!mounted) return;

//     _message('Wishlist update failed. Please try again.');
//     debugPrint('Wishlist Toggle Error: $e');
//   }
// }


//   Widget _sectionTitle(String eyebrow, String title) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           eyebrow,
//           style: const TextStyle(
//             color: gold,
//             fontSize: 9,
//             letterSpacing: 1.5,
//             fontWeight: FontWeight.w900,
//           ),
//         ),
//         const SizedBox(height: 5),
//         Text(
//           title,
//           style: const TextStyle(color: burgundy, fontSize: 15, fontWeight: FontWeight.w900),
//         ),
//       ],
//     );
//   }

//   Widget _detailLine(IconData icon, String title, String description) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: 38,
//           height: 38,
//           decoration: BoxDecoration(color: softCream, borderRadius: BorderRadius.circular(12)),
//           child: Icon(icon, color: gold, size: 19),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: const TextStyle(color: burgundy, fontSize: 11, fontWeight: FontWeight.w900),
//               ),
//               const SizedBox(height: 4),
//               Text(description, style: const TextStyle(color: muted, fontSize: 10, height: 1.5)),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _trustPanel(bool compact) {
//     final items = [
//       _trustItem(Icons.workspace_premium_outlined, 'Curated quality', 'Thoughtful product selection'),
//       _trustItem(Icons.favorite_border_rounded, 'Made with meaning', 'Faith-inspired collections'),
//       _trustItem(Icons.support_agent_rounded, 'Customer care', 'We are here to help'),
//     ];

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 19),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(19),
//         border: Border.all(color: const Color(0xFFE9DDD3)),
//       ),
//       child: compact
//           ? Column(
//               children: [
//                 for (int i = 0; i < items.length; i++) ...[
//                   items[i],
//                   if (i != items.length - 1)
//                     const Divider(height: 22, color: Color(0xFFEFE5DD)),
//                 ],
//               ],
//             )
//           : Row(
//               children: [
//                 for (int i = 0; i < items.length; i++) ...[
//                   Expanded(child: items[i]),
//                   if (i != items.length - 1)
//                     Container(
//                       height: 38,
//                       width: 1,
//                       color: const Color(0xFFEFE5DD),
//                       margin: const EdgeInsets.symmetric(horizontal: 15),
//                     ),
//                 ],
//               ],
//             ),
//     );
//   }

//   Widget _trustItem(IconData icon, String title, String subtitle) {
//     return Row(
//       children: [
//         Icon(icon, color: gold, size: 23),
//         const SizedBox(width: 11),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(title, style: const TextStyle(color: burgundy, fontSize: 11, fontWeight: FontWeight.w900)),
//               const SizedBox(height: 3),
//               Text(subtitle, style: const TextStyle(color: muted, fontSize: 9)),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _featuresPanel(bool compact) {
//     final features = widget.product.features;

//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(compact ? 20 : 28),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF4ECE5),
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: const Color(0xFFE8D9CD)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'PRODUCT DETAILS',
//             style: TextStyle(
//               color: gold,
//               fontSize: 9,
//               letterSpacing: 1.8,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 7),
//           const Text(
//             'The details that matter',
//             style: TextStyle(color: burgundy, fontSize: 22, fontWeight: FontWeight.w900),
//           ),
//           const SizedBox(height: 22),
//           const Text(
//             'FEATURES',
//             style: TextStyle(
//               color: burgundy,
//               fontSize: 10,
//               letterSpacing: 1.2,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 13),
//           if (features.isEmpty)
//             const Text(
//               'No additional features available.',
//               style: TextStyle(color: muted, fontSize: 11),
//             )
//           else
//             Wrap(
//               spacing: 10,
//               runSpacing: 10,
//               children: features.map((feature) {
//                 return Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(30),
//                     border: Border.all(color: const Color(0xFFE7D9CE)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Icon(Icons.check_circle_rounded, color: gold, size: 14),
//                       const SizedBox(width: 7),
//                       Text(
//                         feature,
//                         style: const TextStyle(color: burgundy, fontSize: 10, fontWeight: FontWeight.w700),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ),
//         ],
//       ),
//     );
//   }



// List<ProductModel> _getRelatedProducts() {
//   final current = widget.product;

//   final related = widget.allProducts.where((product) {
//     return product.isActive &&
//         product.isShop == true &&
//         product.id != current.id &&
//         product.categoryId == current.categoryId;
//   }).toList();

//   return related.take(4).toList();
//    }


//    Widget _relatedProductsSection(bool compact) {
//     final related = _getRelatedProducts();
//     if (related.isEmpty) return const SizedBox.shrink();

//     final width = MediaQuery.sizeOf(context).width;
//     final columns = width >= 1100 ? 4 : (width >= 700 ? 3 : 2);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionTitle('DISCOVER MORE', 'You May Also Like'),
//         const SizedBox(height: 7),
//         const Text(
//           'Explore more pieces from the CHRIST ZONE collection.',
//           style: TextStyle(color: muted, fontSize: 11, height: 1.5),
//         ),
//         const SizedBox(height: 20),
//         GridView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: related.length,
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: columns,
//             crossAxisSpacing: 16,
//             mainAxisSpacing: 18,
//             childAspectRatio: compact ? .66 : .72,
//           ),
//           itemBuilder: (context, index) => _relatedProductCard(related[index]),
//         ),
//       ],
//     );
//    }

//    Widget _relatedProductCard(ProductModel product) {
//     final image = product.imageUrl;
//     return InkWell(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => ProductDetailsPage(
//               product: product,
//               allProducts: widget.allProducts,
//             ),
//           ),
//         );
//       },
//       borderRadius: BorderRadius.circular(17),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(17),
//           border: Border.all(color: const Color(0xFFE9DDD3)),
//           boxShadow: [
//             BoxShadow(
//               color: burgundy.withOpacity(.045),
//               blurRadius: 15,
//               offset: const Offset(0, 6),
//             ),
//           ],
//         ),
//         clipBehavior: Clip.antiAlias,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(
//               child: Container(
//                 width: double.infinity,
//                 color: const Color(0xFFF5EEE8),
//                 padding: const EdgeInsets.all(12),
//                 child: image == null || image.isEmpty
//                     ? const Icon(Icons.image_not_supported_outlined, color: gold, size: 38)
//                     : Image.network(
//                         image,
//                         fit: BoxFit.contain,
//                         errorBuilder: (_, __, ___) => const Icon(
//                           Icons.image_not_supported_outlined,
//                           color: gold,
//                           size: 38,
//                         ),
//                       ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(12, 11, 12, 13),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     product.name,
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       color: deepBurgundy,
//                       fontSize: 12,
//                       height: 1.3,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   const SizedBox(height: 7),
                 
//           if (product.isCustomizable == true)
//            const Text(
//           'PRICE AFTER QUOTATION',
//          style: TextStyle(
//            color: gold,
//            fontSize: 10,
//            fontWeight: FontWeight.w800,
//             ),
//           )
//        else
//       Row(
//        children: [
//       Flexible(
//         child: Text(
//           _money(product.displayPrice),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             color: burgundy,
//             fontSize: 14,
//             fontWeight: FontWeight.w900,
//           ),
//         ),
//       ),
//       if (product.hasDiscount) ...[
//         const SizedBox(width: 7),
//         Flexible(
//           child: Text(
//             _money(product.regularPrice),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(
//               color: muted,
//               fontSize: 10,
//               decoration: TextDecoration.lineThrough,
//             ),
//           ),
//         ),
//       ],
//     ],
//    ),

//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
