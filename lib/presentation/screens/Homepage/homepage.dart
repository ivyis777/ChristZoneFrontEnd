
// import 'dart:async';
// import 'dart:math' as math;
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../../data/controllers/home_controller.dart';
// import '../../../data/models/product_model.dart';
// import '../../../core/storage.dart/colours.dart';
// import '../shop/shop_page.dart';
// import '../cart/cart_screen.dart';
// import '../widgets/appbar.dart';
// import '../wishlist/wishlist_page.dart';
// import '../aboutUs/about_us.dart';
// import '../bulkOrders/bulk_order_page.dart';
// import '../contactUs/contact_us_page.dart';

// class ChristZoneHomePage extends StatefulWidget {
//   const ChristZoneHomePage({super.key});

//   @override
//   State<ChristZoneHomePage> createState() => _ChristZoneHomePageState();
// }

// class _ChristZoneHomePageState extends State<ChristZoneHomePage>
//     with TickerProviderStateMixin {
//   static const ink = Color(0xFF292329);
//   static const blush = Color(0xFFF5EDE7);

//   // Official Christ Zone contact and social links.
//   static const String whatsappUrl = 'https://wa.me/918296199947';
//   static const String instagramUrl =
//       'https://www.instagram.com/kamas_supplies?stkn=eGo2N2o4ZW1yZHpz';

//   Future<void> _openExternalLink(String url) async {
//     final uri = Uri.parse(url);
//     final opened = await launchUrl(
//       uri,
//       mode: LaunchMode.externalApplication,
//     );
//     if (!opened && mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Could not open this link. Please try again.')),
//       );
//     }
//   }

//   void _openShop({String? category, String searchQuery = ''}) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ShopPage(
//           initialCategory: category ?? 'All',
//           initialSearch: searchQuery,
//         ),
//       ),
//     );
//   }

//   void _openCart() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => const CartScreen(),
//       ),
//     );
//   }
// void _openWishlist() {
//   Navigator.push(
//     context,
//     MaterialPageRoute(
//       builder: (_) => const WishlistPage(),
//     ),
//   );
// }

//   // Hero banners are loaded from the promotions API through HomeController.

//   late final HomeController _homeController;

//   void _onHomeDataChanged() {
//     if (mounted) setState(() {});
//   }

//   IconData _categoryIconForName(String name) {
//     final value = name.toLowerCase();
//     if (value.contains('wallet')) return Icons.account_balance_wallet_outlined;
//     if (value.contains('key')) return Icons.key_outlined;
//     if (value.contains('handbag')) return Icons.shopping_bag_outlined;
//     if (value.contains('passport')) return Icons.flight_outlined;
//     if (value.contains('card')) return Icons.credit_card_outlined;
//     return Icons.category_outlined;
//   }

//   final ScrollController _scrollController = ScrollController();
//   final ScrollController _categoryScrollController = ScrollController();
//   Timer? _backgroundTimer;
//   Timer? _categoryTimer;
//   int _heroBackgroundIndex = 0;
//   late final AnimationController _heroController;
//   late final AnimationController _floatController;
//   late final Animation<double> _heroFade;
//   late final Animation<Offset> _heroSlide;

//   @override
//   void initState() {
//     super.initState();
//     _homeController = HomeController();
//     _homeController.addListener(_onHomeDataChanged);
//     unawaited(_homeController.loadHomeData());
//     _heroController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1250),
//     );
//     _heroFade = CurvedAnimation(
//       parent: _heroController,
//       curve: Curves.easeOutCubic,
//     );
//     _heroSlide = Tween<Offset>(
//       begin: const Offset(0, .12),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _heroController,
//       curve: Curves.easeOutCubic,
//     ));
//     _heroController.forward();

//     // Automatically move to the next API promotion every 4 seconds.
//     // Do nothing until promotions have loaded.
//     _backgroundTimer = Timer.periodic(const Duration(seconds: 4), (_) {
//       if (!mounted) return;

//       final promotionCount = _homeController.promotions.length;
//       if (promotionCount <= 1) return;

//       setState(() {
//         _heroBackgroundIndex =
//             (_heroBackgroundIndex + 1) % promotionCount;
//       });
//     });

//     // Continuous category movement. The duplicated category list lets the
//     // strip wrap around without a visible jump. Manual scrolling remains enabled.
//     // _categoryTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
//     //   if (!mounted || !_categoryScrollController.hasClients) return;
//     //   final position = _categoryScrollController.position;
//     //   if (position.maxScrollExtent <= 0) return;

//     //   const pixelsPerFrame = 0.55; // approximately 34 px/second
//     //   final nextOffset = position.pixels + pixelsPerFrame;
//     //   final loopPoint =
//     //       (position.maxScrollExtent + position.viewportDimension) / 2;

//     //   if (nextOffset >= loopPoint) {
//     //     _categoryScrollController.jumpTo(0);
//     //   } else {
//     //     _categoryScrollController.jumpTo(nextOffset);
//     //   }
//     // });

//     _categoryTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
//   if (!mounted || !_categoryScrollController.hasClients) return;

//   final position = _categoryScrollController.position;
//   if (position.maxScrollExtent <= 0) return;

//   const pixelsPerFrame = 0.55;

//  final loopPoint = _homeController.categories.length * (258.0 + 16.0);

// final nextOffset = position.pixels + pixelsPerFrame;
//   if (nextOffset >= loopPoint) {
//     _categoryScrollController.jumpTo(nextOffset - loopPoint);
//   } else {
//     _categoryScrollController.jumpTo(nextOffset);
//   }
// });

//     _floatController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 4200),
//     )..repeat(reverse: true);

//   }

//   @override
//   void dispose() {
//     _backgroundTimer?.cancel();
//     _categoryTimer?.cancel();
//     _categoryScrollController.dispose();
//     _scrollController.dispose();
//     _heroController.dispose();
//     _floatController.dispose();
//     _homeController.removeListener(_onHomeDataChanged);
//     _homeController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: colours.cream,
//       body: SingleChildScrollView(
//         controller: _scrollController,
//         child: Column(
//           children: [
//             ChristZoneAppBar(
//               activePage: 'Home',
//               onHomeTap: () {},
//               onShopTap: () => _openShop(),
//               onBulkOrdersTap: () {
//                 Navigator.of(context).push(
//                   MaterialPageRoute<void>(
//                     builder: (_) => const ChristZoneBulkOrdersPage(),
//                   ),
//                 );
//               },
//               onAboutUsTap: () {
//                 Navigator.of(context).push(
//                   MaterialPageRoute<void>(
//                     builder: (_) => const ChristZoneAboutUsPage(),
//                   ),
//                 );
//               },
//               onContactUsTap: () {
//                 Navigator.of(context).push(
//                   MaterialPageRoute<void>(
//                     builder: (_) => const ChristZoneContactUsPage(),
//                   ),
//                 );
//               },
//               onWishlistTap: _openWishlist,
//               onCartTap: _openCart,
//               onSearchSubmitted: (value) {
//                 _openShop(searchQuery: value);
//               },
//             ),
//             _heroSection(),
//             _trustStrip(),
//             _categorySection(),
//             _featuredSection(),
//             _brandStorySection(),
//             _aboutChristZoneSection(),
//             _footer(),
//           ],
//         ),
//       ),
//     );
//   }

//   // HERO: background.png stays as the main banner.
//   // The featured product photo on the right changes every 2 seconds.

// Widget _heroSection() {
//   final promotions = _homeController.promotions;
//   final hasPromotions = promotions.isNotEmpty;
//   final heroIndex = hasPromotions
//       ? _heroBackgroundIndex % promotions.length
//       : 0;
//   final currentPromotion = hasPromotions ? promotions[heroIndex] : null;

//   return LayoutBuilder(
//     builder: (context, constraints) {
//       final mobile = constraints.maxWidth < 720;

//       // Mobile banner follows a 16:9 ratio to prevent side cropping.
//       final heroHeight = mobile
//           ? constraints.maxWidth * 9 / 16
//           : 610.0;

//       Widget heroBackground() {
//         if (currentPromotion != null) {
//           return Image.network(
//             currentPromotion.imageUrl!,
//             key: ValueKey(currentPromotion.imageUrl),
//             fit: BoxFit.cover,
//             alignment: Alignment.center,
//             width: double.infinity,
//             height: double.infinity,
//             loadingBuilder: (context, child, progress) {
//               if (progress == null) return child;

//               return Container(
//                 color: colours.deepBurgundy,
//                 alignment: Alignment.center,
//                 child: const CircularProgressIndicator(
//                   color: colours.gold,
//                 ),
//               );
//             },
//             errorBuilder: (_, error, stackTrace) {
//               return Container(
//                 color: colours.deepBurgundy,
//                 alignment: Alignment.center,
//                 child: const Text(
//                   'Promotion image could not be loaded.',
//                   style: TextStyle(color: Colors.white),
//                 ),
//               );
//             },
//           );
//         }

//         return Container(
//           color: colours.deepBurgundy,
//           alignment: Alignment.center,
//           child: _homeController.isPromotionsLoading
//               ? const CircularProgressIndicator(color: colours.gold)
//               : Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Text(
//                       'Promotions are currently unavailable.',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     if (_homeController.promotionError != null) ...[
//                       const SizedBox(height: 8),
//                       TextButton(
//                         onPressed: _homeController.fetchPromotions,
//                         child: const Text(
//                           'TRY AGAIN',
//                           style: TextStyle(color: colours.gold),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//         );
//       }

//       return SizedBox(
//         height: heroHeight,
//         width: double.infinity,
//         child: Stack(
//           fit: StackFit.expand,
//           children: [
//             Positioned.fill(
//               child: AnimatedSwitcher(
//                 duration: const Duration(milliseconds: 1400),
//                 switchInCurve: Curves.easeInOut,
//                 switchOutCurve: Curves.easeInOut,
//                 transitionBuilder: (child, animation) {
//                   return FadeTransition(
//                     opacity: animation,
//                     child: child,
//                   );
//                 },
//                 child: SizedBox.expand(
//                   key: ValueKey(
//                     currentPromotion?.imageUrl ?? 'no-promotion-image',
//                   ),
//                   child: heroBackground(),
//                 ),
//               ),
//             ),

//             // Subtle shade to keep the foreground content readable.
//             Positioned.fill(
//               child: Container(
//                 color: Colors.black.withOpacity(.16),
//               ),
//             ),

//             // Hero label and shop button.
//             Positioned(
//               left: mobile ? 14 : 68,
//               bottom: mobile ? 18 : 65,
//               child: FadeTransition(
//                 opacity: _heroFade,
//                 child: SlideTransition(
//                   position: _heroSlide,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Container(
//                             width: mobile ? 18 : 28,
//                             height: 1.5,
//                             color: colours.gold,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             'FAITH • STYLE • PURPOSE',
//                             style: TextStyle(
//                               color: const Color(0xFFE7C98E),
//                               fontSize: mobile ? 8 : 11,
//                               letterSpacing: mobile ? 1.5 : 3,
//                               fontWeight: FontWeight.w800,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: mobile ? 10 : 22),
//                       ElevatedButton(
//                         onPressed: () => _openShop(),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: colours.gold,
//                           foregroundColor: colours.deepBurgundy,
//                           elevation: 5,
//                           padding: EdgeInsets.symmetric(
//                             horizontal: mobile ? 15 : 28,
//                             vertical: mobile ? 11 : 19,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(5),
//                           ),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Text(
//                               'SHOP THE COLLECTION',
//                               style: TextStyle(
//                                 fontSize: mobile ? 9 : 11,
//                                 fontWeight: FontWeight.w800,
//                                 letterSpacing: 1,
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Icon(
//                               Icons.arrow_forward,
//                               size: mobile ? 14 : 17,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),

//             // Decorative star.
//             Positioned(
//               right: mobile ? 12 : 70,
//               top: mobile ? 12 : 55,
//               child: AnimatedBuilder(
//                 animation: _floatController,
//                 builder: (_, child) {
//                   return Transform.translate(
//                     offset: Offset(
//                       0,
//                       math.sin(_floatController.value * math.pi) * 8,
//                     ),
//                     child: child,
//                   );
//                 },
//                 child: Icon(
//                   Icons.auto_awesome,
//                   color: const Color(0xFFE8C98D),
//                   size: mobile ? 17 : 25,
//                 ),
//               ),
//             ),

//             // Show indicators only when there is more than one promotion.
//             if (promotions.length > 1)
//               Positioned(
//                 bottom: mobile ? 8 : 24,
//                 right: mobile ? 12 : 35,
//                 child: Row(
//                   children: List.generate(
//                     promotions.length,
//                     (index) => AnimatedContainer(
//                       duration: const Duration(milliseconds: 250),
//                       margin: const EdgeInsets.only(left: 6),
//                       width: index == heroIndex ? 22 : 6,
//                       height: 6,
//                       decoration: BoxDecoration(
//                         color: index == heroIndex
//                             ? colours.gold
//                             : Colors.white70,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       );
//     },
//   );
// }

//   Widget _trustStrip() {
//     const benefits = [
//       (
//         Icons.workspace_premium_outlined,
//         'Quality you can feel',
//         'Thoughtful details & finish',
//       ),
//       (
//         Icons.favorite_border_rounded,
//         'Designed with meaning',
//         'Faith-inspired everyday pieces',
//       ),
//       (
//         Icons.local_shipping_outlined,
//         'Shipping across India',
//         'Delivery to your doorstep',
//       ),
//       (
//         Icons.lock_outline_rounded,
//         'A secure experience',
//         'Shop with confidence',
//       ),
//     ];

//     return Container(
//       width: double.infinity,
//       clipBehavior: Clip.antiAlias,
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.centerLeft,
//           end: Alignment.centerRight,
//           colors: [
//             Color(0xFF32101F),
//             Color(0xFF50172D),
//             Color(0xFF67243F),
//             Color(0xFF50172D),
//             Color(0xFF32101F),
//           ],
//           stops: [0, .24, .5, .76, 1],
//         ),
//         border: Border(
//           top: BorderSide(color: Color(0xFFC9A15B), width: 1.2),
//           bottom: BorderSide(color: Color(0xFFC9A15B), width: 1.2),
//         ),
//       ),
//       child: Stack(
//         children: [
//           // Subtle decorative gold light accents.
//           Positioned(
//             left: -55,
//             top: -95,
//             child: IgnorePointer(
//               child: Container(
//                 width: 210,
//                 height: 210,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       const Color(0xFFD7B477).withOpacity(.15),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Positioned(
//             right: -65,
//             bottom: -115,
//             child: IgnorePointer(
//               child: Container(
//                 width: 240,
//                 height: 240,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       const Color(0xFFD7B477).withOpacity(.13),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.symmetric(
//               horizontal: MediaQuery.sizeOf(context).width < 700 ? 18 : 42,
//               vertical: 25,
//             ),
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 final compact = constraints.maxWidth < 760;

//                 Widget benefitItem(int index) {
//                   final item = benefits[index];
//                   return TweenAnimationBuilder<double>(
//                     key: ValueKey('trust-benefit-$index'),
//                     tween: Tween(begin: 0, end: 1),
//                     duration: Duration(milliseconds: 650 + (index * 130)),
//                     curve: Curves.easeOutCubic,
//                     builder: (context, value, child) {
//                       return Opacity(
//                         opacity: value,
//                         child: Transform.translate(
//                           offset: Offset(0, 15 * (1 - value)),
//                           child: child,
//                         ),
//                       );
//                     },
//                     child: _TrustBenefitItem(
//                       icon: item.$1,
//                       title: item.$2,
//                       subtitle: item.$3,
//                       compact: compact,
//                     ),
//                   );
//                 }

//                 if (compact) {
//                   return Wrap(
//                     alignment: WrapAlignment.center,
//                     runAlignment: WrapAlignment.center,
//                     spacing: 28,
//                     runSpacing: 24,
//                     children: List.generate(
//                       benefits.length,
//                       (index) => SizedBox(
//                         width: constraints.maxWidth < 430
//                             ? constraints.maxWidth - 12
//                             : (constraints.maxWidth - 35) / 2,
//                         child: benefitItem(index),
//                       ),
//                     ),
//                   );
//                 }

//                 return Row(
//                   children: List.generate(benefits.length, (index) {
//                     return Expanded(
//                       child: Padding(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: index == 0 || index == 3 ? 8 : 18,
//                         ),
//                         child: Row(
//                           children: [
//                             Expanded(child: benefitItem(index)),
//                             if (index != benefits.length - 1)
//                               Container(
//                                 width: 1,
//                                 height: 42,
//                                 margin: const EdgeInsets.only(left: 15),
//                                 decoration: BoxDecoration(
//                                   gradient: LinearGradient(
//                                     begin: Alignment.topCenter,
//                                     end: Alignment.bottomCenter,
//                                     colors: [
//                                       Colors.white.withOpacity(0),
//                                       const Color(0xFFD7B477).withOpacity(.55),
//                                       Colors.white.withOpacity(0),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _categorySection() {
//     final categories = _homeController.categories;

//     Widget categoryContent() {
//       if (_homeController.isCategoriesLoading && categories.isEmpty) {
//         return const SizedBox(
//           height: 205,
//           child: Center(
//             child: CircularProgressIndicator(color: colours.burgundy),
//           ),
//         );
//       }

//       if (_homeController.categoryError != null && categories.isEmpty) {
//         return _apiMessage(
//           message: 'Could not load categories.',
//           details: _homeController.categoryError!,
//           onRetry: _homeController.fetchCategories,
//         );
//       }

//       if (categories.isEmpty) {
//         return _apiMessage(
//           message: 'No categories are available right now.',
//           details: 'Please check again later.',
//           onRetry: _homeController.fetchCategories,
//         );
//       }

//       return SizedBox(
//         height: 268,
//         child: ScrollConfiguration(
//           behavior: const MaterialScrollBehavior().copyWith(
//             dragDevices: {
//               PointerDeviceKind.touch,
//               PointerDeviceKind.mouse,
//               PointerDeviceKind.trackpad,
//               PointerDeviceKind.stylus,
//             },
//           ),
//           child: ListView.separated(
//   controller: _categoryScrollController,
//   scrollDirection: Axis.horizontal,
//   physics: const BouncingScrollPhysics(
//     parent: AlwaysScrollableScrollPhysics(),
//   ),
//    itemCount: categories.length * 100,
//   // itemCount: categories.length * 1,
//   separatorBuilder: (_, __) => const SizedBox(width: 16),
//   itemBuilder: (context, index) {
//     final category = categories[index % categories.length];

//     return SizedBox(
//       width: 258,
//       height: 258,
//       child: _CategoryTile(
//         title: category.name,
//         image: category.imageUrl,
//         icon: _categoryIconForName(category.name),
//         onTap: () {
//           _openShop(category: category.name);
//         },
//       ),
//     );
//   },
// ),
//         ),
//       );
//     }

//     return Padding(
//       padding: const EdgeInsets.fromLTRB(28, 70, 28, 72),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _sectionTitle(
//             eyebrow: 'FIND YOUR EVERYDAY FAVOURITE',
//             title: 'Shop by category',
//             subtitle: 'Meaningful pieces for every part of your journey.',
//           ),
//           const SizedBox(height: 30),
//           categoryContent(),
//         ],
//       ),
//     );
//   }

//   Widget _apiMessage({
//     required String message,
//     required String details,
//     required Future<void> Function() onRetry,
//   }) {
//     return Container(
//       width: double.infinity,
//       constraints: const BoxConstraints(minHeight: 150),
//       padding: const EdgeInsets.all(22),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFFFEFC),
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: const Color(0xFFE6D5C8)),
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.cloud_off_outlined, color: colours.muted, size: 28),
//           const SizedBox(height: 10),
//           Text(
//             message,
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               color: colours.burgundy,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             details,
//             textAlign: TextAlign.center,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(color: colours.muted, fontSize: 11),
//           ),
//           const SizedBox(height: 12),
//           TextButton.icon(
//             onPressed: onRetry,
//             icon: const Icon(Icons.refresh, size: 16),
//             label: const Text('TRY AGAIN'),
//             style: TextButton.styleFrom(foregroundColor: colours.burgundy),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _featuredSection() {
//     final products = _homeController.featuredProducts;

//     Widget productContent() {
//       if (_homeController.isProductsLoading && products.isEmpty) {
//         return const SizedBox(
//           height: 365,
//           child: Center(
//             child: CircularProgressIndicator(color: colours.burgundy),
//           ),
//         );
//       }

//       if (_homeController.productError != null && products.isEmpty) {
//         return _apiMessage(
//           message: 'Could not load featured products.',
//           details: _homeController.productError!,
//           onRetry: _homeController.fetchFeaturedProducts,
//         );
//       }

//       if (products.isEmpty) {
//         return _apiMessage(
//           message: 'No featured products are available right now.',
//           details: 'New featured products will appear here when published.',
//           onRetry: _homeController.fetchFeaturedProducts,
//         );
//       }

//       return SizedBox(
//         height: 365,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           itemCount: products.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 18),
//           itemBuilder: (context, index) {
//             final product = products[index];
//             return _ProductTile(
//               product: product,
//               onTap: () => _openShop(searchQuery: product.name),
//             );
//           },
//         ),
//       );
//     }

//     return Container(
//       color: const Color(0xFFF3ECE6),
//       padding: const EdgeInsets.fromLTRB(28, 68, 28, 72),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Expanded(
//                 child: _sectionTitle(
//                   eyebrow: 'SELECTED FOR YOU',
//                   title: 'Featured pieces',
//                   subtitle: 'A closer look at pieces worth carrying.',
//                 ),
//               ),
//               if (MediaQuery.sizeOf(context).width > 560)
//                 TextButton(
//                   onPressed: () => _openShop(),
//                   child: const Text(
//                     'VIEW ALL  →',
//                     style: TextStyle(
//                       color: colours.burgundy,
//                       fontSize: 11,
//                       fontWeight: FontWeight.w800,
//                       letterSpacing: 1,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 30),
//           productContent(),
//         ],
//       ),
//     );
//   }

//   Widget _brandStorySection() {
//     return Padding(
//       padding: EdgeInsets.symmetric(
//         horizontal: MediaQuery.sizeOf(context).width < 600 ? 20 : 48,
//         vertical: MediaQuery.sizeOf(context).width < 600 ? 48 : 78,
//       ),
//       child: Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 1500),
//           child: LayoutBuilder(
//         builder: (context, constraints) {
//           final mobile = constraints.maxWidth < 760;
//           final visual = Container(
//             height: 320,
//             decoration: BoxDecoration(
//               color: colours.deepBurgundy,
//               borderRadius: BorderRadius.circular(3),
//               image: const DecorationImage(
//                 image: AssetImage('assets/images/background.png'),
//                 fit: BoxFit.cover,
//                 opacity: .35,
//               ),
//             ),
//             child: const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.auto_awesome, color: colours.gold, size: 42),
//                   SizedBox(height: 16),
//                   Text(
//                     'FAITH  •  STYLE  •  PURPOSE',
//                     style: TextStyle(
//                       color: Colors.white,
//                       letterSpacing: 3,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );

//           final story = Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'THE HEART OF CHRIST ZONE',
//                 style: TextStyle(
//                   color: colours.gold,
//                   letterSpacing: 2.4,
//                   fontSize: 10,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               const Text(
//                 'More than an accessory.\nA reminder of what matters.',
//                 style: TextStyle(
//                   color: colours.burgundy,
//                   fontSize: 31,
//                   height: 1.2,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               const SizedBox(height: 18),
//               const Text(
//                 'Christ Zone brings together thoughtful, faith-inspired '
//                 'accessories for everyday life. Explore pieces created '
//                 'to express your style while keeping your values close.',
//                 style: TextStyle(
//                   color: colours.muted,
//                   fontSize: 14,
//                   height: 1.8,
//                 ),
//               ),
//               const SizedBox(height: 22),
//               TextButton.icon(
//                 onPressed: () {},
//                 style: TextButton.styleFrom(
//                   foregroundColor: colours.burgundy,
//                   padding: EdgeInsets.zero,
//                 ),
//                 icon: const Icon(Icons.arrow_forward, size: 17),
//                 label: const Text(
//                   'DISCOVER OUR STORY',
//                   style: TextStyle(
//                     fontSize: 10,
//                     letterSpacing: 1,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//               ),
//             ],
//           );

//           if (mobile) {
//             return Column(
//               children: [
//                 visual,
//                 const SizedBox(height: 35),
//                 story,
//               ],
//             );
//           }
//           return Row(
//             children: [
//               Expanded(child: visual),
//               SizedBox(width: constraints.maxWidth < 1100 ? 32 : 65),
//               Expanded(child: story),
//             ],
//           );
//           },
//         ),
//       ),
//     ));
//   }

//   Widget _footer() {
//     final width = MediaQuery.sizeOf(context).width;
//     final compact = width < 760;

//     Widget footerHeading(String title) => Padding(
//           padding: const EdgeInsets.only(bottom: 16),
//           child: Text(
//             title.toUpperCase(),
//             style: const TextStyle(
//               color: Color(0xFFE4C98F),
//               fontSize: 10,
//               letterSpacing: 1.7,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         );

//     Widget footerLink(String title, VoidCallback onTap) => Padding(
//           padding: const EdgeInsets.only(bottom: 11),
//           child: InkWell(
//             onTap: onTap,
//             child: Text(
//               title,
//               style: const TextStyle(
//                 color: Color(0xFFE9DDE1),
//                 fontSize: 11,
//                 height: 1.4,
//               ),
//             ),
//           ),
//         );

//     Widget companyColumn() => SizedBox(
//           width: compact ? width - 56 : 150,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               footerHeading('Company'),
//               footerLink('About Us', () {}),
//               footerLink('The Team', () {}),
//               footerLink('Contact Us', () {}),
//               footerLink('Our Blog', () {}),
//             ],
//           ),
//         );

//     Widget serviceColumn() => SizedBox(
//           width: compact ? width - 56 : 175,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               footerHeading('Customer Service'),
//               footerLink('Shipping', () {}),
//               footerLink('FAQ', () {}),
//               footerLink('Order Tracking', () {}),
//               footerLink('Privacy Policy', () => _openExternalLink(
//                 'https://ivyis777.github.io/christzone-privacy-policy/',
//               )),
//               footerLink('Help', () {}),
//             ],
//           ),
//         );

//     Widget contactColumn() => SizedBox(
//           width: compact ? width - 56 : 285,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               footerHeading('Contact'),
//               const Text(
//                 'Dr. K. Ramesh, EDEN House\n'
//                 'No. 81, 7th Cross, SSA’s Emerald Meadows Layout,\n'
//                 'Mahadevakodigehalli, Gopalpura,\n'
//                 'Bangalore – 562149',
//                 style: TextStyle(
//                   color: Color(0xFFE9DDE1),
//                   fontSize: 10,
//                   height: 1.7,
//                 ),
//               ),
//               const SizedBox(height: 13),
//               InkWell(
//                 onTap: () => _openExternalLink('mailto:order@christzone.in'),
//                 child: const Text(
//                   'order@christzone.in',
//                   style: TextStyle(color: Color(0xFFE9DDE1), fontSize: 11),
//                 ),
//               ),
//               const SizedBox(height: 10),
//               InkWell(
//                 onTap: () => _openExternalLink('tel:+918296199947'),
//                 child: const Text(
//                   '+91 82961 99947',
//                   style: TextStyle(color: Color(0xFFE9DDE1), fontSize: 11),
//                 ),
//               ),
//             ],
//           ),
//         );

//     return Container(
//       width: double.infinity,
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Color(0xFF32101F),
//             Color(0xFF50172D),
//             Color(0xFF351321),
//           ],
//         ),
//         border: Border(top: BorderSide(color: Color(0xFFC9A15B), width: 1.2)),
//       ),
//       padding: EdgeInsets.fromLTRB(compact ? 25 : 64, 48, compact ? 25 : 64, 22),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           LayoutBuilder(
//             builder: (context, constraints) {
//               return Wrap(
//                 spacing: compact ? 28 : 55,
//                 runSpacing: 32,
//                 children: [
//                   SizedBox(
//                     width: compact ? constraints.maxWidth : 250,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'CHRIST ZONE',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 24,
//                             letterSpacing: 2.5,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         const Text(
//                           'WHERE BIBLE COMES ALIVE',
//                           style: TextStyle(
//                             color: Color(0xFFE4C98F),
//                             fontSize: 9,
//                             letterSpacing: 2,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                         const SizedBox(height: 17),
//                         const Text(
//                           'A dedicated online marketplace for Christian products, '
//                           'Bible-inspired gifts and meaningful faith-based living.',
//                           style: TextStyle(
//                             color: Color(0xFFE9DDE1),
//                             fontSize: 11,
//                             height: 1.7,
//                           ),
//                         ),
//                         const SizedBox(height: 18),
//                         Row(
//                           children: [
//                             _socialButton(
//                               icon: Icons.camera_alt_outlined,
//                               tooltip: 'Instagram',
//                               color: const Color(0xFFE5B7C9),
//                               onTap: () => _openExternalLink(instagramUrl),
//                             ),
//                             const SizedBox(width: 10),
//                             _socialButton(
//                               icon: Icons.chat_bubble_outline_rounded,
//                               tooltip: 'WhatsApp',
//                               color: const Color(0xFF8FE0A5),
//                               onTap: () => _openExternalLink(whatsappUrl),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   companyColumn(),
//                   serviceColumn(),
//                   contactColumn(),
//                 ],
//               );
//             },
//           ),
//           const SizedBox(height: 35),
//           const Divider(color: Colors.white24),
//           const SizedBox(height: 17),
//           Wrap(
//             alignment: WrapAlignment.spaceBetween,
//             runSpacing: 10,
//             children: const [
//               Text(
//                 '© 2026 CHRIST ZONE. All rights reserved.',
//                 style: TextStyle(color: Colors.white60, fontSize: 10),
//               ),
//               Text(
//                 'Faith • Style • Purpose',
//                 style: TextStyle(
//                   color: Color(0xFFE4C98F),
//                   fontSize: 10,
//                   letterSpacing: 1.2,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _socialButton({
//     required IconData icon,
//     required String tooltip,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return Tooltip(
//       message: tooltip,
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(30),
//         child: Container(
//           width: 40,
//           height: 40,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(.09),
//             shape: BoxShape.circle,
//             border: Border.all(color: const Color(0xFFD7B477).withOpacity(.55)),
//           ),
//           child: Icon(icon, color: color, size: 19),
//         ),
//       ),
//     );
//   }

//   Widget _aboutChristZoneSection() {
//     return Container(
//       width: double.infinity,
//       color: const Color(0xFFFCF8F3),
//       padding: EdgeInsets.symmetric(
//         horizontal: MediaQuery.sizeOf(context).width < 700 ? 24 : 76,
//         vertical: 76,
//       ),
//       child: Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 1500),
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final compact = constraints.maxWidth < 820;

//           Widget storyCopy() => Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'OUR STORY',
//                     style: TextStyle(
//                       color: colours.gold,
//                       fontSize: 10,
//                       letterSpacing: 2.5,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   const Text(
//                     'Where Bible Comes Alive',
//                     style: TextStyle(
//                       color: colours.burgundy,
//                       fontSize: 32,
//                       height: 1.15,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   const Text(
//                     'CHRIST ZONE is a dedicated online marketplace bringing '
//                     'Christian products, Bible-inspired gifts, personalized '
//                     'creations and faith-based home décor together in one place.',
//                     style: TextStyle(
//                       color: ink,
//                       fontSize: 14,
//                       height: 1.85,
//                     ),
//                   ),
//                   const SizedBox(height: 13),
//                   const Text(
//                     'Whether you are choosing a meaningful gift, preparing for '
//                     'a church occasion or finding a personal reminder of faith, '
//                     'our goal is to make discovering the right product simple.',
//                     style: TextStyle(
//                       color: colours.muted,
//                       fontSize: 13,
//                       height: 1.8,
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   OutlinedButton(
//                     onPressed: () {
//                       // TODO: Navigate to the dedicated About Us page.
//                     },
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: colours.burgundy,
//                       side: const BorderSide(color: colours.gold),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 23,
//                         vertical: 16,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(5),
//                       ),
//                     ),
//                     child: const Text(
//                       'DISCOVER OUR STORY  →',
//                       style: TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: 1,
//                       ),
//                     ),
//                   ),
//                 ],
//               );

//           Widget storyVisual() => Container(
//                 constraints: const BoxConstraints(minHeight: 310),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(5),
//                   border: Border.all(color: const Color(0xFFD8BD8B), width: 1),
//                   boxShadow: [
//                     BoxShadow(
//                       color: colours.deepBurgundy.withOpacity(.12),
//                       blurRadius: 24,
//                       offset: const Offset(0, 12),
//                     ),
//                   ],
//                 ),
//                 clipBehavior: Clip.antiAlias,
//                 child: Stack(
//                   fit: StackFit.expand,
//                   children: [
//                     Image.asset(
//                       'assets/images/background.png',
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, __, ___) => Container(
//                         decoration: const BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [colours.deepBurgundy, colours.burgundy, Color(0xFF9B7658)],
//                           ),
//                         ),
//                       ),
//                     ),
//                     Container(color: colours.deepBurgundy.withOpacity(.30)),
//                     const Center(
//                       child: Padding(
//                         padding: EdgeInsets.all(24),
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(Icons.auto_awesome, color: Color(0xFFE7CC98), size: 34),
//                             SizedBox(height: 15),
//                             Text(
//                               'FAITH IN EVERYDAY LIVING',
//                               textAlign: TextAlign.center,
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 15,
//                                 letterSpacing: 2,
//                                 fontWeight: FontWeight.w800,
//                               ),
//                             ),
//                             SizedBox(height: 9),
//                             Text(
//                               'Meaningful products. A message that matters.',
//                               textAlign: TextAlign.center,
//                               style: TextStyle(
//                                 color: Color(0xFFF2E4D7),
//                                 fontSize: 11,
//                                 height: 1.6,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );

//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               if (compact) ...[
//                 storyCopy(),
//                 const SizedBox(height: 32),
//                 SizedBox(height: 300, child: storyVisual()),
//               ] else
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Expanded(flex: 5, child: storyCopy()),
//                     const SizedBox(width: 55),
//                     Expanded(flex: 5, child: SizedBox(height: 390, child: storyVisual())),
//                   ],
//                 ),
//               const SizedBox(height: 65),
//               const Divider(color: Color(0xFFE8D9CE)),
//               const SizedBox(height: 38),
//               const Text(
//                 'OUR VISION & MISSION',
//                 style: TextStyle(
//                   color: colours.gold,
//                   fontSize: 10,
//                   letterSpacing: 2.5,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               const SizedBox(height: 18),
//               LayoutBuilder(
//                 builder: (context, box) {
//                   final stacked = box.maxWidth < 700;
//                   final vision = _aboutInfoCard(
//                     icon: Icons.visibility_outlined,
//                     title: 'Our Vision',
//                     body: 'To create a convenient, modern Christian marketplace '
//                         'where faith-based products are easy to discover, choose, '
//                         'personalize and purchase—all in one trusted place.',
//                   );
//                   final mission = _aboutInfoCard(
//                     icon: Icons.favorite_outline_rounded,
//                     title: 'Our Mission',
//                     body: 'To make Bible-centred products accessible through '
//                         'creativity and technology, helping meaningful products '
//                         'express faith, love, encouragement and inspiration.',
//                   );
//                   if (stacked) {
//                     return Column(
//                       children: [
//                         vision,
//                         const SizedBox(height: 16),
//                         mission,
//                       ],
//                     );
//                   }
//                   // Do not stretch vertically here: this section lives inside
//                   // a SingleChildScrollView, where the available height is unbounded.
//                   // Let each card take its natural content height.
//                   return Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(child: vision),
//                       const SizedBox(width: 18),
//                       Expanded(child: mission),
//                     ],
//                   );
//                 },
//               ),
//               const SizedBox(height: 58),
//               const Text(
//                 'A MARKETPLACE WITH MEANING',
//                 style: TextStyle(
//                   color: colours.gold,
//                   fontSize: 10,
//                   letterSpacing: 2.5,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               const Text(
//                 'What You’ll Find at CHRIST ZONE',
//                 style: TextStyle(
//                   color: colours.burgundy,
//                   fontSize: 28,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               const SizedBox(height: 22),
//               Wrap(
//                 spacing: 10,
//                 runSpacing: 10,
//                 children: const [
//                   'Christian merchandise',
//                   'Personalized & customized gifts',
//                   'Bible verse wall frames',
//                   'Christian art',
//                   'Faith-inspired home décor',
//                   'Bible-inspired gifts',
//                   'Lifestyle products',
//                   'Special occasion gifts',
//                 ].map((item) => _AboutPill(label: item)).toList(),
//               ),
//               const SizedBox(height: 55),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(27),
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF32101F), Color(0xFF67243F)],
//                   ),
//                   borderRadius: BorderRadius.circular(7),
//                   border: Border.all(color: const Color(0xFFC9A15B), width: 1),
//                 ),
//                 child: const Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'WHO IS CHRIST ZONE FOR?',
//                       style: TextStyle(
//                         color: Color(0xFFE4C98F),
//                         fontSize: 10,
//                         letterSpacing: 2,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     SizedBox(height: 13),
//                     Text(
//                       'For every moment that deserves meaning.',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 23,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     SizedBox(height: 12),
//                     Text(
//                       'For yourself, family, friends, church members and loved ones—'
//                       'from birthdays and anniversaries to Christmas, church '
//                       'celebrations, milestones and everyday encouragement.',
//                       style: TextStyle(
//                         color: Color(0xFFE9DDE1),
//                         fontSize: 12,
//                         height: 1.8,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _aboutInfoCard({
//     required IconData icon,
//     required String title,
//     required String body,
//   }) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(7),
//         border: Border.all(color: const Color(0xFFE8D9CE)),
//         boxShadow: [
//           BoxShadow(
//             color: colours.deepBurgundy.withOpacity(.055),
//             blurRadius: 18,
//             offset: const Offset(0, 7),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: colours.burgundy, size: 29),
//           const SizedBox(height: 15),
//           Text(
//             title,
//             style: const TextStyle(
//               color: colours.burgundy,
//               fontSize: 19,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             body,
//             style: const TextStyle(
//               color: colours.muted,
//               fontSize: 12,
//               height: 1.8,
//             ),
//           ),
//         ],
//       ),
//     );
//   }


//   Widget _sectionTitle({
//     required String eyebrow,
//     required String title,
//     required String subtitle,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           eyebrow,
//           style: const TextStyle(
//             color: colours.gold,
//             fontSize: 10,
//             letterSpacing: 2.2,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//         const SizedBox(height: 11),
//         Text(
//           title,
//           style: const TextStyle(
//             color: colours.burgundy,
//             fontSize: 30,
//             fontWeight: FontWeight.w700,
//             letterSpacing: -.5,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           subtitle,
//           style: const TextStyle(
//             color: colours.muted,
//             fontSize: 13,
//             height: 1.5,
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _AboutPill extends StatelessWidget {
//   const _AboutPill({required this.label});

//   final String label;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF2E8E0),
//         borderRadius: BorderRadius.circular(30),
//         border: Border.all(color: const Color(0xFFE1CFBF)),
//       ),
//       child: Text(
//         label,
//         style: const TextStyle(
//           color: Color(0xFF50172D),
//           fontSize: 11,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }
// }

// class _TrustBenefitItem extends StatefulWidget {
//   const _TrustBenefitItem({
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//     required this.compact,
//   });

//   final IconData icon;
//   final String title;
//   final String subtitle;
//   final bool compact;

//   @override
//   State<_TrustBenefitItem> createState() => _TrustBenefitItemState();
// }

// class _TrustBenefitItemState extends State<_TrustBenefitItem> {
//   bool _hovering = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       cursor: SystemMouseCursors.basic,
//       onEnter: (_) => setState(() => _hovering = true),
//       onExit: (_) => setState(() => _hovering = false),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 280),
//         curve: Curves.easeOut,
//         padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
//         decoration: BoxDecoration(
//           color: _hovering
//               ? Colors.white.withOpacity(.075)
//               : Colors.transparent,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Row(
//           mainAxisAlignment: widget.compact
//               ? MainAxisAlignment.start
//               : MainAxisAlignment.center,
//           children: [
//             AnimatedContainer(
//               duration: const Duration(milliseconds: 300),
//               width: 48,
//               height: 48,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: _hovering
//                       ? const [
//                           Color(0xFFE4C98F),
//                           Color(0xFFC9A15B),
//                         ]
//                       : [
//                           Colors.white.withOpacity(.13),
//                           Colors.white.withOpacity(.045),
//                         ],
//                 ),
//                 border: Border.all(
//                   color: const Color(0xFFD7B477).withOpacity(.65),
//                   width: 1,
//                 ),
//                 boxShadow: _hovering
//                     ? [
//                         BoxShadow(
//                           color: const Color(0xFFD7B477).withOpacity(.22),
//                           blurRadius: 15,
//                           spreadRadius: 1,
//                         ),
//                       ]
//                     : [],
//               ),
//               child: Center(
//                 child: AnimatedScale(
//                   scale: _hovering ? 1.13 : 1,
//                   duration: const Duration(milliseconds: 250),
//                   child: Icon(
//                     widget.icon,
//                     color: _hovering
//                         ? const Color(0xFF421426)
//                         : const Color(0xFFE7CC98),
//                     size: 23,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 13),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     widget.title,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       color: Color(0xFFFFF9F1),
//                       fontSize: 12,
//                       fontWeight: FontWeight.w800,
//                       letterSpacing: .15,
//                     ),
//                   ),
//                   const SizedBox(height: 5),
//                   Text(
//                     widget.subtitle,
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                     style: TextStyle(
//                       color: const Color(0xFFF0E2E5).withOpacity(.78),
//                       fontSize: 10,
//                       height: 1.35,
//                       letterSpacing: .1,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _CategoryTile extends StatefulWidget {
//   const _CategoryTile({
//     required this.title,
//     required this.image,
//     required this.icon,
//     required this.onTap,
//   });

//   final String title;
//   final String? image;
//   final IconData icon;
//   final VoidCallback onTap;

//   @override
//   State<_CategoryTile> createState() => _CategoryTileState();
// }

// class _CategoryTileState extends State<_CategoryTile> {
//   bool _hovering = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       cursor: SystemMouseCursors.click,
//       onEnter: (_) => setState(() => _hovering = true),
//       onExit: (_) => setState(() => _hovering = false),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 380),
//         curve: Curves.easeOutCubic,
//         transform: Matrix4.translationValues(0, _hovering ? -9 : 0, 0)
//           ..scale(_hovering ? 1.015 : 1.0),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: _hovering
//                 ? const [Color(0xFFFFF9F0), Color(0xFFF0E0D1), Color(0xFFE8D0B5)]
//                 : const [Color(0xFFFFFEFC), Color(0xFFF7EEE7), Color(0xFFF0E3D8)],
//           ),
//           border: Border.all(
//             color: _hovering
//                 ? const Color(0xFFC9A15B)
//                 : const Color(0xFFE6D5C8),
//             width: _hovering ? 1.4 : 1,
//           ),
//           borderRadius: BorderRadius.circular(13),
//           boxShadow: [
//             BoxShadow(
//               color: const Color(0xFF50172D).withOpacity(
//                 _hovering ? .16 : .055,
//               ),
//               blurRadius: _hovering ? 25 : 12,
//               offset: Offset(0, _hovering ? 12 : 5),
//             ),
//           ],
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(12),
//           child: Stack(
//             children: [
//               // Decorative soft gold glow in the card background.
//               AnimatedPositioned(
//                 duration: const Duration(milliseconds: 450),
//                 curve: Curves.easeOutCubic,
//                 right: _hovering ? -5 : -24,
//                 top: _hovering ? -24 : -42,
//                 child: Container(
//                   width: 112,
//                   height: 112,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     gradient: RadialGradient(
//                       colors: [
//                         const Color(0xFFD7B477).withOpacity(.30),
//                         const Color(0xFFD7B477).withOpacity(0),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               InkWell(
//                 onTap: widget.onTap,
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
//                   child: Column(
//                     children: [
//                       Expanded(
//                         child: Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             AnimatedContainer(
//                               duration: const Duration(milliseconds: 400),
//                               width: 142,
//                               height: 142,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: Colors.white.withOpacity(
//                                   _hovering ? .88 : .68,
//                                 ),
//                                 border: Border.all(
//                                   color: const Color(0xFFD8BC8B).withOpacity(.65),
//                                   width: 1,
//                                 ),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: const Color(0xFF8C5B42)
//                                         .withOpacity(_hovering ? .13 : .045),
//                                     blurRadius: _hovering ? 20 : 10,
//                                     spreadRadius: _hovering ? 3 : 0,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             AnimatedScale(
//                               scale: _hovering ? 1.14 : 1,
//                               duration: const Duration(milliseconds: 420),
//                               curve: Curves.easeOutBack,
//                               child: widget.image == null
//                                   ? Icon(
//                                       widget.icon,
//                                       color: const Color(0xFF6A3047),
//                                       size: 48,
//                                     )
//                                   : Padding(
//                                       padding: const EdgeInsets.all(7),
//                                       child: SizedBox.expand(
//                                         child: Image.network(
//                                           widget.image!,
//                                           fit: BoxFit.contain,
//                                           alignment: Alignment.center,
//                                           filterQuality: FilterQuality.high,
//                                           loadingBuilder: (context, child, progress) {
//                                             if (progress == null) return child;
//                                             return Center(
//                                               child: SizedBox(
//                                                 width: 22,
//                                                 height: 22,
//                                                 child: CircularProgressIndicator(
//                                                   strokeWidth: 2,
//                                                   color: const Color(0xFF6A3047),
//                                                 ),
//                                               ),
//                                             );
//                                           },
//                                           errorBuilder: (_, __, ___) => Icon(
//                                             widget.icon,
//                                             color: const Color(0xFF6A3047),
//                                             size: 48,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                             ),
//                             Positioned(
//                               right: 8,
//                               bottom: 8,
//                               child: AnimatedOpacity(
//                                 duration: const Duration(milliseconds: 250),
//                                 opacity: _hovering ? 1 : 0,
//                                 child: Container(
//                                   padding: const EdgeInsets.all(7),
//                                   decoration: const BoxDecoration(
//                                     color: Color(0xFF50172D),
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: const Icon(
//                                     Icons.arrow_outward_rounded,
//                                     color: Colors.white,
//                                     size: 13,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Text(
//                         widget.title,
//                         textAlign: TextAlign.center,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           color: Color(0xFF3C2730),
//                           fontSize: 12,
//                           fontWeight: FontWeight.w800,
//                           letterSpacing: .2,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       AnimatedContainer(
//                         duration: const Duration(milliseconds: 300),
//                         width: _hovering ? 76 : 54,
//                         height: 2,
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFC9A15B),
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                       ),
//                       const SizedBox(height: 7),
//                       Text(
//                         _hovering ? 'DISCOVER  ↗' : 'EXPLORE  →',
//                         style: const TextStyle(
//                           color: Color(0xFF946C43),
//                           fontSize: 9,
//                           letterSpacing: 1.1,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// class _ProductTile extends StatefulWidget {
//   const _ProductTile({
//     required this.product,
//     required this.onTap,
//   });

//   final ProductModel product;
//   final VoidCallback onTap;

//   @override
//   State<_ProductTile> createState() => _ProductTileState();
// }

// class _ProductTileState extends State<_ProductTile> {
//   bool _hovering = false;

//   @override
//   Widget build(BuildContext context) {
//     final product = widget.product;
//     final imageUrl = product.imageUrl;
//     final normalizedImageUrl = imageUrl?.trim();
//     final hasImage = normalizedImageUrl != null && normalizedImageUrl.isNotEmpty;

//     // Diagnostic output: identifies products for which the API returns no image.
//     // debugPrint('HOME PRODUCT: ${product.name}');
//     // debugPrint('HOME PRODUCT IMAGE URL: ${imageUrl ?? "null"}');
//     // debugPrint('HOME PRODUCT IMAGE MISSING: ${!hasImage}');

//     return MouseRegion(
//       cursor: SystemMouseCursors.click,
//       onEnter: (_) => setState(() => _hovering = true),
//       onExit: (_) => setState(() => _hovering = false),
//       child: GestureDetector(
//         behavior: HitTestBehavior.opaque,
//         onTap: widget.onTap,
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 380),
//           curve: Curves.easeOutCubic,
//           width: 252,
//           transform: Matrix4.translationValues(0, _hovering ? -9 : 0, 0)
//             ..scale(_hovering ? 1.012 : 1.0),
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [Color(0xFFFFFEFC), Color(0xFFF5EAE1)],
//             ),
//             borderRadius: BorderRadius.circular(13),
//             border: Border.all(
//               color: _hovering
//                   ? const Color(0xFFC9A15B)
//                   : const Color(0xFFE8D9CE),
//               width: _hovering ? 1.3 : 1,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF50172D).withOpacity(
//                   _hovering ? .16 : .06,
//                 ),
//                 blurRadius: _hovering ? 27 : 13,
//                 offset: Offset(0, _hovering ? 13 : 6),
//               ),
//             ],
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Stack(
//                     children: [
//                       Positioned.fill(
//                         child: Container(
//                           decoration: const BoxDecoration(
//                             gradient: LinearGradient(
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                               colors: [
//                                 Color(0xFFFFFCF8),
//                                 Color(0xFFEEDFD2),
//                                 Color(0xFFF8F0E9),
//                               ],
//                             ),
//                           ),
//                           child: Stack(
//                             children: [
//                               Positioned(
//                                 right: -28,
//                                 top: -35,
//                                 child: Container(
//                                   width: 145,
//                                   height: 145,
//                                   decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     gradient: RadialGradient(
//                                       colors: [
//                                         const Color(0xFFD8B77D)
//                                             .withOpacity(.28),
//                                         Colors.transparent,
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               Center(
//                                 child: AnimatedScale(
//                                   scale: _hovering ? 1.10 : 1,
//                                   duration: const Duration(milliseconds: 450),
//                                   curve: Curves.easeOutBack,
//                                   child: !hasImage
//                                       ? const Column(
//                                           mainAxisSize: MainAxisSize.min,
//                                           children: [
//                                             Icon(
//                                               Icons.image_outlined,
//                                               color: Color(0xFF9A7A55),
//                                               size: 55,
//                                             ),
//                                             SizedBox(height: 8),
//                                             Text(
//                                               'Image coming soon',
//                                               style: TextStyle(
//                                                 color: Color(0xFF9A7A55),
//                                                 fontSize: 10,
//                                                 fontWeight: FontWeight.w600,
//                                               ),
//                                             ),
//                                           ],
//                                         )
//                                       : Padding(
//                                           padding: const EdgeInsets.all(17),
//                                           child: Image.network(
//                                             normalizedImageUrl!,
//                                             fit: BoxFit.contain,
//                                             width: double.infinity,
//                                             height: double.infinity,
//                                             loadingBuilder: (context, child, progress) {
//                                               if (progress == null) {
//                                                 // debugPrint(
//                                                 //   'HOME IMAGE LOADED: ${product.name} - $normalizedImageUrl',
//                                                 // );
//                                                 return child;
//                                               }
//                                               return const Center(
//                                                 child: CircularProgressIndicator(
//                                                   color: colours.burgundy,
//                                                 ),
//                                               );
//                                             },
//                                             errorBuilder: (context, error, stackTrace) {
//                                               // debugPrint(
//                                               //   'HOME IMAGE FAILED: ${product.name} - $normalizedImageUrl',
//                                               // );
//                                               // debugPrint('HOME IMAGE ERROR: $error');
//                                               return const Center(
//                                                 child: Icon(
//                                                   Icons.broken_image_outlined,
//                                                   color: Color(0xFF9A7A55),
//                                                   size: 55,
//                                                 ),
//                                               );
//                                             },
//                                           ),
//                                         ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       Positioned(
//                         left: 13,
//                         top: 13,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 11,
//                             vertical: 7,
//                           ),
//                           decoration: BoxDecoration(
//                             gradient: const LinearGradient(
//                               colors: [Color(0xFF6A3047), Color(0xFF421426)],
//                             ),
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                           child: const Text(
//                             'FEATURED',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 8,
//                               letterSpacing: 1,
//                               fontWeight: FontWeight.w800,
//                             ),
//                           ),
//                         ),
//                       ),
//                       Positioned(
//                         left: 0,
//                         right: 0,
//                         bottom: 0,
//                         child: AnimatedContainer(
//                           duration: const Duration(milliseconds: 300),
//                           height: _hovering ? 43 : 0,
//                           color: const Color(0xFF50172D).withOpacity(.94),
//                           child: _hovering
//                               ? const Center(
//                                   child: Text(
//                                     'VIEW PRODUCT  ↗',
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.w800,
//                                       letterSpacing: 1.4,
//                                     ),
//                                   ),
//                                 )
//                               : const SizedBox.shrink(),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         product.name,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           color: Color(0xFF33262B),
//                           fontSize: 12,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                       const SizedBox(height: 9),
//                       Row(
//                         children: [
//                           Text(
//                             '₹${product.displayPrice.toStringAsFixed(0)}',
//                             style: const TextStyle(
//                               color: Color(0xFF6A3047),
//                               fontSize: 15,
//                               fontWeight: FontWeight.w900,
//                             ),
//                           ),
//                           if (product.hasDiscount) ...[
//                             const SizedBox(width: 8),
//                             Text(
//                               '₹${product.regularPrice.toStringAsFixed(0)}',
//                               style: const TextStyle(
//                                 color: colours.muted,
//                                 fontSize: 11,
//                                 decoration: TextDecoration.lineThrough,
//                               ),
//                             ),
//                           ],
//                           const Spacer(),
//                           const Icon(
//                             Icons.arrow_forward_rounded,
//                             color: colours.burgundy,
//                             size: 18,
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }





import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/controllers/home_controller.dart';
import '../../../data/models/product_model.dart';
import '../../../core/storage/colours.dart';
import '../shop/shop_page.dart';
import '../cart/cart_screen.dart';
import '../widgets/appbar.dart';
import '../wishlist/wishlist_page.dart';
import '../aboutUs/about_us.dart';
import '../bulkOrders/bulk_order_page.dart';
import '../contactUs/contact_us_page.dart';
import '../orders/my_orders_page.dart';
import '../widgets/christ_zone_page_layout.dart';

class ChristZoneHomePage extends StatefulWidget {
  const ChristZoneHomePage({super.key});

  @override
  State<ChristZoneHomePage> createState() => _ChristZoneHomePageState();
}

class _ChristZoneHomePageState extends State<ChristZoneHomePage>
    with TickerProviderStateMixin {
  static const ink = Color(0xFF292329);
  static const blush = Color(0xFFF5EDE7);

  // Official Christ Zone contact and social links.
  static const String whatsappUrl = 'https://wa.me/918296199947';
  static const String instagramUrl =
      'https://www.instagram.com/kamas_supplies?stkn=eGo2N2o4ZW1yZHpz';

  Future<void> _openExternalLink(String url) async {
    final uri = Uri.parse(url);
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this link. Please try again.')),
      );
    }
  }

  void _openShop({String? category, String searchQuery = ''}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShopPage(
          initialCategory: category ?? 'All',
          initialSearch: searchQuery,
        ),
      ),
    );
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CartScreen(),
      ),
    );
  }
void _openWishlist() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const WishlistPage(),
    ),
  );
}

  // Hero banners are loaded from the promotions API through HomeController.

  late final HomeController _homeController;

  void _onHomeDataChanged() {
    if (mounted) setState(() {});
  }

  IconData _categoryIconForName(String name) {
    final value = name.toLowerCase();
    if (value.contains('wallet')) return Icons.account_balance_wallet_outlined;
    if (value.contains('key')) return Icons.key_outlined;
    if (value.contains('handbag')) return Icons.shopping_bag_outlined;
    if (value.contains('passport')) return Icons.flight_outlined;
    if (value.contains('card')) return Icons.credit_card_outlined;
    return Icons.category_outlined;
  }

  final ScrollController _scrollController = ScrollController();
  final ScrollController _categoryScrollController = ScrollController();
  Timer? _backgroundTimer;
  Timer? _categoryTimer;
  int _heroBackgroundIndex = 0;
  late final AnimationController _heroController;
  late final AnimationController _floatController;
  late final Animation<double> _heroFade;
  late final Animation<Offset> _heroSlide;

  @override
  void initState() {
    super.initState();
    _homeController = HomeController();
    _homeController.addListener(_onHomeDataChanged);
    unawaited(_homeController.loadHomeData());
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    );
    _heroFade = CurvedAnimation(
      parent: _heroController,
      curve: Curves.easeOutCubic,
    );
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, .12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _heroController,
      curve: Curves.easeOutCubic,
    ));
    _heroController.forward();

    // Automatically move to the next API promotion every 4 seconds.
    // Do nothing until promotions have loaded.
    _backgroundTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;

      final promotionCount = _homeController.promotions.length;
      if (promotionCount <= 1) return;

      setState(() {
        _heroBackgroundIndex =
            (_heroBackgroundIndex + 1) % promotionCount;
      });
    });

    // Continuous category movement. The duplicated category list lets the
    // strip wrap around without a visible jump. Manual scrolling remains enabled.
    // _categoryTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
    //   if (!mounted || !_categoryScrollController.hasClients) return;
    //   final position = _categoryScrollController.position;
    //   if (position.maxScrollExtent <= 0) return;

    //   const pixelsPerFrame = 0.55; // approximately 34 px/second
    //   final nextOffset = position.pixels + pixelsPerFrame;
    //   final loopPoint =
    //       (position.maxScrollExtent + position.viewportDimension) / 2;

    //   if (nextOffset >= loopPoint) {
    //     _categoryScrollController.jumpTo(0);
    //   } else {
    //     _categoryScrollController.jumpTo(nextOffset);
    //   }
    // });

    _categoryTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
  if (!mounted || !_categoryScrollController.hasClients) return;

  final position = _categoryScrollController.position;
  if (position.maxScrollExtent <= 0) return;

  const pixelsPerFrame = 0.55;

 final loopPoint = _homeController.categories.length * (258.0 + 16.0);

final nextOffset = position.pixels + pixelsPerFrame;
  if (nextOffset >= loopPoint) {
    _categoryScrollController.jumpTo(nextOffset - loopPoint);
  } else {
    _categoryScrollController.jumpTo(nextOffset);
  }
});

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);

  }

  @override
  void dispose() {
    _backgroundTimer?.cancel();
    _categoryTimer?.cancel();
    _categoryScrollController.dispose();
    _scrollController.dispose();
    _heroController.dispose();
    _floatController.dispose();
    _homeController.removeListener(_onHomeDataChanged);
    _homeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            ChristZoneAppBar(
              activePage: 'Home',
              onHomeTap: () {},
              onShopTap: () => _openShop(),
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
              onWishlistTap: _openWishlist,
              onCartTap: _openCart,
              onOrdersTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MyOrdersPage(),
                  ),
                );
              },
              onSearchSubmitted: (value) {
                _openShop(searchQuery: value);
              },
            ),
            _heroSection(),
            _trustStrip(),
            _categorySection(),
            _featuredSection(),
            _brandStorySection(),
            _aboutChristZoneSection(),
            _footer(),
          ],
        ),
      ),
    );
  }

  // HERO: background.png stays as the main banner.
  // The featured product photo on the right changes every 2 seconds.

Widget _heroSection() {
  final promotions = _homeController.promotions;
  final hasPromotions = promotions.isNotEmpty;
  final heroIndex = hasPromotions
      ? _heroBackgroundIndex % promotions.length
      : 0;
  final currentPromotion = hasPromotions ? promotions[heroIndex] : null;

  return LayoutBuilder(
    builder: (context, constraints) {
      final mobile = constraints.maxWidth < 720;

      // Mobile banner follows a 16:9 ratio to prevent side cropping.
      final heroHeight = mobile
          ? constraints.maxWidth * 9 / 16
          : 610.0;

      Widget heroBackground() {
        if (currentPromotion != null) {
          return Image.network(
            currentPromotion.imageUrl!,
            key: ValueKey(currentPromotion.imageUrl),
            fit: BoxFit.cover,
            alignment: Alignment.center,
            width: double.infinity,
            height: double.infinity,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;

              return Container(
                color: colours.deepBurgundy,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(
                  color: colours.gold,
                ),
              );
            },
            errorBuilder: (_, error, stackTrace) {
              return Container(
                color: colours.deepBurgundy,
                alignment: Alignment.center,
                child: const Text(
                  'Promotion image could not be loaded.',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
          );
        }

        return Container(
          color: colours.deepBurgundy,
          alignment: Alignment.center,
          child: _homeController.isPromotionsLoading
              ? const CircularProgressIndicator(color: colours.gold)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Promotions are currently unavailable.',
                      style: TextStyle(color: Colors.white),
                    ),
                    if (_homeController.promotionError != null) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _homeController.fetchPromotions,
                        child: const Text(
                          'TRY AGAIN',
                          style: TextStyle(color: colours.gold),
                        ),
                      ),
                    ],
                  ],
                ),
        );
      }

      return SizedBox(
        height: heroHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 1400),
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: SizedBox.expand(
                  key: ValueKey(
                    currentPromotion?.imageUrl ?? 'no-promotion-image',
                  ),
                  child: heroBackground(),
                ),
              ),
            ),

            // Subtle shade to keep the foreground content readable.
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(.16),
              ),
            ),

            // Hero label and shop button.
            Positioned(
              left: mobile ? 14 : 68,
              bottom: mobile ? 18 : 65,
              child: FadeTransition(
                opacity: _heroFade,
                child: SlideTransition(
                  position: _heroSlide,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: mobile ? 18 : 28,
                            height: 1.5,
                            color: colours.gold,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'FAITH • STYLE • PURPOSE',
                            style: TextStyle(
                              color: const Color(0xFFE7C98E),
                              fontSize: mobile ? 8 : 11,
                              letterSpacing: mobile ? 1.5 : 3,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: mobile ? 10 : 22),
                      ElevatedButton(
                        onPressed: () => _openShop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colours.gold,
                          foregroundColor: colours.deepBurgundy,
                          elevation: 5,
                          padding: EdgeInsets.symmetric(
                            horizontal: mobile ? 15 : 28,
                            vertical: mobile ? 11 : 19,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'SHOP THE COLLECTION',
                              style: TextStyle(
                                fontSize: mobile ? 9 : 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              Icons.arrow_forward,
                              size: mobile ? 14 : 17,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Decorative star.
            Positioned(
              right: mobile ? 12 : 70,
              top: mobile ? 12 : 55,
              child: AnimatedBuilder(
                animation: _floatController,
                builder: (_, child) {
                  return Transform.translate(
                    offset: Offset(
                      0,
                      math.sin(_floatController.value * math.pi) * 8,
                    ),
                    child: child,
                  );
                },
                child: Icon(
                  Icons.auto_awesome,
                  color: const Color(0xFFE8C98D),
                  size: mobile ? 17 : 25,
                ),
              ),
            ),

            // Show indicators only when there is more than one promotion.
            if (promotions.length > 1)
              Positioned(
                bottom: mobile ? 8 : 24,
                right: mobile ? 12 : 35,
                child: Row(
                  children: List.generate(
                    promotions.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(left: 6),
                      width: index == heroIndex ? 22 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: index == heroIndex
                            ? colours.gold
                            : Colors.white70,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

  Widget _trustStrip() {
    const benefits = [
      (
        Icons.workspace_premium_outlined,
        'Quality you can feel',
        'Thoughtful details & finish',
      ),
      (
        Icons.favorite_border_rounded,
        'Designed with meaning',
        'Faith-inspired everyday pieces',
      ),
      (
        Icons.local_shipping_outlined,
        'Shipping across India',
        'Delivery to your doorstep',
      ),
      (
        Icons.lock_outline_rounded,
        'A secure experience',
        'Shop with confidence',
      ),
    ];

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF32101F),
            Color(0xFF50172D),
            Color(0xFF67243F),
            Color(0xFF50172D),
            Color(0xFF32101F),
          ],
          stops: [0, .24, .5, .76, 1],
        ),
        border: Border(
          top: BorderSide(color: Color(0xFFC9A15B), width: 1.2),
          bottom: BorderSide(color: Color(0xFFC9A15B), width: 1.2),
        ),
      ),
      child: Stack(
        children: [
          // Subtle decorative gold light accents.
          Positioned(
            left: -55,
            top: -95,
            child: IgnorePointer(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFD7B477).withOpacity(.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -65,
            bottom: -115,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFD7B477).withOpacity(.13),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 700 ? 18 : 42,
              vertical: 25,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 760;

                Widget benefitItem(int index) {
                  final item = benefits[index];
                  return TweenAnimationBuilder<double>(
                    key: ValueKey('trust-benefit-$index'),
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 650 + (index * 130)),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 15 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: _TrustBenefitItem(
                      icon: item.$1,
                      title: item.$2,
                      subtitle: item.$3,
                      compact: compact,
                    ),
                  );
                }

                if (compact) {
                  return Wrap(
                    alignment: WrapAlignment.center,
                    runAlignment: WrapAlignment.center,
                    spacing: 28,
                    runSpacing: 24,
                    children: List.generate(
                      benefits.length,
                      (index) => SizedBox(
                        width: constraints.maxWidth < 430
                            ? constraints.maxWidth - 12
                            : (constraints.maxWidth - 35) / 2,
                        child: benefitItem(index),
                      ),
                    ),
                  );
                }

                return Row(
                  children: List.generate(benefits.length, (index) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: index == 0 || index == 3 ? 8 : 18,
                        ),
                        child: Row(
                          children: [
                            Expanded(child: benefitItem(index)),
                            if (index != benefits.length - 1)
                              Container(
                                width: 1,
                                height: 42,
                                margin: const EdgeInsets.only(left: 15),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withOpacity(0),
                                      const Color(0xFFD7B477).withOpacity(.55),
                                      Colors.white.withOpacity(0),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _categorySection() {
    final categories = _homeController.categories;

    Widget categoryContent() {
      if (_homeController.isCategoriesLoading && categories.isEmpty) {
        return const SizedBox(
          height: 205,
          child: Center(
            child: CircularProgressIndicator(color: colours.burgundy),
          ),
        );
      }

      if (_homeController.categoryError != null && categories.isEmpty) {
        return _apiMessage(
          message: 'Could not load categories.',
          details: _homeController.categoryError!,
          onRetry: _homeController.fetchCategories,
        );
      }

      if (categories.isEmpty) {
        return _apiMessage(
          message: 'No categories are available right now.',
          details: 'Please check again later.',
          onRetry: _homeController.fetchCategories,
        );
      }

      return SizedBox(
        height: 268,
        child: ScrollConfiguration(
          behavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
            },
          ),
          child: ListView.separated(
  controller: _categoryScrollController,
  scrollDirection: Axis.horizontal,
  physics: const BouncingScrollPhysics(
    parent: AlwaysScrollableScrollPhysics(),
  ),
   itemCount: categories.length * 100,
  // itemCount: categories.length * 1,
  separatorBuilder: (_, __) => const SizedBox(width: 16),
  itemBuilder: (context, index) {
    final category = categories[index % categories.length];

    return SizedBox(
      width: 258,
      height: 258,
      child: _CategoryTile(
        title: category.name,
        image: category.imageUrl,
        icon: _categoryIconForName(category.name),
        onTap: () {
          _openShop(category: category.name);
        },
      ),
    );
  },
),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 70, 28, 72),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            eyebrow: 'FIND YOUR EVERYDAY FAVOURITE',
            title: 'Shop by category',
            subtitle: 'Meaningful pieces for every part of your journey.',
          ),
          const SizedBox(height: 30),
          categoryContent(),
        ],
      ),
    );
  }

  Widget _apiMessage({
    required String message,
    required String details,
    required Future<void> Function() onRetry,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 150),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE6D5C8)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_outlined, color: colours.muted, size: 28),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: colours.burgundy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            details,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: colours.muted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('TRY AGAIN'),
            style: TextButton.styleFrom(foregroundColor: colours.burgundy),
          ),
        ],
      ),
    );
  }

  Widget _featuredSection() {
    final products = _homeController.featuredProducts;

    Widget productContent() {
      if (_homeController.isProductsLoading && products.isEmpty) {
        return const SizedBox(
          height: 365,
          child: Center(
            child: CircularProgressIndicator(color: colours.burgundy),
          ),
        );
      }

      if (_homeController.productError != null && products.isEmpty) {
        return _apiMessage(
          message: 'Could not load featured products.',
          details: _homeController.productError!,
          onRetry: _homeController.fetchFeaturedProducts,
        );
      }

      if (products.isEmpty) {
        return _apiMessage(
          message: 'No featured products are available right now.',
          details: 'New featured products will appear here when published.',
          onRetry: _homeController.fetchFeaturedProducts,
        );
      }

      return SizedBox(
        height: 365,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(width: 18),
          itemBuilder: (context, index) {
            final product = products[index];
            return _ProductTile(
              product: product,
              onTap: () => _openShop(searchQuery: product.name),
            );
          },
        ),
      );
    }

    return Container(
      color: const Color(0xFFF3ECE6),
      padding: const EdgeInsets.fromLTRB(28, 68, 28, 72),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _sectionTitle(
                  eyebrow: 'SELECTED FOR YOU',
                  title: 'Featured pieces',
                  subtitle: 'A closer look at pieces worth carrying.',
                ),
              ),
              if (MediaQuery.sizeOf(context).width > 560)
                TextButton(
                  onPressed: () => _openShop(),
                  child: const Text(
                    'VIEW ALL  →',
                    style: TextStyle(
                      color: colours.burgundy,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 30),
          productContent(),
        ],
      ),
    );
  }

  Widget _brandStorySection() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.sizeOf(context).width < 600 ? 20 : 48,
        vertical: MediaQuery.sizeOf(context).width < 600 ? 48 : 78,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1500),
          child: LayoutBuilder(
        builder: (context, constraints) {
          final mobile = constraints.maxWidth < 760;
          final visual = Container(
            height: 320,
            decoration: BoxDecoration(
              color: colours.deepBurgundy,
              borderRadius: BorderRadius.circular(3),
              image: const DecorationImage(
                image: AssetImage('assets/images/background.png'),
                fit: BoxFit.cover,
                opacity: .35,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome, color: colours.gold, size: 42),
                  SizedBox(height: 16),
                  Text(
                    'FAITH  •  STYLE  •  PURPOSE',
                    style: TextStyle(
                      color: Colors.white,
                      letterSpacing: 3,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );

          final story = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'THE HEART OF CHRIST ZONE',
                style: TextStyle(
                  color: colours.gold,
                  letterSpacing: 2.4,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'More than an accessory.\nA reminder of what matters.',
                style: TextStyle(
                  color: colours.burgundy,
                  fontSize: 31,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Christ Zone brings together thoughtful, faith-inspired '
                'accessories for everyday life. Explore pieces created '
                'to express your style while keeping your values close.',
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 14,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: 22),
              TextButton.icon(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: colours.burgundy,
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.arrow_forward, size: 17),
                label: const Text(
                  'DISCOVER OUR STORY',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          );

          if (mobile) {
            return Column(
              children: [
                visual,
                const SizedBox(height: 35),
                story,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: visual),
              SizedBox(width: constraints.maxWidth < 1100 ? 32 : 65),
              Expanded(child: story),
            ],
          );
          },
        ),
      ),
    ));
  }

  Widget _footer() {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;

    Widget footerHeading(String title) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFFE4C98F),
              fontSize: 10,
              letterSpacing: 1.7,
              fontWeight: FontWeight.w800,
            ),
          ),
        );

    Widget footerLink(String title, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: InkWell(
            onTap: onTap,
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFFE9DDE1),
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        );

    Widget companyColumn() => SizedBox(
          width: compact ? width - 56 : 150,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              footerHeading('Company'),
              footerLink('About Us', () {}),
              footerLink('The Team', () {}),
              footerLink('Contact Us', () {}),
              footerLink('Our Blog', () {}),
            ],
          ),
        );

    Widget serviceColumn() => SizedBox(
          width: compact ? width - 56 : 175,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              footerHeading('Customer Service'),
              footerLink('Shipping', () {}),
              footerLink('FAQ', () {}),
              footerLink('Order Tracking', () {}),
              footerLink('Privacy Policy', () => _openExternalLink(
                'https://ivyis777.github.io/christzone-privacy-policy/',
              )),
              footerLink('Help', () {}),
            ],
          ),
        );

    Widget contactColumn() => SizedBox(
          width: compact ? width - 56 : 285,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              footerHeading('Contact'),
              const Text(
                'Dr. K. Ramesh, EDEN House\n'
                'No. 81, 7th Cross, SSA’s Emerald Meadows Layout,\n'
                'Mahadevakodigehalli, Gopalpura,\n'
                'Bangalore – 562149',
                style: TextStyle(
                  color: Color(0xFFE9DDE1),
                  fontSize: 10,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 13),
              InkWell(
                onTap: () => _openExternalLink('mailto:order@christzone.in'),
                child: const Text(
                  'order@christzone.in',
                  style: TextStyle(color: Color(0xFFE9DDE1), fontSize: 11),
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () => _openExternalLink('tel:+918296199947'),
                child: const Text(
                  '+91 82961 99947',
                  style: TextStyle(color: Color(0xFFE9DDE1), fontSize: 11),
                ),
              ),
            ],
          ),
        );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF32101F),
            Color(0xFF50172D),
            Color(0xFF351321),
          ],
        ),
        border: Border(top: BorderSide(color: Color(0xFFC9A15B), width: 1.2)),
      ),
      padding: EdgeInsets.fromLTRB(compact ? 25 : 64, 48, compact ? 25 : 64, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                spacing: compact ? 28 : 55,
                runSpacing: 32,
                children: [
                  SizedBox(
                    width: compact ? constraints.maxWidth : 250,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CHRIST ZONE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            letterSpacing: 2.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'WHERE BIBLE COMES ALIVE',
                          style: TextStyle(
                            color: Color(0xFFE4C98F),
                            fontSize: 9,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 17),
                        const Text(
                          'A dedicated online marketplace for Christian products, '
                          'Bible-inspired gifts and meaningful faith-based living.',
                          style: TextStyle(
                            color: Color(0xFFE9DDE1),
                            fontSize: 11,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _socialButton(
                              icon: Icons.camera_alt_outlined,
                              tooltip: 'Instagram',
                              color: const Color(0xFFE5B7C9),
                              onTap: () => _openExternalLink(instagramUrl),
                            ),
                            const SizedBox(width: 10),
                            _socialButton(
                              icon: Icons.chat_bubble_outline_rounded,
                              tooltip: 'WhatsApp',
                              color: const Color(0xFF8FE0A5),
                              onTap: () => _openExternalLink(whatsappUrl),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  companyColumn(),
                  serviceColumn(),
                  contactColumn(),
                ],
              );
            },
          ),
          const SizedBox(height: 35),
          const Divider(color: Colors.white24),
          const SizedBox(height: 17),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 10,
            children: const [
              Text(
                '© 2026 CHRIST ZONE. All rights reserved.',
                style: TextStyle(color: Colors.white60, fontSize: 10),
              ),
              Text(
                'Faith • Style • Purpose',
                style: TextStyle(
                  color: Color(0xFFE4C98F),
                  fontSize: 10,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _socialButton({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.09),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD7B477).withOpacity(.55)),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
      ),
    );
  }

  Widget _aboutChristZoneSection() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFCF8F3),
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.sizeOf(context).width < 700 ? 24 : 76,
        vertical: 76,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1500),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 820;

          Widget storyCopy() => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'OUR STORY',
                    style: TextStyle(
                      color: colours.gold,
                      fontSize: 10,
                      letterSpacing: 2.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Where Bible Comes Alive',
                    style: TextStyle(
                      color: colours.burgundy,
                      fontSize: 32,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'CHRIST ZONE is a dedicated online marketplace bringing '
                    'Christian products, Bible-inspired gifts, personalized '
                    'creations and faith-based home décor together in one place.',
                    style: TextStyle(
                      color: ink,
                      fontSize: 14,
                      height: 1.85,
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Whether you are choosing a meaningful gift, preparing for '
                    'a church occasion or finding a personal reminder of faith, '
                    'our goal is to make discovering the right product simple.',
                    style: TextStyle(
                      color: colours.muted,
                      fontSize: 13,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    onPressed: () {
                      // TODO: Navigate to the dedicated About Us page.
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colours.burgundy,
                      side: const BorderSide(color: colours.gold),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 23,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    child: const Text(
                      'DISCOVER OUR STORY  →',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              );

          Widget storyVisual() => Container(
                constraints: const BoxConstraints(minHeight: 310),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: const Color(0xFFD8BD8B), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: colours.deepBurgundy.withOpacity(.12),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/background.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colours.deepBurgundy, colours.burgundy, Color(0xFF9B7658)],
                          ),
                        ),
                      ),
                    ),
                    Container(color: colours.deepBurgundy.withOpacity(.30)),
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome, color: Color(0xFFE7CC98), size: 34),
                            SizedBox(height: 15),
                            Text(
                              'FAITH IN EVERYDAY LIVING',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 9),
                            Text(
                              'Meaningful products. A message that matters.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFF2E4D7),
                                fontSize: 11,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (compact) ...[
                storyCopy(),
                const SizedBox(height: 32),
                SizedBox(height: 300, child: storyVisual()),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: storyCopy()),
                    const SizedBox(width: 55),
                    Expanded(flex: 5, child: SizedBox(height: 390, child: storyVisual())),
                  ],
                ),
              const SizedBox(height: 65),
              const Divider(color: Color(0xFFE8D9CE)),
              const SizedBox(height: 38),
              const Text(
                'OUR VISION & MISSION',
                style: TextStyle(
                  color: colours.gold,
                  fontSize: 10,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, box) {
                  final stacked = box.maxWidth < 700;
                  final vision = _aboutInfoCard(
                    icon: Icons.visibility_outlined,
                    title: 'Our Vision',
                    body: 'To create a convenient, modern Christian marketplace '
                        'where faith-based products are easy to discover, choose, '
                        'personalize and purchase—all in one trusted place.',
                  );
                  final mission = _aboutInfoCard(
                    icon: Icons.favorite_outline_rounded,
                    title: 'Our Mission',
                    body: 'To make Bible-centred products accessible through '
                        'creativity and technology, helping meaningful products '
                        'express faith, love, encouragement and inspiration.',
                  );
                  if (stacked) {
                    return Column(
                      children: [
                        vision,
                        const SizedBox(height: 16),
                        mission,
                      ],
                    );
                  }
                  // Do not stretch vertically here: this section lives inside
                  // a SingleChildScrollView, where the available height is unbounded.
                  // Let each card take its natural content height.
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: vision),
                      const SizedBox(width: 18),
                      Expanded(child: mission),
                    ],
                  );
                },
              ),
              const SizedBox(height: 58),
              const Text(
                'A MARKETPLACE WITH MEANING',
                style: TextStyle(
                  color: colours.gold,
                  fontSize: 10,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'What You’ll Find at CHRIST ZONE',
                style: TextStyle(
                  color: colours.burgundy,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  'Christian merchandise',
                  'Personalized & customized gifts',
                  'Bible verse wall frames',
                  'Christian art',
                  'Faith-inspired home décor',
                  'Bible-inspired gifts',
                  'Lifestyle products',
                  'Special occasion gifts',
                ].map((item) => _AboutPill(label: item)).toList(),
              ),
              const SizedBox(height: 55),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(27),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF32101F), Color(0xFF67243F)],
                  ),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: const Color(0xFFC9A15B), width: 1),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WHO IS CHRIST ZONE FOR?',
                      style: TextStyle(
                        color: Color(0xFFE4C98F),
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 13),
                    Text(
                      'For every moment that deserves meaning.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'For yourself, family, friends, church members and loved ones—'
                      'from birthdays and anniversaries to Christmas, church '
                      'celebrations, milestones and everyday encouragement.',
                      style: TextStyle(
                        color: Color(0xFFE9DDE1),
                        fontSize: 12,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
            },
          ),
        ),
      ),
    );
  }

  Widget _aboutInfoCard({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFFE8D9CE)),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(.055),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colours.burgundy, size: 29),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              color: colours.burgundy,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(
              color: colours.muted,
              fontSize: 12,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }


  Widget _sectionTitle({
    required String eyebrow,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: colours.gold,
            fontSize: 10,
            letterSpacing: 2.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 11),
        Text(
          title,
          style: const TextStyle(
            color: colours.burgundy,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            color: colours.muted,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _AboutPill extends StatelessWidget {
  const _AboutPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF2E8E0),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE1CFBF)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF50172D),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TrustBenefitItem extends StatefulWidget {
  const _TrustBenefitItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.compact,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool compact;

  @override
  State<_TrustBenefitItem> createState() => _TrustBenefitItemState();
}

class _TrustBenefitItemState extends State<_TrustBenefitItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
        decoration: BoxDecoration(
          color: _hovering
              ? Colors.white.withOpacity(.075)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: widget.compact
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _hovering
                      ? const [
                          Color(0xFFE4C98F),
                          Color(0xFFC9A15B),
                        ]
                      : [
                          Colors.white.withOpacity(.13),
                          Colors.white.withOpacity(.045),
                        ],
                ),
                border: Border.all(
                  color: const Color(0xFFD7B477).withOpacity(.65),
                  width: 1,
                ),
                boxShadow: _hovering
                    ? [
                        BoxShadow(
                          color: const Color(0xFFD7B477).withOpacity(.22),
                          blurRadius: 15,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: AnimatedScale(
                  scale: _hovering ? 1.13 : 1,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    widget.icon,
                    color: _hovering
                        ? const Color(0xFF421426)
                        : const Color(0xFFE7CC98),
                    size: 23,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFFFF9F1),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFFF0E2E5).withOpacity(.78),
                      fontSize: 10,
                      height: 1.35,
                      letterSpacing: .1,
                    ),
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

class _CategoryTile extends StatefulWidget {
  const _CategoryTile({
    required this.title,
    required this.image,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String? image;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovering ? -9 : 0, 0)
          ..scale(_hovering ? 1.015 : 1.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _hovering
                ? const [Color(0xFFFFF9F0), Color(0xFFF0E0D1), Color(0xFFE8D0B5)]
                : const [Color(0xFFFFFEFC), Color(0xFFF7EEE7), Color(0xFFF0E3D8)],
          ),
          border: Border.all(
            color: _hovering
                ? const Color(0xFFC9A15B)
                : const Color(0xFFE6D5C8),
            width: _hovering ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(13),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF50172D).withOpacity(
                _hovering ? .16 : .055,
              ),
              blurRadius: _hovering ? 25 : 12,
              offset: Offset(0, _hovering ? 12 : 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Decorative soft gold glow in the card background.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                right: _hovering ? -5 : -24,
                top: _hovering ? -24 : -42,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFD7B477).withOpacity(.30),
                        const Color(0xFFD7B477).withOpacity(0),
                      ],
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: widget.onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
                  child: Column(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              width: 142,
                              height: 142,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(
                                  _hovering ? .88 : .68,
                                ),
                                border: Border.all(
                                  color: const Color(0xFFD8BC8B).withOpacity(.65),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF8C5B42)
                                        .withOpacity(_hovering ? .13 : .045),
                                    blurRadius: _hovering ? 20 : 10,
                                    spreadRadius: _hovering ? 3 : 0,
                                  ),
                                ],
                              ),
                            ),
                            AnimatedScale(
                              scale: _hovering ? 1.14 : 1,
                              duration: const Duration(milliseconds: 420),
                              curve: Curves.easeOutBack,
                              child: widget.image == null
                                  ? Icon(
                                      widget.icon,
                                      color: const Color(0xFF6A3047),
                                      size: 48,
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.all(7),
                                      child: SizedBox.expand(
                                        child: Image.network(
                                          widget.image!,
                                          fit: BoxFit.contain,
                                          alignment: Alignment.center,
                                          filterQuality: FilterQuality.high,
                                          loadingBuilder: (context, child, progress) {
                                            if (progress == null) return child;
                                            return Center(
                                              child: SizedBox(
                                                width: 22,
                                                height: 22,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: const Color(0xFF6A3047),
                                                ),
                                              ),
                                            );
                                          },
                                          errorBuilder: (_, __, ___) => Icon(
                                            widget.icon,
                                            color: const Color(0xFF6A3047),
                                            size: 48,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 250),
                                opacity: _hovering ? 1 : 0,
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF50172D),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_outward_rounded,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF3C2730),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _hovering ? 76 : 54,
                        height: 2,
                        decoration: BoxDecoration(
                          color: const Color(0xFFC9A15B),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _hovering ? 'DISCOVER  ↗' : 'EXPLORE  →',
                        style: const TextStyle(
                          color: Color(0xFF946C43),
                          fontSize: 9,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _ProductTile extends StatefulWidget {
  const _ProductTile({
    required this.product,
    required this.onTap,
  });

  final ProductModel product;
  final VoidCallback onTap;

  @override
  State<_ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<_ProductTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final imageUrl = product.imageUrl;
    final normalizedImageUrl = imageUrl?.trim();
    final hasImage = normalizedImageUrl != null && normalizedImageUrl.isNotEmpty;

    // Diagnostic output: identifies products for which the API returns no image.
    // debugPrint('HOME PRODUCT: ${product.name}');
    // debugPrint('HOME PRODUCT IMAGE URL: ${imageUrl ?? "null"}');
    // debugPrint('HOME PRODUCT IMAGE MISSING: ${!hasImage}');

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          width: 252,
          transform: Matrix4.translationValues(0, _hovering ? -9 : 0, 0)
            ..scale(_hovering ? 1.012 : 1.0),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFEFC), Color(0xFFF5EAE1)],
            ),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: _hovering
                  ? const Color(0xFFC9A15B)
                  : const Color(0xFFE8D9CE),
              width: _hovering ? 1.3 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF50172D).withOpacity(
                  _hovering ? .16 : .06,
                ),
                blurRadius: _hovering ? 27 : 13,
                offset: Offset(0, _hovering ? 13 : 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFFFFCF8),
                                Color(0xFFEEDFD2),
                                Color(0xFFF8F0E9),
                              ],
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -28,
                                top: -35,
                                child: Container(
                                  width: 145,
                                  height: 145,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        const Color(0xFFD8B77D)
                                            .withOpacity(.28),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Center(
                                child: AnimatedScale(
                                  scale: _hovering ? 1.10 : 1,
                                  duration: const Duration(milliseconds: 450),
                                  curve: Curves.easeOutBack,
                                  child: !hasImage
                                      ? const Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.image_outlined,
                                              color: Color(0xFF9A7A55),
                                              size: 55,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Image coming soon',
                                              style: TextStyle(
                                                color: Color(0xFF9A7A55),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        )
                                      : Padding(
                                          padding: const EdgeInsets.all(17),
                                          child: Image.network(
                                            normalizedImageUrl!,
                                            fit: BoxFit.contain,
                                            width: double.infinity,
                                            height: double.infinity,
                                            loadingBuilder: (context, child, progress) {
                                              if (progress == null) {
                                                // debugPrint(
                                                //   'HOME IMAGE LOADED: ${product.name} - $normalizedImageUrl',
                                                // );
                                                return child;
                                              }
                                              return const Center(
                                                child: CircularProgressIndicator(
                                                  color: colours.burgundy,
                                                ),
                                              );
                                            },
                                            errorBuilder: (context, error, stackTrace) {
                                              // debugPrint(
                                              //   'HOME IMAGE FAILED: ${product.name} - $normalizedImageUrl',
                                              // );
                                              // debugPrint('HOME IMAGE ERROR: $error');
                                              return const Center(
                                                child: Icon(
                                                  Icons.broken_image_outlined,
                                                  color: Color(0xFF9A7A55),
                                                  size: 55,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 13,
                        top: 13,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6A3047), Color(0xFF421426)],
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            'FEATURED',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: _hovering ? 43 : 0,
                          color: const Color(0xFF50172D).withOpacity(.94),
                          child: _hovering
                              ? const Center(
                                  child: Text(
                                    'VIEW PRODUCT  ↗',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF33262B),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Text(
                            '₹${product.displayPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Color(0xFF6A3047),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 8),
                            Text(
                              '₹${product.regularPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: colours.muted,
                                fontSize: 11,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                          const Spacer(),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: colours.burgundy,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



