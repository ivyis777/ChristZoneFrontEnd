
import 'package:flutter/material.dart';
import '../../../data/controllers/cart_controller.dart';
import '../../../data/controllers/login_controller.dart';
import '../../../data/models/cart_model.dart';
import '../widgets/footer.dart';
import '../widgets/appbar.dart';
import '../../../core/storage/colours.dart';
import '../wishlist/wishlist_page.dart';
import '../shop/shop_page.dart';
import '../bulkOrders/bulk_order_page.dart';
import '../aboutUs/about_us.dart';
import '../contactUs/contact_us_page.dart';
import '../login/login_page.dart';
import '../orders/place_order_page.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartController cartController = CartController.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      cartController.fetchCart();
    });
  }

  void _message(
    BuildContext context,
    String message, {
    bool success = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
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

  Future<void> _handleCheckout() async {
    if (LoginController.instance.isLoggedIn) {
      _openCheckout();
      return;
    }
    // First show a confirmation popup before opening the login page.
    final shouldLogin = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Login Required',
            style: TextStyle(
              color: colours.deepBurgundy,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            'Please log in to your CHRIST ZONE account to continue to checkout.',
            style: TextStyle(
              color: colours.muted,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'CANCEL',
                style: TextStyle(color: colours.muted),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Text('LOGIN'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldLogin != true) return;
    final loginSuccess = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const ChristZoneLoginPage(
          returnToPreviousPage: true,
        ),
      ),
    );

    if (!mounted) return;

    if (loginSuccess != true ||
        !LoginController.instance.isLoggedIn) {
      return;
    }
    _message(context, 'Login successful. You can now proceed to checkout.', success: true);
  }

  void _openCheckout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const OrdersPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: AnimatedBuilder(
        animation: cartController,
        builder: (context, _) {
          final cart = cartController;
          final cartData = cart.cart;
          final compact = MediaQuery.sizeOf(context).width < 850;

          return Column(
            children: [
              ChristZoneAppBar(
                activePage: 'Cart',
                onHomeTap: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                onShopTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ShopPage()),
                  );
                },
                onBulkOrdersTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ChristZoneBulkOrdersPage(),
                    ),
                  );
                },
                onAboutUsTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ChristZoneAboutUsPage(),
                    ),
                  );
                },
                onContactUsTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ChristZoneContactUsPage(),
                    ),
                  );
                },
                onWishlistTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WishlistPage(),
                    ),
                  );
                },
                onCartTap: () {
                  _message(context, 'You are already viewing your shopping bag.', success: true);
                },
                onSearchSubmitted: (query) {
                  final value = query.trim();
                  if (value.isEmpty) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ShopPage(initialSearch: value),
                    ),
                  );
                },
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1320),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 18 : 48,
                              vertical: compact ? 25 : 38,
                            ),
                            child: cart.isLoading && cartData == null
                                ? const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 90),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: colours.burgundy,
                                      ),
                                    ),
                                  )
                                : cart.errorMessage != null && cartData == null
                                    ? _cartLoadError(context, cart.errorMessage!)
                                    : cart.items.isEmpty
                                        ? _emptyCart(context)
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _pageHeading(cart.totalItems),
                                              const SizedBox(height: 25),
                                              compact
                                                  ? Column(
                                                      children: [
                                                        _cartItems(context, cart),
                                                        const SizedBox(height: 22),
                                                        _orderSummary(context, cart),
                                                      ],
                                                    )
                                                  : Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                      children: [
                                                        Expanded(
                                                          flex: 7,
                                                          child: _cartItems(context, cart),
                                                        ),
                                                        const SizedBox(width: 26),
                                                        Expanded(
                                                          flex: 4,
                                                          child: _orderSummary(context, cart),
                                                        ),
                                                      ],
                                                    ),
                                              const SizedBox(height: 34),
                                              _continueShopping(context),
                                            ],
                                          ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: ChristZoneFooter(
                        onLinkTap: (label) => _message(
                          context,
                          '$label page will be connected later.',
                          success: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _cartLoadError(BuildContext context, String error) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 20),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48, color: colours.gold),
            const SizedBox(height: 14),
            const Text(
              'Unable to load your bag',
              style: TextStyle(
                color: colours.deepBurgundy,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: colours.muted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => cartController.fetchCart(),
              style: ElevatedButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
              ),
              child: const Text('TRY AGAIN'),
            ),
          ],
        ),
      ),
    );
  }

  String _money(num? value) => (value ?? 0).toStringAsFixed(2);

  Widget _pageHeading(int count) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR SELECTION',
            style: TextStyle(
              color: colours.gold,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Shopping Bag',
            style: TextStyle(
              color: colours.deepBurgundy,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$count ${count == 1 ? 'item' : 'products'} in your bag',
            style: const TextStyle(color: colours.muted, fontSize: 12),
          ),
        ],
      );

  Widget _cartItems(BuildContext context, CartController cart) {
    return Column(
      children: [
        for (final item in cart.items) ...[
          _CartProductCard(
            item: item,
            onIncrease: () async {
              final ok = await cart.updateQuantity(
                cartId: item.cartId,
                quantity: item.quantity + 1,
              );
              if (!ok && mounted) {
                _message(context, cart.errorMessage ?? 'Unable to update quantity.');
              }
            },
            onDecrease: () async {
  if (item.quantity <= 1) {
    final ok = await cart.removeCartItem(
      cartId: item.cartId,
    );

    if (mounted) {
      _message(
        context,
        ok
            ? '${item.productName} removed from your bag.'
            : (cart.errorMessage ?? 'Unable to remove this item.'),
        success: ok,
      );
    }
    return;
  }

  final ok = await cart.updateQuantity(
    cartId: item.cartId,
    quantity: item.quantity - 1,
  );

  if (!ok && mounted) {
    _message(
      context,
      cart.errorMessage ?? 'Unable to update quantity.',
    );
  }
},
            onRemove: () async {
              final ok = await cart.removeCartItem(cartId: item.cartId);
              if (mounted) {
                _message(
                  context,
                  ok ? '${item.productName} removed from your bag.'
                     : (cart.errorMessage ?? 'Unable to remove this item.'),
                  success: ok,
                );
              }
            },
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _orderSummary(BuildContext context, CartController cart) {
    final amount = _money(cart.totalAmount);
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9DDD3)),
        boxShadow: [
          BoxShadow(
            color: colours.burgundy.withOpacity(.055),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ORDER SUMMARY',
            style: TextStyle(
              color: colours.gold,
              fontSize: 9,
              letterSpacing: 1.7,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your order',
            style: TextStyle(
              color: colours.burgundy,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 22),
          _summaryRow('Items', '${cart.totalQuantity}'),
          const SizedBox(height: 13),
          _summaryRow('Subtotal', '₹$amount'),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFEDE3DB)),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(
                    color: colours.burgundy,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '₹$amount',
                style: const TextStyle(
                  color: colours.burgundy,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Delivery charges and applicable taxes will be confirmed at checkout.',
            style: TextStyle(color: colours.muted, fontSize: 9, height: 1.5),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 53,
            child: ElevatedButton(
              onPressed: _handleCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'PLACE ORDER',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, color: colours.gold, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your checkout details will be handled securely.',
                  style: TextStyle(color: colours.muted, fontSize: 10, height: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F0E9),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              children: [
                Icon(Icons.local_shipping_outlined, color: colours.gold, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Final delivery charges are calculated during checkout.',
                    style: TextStyle(
                      color: colours.burgundy,
                      fontSize: 10,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) => Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: colours.muted, fontSize: 12),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? colours.burgundy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );

  Widget _continueShopping(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('CONTINUE SHOPPING'),
          style: TextButton.styleFrom(
            foregroundColor: colours.burgundy,
            textStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: .7,
            ),
          ),
        ),
      );

  Widget _emptyCart(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 65),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                Container(
                  width: 118,
                  height: 118,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2E8DF),
                    shape: BoxShape.circle,
                    border: Border.all(color: colours.gold.withOpacity(.55)),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: colours.burgundy,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Your bag is waiting',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'You have not added anything yet. Explore our faith-inspired collection and find something meaningful.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colours.muted, fontSize: 12, height: 1.7),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const ShopPage(),
    ),
  );
},
                    icon: const Icon(Icons.storefront_outlined, size: 17),
                    label: const Text('EXPLORE THE SHOP'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colours.burgundy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .7,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _CartProductCard extends StatelessWidget {
  const _CartProductCard({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  final CartItemModel item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final image = item.displayImage ?? '';
    final isNetworkImage =
        image.startsWith('http://') || image.startsWith('https://');

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE9DDD3)),
        boxShadow: [
          BoxShadow(
            color: colours.burgundy.withValues(alpha: 0.04),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 116,
            height: 125,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF8F1EA), Color(0xFFEFE3D9)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: image.isEmpty
                ? const Icon(Icons.image_not_supported_outlined, color: colours.gold)
                : (isNetworkImage
                    ? Image.network(
                        image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_not_supported_outlined,
                          color: colours.gold,
                        ),
                      )
                    : Image.asset(
                        image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_not_supported_outlined,
                          color: colours.gold,
                        ),
                      )),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CHRIST ZONE',
                  style: TextStyle(
                    color: colours.gold,
                    fontSize: 8,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: colours.burgundy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if ((item.variantName ?? '').isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    'Variant: ${item.variantName}',
                    style: const TextStyle(color: colours.muted, fontSize: 10),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  '₹${_formatMoney(item.displayPrice)}',
                  style: const TextStyle(
                    color: colours.burgundy,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _quantityButton(Icons.remove_rounded, onDecrease),
                    SizedBox(
                      width: 25,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: colours.burgundy,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    _quantityButton(Icons.add_rounded, onIncrease),
                    const SizedBox(width: 7),
                    TextButton.icon(
                      onPressed: onRemove,
                      icon: const Icon(Icons.delete_outline_rounded, size: 15),
                      label: const Text('Remove'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        textStyle: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '₹${_formatMoney(item.lineTotal)}',
            style: const TextStyle(
              color: colours.burgundy,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  String _formatMoney(num? value) => (value ?? 0).toStringAsFixed(2);

  Widget _quantityButton(IconData icon, VoidCallback onPressed) => SizedBox(
        width: 29,
        height: 29,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: colours.burgundy,
            side: const BorderSide(color: Color(0xFFE3D6CC)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Icon(icon, size: 14),
        ),
      );
}




// import 'package:flutter/material.dart';
// import '../../../data/controllers/cart_controller.dart';
// import '../../../data/controllers/login_controller.dart';
// import '../../../data/models/cart_model.dart';
// import 'cart_manager.dart';
// import '../widgets/footer.dart';
// import '../widgets/appbar.dart';
// import '../../../core/storage/colours.dart';
// import '../wishlist/wishlist_page.dart';
// import '../shop/shop_page.dart';
// import '../bulkOrders/bulk_order_page.dart';
// import '../aboutUs/about_us.dart';
// import '../contactUs/contact_us_page.dart';
// import '../login/login_page.dart';
// import '../orders/place_order_page.dart';

// class CartScreen extends StatefulWidget {
//   const CartScreen({super.key});

//   @override
//   State<CartScreen> createState() => _CartScreenState();
// }

// class _CartScreenState extends State<CartScreen> {
//   final CartController cartController = CartController.instance;

//   bool _guestCartReady = false;

//   @override
//   void initState() {
//     super.initState();

//     if (LoginController.instance.isLoggedIn) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         cartController.fetchCart();
//       });
//     } else {
//       CartManager.instance.initialize().then((_) {
//         if (!mounted) return;
//         setState(() => _guestCartReady = true);
//       });
//     }
//   }

//   void _message(BuildContext context, String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: colours.deepBurgundy,
//       ),
//     );
//   }

//   Future<void> _handleCheckout() async {
//     if (LoginController.instance.isLoggedIn) {
//       _openCheckout();
//       return;
//     }
//     // First show a confirmation popup before opening the login page.
//     final shouldLogin = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return AlertDialog(
//           backgroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(18),
//           ),
//           title: const Text(
//             'Login Required',
//             style: TextStyle(
//               color: colours.deepBurgundy,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           content: const Text(
//             'Please log in to your CHRIST ZONE account to continue to checkout.',
//             style: TextStyle(
//               color: colours.muted,
//               height: 1.5,
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(dialogContext).pop(false),
//               child: const Text(
//                 'CANCEL',
//                 style: TextStyle(color: colours.muted),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () => Navigator.of(dialogContext).pop(true),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: colours.burgundy,
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(9),
//                 ),
//               ),
//               child: const Text('LOGIN'),
//             ),
//           ],
//         );
//       },
//     );

//     if (!mounted || shouldLogin != true) return;
//     final loginSuccess = await Navigator.of(context).push<bool>(
//       MaterialPageRoute<bool>(
//         builder: (_) => const ChristZoneLoginPage(
//           returnToPreviousPage: true,
//         ),
//       ),
//     );

//     if (!mounted) return;

//     if (loginSuccess != true ||
//         !LoginController.instance.isLoggedIn) {
//       return;
//     }
//     _message(context, 'Login successful. You can now proceed to checkout.');
//   }

//   void _openCheckout() {
//     Navigator.of(context).push(
//       MaterialPageRoute<void>(
//         builder: (_) => const OrdersPage(),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: colours.cream,
//       body: AnimatedBuilder(
//         animation: Listenable.merge([
//           cartController,
//           CartManager.instance,
//           LoginController.instance,
//         ]),
//         builder: (context, _) {
//           final cart = cartController;
//           final guestCart = CartManager.instance;
//           final isLoggedIn = LoginController.instance.isLoggedIn;
//           final cartData = cart.cart;
//           final compact = MediaQuery.sizeOf(context).width < 850;

//           return Column(
//             children: [
//               ChristZoneAppBar(
//                 activePage: 'Cart',
//                 onHomeTap: () {
//                   Navigator.of(context).popUntil((route) => route.isFirst);
//                 },
//                 onShopTap: () {
//                   Navigator.of(context).push(
//                     MaterialPageRoute(builder: (_) => ShopPage()),
//                   );
//                 },
//                 onBulkOrdersTap: () {
//                   Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) => const ChristZoneBulkOrdersPage(),
//                     ),
//                   );
//                 },
//                 onAboutUsTap: () {
//                   Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) => const ChristZoneAboutUsPage(),
//                     ),
//                   );
//                 },
//                 onContactUsTap: () {
//                   Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) => const ChristZoneContactUsPage(),
//                     ),
//                   );
//                 },
//                 onWishlistTap: () {
//                   Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) => const WishlistPage(),
//                     ),
//                   );
//                 },
//                 onCartTap: () {
//                   _message(context, 'You are already viewing your shopping bag.');
//                 },
//                 onSearchSubmitted: (query) {
//                   final value = query.trim();
//                   if (value.isEmpty) return;
//                   Navigator.of(context).push(
//                     MaterialPageRoute(
//                       builder: (_) => ShopPage(initialSearch: value),
//                     ),
//                   );
//                 },
//               ),
//               Expanded(
//                 child: CustomScrollView(
//                   slivers: [
//                     SliverToBoxAdapter(
//                       child: Center(
//                         child: ConstrainedBox(
//                           constraints: const BoxConstraints(maxWidth: 1320),
//                           child: Padding(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: compact ? 18 : 48,
//                               vertical: compact ? 25 : 38,
//                             ),
//                             child: isLoggedIn
//                                 ? (cart.isLoading && cartData == null
//                                     ? const Padding(
//                                         padding: EdgeInsets.symmetric(vertical: 90),
//                                         child: Center(
//                                           child: CircularProgressIndicator(
//                                             color: colours.burgundy,
//                                           ),
//                                         ),
//                                       )
//                                     : cart.errorMessage != null && cartData == null
//                                         ? _cartLoadError(context, cart.errorMessage!)
//                                         : cart.items.isEmpty
//                                             ? _emptyCart(context)
//                                             : Column(
//                                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                                 children: [
//                                                   _pageHeading(cart.totalItems),
//                                                   const SizedBox(height: 25),
//                                                   compact
//                                                       ? Column(
//                                                           children: [
//                                                             _cartItems(context, cart),
//                                                             const SizedBox(height: 22),
//                                                             _orderSummary(context, cart),
//                                                           ],
//                                                         )
//                                                       : Row(
//                                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                                           children: [
//                                                             Expanded(
//                                                               flex: 7,
//                                                               child: _cartItems(context, cart),
//                                                             ),
//                                                             const SizedBox(width: 26),
//                                                             Expanded(
//                                                               flex: 4,
//                                                               child: _orderSummary(context, cart),
//                                                             ),
//                                                           ],
//                                                         ),
//                                                   const SizedBox(height: 34),
//                                                   _continueShopping(context),
//                                                 ],
//                                               ))
//                                 : (!_guestCartReady
//                                     ? const Padding(
//                                         padding: EdgeInsets.symmetric(vertical: 90),
//                                         child: Center(
//                                           child: CircularProgressIndicator(
//                                             color: colours.burgundy,
//                                           ),
//                                         ),
//                                       )
//                                     : guestCart.items.isEmpty
//                                         ? _emptyCart(context)
//                                         : Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               _pageHeading(guestCart.itemCount),
//                                               const SizedBox(height: 25),
//                                               compact
//                                                   ? Column(
//                                                       children: [
//                                                         _guestCartItems(context, guestCart),
//                                                         const SizedBox(height: 22),
//                                                         _guestOrderSummary(context, guestCart),
//                                                       ],
//                                                     )
//                                                   : Row(
//                                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                                       children: [
//                                                         Expanded(
//                                                           flex: 7,
//                                                           child: _guestCartItems(context, guestCart),
//                                                         ),
//                                                         const SizedBox(width: 26),
//                                                         Expanded(
//                                                           flex: 4,
//                                                           child: _guestOrderSummary(context, guestCart),
//                                                         ),
//                                                       ],
//                                                     ),
//                                               const SizedBox(height: 34),
//                                               _continueShopping(context),
//                                             ],
//                                           )), 
//                           ),
//                         ),
//                       ),
//                     ),
//                     SliverToBoxAdapter(
//                       child: ChristZoneFooter(
//                         onLinkTap: (label) => _message(
//                           context,
//                           '$label page will be connected later.',
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   Widget _cartLoadError(BuildContext context, String error) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 20),
//       child: Center(
//         child: Column(
//           children: [
//             const Icon(Icons.cloud_off_outlined, size: 48, color: colours.gold),
//             const SizedBox(height: 14),
//             const Text(
//               'Unable to load your bag',
//               style: TextStyle(
//                 color: colours.deepBurgundy,
//                 fontSize: 22,
//                 fontWeight: FontWeight.w900,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               error,
//               textAlign: TextAlign.center,
//               style: const TextStyle(color: colours.muted, fontSize: 12),
//             ),
//             const SizedBox(height: 18),
//             ElevatedButton(
//               onPressed: () => cartController.fetchCart(),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: colours.burgundy,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('TRY AGAIN'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _money(num? value) => (value ?? 0).toStringAsFixed(2);

//   Widget _pageHeading(int count) => Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'YOUR SELECTION',
//             style: TextStyle(
//               color: colours.gold,
//               fontSize: 10,
//               letterSpacing: 2,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 7),
//           const Text(
//             'Shopping Bag',
//             style: TextStyle(
//               color: colours.deepBurgundy,
//               fontSize: 32,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             '$count ${count == 1 ? 'item' : 'items'} in your bag',
//             style: const TextStyle(color: colours.muted, fontSize: 12),
//           ),
//         ],
//       );

//   Widget _cartItems(BuildContext context, CartController cart) {
//     return Column(
//       children: [
//         for (final item in cart.items) ...[
//           _CartProductCard(
//             item: item,
//             onIncrease: () async {
//               final ok = await cart.updateQuantity(
//                 cartId: item.cartId,
//                 quantity: item.quantity + 1,
//               );
//               if (!ok && mounted) {
//                 _message(context, cart.errorMessage ?? 'Unable to update quantity.');
//               }
//             },
//             onDecrease: () async {
//               if (item.quantity <= 1) {
//                 _message(context, 'Minimum quantity is 1. Remove the item instead.');
//                 return;
//               }
//               final ok = await cart.updateQuantity(
//                 cartId: item.cartId,
//                 quantity: item.quantity - 1,
//               );
//               if (!ok && mounted) {
//                 _message(context, cart.errorMessage ?? 'Unable to update quantity.');
//               }
//             },
//             onRemove: () async {
//               final ok = await cart.removeCartItem(cartId: item.cartId);
//               if (mounted) {
//                 _message(
//                   context,
//                   ok ? '${item.productName} removed from your bag.'
//                      : (cart.errorMessage ?? 'Unable to remove this item.'),
//                 );
//               }
//             },
//           ),
//           const SizedBox(height: 14),
//         ],
//       ],
//     );
//   }


//   Widget _guestCartItems(BuildContext context, CartManager cart) {
//     return Column(
//       children: [
//         for (final item in cart.items) ...[
//           _GuestCartProductCard(
//             item: item,
//             onIncrease: () {
//               cart.updateQuantity(item, item.quantity + 1);
//             },
//             onDecrease: () {
//               if (item.quantity <= 1) {
//                 _message(context, 'Minimum quantity is 1. Remove the item instead.');
//                 return;
//               }
//               cart.updateQuantity(item, item.quantity - 1);
//             },
//             onRemove: () {
//               cart.remove(item);
//               _message(context, '${item.product.name} removed from your bag.');
//             },
//           ),
//           const SizedBox(height: 14),
//         ],
//       ],
//     );
//   }

//   Widget _guestOrderSummary(BuildContext context, CartManager cart) {
//     final subtotal = cart.subtotal;
//     final shipping = cart.shippingCharge;
//     final total = cart.total;

//     return Container(
//       padding: const EdgeInsets.all(23),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: const Color(0xFFE9DDD3)),
//         boxShadow: [
//           BoxShadow(
//             color: colours.burgundy.withOpacity(.055),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'ORDER SUMMARY',
//             style: TextStyle(
//               color: colours.gold,
//               fontSize: 9,
//               letterSpacing: 1.7,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 10),
//           const Text(
//             'Your order',
//             style: TextStyle(
//               color: colours.burgundy,
//               fontSize: 21,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 22),
//           _summaryRow('Items', '${cart.itemCount}'),
//           const SizedBox(height: 13),
//           _summaryRow('Subtotal', '₹${_money(subtotal)}'),
//           const SizedBox(height: 13),
//           _summaryRow(
//             'Delivery',
//             shipping == 0 ? 'FREE' : '₹${_money(shipping)}',
//           ),
//           const SizedBox(height: 16),
//           const Divider(color: Color(0xFFEDE3DB)),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               const Expanded(
//                 child: Text(
//                   'Total',
//                   style: TextStyle(
//                     color: colours.burgundy,
//                     fontSize: 15,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//               ),
//               Text(
//                 '₹${_money(total)}',
//                 style: const TextStyle(
//                   color: colours.burgundy,
//                   fontSize: 23,
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           const Text(
//             'Guest cart totals are estimates. Final delivery charges and taxes are confirmed at checkout.',
//             style: TextStyle(color: colours.muted, fontSize: 9, height: 1.5),
//           ),
//           const SizedBox(height: 22),
//           SizedBox(
//             width: double.infinity,
//             height: 53,
//             child: ElevatedButton(
//               onPressed: _handleCheckout,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: colours.burgundy,
//                 foregroundColor: Colors.white,
//                 elevation: 3,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(13),
//                 ),
//               ),
//               child: const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     'LOGIN TO CONTINUE',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w900,
//                       letterSpacing: .8,
//                     ),
//                   ),
//                   SizedBox(width: 8),
//                   Icon(Icons.arrow_forward_rounded, size: 16),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//           const Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Icon(Icons.lock_outline_rounded, color: colours.gold, size: 16),
//               SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   'Your guest bag is saved on this device. Sign in to continue.',
//                   style: TextStyle(color: colours.muted, fontSize: 10, height: 1.5),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _orderSummary(BuildContext context, CartController cart) {
//     final amount = _money(cart.totalAmount);
//     return Container(
//       padding: const EdgeInsets.all(23),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: const Color(0xFFE9DDD3)),
//         boxShadow: [
//           BoxShadow(
//             color: colours.burgundy.withOpacity(.055),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'ORDER SUMMARY',
//             style: TextStyle(
//               color: colours.gold,
//               fontSize: 9,
//               letterSpacing: 1.7,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 10),
//           const Text(
//             'Your order',
//             style: TextStyle(
//               color: colours.burgundy,
//               fontSize: 21,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 22),
//           _summaryRow('Items', '${cart.totalQuantity}'),
//           const SizedBox(height: 13),
//           _summaryRow('Subtotal', '₹$amount'),
//           const SizedBox(height: 16),
//           const Divider(color: Color(0xFFEDE3DB)),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               const Expanded(
//                 child: Text(
//                   'Total',
//                   style: TextStyle(
//                     color: colours.burgundy,
//                     fontSize: 15,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//               ),
//               Text(
//                 '₹$amount',
//                 style: const TextStyle(
//                   color: colours.burgundy,
//                   fontSize: 23,
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           const Text(
//             'Delivery charges and applicable taxes will be confirmed at checkout.',
//             style: TextStyle(color: colours.muted, fontSize: 9, height: 1.5),
//           ),
//           const SizedBox(height: 22),
//           SizedBox(
//             width: double.infinity,
//             height: 53,
//             child: ElevatedButton(
//               onPressed: _handleCheckout,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: colours.burgundy,
//                 foregroundColor: Colors.white,
//                 elevation: 3,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(13),
//                 ),
//               ),
//               child: const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     'PLACE ORDER',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w900,
//                       letterSpacing: .8,
//                     ),
//                   ),
//                   SizedBox(width: 8),
//                   Icon(Icons.arrow_forward_rounded, size: 16),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//           const Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Icon(Icons.lock_outline_rounded, color: colours.gold, size: 16),
//               SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   'Your checkout details will be handled securely.',
//                   style: TextStyle(color: colours.muted, fontSize: 10, height: 1.5),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 17),
//           Container(
//             padding: const EdgeInsets.all(13),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF7F0E9),
//               borderRadius: BorderRadius.circular(13),
//             ),
//             child: const Row(
//               children: [
//                 Icon(Icons.local_shipping_outlined, color: colours.gold, size: 20),
//                 SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     'Final delivery charges are calculated during checkout.',
//                     style: TextStyle(
//                       color: colours.burgundy,
//                       fontSize: 10,
//                       height: 1.4,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _summaryRow(String label, String value, {Color? valueColor}) => Row(
//         children: [
//           Expanded(
//             child: Text(
//               label,
//               style: const TextStyle(color: colours.muted, fontSize: 12),
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               color: valueColor ?? colours.burgundy,
//               fontSize: 12,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       );

//   Widget _continueShopping(BuildContext context) => Align(
//         alignment: Alignment.centerLeft,
//         child: TextButton.icon(
//           onPressed: () => Navigator.maybePop(context),
//           icon: const Icon(Icons.arrow_back_rounded, size: 16),
//           label: const Text('CONTINUE SHOPPING'),
//           style: TextButton.styleFrom(
//             foregroundColor: colours.burgundy,
//             textStyle: const TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w900,
//               letterSpacing: .7,
//             ),
//           ),
//         ),
//       );

//   Widget _emptyCart(BuildContext context) => Padding(
//         padding: const EdgeInsets.symmetric(vertical: 65),
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 460),
//             child: Column(
//               children: [
//                 Container(
//                   width: 118,
//                   height: 118,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFF2E8DF),
//                     shape: BoxShape.circle,
//                     border: Border.all(color: colours.gold.withOpacity(.55)),
//                   ),
//                   child: const Icon(
//                     Icons.shopping_bag_outlined,
//                     color: colours.burgundy,
//                     size: 48,
//                   ),
//                 ),
//                 const SizedBox(height: 25),
//                 const Text(
//                   'Your bag is waiting',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: colours.deepBurgundy,
//                     fontSize: 26,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 const Text(
//                   'You have not added anything yet. Explore our faith-inspired collection and find something meaningful.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(color: colours.muted, fontSize: 12, height: 1.7),
//                 ),
//                 const SizedBox(height: 24),
//                 SizedBox(
//                   height: 50,
//                   child: ElevatedButton.icon(
//                     onPressed: () => Navigator.maybePop(context),
//                     icon: const Icon(Icons.storefront_outlined, size: 17),
//                     label: const Text('EXPLORE THE SHOP'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: colours.burgundy,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(horizontal: 24),
//                       shape: const StadiumBorder(),
//                       textStyle: const TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w900,
//                         letterSpacing: .7,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
// }

// class _CartProductCard extends StatelessWidget {
//   const _CartProductCard({
//     required this.item,
//     required this.onIncrease,
//     required this.onDecrease,
//     required this.onRemove,
//   });

//   final CartItemModel item;
//   final VoidCallback onIncrease;
//   final VoidCallback onDecrease;
//   final VoidCallback onRemove;

//   @override
//   Widget build(BuildContext context) {
//     final image = item.displayImage ?? '';
//     final isNetworkImage =
//         image.startsWith('http://') || image.startsWith('https://');

//     return Container(
//       padding: const EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(19),
//         border: Border.all(color: const Color(0xFFE9DDD3)),
//         boxShadow: [
//           BoxShadow(
//             color: colours.burgundy.withValues(alpha: 0.04),
//             blurRadius: 13,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 116,
//             height: 125,
//             padding: const EdgeInsets.all(9),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFFF8F1EA), Color(0xFFEFE3D9)],
//               ),
//               borderRadius: BorderRadius.circular(14),
//             ),
//             child: image.isEmpty
//                 ? const Icon(Icons.image_not_supported_outlined, color: colours.gold)
//                 : (isNetworkImage
//                     ? Image.network(
//                         image,
//                         fit: BoxFit.contain,
//                         errorBuilder: (_, __, ___) => const Icon(
//                           Icons.image_not_supported_outlined,
//                           color: colours.gold,
//                         ),
//                       )
//                     : Image.asset(
//                         image,
//                         fit: BoxFit.contain,
//                         errorBuilder: (_, __, ___) => const Icon(
//                           Icons.image_not_supported_outlined,
//                           color: colours.gold,
//                         ),
//                       )),
//           ),
//           const SizedBox(width: 15),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'CHRIST ZONE',
//                   style: TextStyle(
//                     color: colours.gold,
//                     fontSize: 8,
//                     letterSpacing: 1.1,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   item.productName,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     color: colours.burgundy,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 if ((item.variantName ?? '').isNotEmpty) ...[
//                   const SizedBox(height: 7),
//                   Text(
//                     'Variant: ${item.variantName}',
//                     style: const TextStyle(color: colours.muted, fontSize: 10),
//                   ),
//                 ],
//                 const SizedBox(height: 8),
//                 Text(
//                   '₹${_formatMoney(item.displayPrice)}',
//                   style: const TextStyle(
//                     color: colours.burgundy,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 const SizedBox(height: 9),
//                 Wrap(
//                   crossAxisAlignment: WrapCrossAlignment.center,
//                   spacing: 6,
//                   runSpacing: 5,
//                   children: [
//                     _quantityButton(Icons.remove_rounded, onDecrease),
//                     SizedBox(
//                       width: 25,
//                       child: Text(
//                         '${item.quantity}',
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(
//                           color: colours.burgundy,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w900,
//                         ),
//                       ),
//                     ),
//                     _quantityButton(Icons.add_rounded, onIncrease),
//                     const SizedBox(width: 7),
//                     TextButton.icon(
//                       onPressed: onRemove,
//                       icon: const Icon(Icons.delete_outline_rounded, size: 15),
//                       label: const Text('Remove'),
//                       style: TextButton.styleFrom(
//                         foregroundColor: Colors.red,
//                         padding: const EdgeInsets.symmetric(horizontal: 5),
//                         textStyle: const TextStyle(fontSize: 10),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 8),
//           Text(
//             '₹${_formatMoney(item.lineTotal)}',
//             style: const TextStyle(
//               color: colours.burgundy,
//               fontSize: 13,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatMoney(num? value) => (value ?? 0).toStringAsFixed(2);

//   Widget _quantityButton(IconData icon, VoidCallback onPressed) => SizedBox(
//         width: 29,
//         height: 29,
//         child: OutlinedButton(
//           onPressed: onPressed,
//           style: OutlinedButton.styleFrom(
//             padding: EdgeInsets.zero,
//             foregroundColor: colours.burgundy,
//             side: const BorderSide(color: Color(0xFFE3D6CC)),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//           child: Icon(icon, size: 14),
//         ),
//       );
// }


// class _GuestCartProductCard extends StatelessWidget {
//   const _GuestCartProductCard({
//     required this.item,
//     required this.onIncrease,
//     required this.onDecrease,
//     required this.onRemove,
//   });

//   final CartEntry item;
//   final VoidCallback onIncrease;
//   final VoidCallback onDecrease;
//   final VoidCallback onRemove;

//   @override
//   Widget build(BuildContext context) {
//     final product = item.product;
//     final image = product.image;
//     final isNetworkImage =
//         image.startsWith('http://') || image.startsWith('https://');

//     return Container(
//       padding: const EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(19),
//         border: Border.all(color: const Color(0xFFE9DDD3)),
//         boxShadow: [
//           BoxShadow(
//             color: colours.burgundy.withValues(alpha: 0.04),
//             blurRadius: 13,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 116,
//             height: 125,
//             padding: const EdgeInsets.all(9),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFFF8F1EA), Color(0xFFEFE3D9)],
//               ),
//               borderRadius: BorderRadius.circular(14),
//             ),
//             child: image.isEmpty
//                 ? const Icon(Icons.image_not_supported_outlined, color: colours.gold)
//                 : (isNetworkImage
//                     ? Image.network(
//                         image,
//                         fit: BoxFit.contain,
//                         errorBuilder: (_, __, ___) => const Icon(
//                           Icons.image_not_supported_outlined,
//                           color: colours.gold,
//                         ),
//                       )
//                     : Image.asset(
//                         image,
//                         fit: BoxFit.contain,
//                         errorBuilder: (_, __, ___) => const Icon(
//                           Icons.image_not_supported_outlined,
//                           color: colours.gold,
//                         ),
//                       )),
//           ),
//           const SizedBox(width: 15),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'CHRIST ZONE',
//                   style: TextStyle(
//                     color: colours.gold,
//                     fontSize: 8,
//                     letterSpacing: 1.1,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   product.name,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     color: colours.burgundy,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 if ((product.variantName ?? '').isNotEmpty) ...[
//                   const SizedBox(height: 7),
//                   Text(
//                     'Variant: ${product.variantName}',
//                     style: const TextStyle(color: colours.muted, fontSize: 10),
//                   ),
//                 ],
//                 const SizedBox(height: 8),
//                 Text(
//                   '₹${product.price.toStringAsFixed(2)}',
//                   style: const TextStyle(
//                     color: colours.burgundy,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 const SizedBox(height: 9),
//                 Wrap(
//                   crossAxisAlignment: WrapCrossAlignment.center,
//                   spacing: 6,
//                   runSpacing: 5,
//                   children: [
//                     _quantityButton(Icons.remove_rounded, onDecrease),
//                     SizedBox(
//                       width: 25,
//                       child: Text(
//                         '${item.quantity}',
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(
//                           color: colours.burgundy,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w900,
//                         ),
//                       ),
//                     ),
//                     _quantityButton(Icons.add_rounded, onIncrease),
//                     const SizedBox(width: 7),
//                     TextButton.icon(
//                       onPressed: onRemove,
//                       icon: const Icon(Icons.delete_outline_rounded, size: 15),
//                       label: const Text('Remove'),
//                       style: TextButton.styleFrom(
//                         foregroundColor: Colors.red,
//                         padding: const EdgeInsets.symmetric(horizontal: 5),
//                         textStyle: const TextStyle(fontSize: 10),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 8),
//           Text(
//             '₹${item.lineTotal.toStringAsFixed(2)}',
//             style: const TextStyle(
//               color: colours.burgundy,
//               fontSize: 13,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _quantityButton(IconData icon, VoidCallback onPressed) => SizedBox(
//         width: 29,
//         height: 29,
//         child: OutlinedButton(
//           onPressed: onPressed,
//           style: OutlinedButton.styleFrom(
//             padding: EdgeInsets.zero,
//             foregroundColor: colours.burgundy,
//             side: const BorderSide(color: Color(0xFFE3D6CC)),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//           child: Icon(icon, size: 14),
//         ),
//       );
// }
