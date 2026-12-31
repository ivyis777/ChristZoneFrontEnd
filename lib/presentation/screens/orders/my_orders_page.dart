import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'order_details_page.dart';
import '../shop/shop_page.dart';
import '../../../core/storage/colours.dart';
import '../../../data/controllers/order_controller.dart';
import '../../../data/controllers/customization_enquiry_controller.dart';
import '../../../data/controllers/bulk_order_controller.dart';
import '../../../data/models/bulk_order_model.dart';
import '../../../core/constants/app_url.dart';
import '../../../data/models/order_model.dart';
import '../widgets/appbar.dart';
import '../../../data/controllers/razorpay_controller.dart';
import '../../../data/controllers/razorpay_verify_controller.dart';
// import '../../../services/razorpay_web_checkout.dart';
import '../../../services/razorpay_checkout.dart';
import '../../../data/models/customization_enquiry_model.dart';
class MyOrdersPage extends StatefulWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onShopTap;
  final VoidCallback? onBulkOrdersTap;
  final VoidCallback? onAboutUsTap;
  final VoidCallback? onContactUsTap;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onCartTap;

  const MyOrdersPage({
    super.key,
    this.onHomeTap,
    this.onShopTap,
    this.onBulkOrdersTap,
    this.onAboutUsTap,
    this.onContactUsTap,
    this.onWishlistTap,
    this.onCartTap,
  });

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  late final OrderController controller;
  late final CustomizationEnquiryController customizationController;
  late final RazorpayController razorpayController;
  late final RazorpayVerifyController verifyController;
  final BulkOrderController bulkOrderController = BulkOrderController.instance;
  final Set<String> _processingPayments = <String>{};
  _RecentOrderType? _selectedOrderType;

  @override
  void initState() {
    super.initState();

    if (Get.isRegistered<OrderController>()) {
      controller = Get.find<OrderController>();
    } else {
      controller = Get.put(OrderController());
    }

    customizationController = CustomizationEnquiryController.instance;

    razorpayController = Get.isRegistered<RazorpayController>()
        ? Get.find<RazorpayController>()
        : Get.put(RazorpayController());

    verifyController = Get.isRegistered<RazorpayVerifyController>()
        ? Get.find<RazorpayVerifyController>()
        : Get.put(RazorpayVerifyController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      controller.fetchOrders();
      bulkOrderController.fetchMyBulkEnquiries(forceRefresh: true);
      customizationController.fetchMyEnquiries(
        forceRefresh: true,
      );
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 650;

                return RefreshIndicator(
                  color: colours.gold,
                  onRefresh: () async {
                    await Future.wait([
                      controller.refreshOrders(),
                      customizationController.fetchMyEnquiries(
                        forceRefresh: true,
                      ),
                      bulkOrderController.fetchMyBulkEnquiries(
                        forceRefresh: true,
                      ),
                    ]);
                  },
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
                              _buildPageHeader(isMobile),
                              const SizedBox(height: 28),
                              AnimatedBuilder(
                                animation: bulkOrderController,
                                builder: (context, _) => AnimatedBuilder(
                                  animation: customizationController,
                                  builder: (context, _) => Obx(
                                    () => _buildRecentOrders(isMobile),
                                  ),
                                ),
                              ),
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
  Future<void> _processEnquiryPayment({
    required int enquiryId,
    required String paymentType,
  }) async {
    final paymentKey = '$paymentType-$enquiryId';

    if (_processingPayments.contains(paymentKey)) return;

    setState(() {
      _processingPayments.add(paymentKey);
    });

    try {
      // 1. Create a Razorpay order for this enquiry.
      final created = await razorpayController.createPaymentOrder(
        enquiryId,
        paymentType: paymentType,
      );

      if (!mounted) return;

      if (!created) {
        throw Exception(
          razorpayController.errorMessage.value.isNotEmpty
              ? razorpayController.errorMessage.value
              : 'Unable to create payment order.',
        );
      }

      final paymentOrder = razorpayController.razorpayOrder.value;
      if (paymentOrder == null) {
        throw Exception('Razorpay order details are missing.');
      }

      // 2. Open Razorpay checkout.
      final paymentResponse = await RazorpayWebCheckout.open(
        key: paymentOrder.razorpayKeyId,
        amount: paymentOrder.amount,
        currency: paymentOrder.currency,
        orderId: paymentOrder.razorpayOrderId,
      );

      if (!mounted) return;

      if (paymentResponse['status']?.toString() != 'success') {
        await _showPaymentResultDialog(
          success: false,
          paymentType: paymentType,
        );
        return;
      }

      // 3. Read the payment ID and signature returned by Razorpay.
      final paymentId =
          paymentResponse['razorpay_payment_id']?.toString() ?? '';
      final signature =
          paymentResponse['razorpay_signature']?.toString() ?? '';

      if (paymentId.isEmpty || signature.isEmpty) {
        throw Exception('Payment response is incomplete.');
      }

      // 4. Verify the payment with the Django backend.
      final verified = await verifyController.verifyPayment(
        orderId: enquiryId,
        paymentId: paymentId,
        signature: signature,
        paymentType: paymentType,
      );

      if (!mounted) return;

      if (!verified) {
        throw Exception(
          verifyController.errorMessage.value.isNotEmpty
              ? verifyController.errorMessage.value
              : 'Payment verification failed.',
        );
      }

      // 5. Show success only after backend verification succeeds.
      await _showPaymentResultDialog(
        success: true,
        paymentType: paymentType,
      );

      if (!mounted) return;

      // 6. Refresh only the enquiry category that was paid.
      if (paymentType == 'bulk') {
        await bulkOrderController.fetchMyBulkEnquiries(
          forceRefresh: true,
        );
      } else if (paymentType == 'customization') {
        await customizationController.fetchMyEnquiries(
          forceRefresh: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      await _showPaymentResultDialog(
        success: false,
        paymentType: paymentType,
        message: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingPayments.remove(paymentKey);
        });
      }
    }
  }

  Future<void> _showPaymentResultDialog({
    required bool success,
    required String paymentType,
    String? message,
  }) async {
    if (!mounted) return;

    final paymentLabel = paymentType == 'bulk'
        ? 'Bulk order'
        : 'Customization order';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: Icon(
          success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
          color: success ? Colors.green : Colors.red,
          size: 54,
        ),
        title: Text(
          success ? 'Payment Successful!' : 'Payment Failed',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colours.deepBurgundy,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          success
              ? 'Your payment for the $paymentLabel has been confirmed. Your order is placed successfully.'
              : 'Your payment could not be completed. Please try again.'
                  '${message != null && message.isNotEmpty ? '\\n\\n$message' : ''}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colours.muted,
            height: 1.45,
          ),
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
            child: Text(success ? 'OK' : 'TRY AGAIN'),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Orders',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: isMobile ? 29 : 38,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'View and manage your purchases from Christ Zone.',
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
  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required int count,
    required String countLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colours.gold.withOpacity(0.13),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: colours.gold.withOpacity(0.30),
              ),
            ),
            child: Icon(
              icon,
              color: colours.burgundy,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: colours.burgundy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count $countLabel',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkEnquiries() {
    final enquiries = bulkOrderController.myEnquiries;

    if (bulkOrderController.isLoadingMyEnquiries && enquiries.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(color: colours.burgundy)),
      );
    }

    if (bulkOrderController.myEnquiriesError != null && enquiries.isEmpty) {
      return _buildMessageCard(
        icon: Icons.wifi_off_outlined,
        title: 'Unable to load bulk enquiries',
        description: bulkOrderController.myEnquiriesError!,
        buttonText: 'Try Again',
        onPressed: () => bulkOrderController.fetchMyBulkEnquiries(forceRefresh: true),
      );
    }
    if (enquiries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          icon: Icons.inventory_2_outlined,
          title: 'Bulk Order Enquiries',
          subtitle: 'Track the bulk requests you have submitted.',
          count: enquiries.length,
          countLabel: enquiries.length == 1 ? 'enquiry' : 'enquiries',
        ),
        ...enquiries.map(
            (enquiry) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildBulkEnquiryCard(enquiry),
            ),
          ),
        if (bulkOrderController.isLoadingMyEnquiries && enquiries.isNotEmpty)
          const Padding(
            padding: EdgeInsets.all(10),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
      ],
    );
  }

  Widget _buildBulkEnquiryCard(MyBulkOrderEnquiryModel enquiry) {
    final paymentKey = 'bulk-${enquiry.enquiryId}';
    final isPaying = _processingPayments.contains(paymentKey);

    final address = [
      enquiry.address,
      enquiry.city,
      enquiry.state,
      enquiry.country,
      enquiry.pincode,
    ].where((part) => part.trim().isNotEmpty).join(', ');
    final normalizedStatus = enquiry.status.trim().toLowerCase();
    final normalizedPaymentStatus = enquiry.paymentStatus.trim().toLowerCase();
    final isPaid = normalizedStatus == 'paid' ||
        normalizedPaymentStatus == 'success' ||
        normalizedPaymentStatus == 'paid';
    final hasQuotation =
        enquiry.quotedPrice != null && enquiry.quotedPrice! > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colours.gold.withOpacity(0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enquiry ID: ${enquiry.enquiryId}',
                      style: TextStyle(
                        color: colours.deepBurgundy,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatDate(enquiry.createdAt),
                      style: TextStyle(
                        color: colours.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              _buildBulkStatusBadge(enquiry.status),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: colours.gold.withOpacity(0.25)),
          const SizedBox(height: 10),

          // SELECTED PRODUCTS
          const Text(
            'SELECTED PRODUCTS',
            style: TextStyle(
              color: colours.deepBurgundy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),

          if (enquiry.products.isEmpty)
            Text(
              'Product details are not available.',
              style: TextStyle(color: colours.muted, fontSize: 12),
            )
          else
            ...enquiry.products.map((product) {
              final rawImage = product.productImage;
              final imageUrl = rawImage == null || rawImage.trim().isEmpty
                  ? null
                  : Uri.parse(AppUrl.products).resolve(rawImage).toString();

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 75,
                        height: 75,
                        color: colours.cream,
                        child: imageUrl == null
                            ? _buildImagePlaceholder()
                            : Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _buildImagePlaceholder(),
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.productName.isEmpty
                                ? 'Product #${product.productId}'
                                : product.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colours.deepBurgundy,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (product.quantity != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Quantity: ${product.quantity}',
                              style: TextStyle(
                                color: colours.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 4),

          if (enquiry.name.trim().isNotEmpty)
            _bulkDetailLine('CUSTOMER', enquiry.name),
          if (enquiry.phone.trim().isNotEmpty)
            _bulkDetailLine('PHONE', enquiry.phone),
          if (enquiry.email.trim().isNotEmpty)
            _bulkDetailLine('EMAIL', enquiry.email),
          if (address.isNotEmpty)
            _bulkDetailLine('ADDRESS', address),

          const SizedBox(height: 16),
          const Text(
            'YOUR REQUIREMENTS',
            style: TextStyle(
              color: colours.deepBurgundy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            enquiry.comment.trim().isEmpty
                ? 'No requirement details available.'
                : enquiry.comment,
            style: TextStyle(
              color: colours.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),

          if (enquiry.adminNotes != null &&
              enquiry.adminNotes!.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colours.cream,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colours.gold.withOpacity(0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ADMIN NOTES',
                    style: TextStyle(
                      color: colours.deepBurgundy,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    enquiry.adminNotes!,
                    style: TextStyle(
                      color: colours.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colours.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'QUOTATION',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hasQuotation
                      ? _currency(enquiry.quotedPrice!)
                      : 'Awaiting Quote',
                  style: TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: hasQuotation ? 23 : 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isPaid
                      ? 'Payment completed. Your final quotation is shown above.'
                      : hasQuotation
                          ? 'Final quotation received from our team.'
                          : 'Our team is reviewing your requirements.',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          if (isPaid) ...[
            const SizedBox(height: 12),
            _buildBulkPaymentDetails(enquiry),
          ],

          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: colours.gold,
                size: 17,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isPaid
                      ? 'Your payment has been confirmed successfully.'
                      : hasQuotation
                          ? 'Your quotation is ready. You can proceed with payment.'
                          : 'You will see your quotation here once it is provided.',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),

          if (hasQuotation && !isPaid) ...[
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 180,
                child: ElevatedButton(
                  onPressed: isPaying
                      ? null
                      : () => _processEnquiryPayment(
                          enquiryId: enquiry.enquiryId,
                          paymentType: 'bulk',
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colours.burgundy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isPaying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'PAY NOW',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
              ),
            ),),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderStatusBadge(String status) {
    final normalized = status.trim().toLowerCase();

    Color background;
    Color foreground;
    String label;

    switch (normalized) {
      case 'quoted':
        background = Colors.green.withOpacity(0.10);
        foreground = Colors.green.shade800;
        label = 'Quoted';
        break;
      case 'paid':
      case 'completed':
      case 'delivered':
        background = Colors.green.withOpacity(0.10);
        foreground = Colors.green.shade800;
        label = _capitalize(normalized);
        break;
      case 'processing':
      case 'confirmed':
        background = Colors.blue.withOpacity(0.10);
        foreground = Colors.blue.shade800;
        label = _capitalize(normalized);
        break;
      case 'payment_failed':
  background = Colors.red.withOpacity(0.10);
  foreground = Colors.red.shade800;
  label = 'Payment Failed';
  break;

case 'payment_pending':
  background = colours.gold.withOpacity(0.15);
  foreground = colours.deepBurgundy;
  label = 'Payment Pending';
  break;
      case 'shipped':
        background = Colors.teal.withOpacity(0.10);
        foreground = Colors.teal.shade800;
        label = 'Shipped';
        break;
      case 'cancelled':
      case 'rejected':
        background = Colors.red.withOpacity(0.10);
        foreground = Colors.red.shade800;
        label = _capitalize(normalized);
        break;
      case 'pending':
      default:
        background = colours.gold.withOpacity(0.15);
        foreground = colours.deepBurgundy;
        label = normalized.isEmpty ? 'Pending' : _capitalize(normalized);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildBulkStatusBadge(String status) {
    final normalized = status.trim().toLowerCase();

    final bool isQuoted = normalized == 'quoted';
    final Color background = isQuoted
        ? Colors.green.withOpacity(0.10)
        : colours.gold.withOpacity(0.15);
    final Color foreground =
        isQuoted ? Colors.green.shade800 : colours.deepBurgundy;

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
        _capitalize(status.isEmpty ? 'pending' : status),
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _bulkDetailLine(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: TextStyle(
                color: colours.muted,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: colours.deepBurgundy, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkPaymentDetails(MyBulkOrderEnquiryModel enquiry) {
    final paidAt = enquiry.paidAt;
    final paymentAmount = enquiry.paymentAmount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, color: Colors.green, size: 17),
              const SizedBox(width: 7),
              const Text(
                'PAYMENT PAID',
                style: TextStyle(
                  color: Color(0xFF24633B),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          if (enquiry.orderId != null) ...[
            const SizedBox(height: 10),
            _bulkDetailLine('ENQUIRY ID', enquiry.orderId.toString()),
          ],
          if (paymentAmount != null) ...[
            const SizedBox(height: 4),
            _bulkDetailLine('PAID AMOUNT', _currency(paymentAmount)),
          ],
          if (enquiry.razorpayOrderId?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 4),
            _bulkDetailLine('RAZORPAY ORDER', enquiry.razorpayOrderId!),
          ],
          if (enquiry.razorpayPaymentId?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 4),
            _bulkDetailLine('PAYMENT ID', enquiry.razorpayPaymentId!),
          ],
          if (paidAt != null) ...[
            const SizedBox(height: 4),
            _bulkDetailLine('PAID DATE', _formatIstDate(paidAt)),
            const SizedBox(height: 4),
            _bulkDetailLine('PAID TIME (IST)', _formatIstTime(paidAt)),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomizationEnquiries() {
    final enquiries = customizationController.myEnquiries;

    if (customizationController.isFetching && enquiries.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (customizationController.fetchErrorMessage != null &&
        enquiries.isEmpty) {
      return _buildMessageCard(
        icon: Icons.wifi_off_outlined,
        title: 'Unable to load customization enquiries',
        description: customizationController.fetchErrorMessage!,
        buttonText: 'Try Again',
        onPressed: () {
          customizationController.fetchMyEnquiries(forceRefresh: true);
        },
      );
    }

    // Hide this category completely when the customer has no customization enquiries.
    if (enquiries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          icon: Icons.design_services_outlined,
          title: 'Customization Enquiries',
          subtitle: 'Track your custom requests and quotations.',
          count: enquiries.length,
          countLabel: enquiries.length == 1 ? 'enquiry' : 'enquiries',
        ),
        ...enquiries.map(
          (enquiry) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildCustomizationEnquiryCard(enquiry),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomizationEnquiryCard(
    CustomerCustomizationEnquiry enquiry,
  ) {
    final paymentKey = 'customization-${enquiry.enquiryId}';
    final isPaying = _processingPayments.contains(paymentKey);

    // Keep quotation availability separate from payment status.
    final isPaid = enquiry.paymentStatus.trim().toLowerCase() == 'success';
    final hasQuotation =
        enquiry.quotedPrice != null && enquiry.quotedPrice! > 0;

    final imageUrl = enquiry.productImage;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    final fullAddress = [
      enquiry.address,
      enquiry.city,
      enquiry.state,
      enquiry.country,
      enquiry.pincode,
    ].whereType<String>()
     .where((part) => part.trim().isNotEmpty)
     .join(', ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colours.gold.withOpacity(0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 75,
                  height: 75,
                  color: colours.cream,
                  child: hasImage
                      ? Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _buildImagePlaceholder(),
                        )
                      : _buildImagePlaceholder(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      enquiry.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colours.deepBurgundy,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Enquiry ID: ${enquiry.enquiryId}',
                      style: TextStyle(
                        color: colours.deepBurgundy,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatDate(enquiry.createdAt),
                      style: TextStyle(
                        color: colours.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildOrderStatusBadge(
                isPaid ? 'paid' : hasQuotation ? 'quoted' : 'pending',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: colours.gold.withOpacity(0.25)),
          const SizedBox(height: 10),
          const Text(
            'YOUR REQUIREMENTS',
            style: TextStyle(
              color: colours.deepBurgundy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            enquiry.comment.isEmpty
                ? 'No requirement details available.'
                : enquiry.comment,
            style: TextStyle(
              color: colours.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          if ((enquiry.name ?? '').trim().isNotEmpty)
            _bulkDetailLine('CUSTOMER', enquiry.name!),

          if ((enquiry.phone ?? '').trim().isNotEmpty)
            _bulkDetailLine('PHONE', enquiry.phone!),

          if ((enquiry.email ?? '').trim().isNotEmpty)
            _bulkDetailLine('EMAIL', enquiry.email!),

          if (fullAddress.isNotEmpty)
            _bulkDetailLine('ADDRESS', fullAddress),

          const SizedBox(height: 16),
          // ADMIN NOTES / FINAL AGREED REQUIREMENTS
if (enquiry.adminNotes != null &&
    enquiry.adminNotes!.trim().isNotEmpty) ...[
  const SizedBox(height: 16),

  Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: colours.cream,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: colours.gold.withOpacity(0.35),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FINAL AGREED REQUIREMENTS',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          enquiry.adminNotes!,
          style: TextStyle(
            color: colours.muted,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ],
    ),
  ),
],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colours.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'QUOTATION',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                if (hasQuotation)
                  Text(
                    _currency(enquiry.quotedPrice!),
                    style: TextStyle(
                      color: colours.deepBurgundy,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  const Text(
                    'Awaiting Quote',
                    style: TextStyle(
                      color: colours.burgundy,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  isPaid
                      ? 'Payment completed successfully. Your final quotation is shown above.'
                      : hasQuotation
                          ? 'Final quotation received from our team.'
                          : 'Our team is reviewing your requirements.',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (isPaid) ...[
            const SizedBox(height: 12),
            _buildCustomizationPaymentDetails(enquiry),
          ],
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: colours.gold,
                size: 17,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isPaid
                      ? 'Your payment has been confirmed successfully.'
                      : hasQuotation
                          ? 'Your quotation is ready. You can proceed with payment.'
                          : 'You will see your quotation here once it is provided.',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (hasQuotation && !isPaid) ...[
            const SizedBox(height: 16),
            Center(
              child:SizedBox(
              width: 180,
              child: ElevatedButton(
                onPressed: isPaying
                    ? null
                    : () => _processEnquiryPayment(
                          enquiryId: enquiry.enquiryId,
                          paymentType: 'customization',
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colours.burgundy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isPaying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'PAY NOW',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
              ),
            ),),
          ],

        ],
      ),
    );
  }


  Widget _buildCustomizationPaymentDetails(
    CustomerCustomizationEnquiry enquiry,
  ) {
    final paidAt = enquiry.paidAt;
    final paymentAmount = enquiry.paymentAmount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, color: Colors.green, size: 17),
              const SizedBox(width: 7),
              const Text(
                'PAYMENT PAID',
                style: TextStyle(
                  color: Color(0xFF24633B),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          if (enquiry.orderId != null) ...[
            const SizedBox(height: 10),
            _bulkDetailLine('ENQUIRY ID', enquiry.orderId.toString()),
          ],
          if (paymentAmount != null) ...[
            const SizedBox(height: 4),
            _bulkDetailLine('PAID AMOUNT', _currency(paymentAmount)),
          ],
          if (paidAt != null) ...[
            const SizedBox(height: 4),
            _bulkDetailLine('PAID DATE', _formatIstDate(paidAt)),
            const SizedBox(height: 4),
            _bulkDetailLine('PAID TIME (IST)', _formatIstTime(paidAt)),
          ],
        ],
      ),
    );
  }

  String _formatIstDate(DateTime utcDate) {
    final ist = utcDate.toUtc().add(const Duration(hours: 5, minutes: 30));
    final day = ist.day.toString().padLeft(2, '0');
    final month = ist.month.toString().padLeft(2, '0');
    return '$day/$month/${ist.year}';
  }

  String _formatIstTime(DateTime utcDate) {
    final ist = utcDate.toUtc().add(const Duration(hours: 5, minutes: 30));
    final hour = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
    final minute = ist.minute.toString().padLeft(2, '0');
    final period = ist.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
  Widget _buildRecentOrders(bool isMobile) {
    // Regular orders are shown only when payment was successful.
    // Bulk and customization enquiries retain their existing behavior.
    final allRecentItems = <_RecentOrderEntry>[
      ...controller.orders
          .where((order) => order.paymentStatus.trim().toLowerCase() == 'success')
          .map((order) => _RecentOrderEntry.regular(order)),
      ...bulkOrderController.myEnquiries.map(
        (enquiry) => _RecentOrderEntry.bulk(enquiry),
      ),
      ...customizationController.myEnquiries.map(
        (enquiry) => _RecentOrderEntry.customization(enquiry),
      ),
    ];

    allRecentItems.sort((a, b) {
      final aDate = a.createdAt;
      final bDate = b.createdAt;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });

    final isLoading = controller.isLoading.value ||
        bulkOrderController.isLoadingMyEnquiries ||
        customizationController.isFetching;

    final hasError = controller.errorMessage.value.isNotEmpty ||
        bulkOrderController.myEnquiriesError != null ||
        customizationController.fetchErrorMessage != null;

    if (allRecentItems.isEmpty && isLoading) return _buildLoading();

    if (allRecentItems.isEmpty && hasError) {
      return _buildMessageCard(
        icon: Icons.wifi_off_outlined,
        title: 'Unable to load your orders',
        description: controller.errorMessage.value.isNotEmpty
            ? controller.errorMessage.value
            : bulkOrderController.myEnquiriesError ??
                customizationController.fetchErrorMessage ??
                'Please try again.',
        buttonText: 'Try Again',
        onPressed: () async {
          await Future.wait([
            controller.refreshOrders(),
            bulkOrderController.fetchMyBulkEnquiries(forceRefresh: true),
            customizationController.fetchMyEnquiries(forceRefresh: true),
          ]);
        },
      );
    }

    if (allRecentItems.isEmpty) return _buildEmptyOrders();

    final recentItems = _selectedOrderType == null
        ? allRecentItems
        : allRecentItems
            .where((entry) => entry.type == _selectedOrderType)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          icon: Icons.receipt_long_outlined,
          title: 'Recent Orders',
          subtitle: 'All your purchases and enquiries, newest first.',
          count: recentItems.length,
          countLabel: recentItems.length == 1 ? 'item' : 'items',
        ),
        const SizedBox(height: 2),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            _buildOrderTypeFilter(label: 'All', type: null),
            _buildOrderTypeFilter(
              label: 'Regular',
              type: _RecentOrderType.regular,
            ),
            _buildOrderTypeFilter(
              label: 'Bulk',
              type: _RecentOrderType.bulk,
            ),
            _buildOrderTypeFilter(
              label: 'Customised',
              type: _RecentOrderType.customization,
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (recentItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Center(
              child: Text(
                'No ${_selectedOrderType == _RecentOrderType.regular ? 'regular' : _selectedOrderType == _RecentOrderType.bulk ? 'bulk' : 'customised'} orders or enquiries found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 13,
                ),
              ),
            ),
          )
        else
          ...recentItems.map((entry) {
            Widget card;
            switch (entry.type) {
              case _RecentOrderType.regular:
                card = _buildOrderCard(entry.regularOrder!, isMobile);
                break;
              case _RecentOrderType.bulk:
                card = _buildBulkEnquiryCard(entry.bulkEnquiry!);
                break;
              case _RecentOrderType.customization:
                card = _buildCustomizationEnquiryCard(
                  entry.customizationEnquiry!,
                );
                break;
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: card,
            );
          }),
        if (controller.isRefreshing.value ||
            bulkOrderController.isLoadingMyEnquiries ||
            customizationController.isFetching)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );
  }

  Widget _buildOrderTypeFilter({
    required String label,
    required _RecentOrderType? type,
  }) {
    final isSelected = _selectedOrderType == type;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedOrderType = type;
        });
      },
      selectedColor: colours.burgundy,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : colours.deepBurgundy,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: isSelected ? colours.burgundy : colours.gold.withOpacity(0.45),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      showCheckmark: false,
    );
  }

  // ============================================
  // ORDER CARD
  // ============================================

  Widget _buildOrderCard(
    OrderModel order,
    bool isMobile,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colours.gold.withOpacity(0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ORDER HEADER
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order ID: ${order.orderId}',
                        style: TextStyle(
                          color: colours.deepBurgundy,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatDate(order.createdAt),
                        style: TextStyle(
                          color: colours.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildOrderStatusBadge(
  order.orderStatus.toLowerCase() == 'cancelled'
      ? 'cancelled'
      : order.orderStatus.toLowerCase() == 'pending'
          ? order.paymentStatus == 'failed'
              ? 'payment_failed'
              : 'payment_pending'
          : order.orderStatus.toLowerCase() == 'paid' &&
                  order.paymentStatus == 'success'
              ? 'paid'
              : order.orderStatus,
),
              ],
            ),
          ),

          Divider(
            height: 1,
            color: colours.gold.withOpacity(0.20),
          ),

          // PRODUCTS
          Padding(
            padding: const EdgeInsets.all(18),
            child: order.items.isEmpty
                ? _buildNoItemsMessage()
                : Column(
                    children: order.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: 14,
                        ),
                        child: _buildOrderItem(item, isMobile),
                      );
                    }).toList(),
                  ),
          ),

          Divider(
            height: 1,
            color: colours.gold.withOpacity(0.20),
          ),

          // TOTAL AND DETAILS BUTTON
          Padding(
            padding: const EdgeInsets.all(18),
            child: isMobile
                ? Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      _buildTotal(order),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: _buildDetailsButton(order, context),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: _buildTotal(order)),
                      _buildDetailsButton(order, context),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // ORDER ITEM
  // ============================================

  Widget _buildOrderItem(
    OrderItemModel item,
    bool isMobile,
  ) {
    final imageUrl = item.productImage ??
        (item.variantProductImages.isNotEmpty
            ? item.variantProductImages.first
            : item.productImages.isNotEmpty
                ? item.productImages.first
                : null);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 72,
            height: 72,
            color: colours.cream,
            child: imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _buildImagePlaceholder(),
                  )
                : _buildImagePlaceholder(),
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
              if (item.variantName != null &&
                  item.variantName!.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  'Variant: ${item.variantName}',
                  style: TextStyle(
                    color: colours.muted,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 5),
              Text(
                'Qty: ${item.quantity}',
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
            color: colours.deepBurgundy,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder() {
    return Icon(
      Icons.shopping_bag_outlined,
      color: colours.gold,
      size: 30,
    );
  }

  Widget _buildNoItemsMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colours.cream,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: colours.muted,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Product details are not available for this order.',
              style: TextStyle(
                color: colours.muted,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // TOTAL AMOUNT
  // ============================================

  Widget _buildTotal(OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TOTAL AMOUNT',
          style: TextStyle(
            color: colours.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          _currency(order.finalAmount),
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ============================================
  // DETAILS BUTTON
  // ============================================

 
Widget _buildDetailsButton(
  OrderModel order,
  BuildContext context,
) {
  return OutlinedButton(
    onPressed: () {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => OrderDetailsPage(
            orderId: order.orderId,
          ),
        ),
      );
    },
    style: OutlinedButton.styleFrom(
      foregroundColor: colours.burgundy,
      side: BorderSide(color: colours.gold),
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 14,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    child: const Text(
      'View Details',
      style: TextStyle(
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 100),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
  // ERROR
  Widget _buildError() {
    return _buildMessageCard(
      icon: Icons.wifi_off_outlined,
      title: 'Unable to load your orders',
      description: controller.errorMessage.value,
      buttonText: 'Try Again',
      onPressed: controller.fetchOrders,
    );
  }
  Widget _buildEmptyOrders() {
    return _buildMessageCard(
      icon: Icons.shopping_bag_outlined,
      title: 'No Orders Yet',
      description:
          'Your purchases will appear here once you place an order.',
      buttonText: 'Continue Shopping',
      onPressed: () {
        if (widget.onShopTap != null) {
          widget.onShopTap!.call();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ShopPage(),
            ),
          );
        }
      },
    );
  }

  Widget _buildMessageCard({
    required IconData icon,
    required String title,
    required String description,
    required String buttonText,
    VoidCallback? onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 45,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colours.gold.withOpacity(0.30),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 55,
            color: colours.gold,
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colours.deepBurgundy,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colours.muted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );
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

enum _RecentOrderType { regular, bulk, customization }

class _RecentOrderEntry {
  final _RecentOrderType type;
  final DateTime? createdAt;
  final OrderModel? regularOrder;
  final MyBulkOrderEnquiryModel? bulkEnquiry;
  final CustomerCustomizationEnquiry? customizationEnquiry;

  const _RecentOrderEntry._({
    required this.type,
    required this.createdAt,
    this.regularOrder,
    this.bulkEnquiry,
    this.customizationEnquiry,
  });

  factory _RecentOrderEntry.regular(OrderModel order) =>
      _RecentOrderEntry._(
        type: _RecentOrderType.regular,
        createdAt: order.createdAt,
        regularOrder: order,
      );

  factory _RecentOrderEntry.bulk(MyBulkOrderEnquiryModel enquiry) =>
      _RecentOrderEntry._(
        type: _RecentOrderType.bulk,
        createdAt: enquiry.createdAt,
        bulkEnquiry: enquiry,
      );

  factory _RecentOrderEntry.customization(
    CustomerCustomizationEnquiry enquiry,
  ) => _RecentOrderEntry._(
        type: _RecentOrderType.customization,
        createdAt: enquiry.createdAt,
        customizationEnquiry: enquiry,
      );
}
