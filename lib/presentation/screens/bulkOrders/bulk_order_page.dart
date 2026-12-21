
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/storage/colours.dart';
import '../../../data/controllers/bulk_order_controller.dart';
import '../../../data/controllers/login_controller.dart';
import '../../../data/models/bulk_order_model.dart';
import '../widgets/appbar.dart';
import '../widgets/footer.dart';
import '../wishlist/wishlist_page.dart';
import '../shop/shop_page.dart';
import '../cart/cart_screen.dart';
import '../aboutUs/about_us.dart';
import '../contactUs/contact_us_page.dart';
import '../login/login_page.dart';
import '../orders/my_orders_page.dart';

class ChristZoneBulkOrdersPage extends StatefulWidget {
  const ChristZoneBulkOrdersPage({super.key});

  @override
  State<ChristZoneBulkOrdersPage> createState() =>
      _ChristZoneBulkOrdersPageState();
}

class _ChristZoneBulkOrdersPageState extends State<ChristZoneBulkOrdersPage>
    with TickerProviderStateMixin {
  static const Color ink = Color(0xFF292329);

  // Contact and address fields for the bulk enquiry.
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController(text: 'India');
  final _pincodeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final BulkOrderController _controller = BulkOrderController.instance;
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _enquirySectionKey = GlobalKey();
  final Map<int, int> _quantities = {};
  late final AnimationController _introController;

  String _search = '';
  String _category = 'All';
  List<BulkOrderProductModel> get _products =>  _controller.products.where((product) => !product.isCustomizable).toList();
  List<String> get _categories {
    final values = _products
        .map((product) => product.category)
        .where((category) => category.trim().toLowerCase() != 'other')
        .toSet()
        .toList()
      ..sort();
    return ['All', ...values];
  }

  int get _selectedProductCount => _quantities.values.where((quantity) => quantity > 0).length;
  int get _totalUnits => _quantities.values.fold(0, (total, quantity) => total + quantity);

  List<BulkOrderProductModel> get _visibleProducts => _products.where((product) {
        final matchesCategory = _category == 'All' ||  product.category.toLowerCase() == _category.toLowerCase();
        final query = _search.trim().toLowerCase();
        final matchesSearch = query.isEmpty || product.name.toLowerCase().contains(query) || product.category.toLowerCase().contains(query);
        return matchesCategory && matchesSearch;
      }).toList();

  @override
  void initState() {
    super.initState();
    _controller.fetchBulkProducts();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _pincodeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _setQuantity(BulkOrderProductModel product, int quantity) {
    setState(() {
      if (quantity <= 0) {
        _quantities.remove(product.id);
      } else {
        _quantities[product.id] = quantity;
      }
    });
  }
  void _showSnack(String message, {bool error = false}) {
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
                color: error
                    ? const Color(0xFF9D3030)
                    : const Color(0xFF2E7D32),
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
  Future<void> _showLoginRequiredDialog() async {
    final shouldLogin = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        content: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Login Required',
                style: TextStyle(
                  color: colours.deepBurgundy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text('Please log in to continue.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.deepBurgundy,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Login'),
          ),
        ],
      ),
    );

    if (shouldLogin != true || !mounted) return;

    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const ChristZoneLoginPage(
          returnToPreviousPage: true,
        ),
      ),
    );

    if (!mounted) return;

    if (loggedIn == true && LoginController.instance.isLoggedIn) {
      _showSnack('Login successful. You can now submit your enquiry.');
    } else {
      _showSnack('Please log in to submit your bulk enquiry.', error: true);
    }
  }

  Future<void> _submitEnquiry() async {
    if (!_formKey.currentState!.validate()) {
      _showSnack('Please fill in all required fields correctly.', error: true);
      return;
    }
    if (_selectedProductCount == 0) {
      _showSnack('Select at least one product and quantity.', error: true);
      return;
    }

    final isLoggedIn =
        LoginController.instance.isLoggedIn &&
        (LoginController.instance.accessToken ?? '').trim().isNotEmpty;

    final quantitiesComment = _products
        .where((product) => (_quantities[product.id] ?? 0) > 0)
        .map((product) => '${product.name}: ${_quantities[product.id]} units')
        .join('\n');
    final extraMessage = _messageController.text.trim();
    final comment = [
      'Bulk order enquiry',
      quantitiesComment,
      if (extraMessage.isNotEmpty) 'Additional requirements: $extraMessage',
    ].join('\n\n');

    final sent = await _controller.submitEnquiry(
      isGuest: !isLoggedIn,
      enquiry: BulkOrderEnquiryModel(
        products: _products
            .where((product) => (_quantities[product.id] ?? 0) > 0)
            .map(
              (product) => BulkOrderEnquiryItemModel(
                productId: product.id,
                productName: product.name,
                productImage: product.imageUrl,
                quantity: _quantities[product.id]!,
              ),
            )
            .toList(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        comment: comment,
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        country: _countryController.text.trim(),
        pincode: _pincodeController.text.trim(),
      ),
    );

    if (!mounted) return;

    if (!sent) {
      _showSnack(
        _controller.errorMessage ??
            'Enquiry could not be sent. Please try again.',
        error: true,
      );
      return;
    }

    // Guest: the enquiry has already been submitted and the backend
    // has handled the admin email. Keep all entered details on screen,
    // then ask the guest to log in. Do not submit the enquiry again.
    if (!isLoggedIn) {
      await _showLoginRequiredDialog();
      return;
    }

    // Logged-in customer: preserve the existing success flow.
    setState(() {
      _quantities.clear();
      _nameController.clear();
      _addressController.clear();
      _cityController.clear();
      _stateController.clear();
      _countryController.text = 'India';
      _pincodeController.clear();
      _phoneController.clear();
      _emailController.clear();
      _messageController.clear();
    });

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF2E7654),
              size: 54,
            ),
            const SizedBox(height: 16),
            const Text(
              'Bulk order placed successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colours.deepBurgundy,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your bulk order enquiry has been submitted successfully.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colours.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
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

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MyOrdersPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Scaffold(
        backgroundColor: colours.cream,
        body: Column(
          children: [
            ChristZoneAppBar(
              activePage: 'Bulk Orders',
              onHomeTap: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              onShopTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ShopPage()),
                );
              },
              onBulkOrdersTap: () {
                // Already viewing Bulk Orders.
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
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CartScreen(),
                  ),
                );
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHero(context),
                    _buildProductSection(context),
                    _buildEnquirySection(context),
                    _buildHowItWorks(context),
                    _buildContactStrip(context),
                    ChristZoneFooter(
                      onLinkTap: (label) =>
                          _showSnack('$label page will be connected here.'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width < 600 ? 22 : width < 1100 ? 48 : 90,
        vertical: compact ? 54 : 76,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3E9E1), Color(0xFFFCF8F2), Color(0xFFEAF1EC)],
        ),
      ),
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _introController, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, .08), end: Offset.zero)
              .animate(CurvedAnimation(parent: _introController, curve: Curves.easeOutCubic)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: compact
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _heroCopy(),
                      const SizedBox(height: 30),
                      _heroVisual(height: 230),
                    ])
                  : Row(children: [
                      Expanded(flex: 6, child: _heroCopy()),
                      const SizedBox(width: 55),
                      Expanded(flex: 5, child: _heroVisual(height: 340)),
                    ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroCopy() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.72),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: colours.gold.withOpacity(.5)),
            ),
            child: const Text('CHRIST ZONE  •  BULK ENQUIRIES',
                style: TextStyle(color: colours.burgundy, fontSize: 10, letterSpacing: 1.8, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 22),
          const Text('Big moments.\nBigger blessings.',
              style: TextStyle(fontSize: 48, height: 1.08, color: colours.deepBurgundy, fontWeight: FontWeight.w700, letterSpacing: -1.5)),
          const SizedBox(height: 16),
          const Text(
            'Make every celebration meaningful with faith-inspired gifts. Choose your products, tell us the quantities, and send one simple bulk enquiry.',
            style: TextStyle(fontSize: 15, height: 1.8, color: colours.muted),
          ),
          const SizedBox(height: 24),
          Wrap(spacing: 12, runSpacing: 10, children: [
            _heroPill(Icons.inventory_2_outlined, 'Multiple products'),
            _heroPill(Icons.volunteer_activism_outlined, 'Meaningful gifting'),
            _heroPill(Icons.mark_email_read_outlined, 'Personal response'),
          ]),
        ],
      );

  Widget _heroPill(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.white.withOpacity(.75), borderRadius: BorderRadius.circular(30)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: colours.burgundy),
          const SizedBox(width: 7),
          Text(label, style: const TextStyle(fontSize: 11, color: ink, fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _heroVisual({required double height}) => Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: colours.burgundy.withOpacity(.13), blurRadius: 35, offset: const Offset(0, 18))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/background.png', fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: const Color(0xFFE9DDD2))),
            Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomLeft, end: Alignment.topRight, colors: [colours.deepBurgundy.withOpacity(.76), Colors.transparent]))),
            const Positioned(left: 24, bottom: 24, right: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('GIVE WITH PURPOSE', style: TextStyle(color: Color(0xFFE7C98F), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800)),
              SizedBox(height: 7),
              Text('A thoughtful gift\nfor every gathering.', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.15, fontWeight: FontWeight.w600)),
            ])),
          ]),
        ),
      );

  Widget _buildProductSection(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1180 ? 3 : width >= 720 ? 2 : 1;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: width < 600 ? 18 : width < 1100 ? 42 : 82, vertical: 66),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionEyebrow('01  /  BUILD YOUR SELECTION'),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Expanded(child: Text('Choose your products', style: TextStyle(fontSize: 32, color: colours.deepBurgundy, fontWeight: FontWeight.w700))),
              if (width > 650) _selectionCounter(),
            ]),
            const SizedBox(height: 10),
            const Text('Select as many products as you need and set a quantity for each one.', style: TextStyle(color: colours.muted, height: 1.6)),
            const SizedBox(height: 24),
            Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
              SizedBox(width: width < 600 ? double.infinity : 270, child: TextField(
                onChanged: (value) => setState(() => _search = value),
                decoration: InputDecoration(
                  hintText: 'Search products', prefixIcon: const Icon(Icons.search, size: 19),
                  filled: true, fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: Colors.brown.withOpacity(.12))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: Colors.brown.withOpacity(.12))),
                ),
              )),
              ..._categories.map((category) => ChoiceChip(
                label: Text(category), selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
                selectedColor: colours.burgundy, backgroundColor: Colors.white,
                labelStyle: TextStyle(color: _category == category ? Colors.white : ink, fontSize: 12, fontWeight: FontWeight.w600),
                side: BorderSide(color: _category == category ? colours.burgundy : Colors.black12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              )),
            ]),
            const SizedBox(height: 25),
            if (_controller.isLoadingProducts)
              const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: colours.burgundy))),
            if (!_controller.isLoadingProducts && _controller.errorMessage != null && _products.isEmpty)
              Center(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [Text(_controller.errorMessage!, style: const TextStyle(color: colours.muted)), const SizedBox(height: 12), OutlinedButton(onPressed: () => _controller.fetchBulkProducts(forceRefresh: true), child: const Text('Retry'))]))),
            if (!_controller.isLoadingProducts && _products.isNotEmpty) LayoutBuilder(builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - (columns - 1) * 20) / columns;
              return Wrap(spacing: 20, runSpacing: 20, children: _visibleProducts.map((product) => SizedBox(
                width: cardWidth,
                child: _ProductCard(
                  product: product,
                  quantity: _quantities[product.id] ?? 0,
                  onQuantityChanged: (value) => _setQuantity(product, value),
                ),
              )).toList());
            }),
            if (_visibleProducts.isEmpty)
              const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('No products match your search.', style: TextStyle(color: colours.muted)))),
            const SizedBox(height: 25),
            _buildSelectionSummary(context),
          ]),
        ),
      ),
    );
  }

  Widget _selectionCounter() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(color: const Color(0xFFF2E8E1), borderRadius: BorderRadius.circular(14)),
        child: Text('$_selectedProductCount products  •  $_totalUnits units', style: const TextStyle(color: colours.burgundy, fontWeight: FontWeight.w700, fontSize: 12)),
      );

  Widget _buildSelectionSummary(BuildContext context) {
    final selected = _products.where((p) => (_quantities[p.id] ?? 0) > 0).toList();
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: selected.isEmpty ? const Color(0xFFF5F0EB) : const Color(0xFFF2E9E1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected.isEmpty ? Colors.black12 : colours.gold.withOpacity(.6)),
      ),
      child: selected.isEmpty
          ? const Row(children: [Icon(Icons.shopping_bag_outlined, color: colours.burgundy), SizedBox(width: 12), Expanded(child: Text('Your bulk selection will appear here. Add products and quantities to continue.', style: TextStyle(color: colours.muted, height: 1.5, fontSize: 13)))])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const Expanded(child: Text('Your selection', style: TextStyle(color: colours.deepBurgundy, fontWeight: FontWeight.w700, fontSize: 17))), Text('$_totalUnits total units', style: const TextStyle(color: colours.burgundy, fontWeight: FontWeight.w700, fontSize: 12))]),
              const SizedBox(height: 13),
              ...selected.map((p) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [Expanded(child: Text(p.name, style: const TextStyle(color: ink, fontSize: 13))), Text('Qty ${_quantities[p.id]}', style: const TextStyle(color: colours.burgundy, fontWeight: FontWeight.w700)), const SizedBox(width: 12), InkWell(onTap: () => _setQuantity(p, 0), child: const Icon(Icons.close, size: 17, color: colours.muted))]))),
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => _scrollToEnquiry(context), icon: const Icon(Icons.arrow_downward, size: 16), label: const Text('Continue to enquiry'), style: TextButton.styleFrom(foregroundColor: colours.burgundy))),
            ]),
    );
  }

  void _scrollToEnquiry(BuildContext context) {
    final targetContext = _enquirySectionKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
        alignment: 0.05,
      );
    }
  }

  Widget _buildEnquirySection(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 850;
    return Container(
      key: _enquirySectionKey,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: width < 600 ? 18 : width < 1100 ? 42 : 82, vertical: 66),
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF0E8E2), Color(0xFFF8F4EE)])),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1240), child: compact
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_enquiryIntro(), const SizedBox(height: 28), _enquiryForm()])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 5, child: _enquiryIntro()), const SizedBox(width: 55), Expanded(flex: 6, child: _enquiryForm())]))),
    );
  }

  Widget _enquiryIntro() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionEyebrow('02  /  SEND YOUR REQUEST'),
        const SizedBox(height: 12),
        const Text('Let’s make your\noccasion memorable.', style: TextStyle(fontSize: 35, height: 1.15, color: colours.deepBurgundy, fontWeight: FontWeight.w700)),
        const SizedBox(height: 15),
        const Text('Share your contact details and we’ll receive your selected products with their quantities. Our team will follow up personally to discuss pricing, availability and delivery.', style: TextStyle(color: colours.muted, height: 1.8, fontSize: 14)),
        const SizedBox(height: 25),
        _benefitLine(Icons.mark_email_read_outlined, 'One enquiry with all selected products'),
        _benefitLine(Icons.support_agent_outlined, 'Our team will contact you personally'),
        _benefitLine(Icons.handshake_outlined, 'Pricing and fulfilment discussed manually'),
      ]);

  Widget _benefitLine(IconData icon, String label) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 17, color: colours.burgundy)), const SizedBox(width: 11), Expanded(child: Text(label, style: const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600)))]));

  Widget _enquiryForm() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: colours.deepBurgundy.withOpacity(.07), blurRadius: 30, offset: const Offset(0, 12))]),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your details', style: TextStyle(color: colours.deepBurgundy, fontWeight: FontWeight.w700, fontSize: 20)),
          const SizedBox(height: 5),
          const Text('We’ll use these details to respond to your enquiry.', style: TextStyle(color: colours.muted, fontSize: 12)),
          const SizedBox(height: 14),

          _buildResponsiveFieldPair(
            _buildLabeledField(
              'FULL NAME',
              TextFormField(
                controller: _nameController,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                ],
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.isEmpty) return 'Full name is required.';
                  if (!RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$').hasMatch(name)) {
                    return 'Name can contain letters and spaces only.';
                  }
                  return null;
                },
                decoration: _inputDecoration('Your full name', Icons.person_outline),
              ),
              required: true,
            ),
            _buildLabeledField(
              'PHONE NUMBER',
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isEmpty) return 'Phone number is required.';
                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                    return 'Enter a valid 10-digit mobile number.';
                  }
                  return null;
                },
                decoration: _inputDecoration('Your phone number', Icons.phone_outlined),
              ),
              required: true,
            ),
          ),
          const SizedBox(height: 12),
          _buildResponsiveFieldPair(
            _buildLabeledField(
              'EMAIL ADDRESS',
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Email address is required.';
                  // Require a valid local part, domain labels, and a 2-4
                  // letter top-level domain. This rejects entries such as
                  // venkatkurra10@gmail.commm.
                  final emailPattern = RegExp(
                    r'^[A-Za-z0-9]+(?:[._%+-][A-Za-z0-9]+)*@'
                    r'(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+'
                    r'[A-Za-z]{2,4}$',
                  );
                  return emailPattern.hasMatch(email)
                      ? null
                      : 'Enter a valid email address.';
                },
                decoration: _inputDecoration('you@example.com', Icons.mail_outline),
              ),
              required: true,
            ),
            _buildLabeledField(
              'PINCODE',
              TextFormField(
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                inputFormatters: [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(6),
],
                validator: (value) {
                  final pincode = value?.trim() ?? '';
                  if (pincode.isEmpty) return 'Pincode is required.';
                  if (!RegExp(r'^\d{6}$').hasMatch(pincode)) {
                    return 'Enter a valid 6-digit pincode.';
                  }
                  return null;
                },
                decoration: _inputDecoration('Your pincode', Icons.markunread_mailbox_outlined),
              ),
              required: true,
            ),
          ),
          const SizedBox(height: 12),
          _buildLabeledField(
            'ADDRESS',
            TextFormField(
              controller: _addressController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => _requiredValidator(value, 'Address'),
              decoration: _inputDecoration('House number, street, area', Icons.location_on_outlined),
            ),
            required: true,
          ),
          const SizedBox(height: 12),
          _buildResponsiveFieldPair(
            _buildLabeledField(
              'CITY',
              TextFormField(
                controller: _cityController,

                textCapitalization: TextCapitalization.words,
                validator: (value) => _requiredValidator(value, 'City'),
                decoration: _inputDecoration('Your city', Icons.location_city_outlined),
              ),
              required: true,
            ),
            _buildLabeledField(
              'STATE',
              TextFormField(
                controller: _stateController,
                  keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.words,
                validator: (value) => _requiredValidator(value, 'State'),
                decoration: _inputDecoration('Your state', Icons.map_outlined),
              ),
              required: true,
            ),
          ),
          const SizedBox(height: 12),
          _buildLabeledField(
            'COUNTRY',
            TextFormField(
              controller: _countryController,
                keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.words,
              validator: (value) => _requiredValidator(value, 'Country'),
              decoration: _inputDecoration('Your country', Icons.public_outlined),
            ),
            required: true,
          ),
          const SizedBox(height: 12),

          _fieldLabel('ADDITIONAL REQUIREMENTS (OPTIONAL)'),
          TextFormField(
            controller: _messageController,
            maxLines: 3,
            decoration: _inputDecoration(
              'Mention quantities, event details, delivery or customisation...',
              Icons.notes_outlined,
            ),
          ),
          const SizedBox(height: 14),
          _selectedProductsPreview(),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFF8F3ED), borderRadius: BorderRadius.circular(13)), child: Row(children: [const Icon(Icons.inventory_2_outlined, color: colours.burgundy, size: 19), const SizedBox(width: 10), Expanded(child: Text('$_selectedProductCount products selected  •  $_totalUnits total units', style: const TextStyle(color: colours.burgundy, fontSize: 12, fontWeight: FontWeight.w700)))])),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 280,
              child: ElevatedButton.icon(
            onPressed: _controller.isSubmitting ? null : _submitEnquiry,
            icon: _controller.isSubmitting ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.send_rounded, size: 17),
            label: Text(_controller.isSubmitting ? 'SENDING ENQUIRY...' : 'SUBMIT BULK ENQUIRY'),
            style: ElevatedButton.styleFrom(backgroundColor: colours.burgundy, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), textStyle: const TextStyle(fontSize: 10, letterSpacing: 1.0, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Center(child: Text('No payment is taken at this stage.', style: TextStyle(color: colours.muted, fontSize: 11))),
        ])),
      );

  Widget _buildResponsiveFieldPair(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: 12),
              second,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 14),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  Widget _buildLabeledField(
    String label,
    Widget field, {
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label, required: required),
        field,
      ],
    );
  }

  Widget _selectedProductsPreview() {
    final selectedProducts = _products
        .where((product) => (_quantities[product.id] ?? 0) > 0)
        .toList();

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFEDE3DC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_bag_outlined,
                    color: colours.burgundy, size: 18),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'Selected products',
                    style: TextStyle(
                      color: colours.deepBurgundy,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${selectedProducts.length} ${selectedProducts.length == 1 ? 'ITEM' : 'ITEMS'}',
                  style: const TextStyle(
                    color: colours.gold,
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (selectedProducts.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F2ED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: colours.muted, size: 17),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Your selected products and quantities will appear here.',
                        style: TextStyle(
                            color: colours.muted, fontSize: 11, height: 1.5),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...selectedProducts.map((product) {
                final quantity = _quantities[product.id] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: const Color(0xFFF0E8E2)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            product.imageUrl ?? '',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              width: 48,
                              height: 48,
                              color: const Color(0xFFF1EAE4),
                              child: const Icon(Icons.image_not_supported_outlined,
                                  color: colours.muted, size: 19),
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                product.category,
                                style: const TextStyle(
                                    color: colours.muted, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F0EA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Qty: $quantity',
                            style: const TextStyle(
                              color: colours.burgundy,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
        hintText: hint, prefixIcon: Icon(icon, size: 16, color: colours.muted), hintStyle: const TextStyle(fontSize: 11, color: Color(0xFFAAA1A1)),
        filled: true, fillColor: const Color(0xFFFAF8F6), contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: Colors.brown.withOpacity(.12))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: Colors.brown.withOpacity(.12))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: colours.gold, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Colors.redAccent)),
      );

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  Widget _fieldLabel(String label, {bool required = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: label,
                style: const TextStyle(
                  color: colours.burgundy,
                  fontSize: 9,
                  letterSpacing: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (required)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _buildHowItWorks(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final steps = [
      (Icons.grid_view_rounded, '01', 'Choose products', 'Browse the collection and select the items you need.'),
      (Icons.exposure_plus_1_rounded, '02', 'Set quantities', 'Enter the quantity for every selected product.'),
      (Icons.mark_email_read_outlined, '03', 'Send an enquiry', 'Share your name and email, then submit your request.'),
      (Icons.support_agent_rounded, '04', 'We contact you', 'Our team follows up to discuss the next steps.'),
    ];
    return Padding(padding: EdgeInsets.symmetric(horizontal: width < 600 ? 20 : width < 1100 ? 42 : 82, vertical: 68), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1240), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionEyebrow('SIMPLE  •  PERSONAL  •  CONVENIENT'),
      const SizedBox(height: 10),
      const Text('How bulk ordering works', style: TextStyle(fontSize: 30, color: colours.deepBurgundy, fontWeight: FontWeight.w700)),
      const SizedBox(height: 27),
      LayoutBuilder(builder: (context, constraints) {
        final count = constraints.maxWidth > 900 ? 4 : constraints.maxWidth > 570 ? 2 : 1;
        final cardWidth = (constraints.maxWidth - (count - 1) * 16) / count;
        return Wrap(spacing: 16, runSpacing: 16, children: steps.map((step) => SizedBox(width: cardWidth, child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFEDE5DF))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFF4EAE3), borderRadius: BorderRadius.circular(13)), child: Icon(step.$1, color: colours.burgundy)), const Spacer(), Text(step.$2, style: const TextStyle(color: colours.gold, fontWeight: FontWeight.w800, letterSpacing: 1.5))]),
          const SizedBox(height: 14), Text(step.$3, style: const TextStyle(color: colours.deepBurgundy, fontWeight: FontWeight.w700, fontSize: 15)), const SizedBox(height: 8), Text(step.$4, style: const TextStyle(color: colours.muted, height: 1.6, fontSize: 12)),
        ])))).toList());
      }),
    ]))));
  }

  Widget _buildContactStrip(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28), color: colours.deepBurgundy, child: Center(child: Wrap(alignment: WrapAlignment.center, spacing: 35, runSpacing: 14, children: const [
    _ContactItem(icon: Icons.mail_outline, label: 'EMAIL US', value: 'order@christzone.in'),
    _ContactItem(icon: Icons.phone_outlined, label: 'CALL US', value: '+91 82961 96917'),
    _ContactItem(icon: Icons.location_on_outlined, label: 'BULK ENQUIRIES', value: 'We are happy to help'),
  ])));

  Widget _sectionEyebrow(String text) => Text(text, style: const TextStyle(color: colours.gold, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800));
}

class _ProductCard extends StatefulWidget {
  const _ProductCard({required this.product, required this.quantity, required this.onQuantityChanged});
  final BulkOrderProductModel product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _hovering = false;
  late final TextEditingController _quantityController;
 

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: widget.quantity.toString());
  }

  @override
  void didUpdateWidget(covariant _ProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quantity.toString() != _quantityController.text) {
      _quantityController.value = TextEditingValue(
        text: widget.quantity.toString(),
        selection: TextSelection.collapsed(offset: widget.quantity.toString().length),
      );
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.quantity > 0;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        transform: Matrix4.translationValues(0, _hovering ? -5 : 0, 0),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: selected ? colours.gold : const Color(0xFFEDE6E0), width: selected ? 1.5 : 1), boxShadow: [BoxShadow(color: Colors.black.withOpacity(_hovering ? .09 : .035), blurRadius: _hovering ? 24 : 12, offset: Offset(0, _hovering ? 12 : 5))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(18)), child: Container(height: 205, width: double.infinity, color: const Color(0xFFF5F1ED), child: Image.network(widget.product.imageUrl ?? '', fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_not_supported_outlined, color: Colors.black26, size: 40))))),
            
            if (selected) Positioned(right: 13, top: 13, child: Container(width: 29, height: 29, decoration: const BoxDecoration(color: Color(0xFF2E7654), shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 17))),
          ]),
          Padding(padding: const EdgeInsets.fromLTRB(17, 16, 17, 17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.product.category.toUpperCase(), style: const TextStyle(color: colours.gold, fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(widget.product.name, style: const TextStyle(color: Color(0xFF32101F), fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(widget.product.description, style: const TextStyle(color: colours.muted, fontSize: 11, height: 1.5)),
            const SizedBox(height: 15),
            Row(children: [const Text('QUANTITY', style: TextStyle(color: colours.muted, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w800)), const Spacer(), Text('Min. ${widget.product.minimumQuantity}', style: const TextStyle(color: colours.muted, fontSize: 10))]),
            const SizedBox(height: 9),
            Row(children: [
              _qtyButton(Icons.remove, () => widget.onQuantityChanged(widget.quantity <= widget.product.minimumQuantity ? 0 : widget.quantity - 1), enabled: selected),
              SizedBox(
                width: 76,
                child: TextField(
                  controller: _quantityController,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: colours.burgundy, fontSize: 15, fontWeight: FontWeight.w800),
                  decoration: const InputDecoration(isDense: true, border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 7)),
                  onChanged: (value) {
                    final parsed = int.tryParse(value) ?? 0;
                    widget.onQuantityChanged(parsed.clamp(0, 99999).toInt());
                  },
                ),
              ),
              _qtyButton(Icons.add, () => widget.onQuantityChanged(widget.quantity == 0 ? widget.product.minimumQuantity : widget.quantity + 1), enabled: true),
            ]),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: OutlinedButton(
              onPressed: () => widget.onQuantityChanged(selected ? 0 : widget.product.minimumQuantity),
              style: OutlinedButton.styleFrom(foregroundColor: selected ? colours.burgundy : Colors.white, backgroundColor: selected ? const Color(0xFFF8F1EC) : colours.burgundy, side: BorderSide(color: colours.burgundy), padding: const EdgeInsets.symmetric(vertical: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: Text(selected ? 'REMOVE FROM ENQUIRY' : 'ADD TO ENQUIRY', style: const TextStyle(fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w800)),
            )),
          ])),
        ]),
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap, {required bool enabled}) => InkWell(onTap: enabled ? onTap : null, borderRadius: BorderRadius.circular(9), child: Container(width: 34, height: 34, decoration: BoxDecoration(color: const Color(0xFFF5EEE8), borderRadius: BorderRadius.circular(9)), child: Icon(icon, size: 17, color: enabled ? colours.burgundy : Colors.black26)));
}

class _ContactItem extends StatelessWidget {
  const _ContactItem({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: const Color(0xFFE5C78B), size: 19), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Color(0xFFE5C78B), fontSize: 8, letterSpacing: 1.4, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))])]);
}
