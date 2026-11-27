
import 'package:flutter/material.dart';
import '../widgets/appbar.dart';
class ChristZonePageLayout extends StatelessWidget {
  final String activePage;
  final Widget child;

  final VoidCallback? onHomeTap;
  final VoidCallback? onShopTap;
  final VoidCallback? onBulkOrdersTap;
  final VoidCallback? onAboutUsTap;
  final VoidCallback? onContactUsTap;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onCartTap;
  final VoidCallback? onOrdersTap;
  final ValueChanged<String>? onSearchSubmitted;
  final ScrollController? scrollController;
  const ChristZonePageLayout({
    super.key,
    required this.activePage,
    required this.child,
    this.onHomeTap,
    this.onShopTap,
    this.onBulkOrdersTap,
    this.onAboutUsTap,
    this.onContactUsTap,
    this.onWishlistTap,
    this.onCartTap,
    this.onOrdersTap,
    this.scrollController,
    this.onSearchSubmitted, required Color backgroundColor, required bool wrapInScrollView,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: activePage,
            onHomeTap: onHomeTap ?? () {},
            onShopTap: onShopTap ?? () {},
            onBulkOrdersTap: onBulkOrdersTap ?? () {},
            onAboutUsTap: onAboutUsTap ?? () {},
            onContactUsTap: onContactUsTap ?? () {},
            onWishlistTap: onWishlistTap ?? () {},
            onCartTap: onCartTap ?? () {},
            onOrdersTap: onOrdersTap ?? () {},
            onSearchSubmitted: onSearchSubmitted ?? (_) {},
          ),
          Expanded(
            child: SingleChildScrollView(
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
