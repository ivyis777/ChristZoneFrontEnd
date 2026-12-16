import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../aboutUs/about_us.dart';
import '../contactUs/contact_us_page.dart';

/// Reusable CHRIST ZONE footer.
///
/// Add this widget at the bottom of every page:
/// const ChristZoneFooter()
///
/// Use [onLinkTap] later when the corresponding pages/routes are ready.
class ChristZoneFooter extends StatelessWidget {
  const ChristZoneFooter({
    super.key,
    this.onLinkTap,
  });

  final ValueChanged<String>? onLinkTap;

  static const Color _gold = Color(0xFFE4C98F);
  static const Color _footerText = Color(0xFFE9DDE1);

  Future<void> _openUrl(String value, BuildContext context) async {
    final uri = Uri.parse(value);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this link. Please try again.')),
      );
    }
  }

  Future<void> _copyToClipboard(
    String value,
    String label,
    BuildContext context,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$label copied to clipboard')),
      );
  }

 
void _handleLink(String label, BuildContext context) {
  if (label == 'About Us') {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneAboutUsPage(),
      ),
    );
    return;
  }

  if (label == 'Contact Us' || label == 'Help') {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneContactUsPage(),
      ),
    );
    return;
  }

  if (label == 'FAQ') {
    _openUrl('https://christzone.in/faq/', context);
    return;
  }

  if (label == 'Our Blog') {
    _openUrl('https://christzone.in/blog-list/', context);
    return;
  }

  if (label == 'Privacy Policy') {
    _openUrl(
      'https://ivyis777.github.io/christzone-privacy-policy/',
      context,
    );
    return;
  }

  onLinkTap?.call(label);
}

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;

    Widget heading(String value) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            value.toUpperCase(),
            style: const TextStyle(
              color: _gold,
              fontSize: 10,
              letterSpacing: 1.7,
              fontWeight: FontWeight.w800,
            ),
          ),
        );

    Widget link(String value) => Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: InkWell(
            onTap: () => _handleLink(value, context),
            child: Text(
              value,
              style: const TextStyle(
                color: _footerText,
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
              heading('Company'),
              link('About Us'),
              link('The Team'),
              link('Contact Us'),
              link('Our Blog'),
            ],
          ),
        );

    Widget serviceColumn() => SizedBox(
          width: compact ? width - 56 : 175,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Customer Service'),
              link('Shipping'),
              link('FAQ'),
              // link('Order Tracking'), // Not required currently.
              link('Privacy Policy'),
              link('Help'),
            ],
          ),
        );

    Widget contactColumn() => SizedBox(
          width: compact ? width - 56 : 285,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Contact'),
              InkWell(
                onTap: () => _copyToClipboard(
                  'Dr. K. Ramesh, EDEN House\n'
                  'No. 81, 7th Cross, SSA’s Emerald Meadows Layout,\n'
                  'Mahadevakodigehalli, Gopalpura,\n'
                  'Bangalore – 562149',
                  'Address',
                  context,
                ),
                borderRadius: BorderRadius.circular(4),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.location_on_outlined,
                          color: _gold, size: 17),
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Dr. K. Ramesh, EDEN House\n'
                        'No. 81, 7th Cross, SSA’s Emerald Meadows Layout,\n'
                        'Mahadevakodigehalli, Gopalpura,\n'
                        'Bangalore – 562149',
                        style: TextStyle(
                          color: _footerText,
                          fontSize: 10,
                          height: 1.7,
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.copy_rounded, color: _footerText, size: 13),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              InkWell(
                onTap: () => _openUrl('mailto:order@christzone.in', context),
                borderRadius: BorderRadius.circular(4),
                child: const Row(
                  children: [
                    Icon(Icons.email_outlined, color: _gold, size: 16),
                    SizedBox(width: 9),
                    Text(
                      'order@christzone.in',
                      style: TextStyle(color: _footerText, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () => _copyToClipboard(
                  '+91 82961 99947',
                  'Phone number',
                  context,
                ),
                borderRadius: BorderRadius.circular(4),
                child: const Row(
                  children: [
                    Icon(Icons.phone_outlined, color: _gold, size: 16),
                    SizedBox(width: 9),
                    Text(
                      '+91 96630 67474',
                      style: TextStyle(color: _footerText, fontSize: 11),
                    ),
                    SizedBox(width: 7),
                    Icon(Icons.copy_rounded, color: _footerText, size: 12),
                  ],
                ),
              ),
            ],
          ),
        );

    Widget socialButton({
      required Widget icon,
      required String tooltip,
      required String url,
    }) {
      return Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: () => _openUrl(url, context),
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: icon,
          ),
        ),
      );
    }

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
      padding: EdgeInsets.fromLTRB(
        compact ? 25 : 48,
        48,
        compact ? 25 : 48,
        22,
      ),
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
                    width: compact ? constraints.maxWidth : 325,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CHRIST ZONE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            letterSpacing: 2.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'WHERE BIBLE COMES ALIVE',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'A dedicated online marketplace for Christian '
                          'products, Bible-inspired gifts and meaningful '
                          'faith-based living.',
                          style: TextStyle(
                            color: _footerText,
                            fontSize: 13,
                            height: 1.8,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            socialButton(
                              icon: const FaIcon(
                                FontAwesomeIcons.instagram,
                                color: Color(0xFFE5B7C9),
                                size: 20,
                              ),
                              tooltip: 'Instagram',
                              url: 'https://www.instagram.com/kamas_supplies?stkn=eGo2N2o4ZW1yZHpz',
                            ),
                            const SizedBox(width: 14),
                            socialButton(
                              icon: const FaIcon(
                                FontAwesomeIcons.whatsapp,
                                color: Color(0xFF8FE0A5),
                                size: 20,
                              ),
                              tooltip: 'WhatsApp',
                              url: 'https://wa.me/918296199947',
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
          const SizedBox(height: 42),
          const Divider(color: Colors.white24),
          const SizedBox(height: 17),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 10,
            children: const [
              Text(
                '© 2026 Kamas Supplies Private Limited. All rights reserved.',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
              Text(
                '  Faith • Style • Purpose',
                style: TextStyle(
                  color: _gold,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
