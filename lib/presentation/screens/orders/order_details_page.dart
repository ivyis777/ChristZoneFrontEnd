
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/order_controller.dart';
import '../../../data/models/order_model.dart';
import '../widgets/appbar.dart';

class OrderDetailsPage extends StatefulWidget {
  final int orderId;

  final VoidCallback? onHomeTap;
  final VoidCallback? onShopTap;
  final VoidCallback? onBulkOrdersTap;
  final VoidCallback? onAboutUsTap;
  final VoidCallback? onContactUsTap;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onCartTap;

  const OrderDetailsPage({
    super.key,
    required this.orderId,
    this.onHomeTap,
    this.onShopTap,
    this.onBulkOrdersTap,
    this.onAboutUsTap,
    this.onContactUsTap,
    this.onWishlistTap,
    this.onCartTap,
  });

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  late final OrderController controller;

  @override
  void initState() {
    super.initState();

    if (Get.isRegistered<OrderController>()) {
      controller = Get.find<OrderController>();
    } else {
      controller = Get.put(OrderController());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.fetchOrderDetails(widget.orderId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: 'Orders',
            onHomeTap: widget.onHomeTap,
            onShopTap: widget.onShopTap,
            onBulkOrdersTap: widget.onBulkOrdersTap,
            onAboutUsTap: widget.onAboutUsTap,
            onContactUsTap: widget.onContactUsTap,
            onWishlistTap: widget.onWishlistTap,
            onCartTap: widget.onCartTap,
            onSearchSubmitted: (_) {},
          ),
          Expanded(
            child: Obx(() {
              if (controller.isDetailsLoading.value &&
                  controller.selectedOrder.value == null) {
                return _buildLoading();
              }

              if (controller.detailsError.value.isNotEmpty &&
                  controller.selectedOrder.value == null) {
                return _buildError();
              }

              final order = controller.selectedOrder.value;

              if (order == null) {
                return _buildError();
              }

              return _buildContent(order);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(OrderModel order) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return RefreshIndicator(
          color: colours.gold,
          onRefresh: () =>
              controller.fetchOrderDetails(widget.orderId),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1150),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 18 : 35,
                    vertical: isMobile ? 25 : 40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeading(isMobile),
                      const SizedBox(height: 25),
                      _buildOrderOverview(order, isMobile),
                      const SizedBox(height: 22),
                      _buildSectionTitle('Ordered Products'),
                      const SizedBox(height: 13),
                      _buildProducts(order, isMobile),
                      const SizedBox(height: 22),
                      _buildPriceSummary(order),
                      const SizedBox(height: 22),
                      _buildAddressSection(order, isMobile),
                      const SizedBox(height: 22),
                      _buildDeliverySection(order),
                      const SizedBox(height: 25),
                      // _buildCancelButton(order),
                      // const SizedBox(height: 35),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================
  // HEADING
  // ============================================

  Widget _buildHeading(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_back,
                color: colours.burgundy,
                size: 19,
              ),
              const SizedBox(width: 8),
              Text(
                'Back to Orders',
                style: TextStyle(
                  color: colours.burgundy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'ORDER DETAILS',
          style: TextStyle(
            color: colours.burgundy,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Your Purchase',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: isMobile ? 28 : 35,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Review your order and delivery information.',
          style: TextStyle(
            color: colours.muted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderOverview(
    OrderModel order,
    bool isMobile,
  ) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #${order.orderNumber?.isNotEmpty == true ? order.orderNumber : order.orderId}',
                  style: TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: isMobile ? 14 : 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _statusBadge(order.orderStatus),
            ],
          ),
          const SizedBox(height: 17),
          Divider(color: colours.gold.withOpacity(0.25)),
          const SizedBox(height: 14),
          _infoRow(
            'Order Date',
            _formatDate(order.createdAt),
          ),
          const SizedBox(height: 12),
          _infoRow(
            'Last Updated',
            _formatDate(order.updatedAt),
          ),
          const SizedBox(height: 12),
          _infoRow(
            'Total Amount',
            _currency(order.finalAmount),
            highlight: true,
          ),
        ],
      ),
    );
  }
  Widget _buildProducts(
    OrderModel order,
    bool isMobile,
  ) {
    if (order.items.isEmpty) {
      return _card(
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: colours.gold,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Product details are not available for this order.',
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _card(
      child: Column(
        children: order.items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: _productItem(item),
          );
        }).toList(),
      ),
    );
  }

  Widget _productItem(OrderItemModel item) {
    final imageUrl = item.productImage ??
        (item.variantProductImages.isNotEmpty
            ? item.variantProductImages.first
            : item.productImages.isNotEmpty
                ? item.productImages.first
                : null);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 85,
            height: 90,
            color: colours.cream,
            child: imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _productPlaceholder(),
                  )
                : _productPlaceholder(),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                style: TextStyle(
                  color: colours.deepBurgundy,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (item.variantName != null &&
                  item.variantName!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Variant: ${item.variantName}',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                'Quantity: ${item.quantity}',
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_currency(item.price)} × ${item.quantity}',
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _currency(item.totalPrice),
          style: TextStyle(
            color: colours.burgundy,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _productPlaceholder() {
    return Icon(
      Icons.shopping_bag_outlined,
      color: colours.gold,
      size: 32,
    );
  }

  // ============================================
  // PRICE SUMMARY WITH COUPON
  // ============================================

  Widget _buildPriceSummary(OrderModel order) {
    final hasCouponCode =
        order.couponCode?.trim().isNotEmpty == true;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Price Summary'),
          const SizedBox(height: 18),

          _infoRow(
            'Subtotal',
            _currency(order.totalAmount),
          ),

          const SizedBox(height: 12),

          _infoRow(
            'Discount',
            '- ${_currency(order.appliedDiscount)}',
          ),

          // Show coupon code only when a coupon was applied.
          if (hasCouponCode) ...[
            const SizedBox(height: 12),
            _infoRow(
              'Coupon Code',
              order.couponCode!.trim(),
            ),
          ],

          const SizedBox(height: 12),

          _infoRow(
            'Tax',
            _currency(order.taxAmount),
          ),

          const SizedBox(height: 12),

          _infoRow(
            'Shipping Charge',
            _currency(order.shippingCharge),
          ),

          const SizedBox(height: 25),
          Divider(color: colours.gold.withOpacity(0.3)),
          const SizedBox(height: 18),

          _infoRow(
            'Final Amount',
            _currency(order.finalAmount),
            highlight: true,
          ),
        ],
      ),
    );
  }

  // ============================================
  // SHIPPING AND BILLING ADDRESS
  // ============================================

  Widget _buildAddressSection(
    OrderModel order,
    bool isMobile,
  ) {
    final shippingAddressCard = _addressCard(
      'Shipping Address',
      order.shippingAddress,
      Icons.local_shipping_outlined,
    );

    final commentsCard = _buildOrderNotes(order);

    final hasComments =
        order.orderNotes?.trim().isNotEmpty == true ||
        order.adminDescription?.trim().isNotEmpty == true;

    if (isMobile) {
      return Column(
        children: [
          shippingAddressCard,
          if (hasComments) ...[
            const SizedBox(height: 15),
            commentsCard,
          ],
        ],
      );
    }

    if (!hasComments) {
      return shippingAddressCard;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: shippingAddressCard),
        const SizedBox(width: 15),
        Expanded(flex: 2, child: commentsCard),
      ],
    );
  }

  Widget _addressCard(
    String title,
    String? address,
    IconData icon,
  ) {
    final rawAddress = (address ?? '').replaceAll('\r', '').trim();

    String extractField(RegExp pattern, {String fallback = 'Not available'}) {
      final match = pattern.firstMatch(rawAddress);
      final value = match?.group(1)?.trim();
      return value == null || value.isEmpty ? fallback : value;
    }

    final name = extractField(
      RegExp(r'(?:^|\n)\s*Name\s*:\s*([^\n,]+)', caseSensitive: false),
      fallback: rawAddress.isNotEmpty
          ? rawAddress.split('\n').first.replaceFirst(
                RegExp(r'^Name\s*:\s*', caseSensitive: false),
                '',
              ).trim()
          : 'Not available',
    );

    final mobile = extractField(
      RegExp(
        r'(?:^|\n)\s*(?:Mobile(?:\s*Number)?|Phone(?:\s*Number)?)\s*:\s*([^\n,]+)',
        caseSensitive: false,
      ),
      fallback: rawAddress.split('\n').length > 1
          ? rawAddress.split('\n')[1].replaceFirst(
                RegExp(
                  r'^(?:Mobile(?:\s*Number)?|Phone(?:\s*Number)?)\s*:\s*',
                  caseSensitive: false,
                ),
                '',
              ).trim()
          : 'Not available',
    );

    final email = extractField(
      RegExp(r'Email\s*:\s*([^,\n]+)', caseSensitive: false),
    );

    final addressMatch = RegExp(
      r'Address\s*:\s*(.*)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(rawAddress);

    String fullAddress;
    if (addressMatch != null) {
      fullAddress = addressMatch.group(1)!.trim();
    } else {
      // Fallback for address strings that do not contain an explicit
      // "Address:" label.
      fullAddress = rawAddress
          .split('\n')
          .skip(2)
          .where((line) => !line.trim().toLowerCase().startsWith('email:'))
          .join(', ')
          .replaceFirst(RegExp(r'^Address\s*:\s*', caseSensitive: false), '')
          .trim();
    }

    fullAddress = fullAddress
        .replaceAll(RegExp(r'\s*\n\s*'), ', ')
        .replaceAll(RegExp(r',\s*,'), ', ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (fullAddress.isEmpty) {
      fullAddress = 'Address not available';
    }

    Widget detailRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 500,
              child: Text(
                label,
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.left,
                softWrap: true,
                style: TextStyle(
                  color: colours.deepBurgundy,
                  fontSize: 13,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: colours.gold,
                size: 21,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          detailRow('Name', name),
          detailRow('Mobile No.', mobile),
          detailRow('Email', email),
          detailRow('Address', fullAddress),
        ],
      ),
    );
  }

  Widget _buildDeliverySection(OrderModel order) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Delivery Information'),
          const SizedBox(height: 18),
          // _infoRow(
          //   'Courier',
          //   order.courierName ?? 'Not assigned',
          // ),
          // const SizedBox(height: 13),
          // _infoRow(
          //   'Tracking Number',
          //   order.trackingNumber ?? 'Not available',
          // ),
          // const SizedBox(height: 13),
          _infoRow(
            'Order Status',
            _capitalize(order.orderStatus),
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderNotes(OrderModel order) {
    final hasCustomerNotes =
        order.orderNotes?.trim().isNotEmpty == true;

    final hasAdminDescription =
        order.adminDescription?.trim().isNotEmpty == true;

    if (!hasCustomerNotes && !hasAdminDescription) {
      return const SizedBox.shrink();
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Comments'),
          if (hasCustomerNotes) ...[
            const SizedBox(height: 16),
            Text(
              'Your Comments',
              style: TextStyle(
                color: colours.burgundy,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              order.orderNotes!,
              style: TextStyle(
                color: colours.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
          if (hasAdminDescription) ...[
            const SizedBox(height: 17),
            Text(
              'Update from Christ Zone',
              style: TextStyle(
                color: colours.burgundy,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              order.adminDescription!,
              style: TextStyle(
                color: colours.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCancelButton(OrderModel order) {
    final status = order.orderStatus.toLowerCase();

    final canAttemptCancel =
        status != 'cancelled' &&
        status != 'delivered';

    if (!canAttemptCancel) {
      return const SizedBox.shrink();
    }

    return Obx(() {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: controller.isCancellingOrder.value
              ? null
              : () => _confirmCancellation(order),
          icon: controller.isCancellingOrder.value
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.cancel_outlined),
          label: Text(
            controller.isCancellingOrder.value
                ? 'Cancelling...'
                : 'Cancel Order',
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red.shade700,
            side: BorderSide(
              color: Colors.red.shade300,
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    });
  }

  Future<void> _confirmCancellation(OrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Cancel Order?',
            style: TextStyle(
              color: colours.deepBurgundy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this order?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: Text(
                'Keep Order',
                style: TextStyle(
                  color: colours.muted,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Cancel Order'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final success =
        await controller.cancelOrder(order.orderId);

    if (!mounted) return;

    if (success) {
      Get.snackbar(
        'Order Cancelled',
        controller.cancelResponse.value?.message ??
            'Your order has been cancelled.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: colours.deepBurgundy,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Cancellation Failed',
        controller.cancelOrderError.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  Widget _statusBadge(String status) {
    final normalized = status.toLowerCase();

    Color background;
    Color foreground;

    switch (normalized) {
      case 'confirmed':
        background = Colors.green.withOpacity(0.10);
        foreground = Colors.green.shade800;
        break;

      case 'shipped':
        background = Colors.blue.withOpacity(0.10);
        foreground = Colors.blue.shade800;
        break;

      case 'delivered':
        background = Colors.teal.withOpacity(0.10);
        foreground = Colors.teal.shade800;
        break;

      case 'cancelled':
        background = Colors.red.withOpacity(0.10);
        foreground = Colors.red.shade800;
        break;

      case 'paid':
        background = Colors.green.withOpacity(0.10);
        foreground = Colors.green.shade800;
        break;

      case 'pending':
      default:
        background = colours.gold.withOpacity(0.15);
        foreground = colours.deepBurgundy;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _capitalize(status),
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colours.gold.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: colours.deepBurgundy,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: colours.muted,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: highlight
                  ? colours.burgundy
                  : colours.deepBurgundy,
              fontSize: 13,
              fontWeight:
                  highlight ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 15),
            Text(
              'Unable to load order details',
              style: TextStyle(
                color: colours.deepBurgundy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.detailsError.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colours.muted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () =>
                  controller.fetchOrderDetails(widget.orderId),
              style: ElevatedButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
  // HELPERS
  String _currency(double amount) =>
      '₹${amount.toStringAsFixed(2)}';

  String _capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() +
        value.substring(1).toLowerCase();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';

    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');

    return '$day/$month/${local.year}';
  }
}
