
import 'package:flutter/material.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/shop_controller.dart';
import '../../../data/models/product_model.dart';
import '../wishlist/wishlist_manager.dart';
import '../Homepage/homepage.dart';
import '../widgets/appbar.dart';
import '../widgets/footer.dart';
import '../aboutUs/about_us.dart';
import '../bulkOrders/bulk_order_page.dart';
import '../contactUs/contact_us_page.dart';
import '../cart/cart_screen.dart';
import '../wishlist/wishlist_page.dart';
import '../product/product_details_page.dart';

class ShopPage extends StatefulWidget {
  final String initialCategory;
  final String initialSearch;

  const ShopPage({
    super.key,
    this.initialCategory = 'All',
    this.initialSearch = '',
  });

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final TextEditingController _searchController =
      TextEditingController();

  late final ShopController _shopController;

  static const List<String> _specialFilters = [
    'All',
    'Premium',
    'Executive',
    'Customised',
  ];

  @override
  void initState() {
    super.initState();

    _shopController = ShopController();
    _shopController.addListener(_onShopChanged);

    _searchController.text = widget.initialSearch;
    _shopController.setSearch(widget.initialSearch);

    _loadShopData();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    try {
      await WishlistManager.instance.fetchWishlist();
    } catch (e) {
      debugPrint('Initial Wishlist Fetch Error: $e');
    }
  }

  Future<void> _loadShopData() async {
    await _shopController.loadShopData();

    if (!mounted) return;

    final requestedCategory = widget.initialCategory.trim();

    if (requestedCategory.isEmpty || requestedCategory == 'All') {
      return;
    }

    final matchingCategories =
        _shopController.categories.where(
      (category) =>
          category.name.toLowerCase() ==
          requestedCategory.toLowerCase(),
    );

    if (matchingCategories.isNotEmpty) {
      _shopController.setFilter(
        matchingCategories.first.name,
      );
    } else {
      final matchingFilter = _specialFilters.where(
        (filter) =>
            filter.toLowerCase() ==
            requestedCategory.toLowerCase(),
      );

      if (matchingFilter.isNotEmpty) {
        _shopController.setFilter(matchingFilter.first);
      }
    }
  }

  void _onShopChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _shopController.removeListener(_onShopChanged);
    _shopController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Determines the product badge.
  // Premium and Executive detection is provisional until
  // the backend provides an explicit product type field.
  String _getProductType(ProductModel product) {
    if (product.isCustomizable == true) {
      return 'Customised';
    }

    final name = product.name.toLowerCase();

    if (name.contains('premium')) {
      return 'Premium';
    }

    if (name.contains('executive')) {
      return 'Executive';
    }

    return '';
  }
  List<ProductModel> get _displayedProducts {
    final selectedFilter = _shopController.selectedFilter.toLowerCase();

    if (selectedFilter == 'customised') {
      return _sortAndSearchProducts(
        _shopController.allProducts
            .where((product) => product.isCustomizable == true)
            .toList(),
      );
    }

    final filtered = _shopController.filteredProducts;

    if (selectedFilter != 'all') {
      return filtered;
    }
    final productsById = <int, ProductModel>{
      for (final product in filtered) product.id: product,
    };

    for (final product in _shopController.allProducts) {
      if (product.isCustomizable == true) {
        productsById[product.id] = product;
      }
    }

    return _sortAndSearchProducts(productsById.values.toList());
  }

  List<ProductModel> _sortAndSearchProducts(List<ProductModel> products) {
    final query = _shopController.searchText.trim().toLowerCase();
    if (query.isNotEmpty) {
      products = products.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query);
      }).toList();
    }

    switch (_shopController.selectedSort) {
      case 'Price: Low to High':
        products.sort((a, b) => a.displayPrice.compareTo(b.displayPrice));
        break;
      case 'Price: High to Low':
        products.sort((a, b) => b.displayPrice.compareTo(a.displayPrice));
        break;
      case 'Name: A to Z':
        products.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'Featured':
      default:
        products.sort((a, b) => (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0));
        break;
    }

    return products;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: 'Shop',
            onHomeTap: _goHome,
            onShopTap: () {},
            onBulkOrdersTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChristZoneBulkOrdersPage(),
                ),
              );
            },
            onAboutUsTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChristZoneAboutUsPage(),
                ),
              );
            },
            onContactUsTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChristZoneContactUsPage(),
                ),
              );
            },
            onWishlistTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WishlistPage(),
                ),
              );
            },
            onCartTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartScreen(),
                ),
              );
            },
            onSearchChanged: (value) {
              _searchController.text = value;
              _shopController.setSearch(value);
            },
            onSearchSubmitted: (value) {
              _searchController.text = value;
              _shopController.setSearch(value);
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildShopBanner(),
                  _buildShopContent(),
                  ChristZoneFooter(
                    onLinkTap: (label) {
                      _showMessage(
                        '$label page will be connected later.',
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message, {bool success = false}) {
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

  void _goHome() {
    final navigator = Navigator.of(context);

    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => const ChristZoneHomePage(),
        ),
      );
    }
  }

  Widget _buildShopBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 62,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colours.deepBurgundy,
            colours.burgundy,
            colours.gold,
          ],
        ),
      ),
      child: Column(
        children: [
          const Text(
            'DISCOVER SOMETHING MEANINGFUL',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE7CC98),
              fontSize: 10,
              letterSpacing: 2.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'The CHRIST ZONE Collection',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Faith-inspired essentials, thoughtful gifts and everyday favourites.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFF0E2E5),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 42,
            height: 2,
            color: colours.gold,
          ),
        ],
      ),
    );
  }

  Widget _buildShopContent() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 1440,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal:
                MediaQuery.sizeOf(context).width < 600 ? 18 : 48,
            vertical: 48,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SHOP ALL PRODUCTS',
                style: TextStyle(
                  color: colours.gold,
                  fontSize: 10,
                  letterSpacing: 2.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Find your favourite',
                style: TextStyle(
                  color: colours.burgundy,
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore meaningful pieces made to be part of your everyday life.',
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              _buildFilters(),
              const SizedBox(height: 25),
              _buildToolbar(),
              const SizedBox(height: 24),
              _buildProductGrid(),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildFilters() {
    final apiCategoryNames = _shopController.categories
        .map((category) => category.name.trim())
        .where((name) => name.isNotEmpty)
        .where(
          (name) => !_specialFilters.any(
            (filter) =>
                filter.toLowerCase() == name.toLowerCase(),
          ),
        )
        .toSet()
        .toList();

    final filters = <String>[
      ..._specialFilters,
      ...apiCategoryNames,
    ];

    return SizedBox(
      height: 43,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final filter = filters[index];

          final selected =
              _shopController.selectedFilter.toLowerCase() ==
                  filter.toLowerCase();

          return InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () {
              _shopController.setFilter(filter);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(
                horizontal: 19,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        colors: [
                          colours.deepBurgundy,
                          colours.burgundy,
                        ],
                      )
                    : null,
                color: selected
                    ? null
                    : const Color(0xFFF3EAE3),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: selected
                      ? colours.gold
                      : const Color(0xFFE4D6CA),
                  width: selected ? 1.3 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: colours.burgundy.withOpacity(.18),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : const [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    const Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    filter,
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : colours.burgundy,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // SEARCH AND SORT TOOLBAR
  Widget _buildToolbar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;

        final search = SizedBox(
          width: compact ? constraints.maxWidth : 320,
          height: 45,
          child: TextField(
            controller: _searchController,
            onChanged: _shopController.setSearch,
            decoration: InputDecoration(
              hintText: 'Search products...',
              hintStyle: const TextStyle(
                color: colours.muted,
                fontSize: 12,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: colours.burgundy,
                size: 19,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.zero,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(
                  color: Color(0xFFE8DCD2),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(
                  color: colours.gold,
                ),
              ),
            ),
          ),
        );

        final sort = SizedBox(
          width: compact ? constraints.maxWidth : 205,
          child: DropdownButtonFormField<String>(
            value: _shopController.selectedSort,
            decoration: InputDecoration(
              labelText: 'Sort by',
              labelStyle: const TextStyle(
                fontSize: 11,
                color: colours.muted,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(
                  color: Color(0xFFE8DCD2),
                ),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Featured',
                child: Text('Featured'),
              ),
              DropdownMenuItem(
                value: 'Price: Low to High',
                child: Text('Price: Low to High'),
              ),
              DropdownMenuItem(
                value: 'Price: High to Low',
                child: Text('Price: High to Low'),
              ),
              DropdownMenuItem(
                value: 'Name: A to Z',
                child: Text('Name: A to Z'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                _shopController.setSort(value);
              }
            },
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              search,
              const SizedBox(height: 12),
              sort,
              const SizedBox(height: 12),
              Text(
                '${_displayedProducts.length} products',
                style: const TextStyle(
                  color: colours.muted,
                  fontSize: 12,
                ),
              ),
            ],
          );
        }

        return Row(
          children: [
            search,
            const Spacer(),
            Text(
              '${_displayedProducts.length} products',
              style: const TextStyle(
                color: colours.muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 18),
            sort,
          ],
        );
      },
    );
  }

  Widget _buildProductGrid() {
    if (_shopController.isLoading ||
        _shopController.isCategoriesLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 70),
        child: Center(
          child: CircularProgressIndicator(
            color: colours.burgundy,
          ),
        ),
      );
    }

    if (_shopController.error != null) {
      return _buildErrorState(_shopController.error!);
    }

    if (_shopController.categoryError != null) {
      return _buildErrorState(_shopController.categoryError!);
    }

    final products = _displayedProducts;

    if (products.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 65),
        child: const Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: colours.gold,
              size: 42,
            ),
            SizedBox(height: 12),
            Text(
              'No products found',
              style: TextStyle(
                color: colours.burgundy,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Try another search or category.',
              style: TextStyle(
                color: colours.muted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 1100
            ? 4
            : width >= 720
                ? 3
                : width >= 430
                    ? 2
                    : 1;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, .035),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: GridView.builder(
            key: ValueKey(
              '${_shopController.selectedFilter}-'
              '${_shopController.searchText}-'
              '${_shopController.selectedSort}',
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 18,
              mainAxisSpacing: 22,
              childAspectRatio: width < 430 ? 0.88 : 0.70,
            ),
            itemBuilder: (context, index) {
              final product = products[index];

              final matchingCategories =
                  _shopController.categories.where(
                (category) =>
                    category.id == product.categoryId,
              );

              final categoryName =
                  matchingCategories.isNotEmpty
                      ? matchingCategories.first.name
                      : '';

              return _ProductCard(
                key: ValueKey(product.id),
                product: product,
                categoryName: categoryName,
                productType: _getProductType(product),
                animationDelay: index * 65,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsPage(
                        product: product,
                        allProducts: _shopController.allProducts,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
  Widget _buildErrorState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _loadShopData,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
class _ProductCard extends StatefulWidget {
  const _ProductCard({
    required this.product,
    required this.categoryName,
    required this.productType,
    required this.onTap,
    this.animationDelay = 0,
    super.key,
  });

  final ProductModel product;
  final String categoryName;
  final String productType;
  final VoidCallback onTap;
  final int animationDelay;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _hovering = false;
  bool _isWishlisted = false;
  bool _isWishlistUpdating = false;

  @override
  void initState() {
    super.initState();

    _isWishlisted = WishlistManager.instance.contains(
      _toWishlistProduct(),
    );

    WishlistManager.instance.addListener(
      _onWishlistChanged,
    );
  }

  // Converts API ProductModel into existing ShopProduct model.
  ShopProduct _toWishlistProduct() {
    final product = widget.product;

    return ShopProduct(
      productId: product.id,
      name: product.name,
      category: widget.categoryName,
      price: product.displayPrice.round(),
      originalPrice: product.hasDiscount
          ? product.regularPrice.round()
          : null,
      image: product.imageUrl ?? '',
      tag: product.isFeatured ? 'FEATURED' : 'CHRIST ZONE',
      description: product.description,
      sizes: const [],
      colors: const [],
      material: 'Not specified',
      features: product.features,
    );
  }

  void _onWishlistChanged() {
    if (!mounted) return;

    setState(() {
      _isWishlisted = WishlistManager.instance.contains(
        _toWishlistProduct(),
      );
    });
  }

  void _showMessage(String message, {bool success = false}) {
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

  Future<void> _toggleWishlist() async {
    if (_isWishlistUpdating) return;

    final wishlistProduct = _toWishlistProduct();

    setState(() {
      _isWishlistUpdating = true;
    });

    try {
      await WishlistManager.instance.toggle(wishlistProduct);

      if (!mounted) return;

      setState(() {
        _isWishlisted =
            WishlistManager.instance.contains(wishlistProduct);
      });

      _showMessage(
        _isWishlisted
            ? 'Product added to wishlist.'
            : 'Product removed from wishlist.',
        success: true,
      );
    } catch (e) {
      debugPrint('Wishlist Button Error: $e');

      if (!mounted) return;

      _showMessage('Wishlist update failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isWishlistUpdating = false;
        });
      }
    }
  }

  @override
  void dispose() {
    WishlistManager.instance.removeListener(
      _onWishlistChanged,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final imageUrl = product.imageUrl;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 420 + widget.animationDelay,
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) {
          setState(() => _hovering = true);
        },
        onExit: (_) {
          setState(() => _hovering = false);
        },
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            transform: Matrix4.translationValues(
              0,
              _hovering ? -6 : 0,
              0,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: _hovering
                    ? colours.gold
                    : const Color(0xFFE9DDD4),
              ),
              boxShadow: [
                BoxShadow(
                  color: colours.burgundy.withOpacity(
                    _hovering ? .13 : .055,
                  ),
                  blurRadius: _hovering ? 22 : 12,
                  offset: Offset(
                    0,
                    _hovering ? 11 : 5,
                  ),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFFF4EBE4),
                      padding: const EdgeInsets.all(18),
                      child: Stack(
                        children: [
                          // PRODUCT IMAGE
                          Positioned.fill(
                            child: ClipRect(
                              child: AnimatedScale(
                                scale: _hovering ? 1.075 : 1,
                                duration: const Duration(
                                  milliseconds: 350,
                                ),
                                curve: Curves.easeOutCubic,
                                child: imageUrl != null &&
                                        imageUrl.isNotEmpty
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) {
                                          return const Icon(
                                            Icons.image_not_supported_outlined,
                                            color: colours.gold,
                                            size: 55,
                                          );
                                        },
                                      )
                                    : const Icon(
                                        Icons.image_outlined,
                                        color: colours.gold,
                                        size: 55,
                                      ),
                              ),
                            ),
                          ),

                          // PRODUCT TYPE BADGE
                          if (widget.productType.isNotEmpty)
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      colours.burgundy,
                                      colours.deepBurgundy,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colours.burgundy
                                          .withOpacity(.16),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  widget.productType.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),

                          // WISHLIST HEART ICON
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Material(
                              color: Colors.white.withOpacity(.96),
                              shape: const CircleBorder(),
                              elevation: 2,
                              child: IconButton(
                                tooltip: _isWishlisted
                                    ? 'Remove from wishlist'
                                    : 'Add to wishlist',
                                onPressed: _isWishlistUpdating
                                    ? null
                                    : _toggleWishlist,
                                icon: _isWishlistUpdating
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colours.burgundy,
                                        ),
                                      )
                                    : AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        transitionBuilder: (
                                          child,
                                          animation,
                                        ) {
                                          return ScaleTransition(
                                            scale: animation,
                                            child: child,
                                          );
                                        },
                                        child: Icon(
                                          _isWishlisted
                                              ? Icons.favorite_rounded
                                              : Icons.favorite_border_rounded,
                                          key: ValueKey(_isWishlisted),
                                          color: _isWishlisted
                                              ? Colors.redAccent
                                              : colours.burgundy,
                                          size: 22,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // PRODUCT INFORMATION
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      13,
                      13,
                      13,
                      15,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.categoryName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: colours.gold,
                            fontSize: 8,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF33262B),
                            fontSize: 13,
                            height: 1.35,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // PRICE DISPLAY
                        Row(
                          children: [
                            if (product.isCustomizable == true)
                              const Text(
                                'PRICE AFTER QUOTATION',
                                style: TextStyle(
                                  color: colours.gold,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .5,
                                ),
                              )
                            else ...[
                              if (product.hasDiscount) ...[
                                Text(
                                  '₹${product.regularPrice.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: colours.muted,
                                    fontSize: 11,
                                    decoration:
                                        TextDecoration.lineThrough,
                                  ),
                                ),
                                const SizedBox(width: 7),
                              ],

                              Text(
                                '₹${product.displayPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: colours.burgundy,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],

                            const Spacer(),

                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: _hovering
                                  ? colours.gold
                                  : colours.burgundy,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          'VIEW DETAILS',
                          style: TextStyle(
                            color: colours.burgundy,
                            fontSize: 9,
                            letterSpacing: .8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
