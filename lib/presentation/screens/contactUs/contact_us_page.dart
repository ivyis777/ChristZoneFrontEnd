import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/services.dart';

import '../../../data/controllers/contact_us_controller.dart';

import '../../../core/storage/colours.dart';
import '../widgets/appbar.dart';
import '../widgets/footer.dart';
import '../cart/cart_screen.dart';
import '../wishlist/wishlist_page.dart';
import '../shop/shop_page.dart';
import '../aboutUs/about_us.dart';
import '../bulkOrders/bulk_order_page.dart';

class ChristZoneContactUsPage extends StatefulWidget {
  const ChristZoneContactUsPage({super.key});

  @override
  State<ChristZoneContactUsPage> createState() => _ChristZoneContactUsPageState();
}

class _ChristZoneContactUsPageState extends State<ChristZoneContactUsPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  late final AnimationController _ambient;
  late final AnimationController _entrance;
  final ContactUsController _contactUsController = ContactUsController.instance;

  // Update email and phone when your final business contact details are confirmed.
  static const _businessEmail = 'kamassupplies@gmail.com';
  static const _businessPhone = '+91 82961 99947';
  static const _businessAddress =
      'Dr. K. Ramesh, EDEN House No. 81, 7th Cross, SSA’s Emerald Meadows Layout, '
      'Mahadevakodigehalli, Gopalpura, Bangalore – 562149';

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(reverse: true);
    _entrance = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..forward();
  }

  @override
  void dispose() {
    _ambient.dispose();
    _entrance.dispose();
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  void _snack(String text, {bool error = false}) {
    if (!mounted) return;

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
                  color: error
                      ? const Color(0xFF9D3030)
                      : const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  text,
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

  Future<void> _showSubmissionDialog({
    required String title,
    required String message,
    required bool isError,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: (isError ? Colors.red : Colors.green).withOpacity(.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                color: isError ? Colors.red.shade700 : Colors.green.shade700,
                size: 38,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: colours.deepBurgundy,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: colours.muted,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('OK'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await _contactUsController.submitContactUs(
      fullName: _name.text,
      phoneNumber: _phone.text,
      emailAddress: _email.text,
      subject: _subject.text,
      message: _message.text,
    );

    if (!mounted) return;

    if (success) {
      _formKey.currentState!.reset();
      _name.clear();
      _phone.clear();
      _email.clear();
      _subject.clear();
      _message.clear();

      await _showSubmissionDialog(
        title: 'Message Sent Successfully',
        message: _contactUsController.successMessage ??
            'Thank you for contacting CHRIST ZONE. Our team will get back to you shortly.',
        isError: false,
      );
    } else {
      await _showSubmissionDialog(
        title: 'Submission Failed',
        message: _contactUsController.errorMessage ??
            'Unable to submit your message. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: 'Contact Us',
            onHomeTap: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            onShopTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ShopPage()),
              );
            },
            onBulkOrdersTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ChristZoneBulkOrdersPage(),
                ),
              );
            },
            onAboutUsTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ChristZoneAboutUsPage(),
                ),
              );
            },
            onContactUsTap: () {},
            onWishlistTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistPage()),
              );
            },
            onCartTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
            onSearchSubmitted: (query) {
              final value = query.trim();
              if (value.isEmpty) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShopPage(initialSearch: value),
                ),
              );
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _hero(),
                  _mainContent(),
                  _closingBanner(),
                  ChristZoneFooter(
                    onLinkTap: (label) =>
                        _snack('$label page will be connected later.'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    final compact = MediaQuery.sizeOf(context).width < 760;
    return AnimatedBuilder(
      animation: _ambient,
      builder: (context, _) {
        final t = _ambient.value;
        return Container(
          width: double.infinity,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFF8F0E9), Color(0xFFF4EAE3), Color(0xFFEAF1EC)],
          )),
          child: Stack(children: [
            Positioned(left: compact ? -105 : 55, top: -155 + t * 20, child: _orb(compact ? 245 : 355)),
            Positioned(right: compact ? -130 : 100, bottom: -195 + t * 22, child: _orb(compact ? 285 : 410)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 22 : 65, vertical: compact ? 48 : 76),
              child: Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: FadeTransition(
                  opacity: CurvedAnimation(parent: _entrance, curve: Curves.easeOut),
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, .12), end: Offset.zero)
                        .animate(CurvedAnimation(parent: _entrance, curve: Curves.easeOutCubic)),
                    child: Column(children: [
                      _eyebrow('WE WOULD LOVE TO HEAR FROM YOU'),
                      const SizedBox(height: 18),
                      Text('Let’s start a\nmeaningful conversation.', textAlign: TextAlign.center,
                        style: TextStyle(color: colours.deepBurgundy, fontSize: compact ? 35 : 55,
                          height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -1.8)),
                      const SizedBox(height: 18),
                      Container(width: 68, height: 3, decoration: BoxDecoration(
                        color: colours.gold, borderRadius: BorderRadius.circular(8))),
                      const SizedBox(height: 18),
                      ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620),
                        child: Text('Questions about an order, a product or a special request? '
                          'Send us a message. The CHRIST ZONE team is here to help.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colours.muted, fontSize: compact ? 13 : 15, height: 1.85))),
                      const SizedBox(height: 22),
                      _breadcrumb(),
                    ]),
                  ),
                ),
              )),
            ),
          ]),
        );
      },
    );
  }

  Widget _orb(double size) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(.48),
      boxShadow: [BoxShadow(color: const Color(0xFFD7E7DD).withOpacity(.4), blurRadius: 65, spreadRadius: 12)]));

  Widget _breadcrumb() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.75), borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white)),
    child: const Row(mainAxisSize: MainAxisSize.min, children: [
      Text('HOME', style: TextStyle(color: colours.muted, fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w800)),
      SizedBox(width: 9), Icon(Icons.chevron_right_rounded, size: 13, color: colours.gold), SizedBox(width: 9),
      Text('CONTACT US', style: TextStyle(color: colours.burgundy, fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w900)),
    ]));

  Widget _mainContent() {
    final compact = MediaQuery.sizeOf(context).width < 820;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 55, vertical: compact ? 42 : 76),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180),
        child: compact ? Column(children: [_infoPanel(true), const SizedBox(height: 28), _formCard(true)])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 5, child: _infoPanel(false)), const SizedBox(width: 48), Expanded(flex: 6, child: _formCard(false)),
            ]))),
    );
  }

  Widget _infoPanel(bool compact) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _eyebrow('GET IN TOUCH'),
      const SizedBox(height: 14),
      Text(
        'We’re just a\nmessage away.',
        style: TextStyle(
          color: colours.deepBurgundy,
          fontSize: compact ? 34 : 45,
          height: 1.08,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.5,
        ),
      ),
      const SizedBox(height: 16),
      Container(
        width: 62,
        height: 3,
        decoration: BoxDecoration(
          color: colours.gold,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'Have a question, need help with an order or want to work with us? '
        'Reach out. We would be happy to hear from you.',
        style: TextStyle(color: colours.muted, fontSize: 13, height: 1.9),
      ),
      const SizedBox(height: 26),
      _contactTile(
        Icons.mail_outline_rounded,
        'EMAIL US',
        _businessEmail,
        'For orders, questions and support',
      ),
      const SizedBox(height: 12),
      _contactTile(
        Icons.call_outlined,
        'CALL US',
        _businessPhone,
        'Speak with our team',
      ),
      const SizedBox(height: 18),
      _officeLocationCard(),
      const SizedBox(height: 20),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Color(0xFFF5EDE7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colours.gold.withOpacity(.28)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.volunteer_activism_outlined,
                color: colours.burgundy, size: 23),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Here to serve with purpose',
                    style: TextStyle(
                      color: colours.burgundy,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Every enquiry matters. Our team will do its best to guide you '
                    'with care and clarity.',
                    style: TextStyle(
                      color: colours.muted,
                      fontSize: 11,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _officeLocationCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [colours.deepBurgundy, colours.burgundy, Color(0xFF71334C)],
      ),
      borderRadius: BorderRadius.circular(19),
      boxShadow: [
        BoxShadow(
          color: colours.deepBurgundy.withOpacity(.18),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          right: -8,
          top: -14,
          child: Icon(
            Icons.location_on_rounded,
            size: 100,
            color: Colors.white.withOpacity(.055),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colours.gold.withOpacity(.17),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colours.gold.withOpacity(.55)),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: colours.gold,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COME FIND US',
                        style: TextStyle(
                          color: colours.gold,
                          fontSize: 9,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Our Office Location',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(height: 1, color: Colors.white.withOpacity(.16)),
            const SizedBox(height: 16),
            const Text(
              'Dr. K. Ramesh, EDEN House No. 81, 7th Cross, '
              'SSA’s Emerald Meadows Layout, Mahadevakodigehalli, '
              'Gopalpura, Bangalore – 562149',
              style: TextStyle(
                color: Color(0xFFF8EEE9),
                fontSize: 12,
                height: 1.8,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),
            _mapPreview(),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        const ClipboardData(text: _businessAddress),
                      );
                      _snack('Office address copied');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: colours.gold.withOpacity(.8)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 15),
                    label: const Text(
                      'COPY ADDRESS',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: .8,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () async {
                  const mapsSearch = 'https://www.google.com/maps/search/?api=1&query=Dr+K+Ramesh+EDEN+House+No+81+7th+Cross+SSAs+Emerald+Meadows+Layout+Mahadevakodigehalli+Bangalore+562149';
                  await Clipboard.setData(const ClipboardData(text: mapsSearch));
                  _snack('Google Maps search link copied');
                },
                style: TextButton.styleFrom(foregroundColor: colours.gold),
                icon: const Icon(Icons.directions_outlined, size: 17),
                label: const Text(
                  'COPY GOOGLE MAPS LINK',
                  style: TextStyle(fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  static const LatLng _officePoint = LatLng(13.1443, 77.7028);

  List<Widget> _officeMapLayers() => [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.christzone.app',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _officePoint,
              width: 110,
              height: 68,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    color: colours.burgundy,
                    size: 43,
                  ),
                  SizedBox(height: 1),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      child: Text(
                        'CHRIST ZONE',
                        style: TextStyle(
                          color: colours.deepBurgundy,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution('© OpenStreetMap contributors'),
          ],
        ),
      ];

  Widget _mapPreview() => ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Material(
          color: const Color(0xFFE7EDE8),
          child: InkWell(
            onTap: _showExpandedMap,
            child: SizedBox(
              width: double.infinity,
              height: 220,
              child: Stack(
                children: [
                  IgnorePointer(
                    child: FlutterMap(
                      options: const MapOptions(
                        initialCenter: _officePoint,
                        initialZoom: 14.5,
                        interactionOptions: InteractionOptions(
                          flags: InteractiveFlag.none,
                        ),
                      ),
                      children: _officeMapLayers(),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(.04),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.96),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.open_in_full_rounded,
                              color: colours.burgundy, size: 17),
                          SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Tap to open interactive map',
                              style: TextStyle(
                                color: colours.deepBurgundy,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_forward_rounded,
                              color: colours.gold, size: 17),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Future<void> _showExpandedMap() async {
    final mapController = MapController();

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(.72),
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          backgroundColor: colours.cream,
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 1050,
            height: MediaQuery.sizeOf(dialogContext).height * .86,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colours.deepBurgundy, colours.burgundy],
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          color: colours.gold, size: 22),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CHRIST ZONE OFFICE',
                              style: TextStyle(
                                color: colours.gold,
                                fontSize: 9,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Mahadevakodigehalli, Bengaluru',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close map',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StatefulBuilder(
                    builder: (context, setMapState) {
                      return Stack(
                        children: [
                          FlutterMap(
                            mapController: mapController,
                            options: const MapOptions(
                              initialCenter: _officePoint,
                              initialZoom: 15,
                              minZoom: 4,
                              maxZoom: 19,
                              interactionOptions: InteractionOptions(
                                flags: InteractiveFlag.all,
                              ),
                            ),
                            children: _officeMapLayers(),
                          ),
                          Positioned(
                            right: 14,
                            top: 14,
                            child: Column(
                              children: [
                                _mapControl(
                                  icon: Icons.add_rounded,
                                  tooltip: 'Zoom in',
                                  onTap: () {
                                    final zoom = mapController.camera.zoom;
                                    mapController.move(
                                      mapController.camera.center,
                                      (zoom + 1).clamp(4.0, 19.0),
                                    );
                                    setMapState(() {});
                                  },
                                ),
                                const SizedBox(height: 8),
                                _mapControl(
                                  icon: Icons.remove_rounded,
                                  tooltip: 'Zoom out',
                                  onTap: () {
                                    final zoom = mapController.camera.zoom;
                                    mapController.move(
                                      mapController.camera.center,
                                      (zoom - 1).clamp(4.0, 19.0),
                                    );
                                    setMapState(() {});
                                  },
                                ),
                                const SizedBox(height: 8),
                                _mapControl(
                                  icon: Icons.my_location_rounded,
                                  tooltip: 'Return to office',
                                  onTap: () {
                                    mapController.move(_officePoint, 15);
                                    setMapState(() {});
                                  },
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.95),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Pinch or use + / − to zoom • Drag to move',
                                style: TextStyle(
                                  color: colours.deepBurgundy,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _mapControl({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 4,
      borderRadius: BorderRadius.circular(10),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, color: colours.burgundy),
      ),
    );
  }

  Widget _contactTile(
    IconData icon,
    String label,
    String value,
    String subtitle,
  ) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: value));
        _snack('$label copied to clipboard');
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFEDE3DD)),
          boxShadow: [
            BoxShadow(
              color: colours.burgundy.withOpacity(.035),
              blurRadius: 13,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color:Color(0xFFF5EDE7),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: colours.burgundy, size: 21),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: colours.gold,
                      fontSize: 9,
                      letterSpacing: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      color: colours.deepBurgundy,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: colours.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.content_copy_rounded,
              color: colours.muted,
              size: 15,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _formCard(bool compact) => AnimatedBuilder(
    animation: _contactUsController,
    builder: (context, _) {
      final submitting = _contactUsController.isSubmitting;
      return Container(
        padding: EdgeInsets.all(compact ? 20 : 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colours.gold.withOpacity(.20)),
          boxShadow: [
            BoxShadow(
              color: colours.deepBurgundy.withOpacity(.09),
              blurRadius: 38,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Send us a message',
                style: TextStyle(
                  color: colours.deepBurgundy,
                  fontSize: compact ? 23 : 27,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Fill in the details below and our team will get back to you.',
                style: TextStyle(color: colours.muted, fontSize: 12, height: 1.6),
              ),
              const SizedBox(height: 25),
              _label('FULL NAME'),
              const SizedBox(height: 8),
              _input(
                _name,
                'Enter your full name',
                Icons.person_outline_rounded,
                maxLength: 150,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                ],
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter your full name'
                    : null,
              ),
              const SizedBox(height: 18),
              _label('PHONE NUMBER'),
              const SizedBox(height: 8),
              _input(
                _phone,
                'Enter your phone number',
                Icons.phone_outlined,
                keyboard: TextInputType.number,
                maxLength: 10,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isEmpty) return 'Please enter your phone number';
                  if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone)) {
                    return 'Enter a valid 10-digit mobile number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              _label('EMAIL ADDRESS'),
              const SizedBox(height: 8),
              _input(
                _email,
                'you@example.com',
                Icons.mail_outline_rounded,
                keyboard: TextInputType.emailAddress,
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Please enter your email';
                  final emailPattern = RegExp(
                    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*\.[A-Za-z]{2,63}$",
                  );
                  if (!emailPattern.hasMatch(email)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              _label('SUBJECT'),
              const SizedBox(height: 8),
              _input(
                _subject,
                'What would you like to talk about?',
                Icons.short_text_rounded,
                maxLength: 200,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter a subject'
                    : null,
              ),
              const SizedBox(height: 18),
              _label('YOUR MESSAGE'),
              const SizedBox(height: 8),
              _input(
                _message,
                'Write your message here...',
                Icons.notes_rounded,
                maxLines: 5,
                maxLength: 5000,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter your message'
                    : null,
              ),
              const SizedBox(height: 23),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: submitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: colours.burgundy,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: colours.muted,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'SEND MESSAGE',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(width: 11),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Your details are used only to respond to your enquiry.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colours.muted, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _label(String text) => RichText(
    text: TextSpan(
      children: [
        TextSpan(
          text: text,
          style: const TextStyle(
            color: colours.burgundy,
            fontSize: 9,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w900,
          ),
        ),
        const TextSpan(
          text: ' *',
          style: TextStyle(
            color: Colors.red,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );

  Widget _input(
    TextEditingController controller,
    String hint,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    int maxLines = 1,
    int? maxLength,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboard,
    textCapitalization: textCapitalization,
    maxLines: maxLines,
    maxLength: maxLength,
    inputFormatters: [
      if (inputFormatters != null) ...inputFormatters,
      if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
    ],
    validator: validator,
    style: const TextStyle(color: Color(0xFF292329), fontSize: 13),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB0A5A1), fontSize: 12),
      counterText: '',
      prefixIcon: Padding(
        padding: EdgeInsets.only(bottom: maxLines > 1 ? 72 : 0),
        child: Icon(icon, color: colours.muted, size: 19),
      ),
      filled: true,
      fillColor: const Color(0xFFFAF8F6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: _inputBorder(const Color(0xFFECE2DC)),
      enabledBorder: _inputBorder(const Color(0xFFECE2DC)),
      focusedBorder: _inputBorder(colours.gold, width: 1.4),
      errorBorder: _inputBorder(Colors.redAccent),
      focusedErrorBorder: _inputBorder(Colors.redAccent, width: 1.3),
    ),
  );

  OutlineInputBorder _inputBorder(Color color, {double width = 1}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: color, width: width));

  Widget _closingBanner() {
    final compact = MediaQuery.sizeOf(context).width < 650;
    return Container(width: double.infinity, padding: EdgeInsets.symmetric(horizontal: compact ? 22 : 50, vertical: compact ? 42 : 55),
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [colours.deepBurgundy, colours.burgundy, Color(0xFF71334C)])),
      child: Column(children: [
        const Icon(Icons.auto_awesome_rounded, color: colours.gold, size: 26), const SizedBox(height: 13),
        Text('We’re listening. Let’s connect.', textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: compact ? 23 : 31, fontWeight: FontWeight.w900, letterSpacing: -.6)),
        const SizedBox(height: 9), const Text('CHRIST ZONE — Where the Bible Comes Alive.', textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFE8D5B8), fontSize: 12, letterSpacing: .4)),
      ]));
  }

  Widget _eyebrow(String text) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 24, height: 2, color: colours.gold), const SizedBox(width: 9),
    Text(text, style: const TextStyle(color: colours.gold, fontSize: 9, letterSpacing: 1.55, fontWeight: FontWeight.w900)),
  ]);
}
