



import 'package:flutter/material.dart';

import '../../../core/storage/colours.dart';
import '../wishlist/wishlist_manager.dart';
import '../cart/cart_manager.dart';
import '../cart/cart_screen.dart';
import '../shop/shop_page.dart';
import '../widgets/appbar.dart';
import '../widgets/footer.dart';
import '../product/product_details_page.dart';
import '../../../data/controllers/cart_controller.dart';
class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}
class _WishlistPageState extends State<WishlistPage> {
  final WishlistManager manager = WishlistManager.instance;

  @override
  void initState() {
    super.initState();

    // Fetch wishlist products when this page opens.
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    try {
      await manager.fetchWishlist();
    } catch (e) {
      debugPrint('Wishlist Page Fetch Error: $e');
    }
  }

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

Future<void> _removeProduct(ShopProduct product) async {
  try {
    await manager.remove(product);

    _message('${product.name} removed from wishlist.', success: true);
  } catch (e) {
    debugPrint('Wishlist Remove Error: $e');

    _message('Unable to remove product. Please try again.');
  }
}
Future<void> _moveToBag(ShopProduct product) async {
  try {
    final productId = product.productId;

    if (productId == null || productId <= 0) {
      _message('Invalid product ID. Cannot add to bag.');
      return;
    }

    final cartController = CartController.instance;

    // Existing backend cart call remains unchanged.
    final success = await cartController.addToCart(
      productId: productId,
      quantity: 1,
    );

    if (!success) {
      _message(
        cartController.errorMessage ?? 'Unable to add product to bag.',
      );
      return;
    }

    // Remove from wishlist only after cart addition succeeds.
    try {
      await manager.remove(product);
      _message('${product.name} moved to your bag.', success: true);
    } catch (e) {
      debugPrint('Wishlist Removal Error: $e');
      _message(
        '${product.name} was added to your bag, '
        'but could not be removed from wishlist.',
      );
    }
  } catch (e) {
    debugPrint('Move To Bag Error: $e');
    _message('Unable to move product to bag. Please try again.');
  }
}


  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 650;

    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: 'Wishlist',
            onHomeTap: () =>
                Navigator.of(context).popUntil((r) => r.isFirst),
            onShopTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ShopPage(),
              ),
            ),
            onWishlistTap: () {},
            onCartTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CartScreen(),
              ),
            ),
            onSearchSubmitted: (query) {
              final value = query.trim();

              if (value.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ShopPage(initialSearch: value),
                  ),
                );
              }
            },
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: manager,
              builder: (context, _) {
                final products = manager.items;

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      _hero(products.length),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1380),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 18 : 48,
                              vertical: compact ? 30 : 48,
                            ),
                            child: manager.isLoading && products.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.all(60),
                                    child: CircularProgressIndicator(
                                      color: colours.burgundy,
                                    ),
                                  )
                                : manager.errorMessage != null && products.isEmpty
                                    ? _errorState()
                                    : products.isEmpty
                                        ? _emptyState()
                                        : _wishlistContent(products),
                          ),
                        ),
                      ),
                      ChristZoneFooter(
                        onLinkTap: (label) =>
                            _message('$label page will be connected later.'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _wishlistContent(List<ShopProduct> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your saved favourites',
                style: TextStyle(
                  color: colours.burgundy,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: manager.isLoading
                  ? null
                  : () => _confirmClear(),
              icon: const Icon(Icons.delete_outline, size: 17),
              label: const Text('Clear all'),
              style: TextButton.styleFrom(
                foregroundColor: colours.muted,
              ),
            ),
          ],
        ),

        const SizedBox(height: 7),

        Text(
          '${products.length} ${products.length == 1 ? 'item' : 'items'} saved for later',
          style: const TextStyle(
            color: colours.muted,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 24),

        if (manager.isLoading)
          const LinearProgressIndicator(
            color: colours.gold,
          ),

        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final columns = width >= 1050
                ? 4
                : width >= 680
                    ? 3
                    : width >= 420
                        ? 2
                        : 1;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 18,
                mainAxisSpacing: 20,
                childAspectRatio: width < 420 ? 1.48 : .76,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return _WishlistCard(
                  product: product,
                  compact: width < 420,
                  onOpen: () {
                    // Direct product-detail navigation will be connected
                    // after retaining the original ProductModel.
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShopPage(
                          initialSearch: product.name,
                        ),
                      ),
                    );
                  },
                  onRemove: () => _removeProduct(product),
                  onMoveToBag: () => _moveToBag(product),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _errorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(45),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: colours.gold,
            size: 45,
          ),
          const SizedBox(height: 15),
          const Text(
            'Unable to load wishlist',
            style: TextStyle(
              color: colours.burgundy,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Please check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colours.muted),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadWishlist,
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
            ),
            child: const Text('RETRY'),
          ),
        ],
      ),
    );
  }

  Widget _hero(int count) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 54,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colours.deepBurgundy,
              colours.burgundy,
              Color(0xFF75402F),
            ],
          ),
        ),
        child: Column(
          children: [
            const Text(
              'THE PIECES YOU LOVE',
              style: TextStyle(
                color: Color(0xFFE7CC98),
                fontSize: 10,
                letterSpacing: 2.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your Wishlist',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              count == 0
                  ? 'Keep the things that speak to you, all in one place.'
                  : '$count thoughtful ${count == 1 ? 'find' : 'finds'} saved just for you.',
              textAlign: TextAlign.center,
              style: const TextStyle(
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

  Widget _emptyState() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: 54,
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE9DDD3),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF4EBE4),
              ),
              child: const Icon(
                Icons.favorite_border_rounded,
                color: colours.gold,
                size: 39,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your wishlist is waiting',
              style: TextStyle(
                color: colours.burgundy,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Save the pieces you love and come back to them anytime.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colours.muted,
                fontSize: 12,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ShopPage(),
                ),
              ),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: 17,
              ),
              label: const Text('EXPLORE THE COLLECTION'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _confirmClear() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear wishlist?'),
        content: const Text(
          'This will remove all saved products from your wishlist.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Clear all',
              style: TextStyle(color: colours.burgundy),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await manager.clear();
      _message('Wishlist cleared successfully.', success: true);
    } catch (e) {
      debugPrint('Clear Wishlist Error: $e');
      _message(
        'Some products could not be removed. Please try again.',
      );
    }
  }
}

class _WishlistCard extends StatefulWidget {
  const _WishlistCard({
    required this.product,
    required this.onOpen,
    required this.onRemove,
    required this.onMoveToBag,
    required this.compact,
  });

  final ShopProduct product;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final VoidCallback onMoveToBag;
  final bool compact;

  @override
  State<_WishlistCard> createState() => _WishlistCardState();
}

class _WishlistCardState extends State<_WishlistCard> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        transform: Matrix4.translationValues(
          0,
          hovering ? -5 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: hovering
                ? colours.gold
                : const Color(0xFFE9DDD3),
          ),
          boxShadow: [
            BoxShadow(
              color: colours.burgundy.withOpacity(
                hovering ? .12 : .05,
              ),
              blurRadius: hovering ? 20 : 11,
              offset: Offset(0, hovering ? 9 : 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: widget.compact
              ? Row(
                  children: [
                    SizedBox(
                      width: 125,
                      height: 150,
                      child: _productImage(product.image),
                    ),
                    Expanded(child: _details()),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _productImage(product.image),
                    ),
                    _details(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _productImage(String path) {
    final isNetworkImage =
        path.startsWith('http://') || path.startsWith('https://');

    return InkWell(
      onTap: widget.onOpen,
      child: Container(
        color: const Color(0xFFF4EBE4),
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Center(
              child: isNetworkImage
                  ? Image.network(
                      path,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          _imagePlaceholder(),
                    )
                  : path.isNotEmpty
                      ? Image.asset(
                          path,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              _imagePlaceholder(),
                        )
                      : _imagePlaceholder(),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Remove from wishlist',
                  onPressed: widget.onRemove,
                  icon: const Icon(
                    Icons.favorite_rounded,
                    color: Colors.redAccent,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() => const Icon(
        Icons.image_not_supported_outlined,
        color: colours.gold,
        size: 42,
      );

  Widget _details() => Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.product.category.toUpperCase(),
              style: const TextStyle(
                color: colours.gold,
                fontSize: 8,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              widget.product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: colours.burgundy,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              '₹${widget.product.price}',
              style: const TextStyle(
                color: colours.burgundy,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: ElevatedButton.icon(
                onPressed: widget.onMoveToBag,
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  size: 15,
                ),
                label: const Text(
                  'MOVE TO BAG',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colours.burgundy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
