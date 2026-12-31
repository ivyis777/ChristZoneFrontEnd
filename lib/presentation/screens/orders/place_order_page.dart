

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import '../../../core/storage/localstorage.dart';
import '../../../data/models/order_model.dart';
import 'order_details_page.dart';
import 'my_orders_page.dart';
import '../shop/shop_page.dart';
import '../cart/cart_screen.dart';
import '../wishlist/wishlist_page.dart';
import '../../../core/storage/colours.dart';
import '../../../data/controllers/order_controller.dart';
import '../../../data/controllers/coupon_controller.dart';
import '../../../data/controllers/login_controller.dart';
import '../widgets/appbar.dart';
import '../../../data/controllers/cart_controller.dart';
import '../../../data/controllers/razorpay_controller.dart';
import '../../../data/controllers/razorpay_verify_controller.dart';
// import '../../../services/razorpay_web_checkout.dart';
import '../../../services/razorpay_checkout.dart';

class OrdersPage extends StatefulWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onShopTap;
  final VoidCallback? onBulkOrdersTap;
  final VoidCallback? onAboutUsTap;
  final VoidCallback? onContactUsTap;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onCartTap;

  // Connect this callback to OrderDetailsPage later.
  final ValueChanged<int>? onOrderTap;

  const OrdersPage({
    super.key,
    this.onHomeTap,
    this.onShopTap,
    this.onBulkOrdersTap,
    this.onAboutUsTap,
    this.onContactUsTap,
    this.onWishlistTap,
    this.onCartTap,
    this.onOrderTap,
  });

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late final OrderController controller;
  late final RazorpayController razorpayController;
  late final RazorpayVerifyController verifyController;
  late final CouponController couponController;

  final TextEditingController _couponTextController = TextEditingController();
  final CartController cartController = CartController.instance;
  final _checkoutFormKey = GlobalKey<FormState>();
  final _shippingAddressController = TextEditingController();
  final _orderNotesController = TextEditingController();

  bool _isPlacingOrder = false;
  OrderModel? _pendingOrder;
  final LocalAddressStorage _addressStorage = LocalAddressStorage();
  List<SavedDeliveryAddress> _savedAddresses = [];

  @override
  void initState() {
    super.initState();

    if (Get.isRegistered<OrderController>()) {
      controller = Get.find<OrderController>();
    } else {
      controller = Get.put(OrderController());
    }

    razorpayController = Get.isRegistered<RazorpayController>()
        ? Get.find<RazorpayController>()
        : Get.put(RazorpayController());

    verifyController = Get.isRegistered<RazorpayVerifyController>()
        ? Get.find<RazorpayVerifyController>()
        : Get.put(RazorpayVerifyController());

    couponController = Get.isRegistered<CouponController>()
        ? Get.find<CouponController>()
        : Get.put(CouponController());

    _loadSavedAddresses();
  }

  Future<void> _loadSavedAddresses() async {
    final userId = LoginController.instance.currentUserId;

    if (userId == null) {
      debugPrint('[ADDRESS] No logged-in user ID found.');
      if (!mounted) return;
      setState(() {
        _savedAddresses = [];
        _shippingAddressController.clear();
      });
      return;
    }

    final addresses = await _addressStorage.getAddresses(userId);
    final selectedId = await _addressStorage.getSelectedAddressId(userId);

    if (!mounted) return;
    setState(() {
      _savedAddresses = addresses;
      final selected = addresses.where((item) => item.id == selectedId);
      if (selected.isNotEmpty) {
        _shippingAddressController.text = selected.first.formattedAddress;
      } else {
        _shippingAddressController.clear();
      }
    });

    debugPrint('[ADDRESS] Loaded addresses for user: $userId');
    debugPrint('[ADDRESS] Address count: ${addresses.length}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: 'Place Order',
        
            onHomeTap: widget.onHomeTap ?? () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            onShopTap: widget.onShopTap ?? () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ShopPage(),
                ),
              );
            },
            onBulkOrdersTap: widget.onBulkOrdersTap,
            onAboutUsTap: widget.onAboutUsTap,
            onContactUsTap: widget.onContactUsTap,
            onWishlistTap: widget.onWishlistTap ?? () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WishlistPage(),
                ),
              );
            },
            onCartTap: widget.onCartTap ?? () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CartScreen(),
                ),
              );
            },
            onSearchSubmitted: (_) {},
          ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 650;

                return RefreshIndicator(
                  color: colours.gold,
                  onRefresh: () async {
                    await controller.refreshOrders();
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 1150,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 18 : 35,
                            vertical: isMobile ? 25 : 40,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
  _buildPageHeader(isMobile),
  const SizedBox(height: 28),

  // NEW: Checkout section
  _buildCheckoutSection(),

  const SizedBox(height: 35),


],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // PAGE HEADER
  // ============================================

  Widget _buildPageHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   'MY ORDERS',
        //   style: TextStyle(
        //     color: colours.burgundy,
        //     fontSize: 12,
        //     fontWeight: FontWeight.w700,
        //     letterSpacing: 3,
        //   ),
        // ),
        const SizedBox(height: 10),
        Text(
          'Place Order',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: isMobile ? 28 : 36,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Review your items and enter your delivery details to place your order.',
          style: TextStyle(
            color: colours.muted,
            fontSize: isMobile ? 13 : 15,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: 65,
          height: 3,
          decoration: BoxDecoration(
            color: colours.gold,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  // ============================================
  // CHECKOUT SECTION
  // ============================================

  Widget _buildCheckoutSection() {
    return AnimatedBuilder(
      animation: cartController,
      builder: (context, _) {
        final items = cartController.items;
        final isCartEmpty = items.isEmpty;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colours.gold.withOpacity(0.30)),
            boxShadow: [
              BoxShadow(
                color: colours.deepBurgundy.withOpacity(0.05),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Form(
            key: _checkoutFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Place Your Order',
                  style: TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Enter your delivery address and review your items.',
                  style: TextStyle(color: colours.muted, fontSize: 13),
                ),
                const SizedBox(height: 22),

                // Delivery address and saved-address selector
                Text(
                  'DELIVERY ADDRESS',
                  style: TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _shippingAddressController,
                        minLines: 3,
                        maxLines: 4,
                        readOnly: true,
                        onTap: _showAddressDialog,
                        decoration: InputDecoration(
                          hintText: 'Select your delivery address',
                          hintStyle: TextStyle(color: colours.muted.withOpacity(0.8)),
                          filled: true,
                          fillColor: const Color(0xFFFFFCF9),
                          contentPadding: const EdgeInsets.all(16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colours.gold.withOpacity(0.45)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colours.gold.withOpacity(0.45)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: colours.burgundy, width: 1.5),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 10) {
                            return 'Please select a complete delivery address';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 54,
                      child: OutlinedButton.icon(
                        onPressed: _showAddressDialog,
                        icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                        label: Text(_savedAddresses.isEmpty ? 'Add' : 'Change'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colours.burgundy,
                          side: BorderSide(color: colours.gold.withOpacity(0.8)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // Products in the cart
                Row(
                  children: [
                    Text(
                      'Your Products',
                      style: TextStyle(
                        color: colours.deepBurgundy,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${items.length} ${items.length == 1 ? 'PRODUCT' : 'PRODUCTS'}',
                      style: const TextStyle(
                        color: colours.gold,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (isCartEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colours.cream,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Your cart is empty. Add products before placing an order.',
                      style: TextStyle(color: colours.muted),
                    ),
                  )
                else
                  ...items.map((item) {
                    final image = item.displayImage ?? '';
                    final isNetworkImage = image.startsWith('http://') ||
                        image.startsWith('https://');

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFCF9),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: const Color(0xFFE9DDD3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 88,
                              height: 96,
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5EEE7),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: image.isEmpty
                                  ? const Icon(
                                      Icons.image_not_supported_outlined,
                                      color: colours.gold,
                                    )
                                  : isNetworkImage
                                      ? Image.network(
                                          image,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                            Icons.image_not_supported_outlined,
                                            color: colours.gold,
                                          ),
                                        )
                                      : Image.asset(
                                          image,
                                          fit: BoxFit.contain,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                            Icons.image_not_supported_outlined,
                                            color: colours.gold,
                                          ),
                                        ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: colours.deepBurgundy,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if ((item.variantName ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      'Variant: ${item.variantName}',
                                      style: TextStyle(
                                        color: colours.muted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 7),
                                  Text(
                                    'Unit price: ${_currency(item.displayPrice.toDouble())}',
                                    style: TextStyle(
                                      color: colours.muted,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Quantity: ${item.quantity}',
                                    style: TextStyle(
                                      color: colours.deepBurgundy,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _currency(item.lineTotal.toDouble()),
                              style: TextStyle(
                                color: colours.burgundy,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 18),

                // Coupon code entry
                _buildCouponSection(),

                const SizedBox(height: 18),
                Divider(color: colours.gold.withOpacity(0.35)),
                const SizedBox(height: 14),

                // Order totals. Discount and final amount come from the API.
                _checkoutSummaryRow(
                  'Total Items',
                  '${cartController.totalQuantity}',
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final applied = couponController.appliedCoupon.value;

                  return Column(
                    children: [
                      _checkoutSummaryRow(
                        'Total Amount',
                        _currency(
                          applied?.totalAmount ?? cartController.totalAmount,
                        ),
                      ),
                      if (applied != null) ...[
                        const SizedBox(height: 10),
                        _checkoutSummaryRow(
                          'Coupon Discount',
                          '- ${_currency(applied.appliedDiscount)}',
                        ),
                      ],
                      const SizedBox(height: 10),
                      _checkoutSummaryRow(
                        'Final Amount',
                        _currency(
                          applied?.finalAmount ?? cartController.totalAmount,
                        ),
                        isTotal: true,
                      ),
                    ],
                  );
                }),

                const SizedBox(height: 22),
                Center(
  child: SizedBox(
    width: 200, // Adjust width as needed
                  child: ElevatedButton(
                    onPressed: isCartEmpty || _isPlacingOrder
                        ? null
                        : _placeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colours.burgundy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: _isPlacingOrder
                        ? const SizedBox(
                            height: 21,
                            width: 21,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'PLACE ORDER',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                  ),
                ),),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================
  // COUPON SECTION
  // ============================================

  Widget _buildCouponSection() {
    return Obx(() {
      final applied = couponController.appliedCoupon.value;
      final isApplied = applied != null;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF9),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: colours.gold.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'APPLY COUPON',
              style: TextStyle(
                color: colours.deepBurgundy,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            if (isApplied) ...[
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${applied.couponCode ?? couponController.appliedCouponCode.value} applied',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: couponController.isRemovingCoupon.value
                        ? null
                        : () async {
                            final removed = await couponController.removeCoupon();
                            if (!mounted) return;
                            if (removed) {
                              _couponTextController.clear();
                            }
                          },
                    child: couponController.isRemovingCoupon.value
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('REMOVE'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _checkoutSummaryRow(
                'Discount applied',
                '- ${_currency(applied.appliedDiscount)}',
              ),
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _couponTextController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'Enter coupon code',
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 15,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: colours.gold.withOpacity(0.5),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: colours.burgundy,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: couponController.isApplyingCoupon.value
                          ? null
                          : () async {
                              FocusScope.of(context).unfocus();
                              await couponController.applyCoupon(
                                _couponTextController.text,
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colours.burgundy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: couponController.isApplyingCoupon.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'APPLY',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ],
            if (couponController.errorMessage.value.isNotEmpty) ...[
              const SizedBox(height: 9),
              Text(
                couponController.errorMessage.value,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),
            ],

          ],
        ),
      );
    });
  }

  // ============================================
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

  Future<void> _showAddressDialog() async {
    final userId = LoginController.instance.currentUserId;

    if (userId == null) {
      _showMessage('Unable to identify your account. Please log in again.');
      return;
    }

    final nameController = TextEditingController();
    final mobileController = TextEditingController();
    final emailController = TextEditingController();
    final buildingController = TextEditingController();
    final landmarkController = TextEditingController();
    final villageController = TextEditingController();
    final cityController = TextEditingController();
    final pincodeController = TextEditingController();
    final stateController = TextEditingController();
    final countryController = TextEditingController(text: 'India');
    final formKey = GlobalKey<FormState>();

    var addresses = await _addressStorage.getAddresses(userId);
    var selectedId = await _addressStorage.getSelectedAddressId(userId);
    var showForm = addresses.isEmpty;
    SavedDeliveryAddress? editingAddress;
    SavedDeliveryAddress? chosenAddress;

    void editAddress(SavedDeliveryAddress address) {
      debugPrint('========== EDIT DELIVERY ADDRESS ==========');
      debugPrint('[ADDRESS EDIT] Selected address ID: ${address.id}');
      debugPrint('[ADDRESS EDIT] Existing name: ${address.name}');
      debugPrint('[ADDRESS EDIT] Existing mobile: ${address.mobile}');
      debugPrint('[ADDRESS EDIT] Existing building: ${address.building}');
      debugPrint('[ADDRESS EDIT] Existing landmark: ${address.landmark}');
      debugPrint('[ADDRESS EDIT] Existing city: ${address.city}');
      debugPrint('[ADDRESS EDIT] Existing state: ${address.state}');
      debugPrint('[ADDRESS EDIT] Existing country: ${address.country}');

      editingAddress = address;
      nameController.text = address.name;
      mobileController.text = address.mobile;
      emailController.text = address.email;
      buildingController.text = address.building;
      landmarkController.text = address.landmark;
      villageController.text = address.village;
      cityController.text = address.city;
      pincodeController.text = address.pincode;
      stateController.text = address.state;
      countryController.text = address.country;

      debugPrint('[ADDRESS EDIT] Form controllers populated.');
      debugPrint('===========================================');
      showForm = true;
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          InputDecoration decoration(String label, String hint) =>
              InputDecoration(
                labelText: label,
                hintText: hint,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: colours.burgundy, width: 1.5),
                ),
              );

          Widget field(
            TextEditingController controller,
            String label,
            String hint, {
            TextInputType keyboard = TextInputType.text,
            int maxLines = 1,
            String? Function(String?)? validator,
            List<TextInputFormatter>? formatters,
            TextCapitalization textCapitalization = TextCapitalization.none,
          }) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboard,
              textCapitalization: textCapitalization,
              maxLines: maxLines,
              inputFormatters: formatters,
              decoration: decoration(label, hint),
              validator: validator ?? (value) =>
                  value == null || value.trim().isEmpty ? 'Enter $label' : null,
            ),
          );

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(
              showForm ? (editingAddress == null ? 'Add Delivery Address' : 'Edit Address') : 'Choose Delivery Address',
              style: TextStyle(color: colours.deepBurgundy, fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: showForm
                    ? Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            field(
                              nameController,
                              'Full Name',
                              'Enter recipient name',
                              textCapitalization: TextCapitalization.words,
                              formatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                              ],
                              validator: (value) {
                                final name = value?.trim() ?? '';
                                if (name.isEmpty) return 'Please enter your name';
                                if (name.length < 2 ||
                                    !RegExp(r'^[a-zA-Z ]+$').hasMatch(name)) {
                                  return 'Enter a valid name using letters only';
                                }
                                return null;
                              },
                            ),
                            field(
                              mobileController,
                              'Mobile Number',
                              '10-digit mobile number',
                              keyboard: TextInputType.phone,
                              formatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              validator: (value) =>
                                  value == null ||
                                  !RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim())
                                      ? 'Enter a valid 10-digit mobile number'
                                      : null,
                            ),
                            field(
                              emailController,
                              'Email Address',
                              'Enter your email address',
                              keyboard: TextInputType.emailAddress,
                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (email.isEmpty) return 'Please enter your email address';
                                if (!RegExp(
                                  r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)+$",
                                ).hasMatch(email)) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            field(
                              buildingController,
                              'Building / House Name',
                              'Flat, house number, street',
                              textCapitalization: TextCapitalization.words,
                            ),
                            field(
                              landmarkController,
                              'Landmark',
                              'Nearby landmark',
                              validator: (value) => null,
                              textCapitalization: TextCapitalization.words,
                            ),
                            field(
                              villageController,
                              'Village',
                              'Enter village / centre',
                              textCapitalization: TextCapitalization.words,
                            ),
                            field(
                              cityController,
                              'City',
                              'Enter city',
                              textCapitalization: TextCapitalization.words,
                            ),
                            field(
                              pincodeController,
                              'PIN Code',
                              '6-digit PIN code',
                              keyboard: TextInputType.number,
                              formatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              validator: (value) =>
                                  value == null || !RegExp(r'^\d{6}$').hasMatch(value.trim())
                                      ? 'Enter a valid 6-digit PIN code'
                                      : null,
                            ),
                            field(
                              stateController,
                              'State',
                              'Enter state',
                              textCapitalization: TextCapitalization.words,
                            ),
                            field(
                              countryController,
                              'Country',
                              'Enter country',
                              textCapitalization: TextCapitalization.words,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (addresses.isEmpty)
                            const Text('No saved addresses yet. Add your delivery details.'),
                          ...addresses.map((address) {
                            final isSelected = address.id == selectedId;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected ? colours.burgundy : colours.gold.withOpacity(0.35),
                                  width: isSelected ? 1.5 : 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                color: const Color(0xFFFFFCF9),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  isSelected ? Icons.radio_button_checked : Icons.location_on_outlined,
                                  color: colours.burgundy,
                                ),
                                title: Text(
                                  '${address.name}  •  ${address.mobile}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(
                                  address.locationSummary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                isThreeLine: false,
                                trailing: IconButton(
                                  tooltip: 'Edit address',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () {
                                    setDialogState(() {
                                      editAddress(address);
                                    });
                                  },
                                ),
                                onTap: () => setDialogState(() => selectedId = address.id),
                              ),
                            );
                          }),
                        ],
                      ),
              ),
            ),
            actions: showForm
                ? [
                    TextButton(
                      onPressed: () {
                        if (addresses.isNotEmpty) {
                          setDialogState(() {
                            showForm = false;
                            editingAddress = null;
                          });
                        } else {
                          Navigator.pop(dialogContext);
                        }
                      },
                      child: const Text('CANCEL'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: colours.burgundy, foregroundColor: Colors.white),
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final address = SavedDeliveryAddress(
                          id: editingAddress?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                          name: nameController.text.trim(),
                          mobile: mobileController.text.trim(),
                          email: emailController.text.trim(),
                          building: buildingController.text.trim(),
                          landmark: landmarkController.text.trim(),
                          village: villageController.text.trim(),
                          city: cityController.text.trim(),
                          pincode: pincodeController.text.trim(),
                          state: stateController.text.trim(),
                          country: countryController.text.trim(),
                        );
                        debugPrint('========== SAVE DELIVERY ADDRESS ==========');
                        debugPrint('[ADDRESS SAVE] Mode: ${editingAddress == null ? 'NEW ADDRESS' : 'UPDATE EXISTING ADDRESS'}');
                        debugPrint('[ADDRESS SAVE] Address ID: ${address.id}');
                        debugPrint('[ADDRESS SAVE] Name: ${address.name}');
                        debugPrint('[ADDRESS SAVE] Mobile: ${address.mobile}');
                        debugPrint('[ADDRESS SAVE] Building: ${address.building}');
                        debugPrint('[ADDRESS SAVE] Landmark: ${address.landmark}');
                        debugPrint('[ADDRESS SAVE] City: ${address.city}');
                        debugPrint('[ADDRESS SAVE] State: ${address.state}');
                        debugPrint('[ADDRESS SAVE] Country: ${address.country}');

                        try {
                          await _addressStorage.saveAddress(userId, address);
                          addresses = await _addressStorage.getAddresses(userId);
                          await _addressStorage.selectAddress(userId, address.id);
                          selectedId = address.id;
                          chosenAddress = address;

                          debugPrint('[ADDRESS SAVE] Saved address count: ${addresses.length}');
                          debugPrint('[ADDRESS SAVE] Selected address ID: $selectedId');
                          debugPrint('[ADDRESS SAVE] Storage save successful.');

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                        } catch (error, stackTrace) {
                          debugPrint('[ADDRESS SAVE] ERROR: $error');
                          debugPrintStack(stackTrace: stackTrace);
                          if (dialogContext.mounted) {
                            _showMessage('Unable to save this address. Please try again.');
                          }
                        }
                        debugPrint('============================================');
                      },
                      child: const Text('SAVE ADDRESS'),
                    ),
                  ]
                : [
                    TextButton(
                      onPressed: () => setDialogState(() {
                        editingAddress = null;
                        nameController.clear();
                        mobileController.clear();
                        emailController.clear();
                        buildingController.clear();
                        landmarkController.clear();
                        villageController.clear();
                        cityController.clear();
                        pincodeController.clear();
                        stateController.clear();
                        countryController.text = 'India';
                        showForm = true;
                      }),
                      child: const Text('ADD NEW ADDRESS'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: colours.burgundy, foregroundColor: Colors.white),
                      onPressed: () async {
                        final matches = addresses.where((item) => item.id == selectedId);
                        if (matches.isEmpty) return;
                        final selected = matches.first;
                        debugPrint('[ADDRESS SELECT] Selected ID: ${selected.id}');
                        debugPrint('[ADDRESS SELECT] Name: ${selected.name}');
                        debugPrint('[ADDRESS SELECT] Mobile: ${selected.mobile}');
                        await _addressStorage.selectAddress(userId, selected.id);
                        chosenAddress = selected;
                        debugPrint('[ADDRESS SELECT] Saved selected address preference.');
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      },
                      child: const Text('USE THIS ADDRESS'),
                    ),
                  ],
          );
        },
      ),
    );

    // Update the checkout page only after the dialog route has been removed.
    // Calling the parent setState while the dialog's StatefulBuilder is still
    // mounted can dirty widgets in a different build scope on Flutter Web.
    if (chosenAddress != null && mounted) {
      debugPrint('[ADDRESS DIALOG] Applying selected address to checkout.');
      debugPrint('[ADDRESS DIALOG] Selected address ID: ${chosenAddress!.id}');
      debugPrint('[ADDRESS DIALOG] Formatted address: ${chosenAddress!.formattedAddress}');
      setState(() {
        _savedAddresses = addresses;
        _shippingAddressController.text = chosenAddress!.formattedAddress;
      });
    }

    // showDialog can complete while Flutter is still finishing the dialog's
    // reverse transition. Keep the controllers alive until the dialog subtree
    // has had time to unmount; disposing them immediately causes
    // "TextEditingController was used after being disposed" on Flutter Web.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    buildingController.dispose();
    landmarkController.dispose();
    villageController.dispose();
    cityController.dispose();
    pincodeController.dispose();
    stateController.dispose();
    countryController.dispose();
  }

  // PLACE ORDER
  // ============================================

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;

    if (!_checkoutFormKey.currentState!.validate()) return;

    if (cartController.items.isEmpty) {
      _showMessage('Your cart is empty.');
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      // 1. Create the store order only once. If payment was cancelled or
      // failed earlier, reuse the same pending order on the next attempt.
      if (_pendingOrder == null) {
        final address = _shippingAddressController.text.trim();
        final request = CreateOrderRequest(
          shippingAddress: address,
          billingAddress: address,
          orderNotes: '',
          couponCode: couponController.appliedCouponCode.value.isEmpty
              ? null
              : couponController.appliedCouponCode.value,
        );

        final orderCreated = await controller.createOrder(request);
        if (!mounted) return;

        if (!orderCreated) {
          throw Exception(
            controller.createOrderError.value.isNotEmpty
                ? controller.createOrderError.value
                : 'Unable to create your order.',
          );
        }

        _pendingOrder = controller.createdOrder.value;
      }

      final order = _pendingOrder;
      if (order == null) {
        throw Exception('Order details were not returned by the server.');
      }

      // 2. Create the Razorpay order using the CHRIST ZONE order ID.
      final paymentOrderCreated =
          await razorpayController.createPaymentOrder(order.orderId);
      if (!mounted) return;

      if (!paymentOrderCreated) {
        throw Exception(
          razorpayController.errorMessage.value.isNotEmpty
              ? razorpayController.errorMessage.value
              : 'Unable to initialize payment.',
        );
      }

      final paymentOrder = razorpayController.razorpayOrder.value;
      if (paymentOrder == null) {
        throw Exception('Razorpay order details are missing.');
      }

      // 3. Open Razorpay Checkout in the browser.
      final paymentResponse = await RazorpayWebCheckout.open(
        key: paymentOrder.razorpayKeyId,
        amount: paymentOrder.amount,
        currency: paymentOrder.currency,
        orderId: paymentOrder.razorpayOrderId,
      );

      if (!mounted) return;

      if (paymentResponse['status']?.toString() != 'success') {
        final wasDismissed =
            paymentResponse['status']?.toString() == 'dismissed';
        final message = paymentResponse['message']?.toString();

        await _showPaymentFailedDialog(
          wasDismissed
              ? 'You cancelled the payment. '
                  'Click PLACE ORDER again.'
              : (message?.isNotEmpty == true
                  ? message!
                  : 'Your payment could not be completed. '
                      'Your order is still pending. Please try again.'),
        );
        return;
      }

      final paymentId =
          paymentResponse['razorpay_payment_id']?.toString() ?? '';
      final signature =
          paymentResponse['razorpay_signature']?.toString() ?? '';

      if (paymentId.isEmpty || signature.isEmpty) {
        throw Exception('Payment response is incomplete.');
      }

      // 4. Verify the payment signature with the Django backend.
      final verified = await verifyController.verifyPayment(
        orderId: order.orderId,
        paymentId: paymentId,
        signature: signature,
      );

      if (!mounted) return;

      if (!verified) {
        throw Exception(
          verifyController.errorMessage.value.isNotEmpty
              ? verifyController.errorMessage.value
              : 'Payment verification failed.',
        );
      }

      // 5. Payment is confirmed by the backend. Clear the applied coupon
      // and pending-order state only after successful verification.
      couponController.clearCouponState();
      _couponTextController.clear();
      _pendingOrder = null;

      // Show a success popup before navigating to My Orders.
      await _showOrderSuccessDialog();
      if (!mounted) return;

      await cartController.fetchCart();
      if (!mounted) return;

      // 6. Open My Orders after the customer acknowledges the success popup.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const MyOrdersPage(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  Future<void> _showOrderSuccessDialog() async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: Colors.green,
          size: 54,
        ),
        title: Text(
          'Order Placed Successfully!',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        content: Text(
          'Your payment has been confirmed and your order is placed successfully. '
          'You can now view your order in My Orders.',
          textAlign: TextAlign.center,
          style: TextStyle(color: colours.muted, height: 1.45),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('VIEW MY ORDERS'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPaymentFailedDialog(String message) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(
          Icons.error_outline_rounded,
          color: Colors.red,
          size: 46,
        ),
        title: Text(
          'Payment Failed',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: colours.muted, height: 1.45),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _checkoutSummaryRow(
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? colours.deepBurgundy : colours.muted,
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }


  @override
  void dispose() {
    _shippingAddressController.dispose();
    _couponTextController.dispose();
    super.dispose();
  }

  String _currency(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() +
        value.substring(1).toLowerCase();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    return '$day/$month/$year';
  }
}
