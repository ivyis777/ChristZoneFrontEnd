import 'package:flutter/material.dart';
import '../../../core/storage/colours.dart';
import '../shop/shop_page.dart';
import '../cart/cart_screen.dart';
import '../wishlist/wishlist_page.dart';
import '../bulkOrders/bulk_order_page.dart';
import '../contactUs/contact_us_page.dart';
import '../widgets/appbar.dart';
import '../widgets/footer.dart';

class ChristZoneAboutUsPage extends StatefulWidget {
  const ChristZoneAboutUsPage({super.key});

  @override
  State<ChristZoneAboutUsPage> createState() => _ChristZoneAboutUsPageState();
}

class _ChristZoneAboutUsPageState extends State<ChristZoneAboutUsPage>
    with SingleTickerProviderStateMixin {
  static const Color paleBlue = Color(0xFFE5F0F3);
  late final AnimationController _ambientController;
  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
  }
  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: colours.deepBurgundy,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: 'About Us',
            onHomeTap: () => Navigator.of(context).popUntil(
              (route) => route.isFirst,
            ),
            onShopTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ShopPage(),
              ),
            ),
            onBulkOrdersTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ChristZoneBulkOrdersPage(),
              ),
            ),
            onAboutUsTap: () {},
            onContactUsTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ChristZoneContactUsPage(),
              ),
            ),
            onWishlistTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const WishlistPage(),
              ),
            ),
            onCartTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CartScreen(),
              ),
            ),
            onSearchSubmitted: (_) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ShopPage(),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHero(context),
                  _buildIntroduction(context),
                  _buildCollectionSection(context),
                  _buildMarketplaceStory(context),
                  _buildFounderSection(context),
                  _buildValuesSection(context),
                  _buildClosingSection(context),
                  ChristZoneFooter(
                    onLinkTap: (label) =>
                        _showMessage('$label page will be connected later.'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 820;

    return AnimatedBuilder(
      animation: _ambientController,
      builder: (context, child) {
        final t = _ambientController.value;
        return Container(
          width: double.infinity,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF8F1E9),
                Color(0xFFF1E8DF),
                Color(0xFFE9F0EA),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: -115 + (t * 18),
                top: -155,
                child: _orb(
                  size: compact ? 250 : 390,
                  color: Colors.white.withOpacity(.55),
                ),
              ),
              Positioned(
                right: -110,
                bottom: -190 + (t * 22),
                child: _orb(
                  size: compact ? 290 : 440,
                  color: const Color(0xFFD8E6DC).withOpacity(.62),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 22 : 64,
                  vertical: compact ? 48 : 72,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1220),
                    child: compact
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _heroCopy(compact),
                              const SizedBox(height: 34),
                              _heroVisual(compact, t),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: _heroCopy(compact),
                              ),
                              const SizedBox(width: 55),
                              Expanded(
                                flex: 5,
                                child: _heroVisual(compact, t),
                              ),
                            ],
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

  Widget _heroCopy(bool compact) {
    return Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        _eyebrow('OUR STORY  •  OUR PURPOSE'),
        const SizedBox(height: 20),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: .92, end: 1),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutBack,
          builder: (context, value, child) => Transform.scale(
            scale: value,
            alignment: compact ? Alignment.center : Alignment.centerLeft,
            child: child,
          ),
          child: Text(
            'Faith with a\npurpose. Gifts with\na meaning.',
            textAlign: compact ? TextAlign.center : TextAlign.left,
            style: TextStyle(
              color: colours.deepBurgundy,
              fontSize: compact ? 36 : 57,
              height: 1.04,
              fontWeight: FontWeight.w900,
              letterSpacing: -2,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: 72,
          height: 3,
          alignment: compact ? Alignment.center : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: colours.gold,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            'CHRIST ZONE — Where the Bible Comes Alive. Discover thoughtful Christian gifts, faith-inspired products and meaningful pieces created to bring faith into everyday life.',
            textAlign: compact ? TextAlign.center : TextAlign.left,
            style: TextStyle(
              color: colours.muted,
              fontSize: compact ? 13 : 15,
              height: 1.9,
            ),
          ),
        ),
        const SizedBox(height: 27),
        Wrap(
          alignment: compact ? WrapAlignment.center : WrapAlignment.start,
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ShopPage(),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
                elevation: 5,
                shadowColor: colours.burgundy.withOpacity(.25),
                padding: const EdgeInsets.symmetric(
                  horizontal: 23,
                  vertical: 17,
                ),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              label: const Text(
                'EXPLORE COLLECTION',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
            OutlinedButton(
              onPressed: () => _showMessage(
                'Scroll down to discover our story and values.',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: colours.burgundy,
                side: BorderSide(color: colours.burgundy.withOpacity(.28)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 17,
                ),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'OUR STORY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
  Widget _heroVisual(bool compact, double t) {
    return Transform.translate(
      offset: Offset(0, compact ? -5 * t : -9 * t),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: compact ? 440 : 500,
            ),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.55),
              borderRadius: BorderRadius.circular(190),
              border: Border.all(
                color: Colors.white.withOpacity(.85),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: colours.burgundy.withOpacity(.10),
                  blurRadius: 40,
                  offset: const Offset(0, 22),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(175),
              child: AspectRatio(
                aspectRatio: compact ? 1.25 : .92,
                child: Image.asset(
                  'assets/images/background.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _imageFallback(),
                ),
              ),
            ),
          ),
          Positioned(
            left: compact ? 0 : -24,
            bottom: compact ? 12 : 42,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                color: colours.deepBurgundy,
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: colours.deepBurgundy.withOpacity(.22),
                    blurRadius: 20,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, color: colours.gold, size: 17),
                  SizedBox(width: 9),
                  Text(
                    'FAITH • PURPOSE • EXCELLENCE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: compact ? 3 : -13,
            top: compact ? 10 : 35,
            child: Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: colours.gold,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colours.gold.withOpacity(.28),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: colours.deepBurgundy,
                size: 25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orb({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(.35),
            blurRadius: 55,
            spreadRadius: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildIntroduction(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;

    return _sectionPadding(
      context,
      child: _Reveal(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _introImage(),
                    const SizedBox(height: 30),
                    _introCopy(compact),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: _introImage()),
                    const SizedBox(width: 70),
                    Expanded(flex: 6, child: _introCopy(compact)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _introImage() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -14,
          top: -14,
          child: Container(
            width: 105,
            height: 105,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colours.gold.withOpacity(.8), width: 2),
                left: BorderSide(color: colours.gold.withOpacity(.8), width: 2),
              ),
            ),
          ),
        ),
        AspectRatio(
          aspectRatio: 1.13,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imageFallback(),
            ),
          ),
        ),
        Positioned(
          right: -16,
          bottom: -16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
            decoration: BoxDecoration(
              color: colours.burgundy,
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(
                  color: colours.burgundy.withOpacity(.2),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Text(
              'FAITH • PURPOSE • EXCELLENCE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _imageFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEADFD3), Color(0xFFD5E4E0)],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.church_outlined,
          color: colours.burgundy,
          size: 70,
        ),
      ),
    );
  }

  Widget _introCopy(bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow('A LITTLE ABOUT US'),
        const SizedBox(height: 12),
        Text(
          'CHRIST ZONE —\nWhere the Bible Comes Alive',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: compact ? 29 : 39,
            height: 1.14,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 17),
        const Text(
          'CHRIST ZONE brings Christian gifts, faith-inspired products, personalized merchandise and faith-based home décor together in one place.',
          style: TextStyle(color: colours.muted, fontSize: 13, height: 1.9),
        ),
        const SizedBox(height: 11),
        const Text(
          'We believe the things around us can carry meaning. Our goal is to make it easier to discover thoughtful products that reflect faith, celebrate special moments and share the message of Christ.',
          style: TextStyle(color: colours.muted, fontSize: 13, height: 1.9),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 24,
          runSpacing: 14,
          children: const [
            _ContactPoint(
              icon: Icons.favorite_outline_rounded,
              title: 'Our belief',
              subtitle: 'Faith in everyday life',
            ),
            _ContactPoint(
              icon: Icons.auto_awesome_outlined,
              title: 'Our promise',
              subtitle: 'Meaningful discoveries',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCollectionSection(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    final items = const [
      _CollectionItem(
        number: '01',
        title: 'Personalized Gifts',
        description:
            'Customized gifts that make birthdays, anniversaries and special moments more personal and meaningful.',
        icon: Icons.card_giftcard_rounded,
      ),
      _CollectionItem(
        number: '02',
        title: 'Bible-Inspired Home Décor',
        description:
            'Faith-filled details and meaningful décor that bring reminders of faith into your home.',
        icon: Icons.home_outlined,
      ),
      _CollectionItem(
        number: '03',
        title: 'Gifts for Special Occasions',
        description:
            'Thoughtful Christian gifts for birthdays, anniversaries, Christmas and church celebrations.',
        icon: Icons.celebration_outlined,
      ),
      _CollectionItem(
        number: '04',
        title: 'Christian Merchandise',
        description:
            'Faith-inspired merchandise that helps you express your beliefs and carry reminders of God’s Word into everyday life.',
        icon: Icons.auto_awesome_outlined,
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAF2F3), Color(0xFFF4F7F5)],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 20 : 48,
        vertical: compact ? 55 : 78,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            children: [
              _Reveal(
                child: Column(
                  children: [
                    _eyebrow('OUR COLLECTION'),
                    const SizedBox(height: 10),
                    Text(
                      'What You’ll Find at CHRIST ZONE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colours.burgundy,
                        fontSize: compact ? 25 : 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.7,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'A thoughtful collection for faith, gifting and everyday inspiration.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colours.muted, fontSize: 12, height: 1.7),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 42),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth < 580 ? 1 : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 25,
                      mainAxisSpacing: 18,
                      mainAxisExtent: compact ? 170 : 185,
                    ),
                    itemBuilder: (context, index) => _CollectionCard(
                      item: items[index],
                      index: index,
                    ),
                  );
                },
              ),
              const SizedBox(height: 36),
              _editorialImages(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editorialImages(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 650;
    final images = [
      _EditorialImage(
        path: 'assets/images/background3.png',
        label: 'Faith-inspired spaces',
      ),
      _EditorialImage(
        path: 'assets/images/background.png',
        label: 'Thoughtful everyday living',
      ),
    ];

    return _Reveal(
      child: compact
          ? Column(
              children: [
                for (final item in images) ...[
                  _editorialImage(item),
                  const SizedBox(height: 14),
                ],
              ],
            )
          : Row(
              children: [
                Expanded(child: _editorialImage(images[0])),
                const SizedBox(width: 22),
                Expanded(child: _editorialImage(images[1])),
              ],
            ),
    );
  }

  Widget _editorialImage(_EditorialImage item) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 1.55,
            child: Image.asset(
              item.path,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imageFallback(),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(17, 28, 17, 15),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC24121A)],
                ),
              ),
              child: Text(
                item.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketplaceStory(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    return _sectionPadding(
      context,
      child: _Reveal(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _storyHeading(compact),
                    const SizedBox(height: 20),
                    _storyText(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: _storyHeading(compact)),
                    const SizedBox(width: 70),
                    Expanded(flex: 7, child: _storyText()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _storyHeading(bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow('THE IDEA BEHIND THE BRAND'),
        const SizedBox(height: 13),
        Text(
          'More Than a\nMarketplace',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: compact ? 32 : 45,
            height: 1.08,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: 65,
          height: 3,
          decoration: BoxDecoration(
            color: colours.gold,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }

  Widget _storyText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CHRIST ZONE is more than an e-commerce website. It is a growing vision to create a Christian marketplace where faith, creativity and convenience come together.',
          style: TextStyle(
            color: colours.burgundy,
            fontSize: 14,
            height: 1.9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Finding Christian products online can often mean searching across multiple websites, stores and platforms. CHRIST ZONE is being created with a different vision—to bring Christian products under one roof.',
          style: TextStyle(color: colours.muted, fontSize: 13, height: 1.9),
        ),
        const SizedBox(height: 12),
        const Text(
          'We aim to create a dedicated marketplace where you can discover Christian gifts, Bible-inspired products, personalized Christian merchandise, Christian home décor, faith-based art and much more without having to search in multiple places.',
          style: TextStyle(color: colours.muted, fontSize: 13, height: 1.9),
        ),
        const SizedBox(height: 12),
        const Text(
          'As we prepare to launch, our goal is to build a platform that serves individuals, families, churches, communities and anyone who wants to bring the message of the Bible into everyday life through meaningful products.',
          style: TextStyle(color: colours.muted, fontSize: 13, height: 1.9),
        ),
        const SizedBox(height: 17),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: const Color(0xFFF5EEE8),
            border: Border(
              left: BorderSide(color: colours.gold, width: 3),
            ),
          ),
          child: const Text(
            'One platform. Multiple categories. One purpose—to bring faith-inspired products closer to you.',
            style: TextStyle(
              color: colours.deepBurgundy,
              fontSize: 13,
              height: 1.7,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFounderSection(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF7EEE7), Color(0xFFFDF9F4)],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 20 : 48,
        vertical: compact ? 52 : 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: _Reveal(
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _founderMark(),
                      const SizedBox(height: 25),
                      _founderCopy(compact),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(flex: 4, child: _founderMark()),
                      const SizedBox(width: 65),
                      Expanded(flex: 7, child: _founderCopy(compact)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _founderMark() {
    return Container(
      constraints: const BoxConstraints(minHeight: 270),
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colours.deepBurgundy, Color(0xFF71334C)],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: colours.burgundy.withOpacity(.17),
            blurRadius: 25,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colours.gold, width: 1.4),
            ),
            child: const Icon(
              Icons.auto_stories_outlined,
              color: colours.gold,
              size: 29,
            ),
          ),
          const SizedBox(height: 19),
          const Text(
            'A VISION ROOTED IN FAITH',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE9D6B4),
              fontSize: 10,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'More than 20 years\nof serving the Lord',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _founderCopy(bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _eyebrow('THE PERSON BEHIND THE VISION'),
        const SizedBox(height: 12),
        Text(
          'Our Founder',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: compact ? 30 : 39,
            fontWeight: FontWeight.w900,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'CHRIST ZONE was founded by Dr. K. Ramesh, Founder of Key to Heaven Ministries and an Evangelist who has been serving the Lord for more than 20 years.',
          style: TextStyle(
            color: colours.burgundy,
            fontSize: 13,
            height: 1.9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 13),
        const Text(
          'With a passion for sharing the message of Christ and making the Word of God accessible to people, the vision behind CHRIST ZONE is to combine faith, creativity and modern technology to create a dedicated space for Christian products.',
          style: TextStyle(color: colours.muted, fontSize: 13, height: 1.9),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Container(width: 34, height: 1, color: colours.gold),
            const SizedBox(width: 10),
            const Text(
              'FAITH THAT INSPIRES',
              style: TextStyle(
                color: colours.burgundy,
                fontSize: 9,
                letterSpacing: 1.3,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildValuesSection(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    const values = [
      _ValueItem(
        icon: Icons.favorite_outline_rounded,
        title: 'Faith',
        description:
            'Keeping Christ and the Word of God at the centre of what we do.',
      ),
      _ValueItem(
        icon: Icons.flag_outlined,
        title: 'Purpose',
        description:
            'Creating and bringing together products that carry meaning and inspiration.',
      ),
      _ValueItem(
        icon: Icons.shopping_bag_outlined,
        title: 'Convenience',
        description:
            'Making Christian shopping simple through one online platform.',
      ),
      _ValueItem(
        icon: Icons.lightbulb_outline_rounded,
        title: 'Creativity',
        description:
            'Encouraging innovative and beautiful ways to express faith.',
      ),
      _ValueItem(
        icon: Icons.accessibility_new_rounded,
        title: 'Accessibility',
        description:
            'Making Christian products easier for people to discover and purchase.',
      ),
    ];

    return _sectionPadding(
      context,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _eyebrow('WHAT GUIDES US'),
                  const SizedBox(height: 11),
                  Text(
                    'Our Core Values',
                    style: TextStyle(
                      color: colours.deepBurgundy,
                      fontSize: compact ? 31 : 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'At the heart of CHRIST ZONE is one central purpose:',
                    style: TextStyle(color: colours.muted, fontSize: 13, height: 1.8),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'To make the Bible come alive through products that inspire, encourage, remind and connect people with the Word of God.',
                    style: TextStyle(
                      color: colours.burgundy,
                      fontSize: 14,
                      height: 1.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'We believe Christian products can be more than possessions. A Bible verse on a wall, a meaningful gift, a piece of Christian art or a personalized faith-based product can serve as a daily reminder of God’s Word and His presence in our lives.',
                    style: TextStyle(color: colours.muted, fontSize: 12, height: 1.8),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth < 560
                    ? 1
                    : constraints.maxWidth < 900
                        ? 2
                        : 3;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: values.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 160,
                  ),
                  itemBuilder: (context, index) => _ValueCard(
                    item: values[index],
                    index: index,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClosingSection(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 650;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 22 : 48,
        vertical: compact ? 50 : 68,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colours.deepBurgundy, colours.burgundy, Color(0xFF71334C)],
        ),
      ),
      child: _Reveal(
        child: Column(
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              color: colours.gold,
              size: 27,
            ),
            const SizedBox(height: 15),
            Text(
              'Be Part of the CHRIST ZONE Journey',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 24 : 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -.6,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Discover. Personalize. Gift. Inspire.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE8D4B2),
                fontSize: 13,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 25),
            OutlinedButton(
              onPressed: () {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const ShopPage(),
    ),
  );
},
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: colours.gold, width: 1.2),
                padding: const EdgeInsets.symmetric(
                  horizontal: 27,
                  vertical: 17,
                ),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'EXPLORE THE COLLECTION',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionPadding(
    BuildContext context, {
    required Widget child,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 700;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 22 : 55,
        vertical: compact ? 52 : 78,
      ),
      child: Center(child: child),
    );
  }

  Widget _eyebrow(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 23,
          height: 2,
          color: colours.gold,
        ),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(
            color: colours.gold,
            fontSize: 9,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _Reveal extends StatefulWidget {
  const _Reveal({required this.child});

  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, .85, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, .10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    Future<void>.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

class _CollectionCard extends StatefulWidget {
  const _CollectionCard({required this.item, required this.index});

  final _CollectionItem item;
  final int index;

  @override
  State<_CollectionCard> createState() => _CollectionCardState();
}

class _CollectionCardState extends State<_CollectionCard> {


  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .94, end: 1),
      duration: Duration(milliseconds: 550 + widget.index * 110),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          padding: const EdgeInsets.all(22),
          transform: Matrix4.translationValues(0, _hovering ? -6 : 0, 0),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.78),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: _hovering ? colours.gold : const Color(0xFFD3E1E5),
            ),
            boxShadow: [
              BoxShadow(
                color: colours.burgundy.withOpacity(_hovering ? .10 : .035),
                blurRadius: _hovering ? 22 : 12,
                offset: Offset(0, _hovering ? 11 : 5),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 68,
                child: Text(
                  item.number,
                  style: TextStyle(
                    color: colours.burgundy.withOpacity(.48),
                    fontSize: 43,
                    fontWeight: FontWeight.w200,
                    letterSpacing: -2,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(item.icon, color: colours.gold, size: 21),
                    const SizedBox(height: 9),
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: colours.burgundy,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      item.description,
                      style: const TextStyle(
                        color: colours.muted,
                        fontSize: 10,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueCard extends StatefulWidget {
  const _ValueCard({required this.item, required this.index});

  final _ValueItem item;
  final int index;

  @override
  State<_ValueCard> createState() => _ValueCardState();
}

class _ValueCardState extends State<_ValueCard> {


  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(21),
        transform: Matrix4.translationValues(0, _hovering ? -5 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: _hovering ? colours.gold : const Color(0xFFE9DDD3),
          ),
          boxShadow: [
            BoxShadow(
              color: colours.burgundy.withOpacity(_hovering ? .10 : .035),
              blurRadius: _hovering ? 20 : 10,
              offset: Offset(0, _hovering ? 9 : 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5EEE8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, color: colours.burgundy, size: 19),
                ),
                const Spacer(),
                Text(
                  '0${widget.index + 1}',
                  style: TextStyle(
                    color: colours.gold.withOpacity(.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              item.title,
              style: const TextStyle(
                color: colours.burgundy,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              item.description,
              style: const TextStyle(
                color: colours.muted,
                fontSize: 11,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactPoint extends StatelessWidget {
  static const Color paleBlue = Color(0xFFE5F0F3);
  const _ContactPoint({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: colours.burgundy, size: 21),
        const SizedBox(width: 9),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: colours.burgundy,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(color: colours.muted, fontSize: 9),
            ),
          ],
        ),
      ],
    );
  }
}

class _CollectionItem {
  const _CollectionItem({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String number;
  final String title;
  final String description;
  final IconData icon;
}

class _EditorialImage {
  const _EditorialImage({required this.path, required this.label});

  final String path;
  final String label;
}

class _ValueItem {
  const _ValueItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
