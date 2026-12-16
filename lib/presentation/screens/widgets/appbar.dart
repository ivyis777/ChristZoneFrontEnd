

import 'package:flutter/material.dart';
import '../aboutUs/about_us.dart';
import '../admin/admin_customization_enquiries_page.dart';
import '../../../data/controllers/cart_controller.dart';
import '../../../core/storage/colours.dart';
import '../bulkOrders/bulk_order_page.dart' show ChristZoneBulkOrdersPage;
import '../contactUs/contact_us_page.dart';
import '../cart/cart_screen.dart';
import '../login/login_page.dart';
import '../../../data/controllers/login_controller.dart';
import '../orders/my_orders_page.dart';
import '../profile/customer_profile_page.dart';
import '../shop/shop_page.dart';
import '../wishlist/wishlist_page.dart';

class ChristZoneAppBar extends StatefulWidget {
  const ChristZoneAppBar({
    super.key,
    this.activePage = 'Home',
    this.onHomeTap,
    this.onShopTap,
    this.onBulkOrdersTap,
    this.onAboutUsTap,
    this.onContactUsTap,
    this.onWishlistTap,
    this.onCartTap,
    this.onLoginTap,
    this.onOrdersTap,
    this.onProfileTap,
    this.onGiftCardsTap,
    this.onSearchChanged,
    this.onSearchSubmitted,
  });

  final String activePage;
  final VoidCallback? onHomeTap;
  final VoidCallback? onShopTap;
  final VoidCallback? onBulkOrdersTap;
  final VoidCallback? onAboutUsTap;
  final VoidCallback? onContactUsTap;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onCartTap;

  
  final VoidCallback? onLoginTap;
  final VoidCallback? onOrdersTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onGiftCardsTap;

  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;

  @override
  State<ChristZoneAppBar> createState() => _ChristZoneAppBarState();
}

enum _ProfileAction { login, profile, orders, wishlist, contact, logout }

class _ChristZoneAppBarState extends State<ChristZoneAppBar> {
  static const Color _ink = Color(0xFF292329);
  static const Color _searchFill = Color(0xFFF5EDE7);

  bool _menuOpen = false;
  bool _mobileSearchOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        CartController.instance.fetchCart();
      }
    });
  }

  void _showNotConnected(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available once its page is connected.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openLoginPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneLoginPage(),
      ),
    );
  }

  void _openMyOrdersPage() {
    if (widget.activePage.toLowerCase() == 'orders') {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MyOrdersPage(),
      ),
    );
  }

  void _openAdminOrdersPage() {
    if (!LoginController.instance.isAdmin) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AdminCustomizationEnquiriesPage(),
      ),
    );
  }

  Widget _buildAdminOrdersButton() {
    return AnimatedBuilder(
      animation: LoginController.instance,
      builder: (context, child) {
        if (!LoginController.instance.isAdmin) {
          return const SizedBox.shrink();
        }

        return IconButton(
          tooltip: 'Admin Orders',
          onPressed: _openAdminOrdersPage,
          icon: const Icon(
            Icons.receipt_long_outlined,
            color: colours.burgundy,
            size: 25,
          ),
        );
      },
    );
  }

  

  void _openCartPage() {
    if (widget.activePage.toLowerCase() == 'cart') {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CartScreen(),
      ),
    );
  }

  void _openWishlistPage() {
    if (widget.activePage.toLowerCase() == 'wishlist') {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const WishlistPage(),
      ),
    );
  }

  void _handleProfileAction(_ProfileAction action) {
    switch (action) {
      case _ProfileAction.login:
        if (widget.onLoginTap != null) {
          widget.onLoginTap!.call();
        } else {
          _openLoginPage();
        }
        break;
      case _ProfileAction.profile:
        if (widget.onProfileTap != null) {
          widget.onProfileTap!.call();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const CustomerProfilePage(),
            ),
          );
        }
        break;
      case _ProfileAction.orders:
        _openMyOrdersPage();
        break;
      case _ProfileAction.wishlist:
        _openWishlistPage();
        break;
      case _ProfileAction.contact:
        if (widget.onContactUsTap != null) {
          widget.onContactUsTap!.call();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ChristZoneContactUsPage(),
            ),
          );
        }
        break;
      case _ProfileAction.logout:
        _confirmLogout();
        break;
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colours.burgundy,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    LoginController.instance.logout();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneLoginPage(),
      ),
      (route) => false,
    );
  }

  void _handleNavigation(String label) {
    setState(() {
      _menuOpen = false;
      _mobileSearchOpen = false;
    });

    switch (label) {
      case 'Home':
        if (widget.onHomeTap != null) {
          widget.onHomeTap!.call();
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
        break;
      case 'Shop':
        if (widget.onShopTap != null) {
          widget.onShopTap!.call();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ShopPage(),
            ),
          );
        }
        break;
      case 'Bulk Orders':
        if (widget.onBulkOrdersTap != null) {
          widget.onBulkOrdersTap!.call();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ChristZoneBulkOrdersPage(),
            ),
          );
        }
        break;
      case 'About Us':
        if (widget.onAboutUsTap != null) {
          widget.onAboutUsTap!.call();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ChristZoneAboutUsPage(),
            ),
          );
        }
        break;
      case 'Contact Us':
        if (widget.onContactUsTap != null) {
          widget.onContactUsTap!.call();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ChristZoneContactUsPage(),
            ),
          );
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < 1120;
        final verySmall = width < 800;

        return Material(
          color: colours.cream,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                constraints: BoxConstraints(
  // minHeight: compact ? 65 : 78,
  minHeight: compact ? 65 : 68,
),
padding: EdgeInsets.symmetric(
  horizontal: compact ? 16 : 30,
  vertical: 5,
),
                decoration: const BoxDecoration(
                  color: colours.cream,
                  border: Border(
                    bottom: BorderSide(
                      color: Color(0xFFEDE5DE),
                      width: 0.7,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _buildLogo(
                      width: verySmall ? 142 : (compact ? 180 : 232),
                      height: compact ? 54 : 54,
                    ),
                    const Spacer(),
                    if (!compact) ...[
                      _buildDesktopNavigation(),
                      const SizedBox(width: 20),
                      _buildSearchField(),
                      const SizedBox(width: 12),
                      _buildWishlistButton(),
                      const SizedBox(width: 4),
                      _buildCartButton(),
                      const SizedBox(width: 4),
                      _buildAdminOrdersButton(),
                      const SizedBox(width: 4),
                      _buildProfileButton(),
                    ] else ...[
                      if (_mobileSearchOpen)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: _buildSearchField(width: double.infinity),
                          ),
                        )
                      else ...[
                        IconButton(
                          tooltip: 'Search products',
                          onPressed: () {
                            setState(() {
                              _mobileSearchOpen = !_mobileSearchOpen;
                              _menuOpen = _mobileSearchOpen;
                            });
                          },
                          icon: const Icon(
                            Icons.search_rounded,
                            color: colours.burgundy,
                            size: 22,
                          ),
                        ),
                        if (!verySmall) ...[
                          _buildWishlistButton(),
                          _buildCartButton(),
                          _buildAdminOrdersButton(),
                          _buildProfileButton(),
                        ],
                      ],
                      IconButton(
                        tooltip: _menuOpen ? 'Close menu' : 'Open menu',
                        onPressed: () {
                          setState(() {
                            _menuOpen = !_menuOpen;
                            _mobileSearchOpen = false;
                          });
                        },
                        icon: Icon(
                          _menuOpen ? Icons.close_rounded : Icons.menu_rounded,
                          color: colours.burgundy,
                          size: 25,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (compact)
                AnimatedCrossFade(
                  firstChild: const SizedBox(
                    width: double.infinity,
                    height: 0,
                  ),
                  secondChild: Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_mobileSearchOpen) ...[
                          _buildSearchField(width: double.infinity),
                          const SizedBox(height: 10),
                        ],
                        if (verySmall) ...[
                          _buildMobileActionRow(),
                          const SizedBox(height: 8),
                        ],
                        _buildMobileNavigationLink('Home'),
                        _buildMobileNavigationLink('Shop'),
                        _buildMobileNavigationLink('Bulk Orders'),
                        _buildMobileNavigationLink('About Us'),
                        _buildMobileNavigationLink('Contact Us'),
                      ],
                    ),
                  ),
                  crossFadeState: _menuOpen
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 220),
                  sizeCurve: Curves.easeInOut,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLogo({required double width, required double height}) {
    return SizedBox(
      width: width,
      height: height,
      child: InkWell(
        onTap: widget.onHomeTap,
        child: Image.asset(
          // 'assets/images/christlogo.jpeg',
          'assets/images/christzone_logo1.jpeg.jpeg',
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
          errorBuilder: (context, error, stackTrace) {
            return const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'CHRIST ZONE',
                style: TextStyle(
                  color: colours.burgundy,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDesktopNavigation() {
    const labels = [
      'Home',
      'Shop',
      'Bulk Orders',
      'About Us',
      'Contact Us',
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final label in labels) _buildDesktopNavigationLink(label),
      ],
    );
  }

  Widget _buildDesktopNavigationLink(String label) {
    final selected = widget.activePage.toLowerCase() == label.toLowerCase();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11),
      child: InkWell(
        onTap: () => _handleNavigation(label),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected ? colours.burgundy : _ink,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 7),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: selected ? 20 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: colours.gold,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField({double width = 238}) {
    return SizedBox(
      width: width,
      height: 50,
      child: TextField(
        textInputAction: TextInputAction.search,
        onChanged: widget.onSearchChanged,
        onSubmitted: widget.onSearchSubmitted,
        decoration: InputDecoration(
          hintText: 'Search products',
          hintStyle: const TextStyle(
            color: Color(0xFF81777B),
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: Color(0xFF514A4D),
          ),
          filled: true,
          fillColor: _searchFill,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(
              color: Color(0xFFD8BD8B),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWishlistButton() {
    return IconButton(
      tooltip: 'Wishlist',
      onPressed: _openWishlistPage,
      icon: const Icon(
        Icons.favorite_border_rounded,
        color: colours.burgundy,
        size: 25,
      ),
    );
  }

  Widget _buildCartButton() {
    return AnimatedBuilder(
      animation: CartController.instance,
      builder: (context, child) {
        final count = CartController.instance.totalQuantity;

        return IconButton(
          tooltip: 'Shopping bag${count > 0 ? ' ($count)' : ''}',
          onPressed: widget.onCartTap ?? _openCartPage,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                color: colours.burgundy,
                size: 24,
              ),
              if (count > 0)
                Positioned(
                  right: -9,
                  top: -8,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 17,
                      minHeight: 17,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: const BoxDecoration(
                      color: colours.gold,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(
                        color: colours.burgundy,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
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

  Widget _buildProfileButton() {
    return AnimatedBuilder(
      animation: LoginController.instance,
      builder: (context, child) {
        final controller = LoginController.instance;
        final isLoggedIn = controller.isLoggedIn;
        final rawUsername = controller.user?['username']?.toString().trim();
        final username = (rawUsername != null && rawUsername.isNotEmpty)
            ? rawUsername
            : 'My Account';

        return PopupMenuButton<_ProfileAction>(
          tooltip: 'My account',
          icon: const Icon(
            Icons.person_outline,
            color: colours.burgundy,
            size: 25,
          ),
          offset: const Offset(0, 52),
          position: PopupMenuPosition.under,
          elevation: 12,
          color: Colors.white,
          surfaceTintColor: Colors.white,
          shadowColor: colours.deepBurgundy.withOpacity(.16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFEDE3DC)),
          ),
          constraints: const BoxConstraints(minWidth: 286, maxWidth: 310),
          onSelected: _handleProfileAction,
          itemBuilder: (context) => [
            PopupMenuItem<_ProfileAction>(
              enabled: false,
              height:  isLoggedIn ? 88 : 142,
              padding: const EdgeInsets.fromLTRB(18, 15, 18, 10),
              child: SizedBox(
                width: 274,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [colours.gold, Color(0xFFEAD8B6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colours.gold.withOpacity(.22),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: colours.deepBurgundy,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isLoggedIn
                                    ? 'Welcome, $username'
                                    : 'Welcome to CHRIST ZONE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: colours.deepBurgundy,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Your faith. Your style. Your account.',
                                style: TextStyle(
                                  color: Color(0xFF81777B),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!isLoggedIn) ...[
                      const SizedBox(height: 13),
                      SizedBox(
                        width: double.infinity,
                        height: 39,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            if (widget.onLoginTap != null) {
                              widget.onLoginTap!.call();
                            } else {
                              _openLoginPage();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colours.burgundy,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'LOGIN / SIGNUP',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .7,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (isLoggedIn) ...[
              const PopupMenuDivider(height: 1),
              _profileMenuItem(
                action: _ProfileAction.profile,
                icon: Icons.person_outline_rounded,
                title: 'Profile',
                subtitle: 'View and update your personal details',
              ),
              _profileMenuItem(
                action: _ProfileAction.orders,
                icon: Icons.receipt_long_outlined,
                title: 'My Orders',
                subtitle: 'View and track your purchases',
              ),
              _profileMenuItem(
                action: _ProfileAction.wishlist,
                icon: Icons.favorite_border_rounded,
                title: 'Wishlist',
                subtitle: 'Your saved faith-inspired pieces',
              ),
              _profileMenuItem(
                action: _ProfileAction.contact,
                icon: Icons.support_agent_rounded,
                title: 'Help & Contact',
                subtitle: 'We are here to help',
              ),
              _profileMenuItem(
                action: _ProfileAction.logout,
                icon: Icons.logout_rounded,
                title: 'Logout',
                subtitle: 'Sign out of your account',
              ),
            ],
          ],
        );
      },
    );
  }

  PopupMenuItem<_ProfileAction> _profileMenuItem({
    required _ProfileAction action,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return PopupMenuItem<_ProfileAction>(
      value: action,
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F0EA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: colours.burgundy, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: colours.deepBurgundy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF8A7E81),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFFB5A6A1),
            size: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildMobileActionRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildWishlistButton(),
        _buildCartButton(),
        _buildAdminOrdersButton(),
        _buildProfileButton(),
      ],
    );
  }

  Widget _buildMobileNavigationLink(String label) {
    final selected = widget.activePage.toLowerCase() == label.toLowerCase();

    return TextButton(
      onPressed: () => _handleNavigation(label),
      style: TextButton.styleFrom(
        alignment: Alignment.centerLeft,
        foregroundColor: selected ? colours.burgundy : _ink,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (selected)
            Container(
              width: 18,
              height: 2,
              decoration: BoxDecoration(
                color: colours.gold,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}


