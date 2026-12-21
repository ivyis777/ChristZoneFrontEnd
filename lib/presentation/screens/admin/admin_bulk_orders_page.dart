import 'package:flutter/material.dart';

import '../widgets/appbar.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/bulk_order_controller.dart';
import '../../../data/models/bulk_order_model.dart';

/// Admin dashboard for reviewing bulk-order enquiries and preparing
/// quotations. Bulk enquiries remain independent from customisation requests.
class AdminBulkOrdersPage extends StatefulWidget {
  const AdminBulkOrdersPage({super.key, this.onCustomizationTap});

  final VoidCallback? onCustomizationTap;

  @override
  State<AdminBulkOrdersPage> createState() => _AdminBulkOrdersPageState();
}

class _AdminBulkOrdersPageState extends State<AdminBulkOrdersPage> {
  static const Color _ink = Color(0xFF292329);
  static const Color _surface = Color(0xFFFFFEFC);
  static const Color _border = Color(0xFFE8D9CE);
  static const Color _goldLight = Color(0xFFE4C98F);

  final BulkOrderController _controller = BulkOrderController.instance;
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.fetchAdminBulkEnquiries(forceRefresh: true);
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  bool _isQuoted(AdminBulkOrderEnquiryModel item) => item.quotedPrice != null && item.quotedPrice! > 0;

  bool _isPaid(AdminBulkOrderEnquiryModel item) =>
      item.paymentStatus.trim().toLowerCase() == 'success';

  double _displayPaymentAmount(AdminBulkOrderEnquiryModel item) {
    final isPaid = item.paymentStatus.trim().toLowerCase() == 'success';
    return isPaid ? (item.paymentAmount ?? 0.0) : 0.0;
  }

  int get _pendingCount => _controller.adminEnquiries.where((item) => !_isQuoted(item)).length;

  int get _quotedCount =>  _controller.adminEnquiries.where(_isQuoted).length;

  List<AdminBulkOrderEnquiryModel> get _filteredEnquiries {
    final query = _searchController.text.trim().toLowerCase();

    return _controller.adminEnquiries.where((item) {
      final matchesSearch = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.username.toLowerCase().contains(query) ||
          item.phone.toLowerCase().contains(query) ||
          item.email.toLowerCase().contains(query) ||
          item.enquiryId.toString().contains(query) ||
          item.products.any(
            (product) => product.productName.toLowerCase().contains(query),
          );

      final matchesFilter = switch (_filter) {
        'Pending' => !_isQuoted(item),
        'Quoted' => _isQuoted(item),
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  Future<void> _refresh() async {
    await _controller.fetchAdminBulkEnquiries(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;

    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          const ChristZoneAppBar(),
          Expanded(
            child: SafeArea(
              child: RefreshIndicator(
          color: colours.burgundy,
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 16 : 42,
                    compact ? 20 : 34,
                    compact ? 16 : 42,
                    48,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopBar(compact),
                      const SizedBox(height: 22),
                      _buildOrderNavigation(compact),
                      const SizedBox(height: 26),
                      _buildHero(compact),
                      const SizedBox(height: 22),
                      _buildSummaryCards(),
                      const SizedBox(height: 30),
                      _buildEnquirySection(compact),
                    ],
                  ),
                ),
              ),
            ),
          ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderNavigation(bool compact) {
    final cards = [
      _buildOrderNavCard(
        title: 'Customised Orders',
        subtitle: 'Manage custom requests',
        icon: Icons.tune_rounded,
        active: false,
        onTap: () => widget.onCustomizationTap?.call(),
      ),
      _buildOrderNavCard(
        title: 'Bulk Orders',
        subtitle: 'Review bulk enquiries',
        icon: Icons.inventory_2_rounded,
        active: true,
        onTap: () {},
      ),
    ];

    if (compact) {
      return Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            cards[i],
            if (i != cards.length - 1) const SizedBox(height: 10),
          ],
        ],
      );
    }

    return Row(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          Expanded(child: cards[i]),
          if (i != cards.length - 1) const SizedBox(width: 14),
        ],
      ],
    );
  }

  Widget _buildOrderNavCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
          decoration: BoxDecoration(
            color: active ? colours.deepBurgundy : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: active ? colours.gold : _border,
              width: active ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(active ? .09 : .035),
                blurRadius: active ? 18 : 12,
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
                  color: active
                      ? colours.gold.withOpacity(.16)
                      : const Color(0xFFF7F0E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: active ? _goldLight : colours.burgundy,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? Colors.white : colours.deepBurgundy,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? Colors.white70 : colours.muted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                active ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
                color: active ? _goldLight : colours.gold,
                size: active ? 18 : 14,
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildTopBar(bool compact) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colours.deepBurgundy,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colours.gold.withOpacity(.7)),
            boxShadow: [
              BoxShadow(
                color: colours.deepBurgundy.withOpacity(.12),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(Icons.auto_awesome, color: _goldLight, size: 23),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CHRIST ZONE',
                style: TextStyle(
                  color: colours.burgundy,
                  fontSize: compact ? 15 : 18,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'ADMINISTRATION',
                style: TextStyle(
                  color: colours.muted,
                  fontSize: 9,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh bulk enquiries',
          onPressed: _controller.isLoadingAdminEnquiries ? null : _refresh,
          icon: const Icon(Icons.refresh_rounded),
          color: colours.burgundy,
        ),
      ],
    );
  }

  Widget _buildHero(bool compact) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 22 : 34),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF32101F),
            Color(0xFF50172D),
            Color(0xFF67243F),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC9A15B), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(.12),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CUSTOMER REQUESTS',
                  style: TextStyle(
                    color: _goldLight,
                    fontSize: 10,
                    letterSpacing: 2.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Bulk Order Enquiries',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 23 : 31,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Review requested products and quantities, add delivery notes, '
                  'and prepare one total quotation for each bulk enquiry.',
                  style: TextStyle(
                    color: Color(0xFFE9DDE1),
                    fontSize: 12,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 20),
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(.07),
                border: Border.all(color: colours.gold.withOpacity(.7)),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: _goldLight,
                size: 34,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      _SummaryData(
        label: 'Total enquiries',
        value: _controller.adminEnquiries.length.toString(),
        icon: Icons.inbox_outlined,
      ),
      _SummaryData(
        label: 'Awaiting quotation',
        value: _pendingCount.toString(),
        icon: Icons.hourglass_top_rounded,
      ),
      _SummaryData(
        label: 'Quotation sent',
        value: _quotedCount.toString(),
        icon: Icons.price_check_rounded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 560 ? 1 : 3;
        final itemWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - 24) / 3;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards
              .map(
                (item) => SizedBox(
                  width: itemWidth,
                  child: _summaryCard(item),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _summaryCard(_SummaryData data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFF2E8E0),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(data.icon, color: colours.burgundy, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.label,
                  style: const TextStyle(
                    color: colours.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.value,
                  style: const TextStyle(
                    color: colours.burgundy,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnquirySection(bool compact) {
    final enquiries = _filteredEnquiries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 620) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeading(),
                  const SizedBox(height: 16),
                  _buildSearchField(),
                  const SizedBox(height: 12),
                  _buildFilter(),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: _sectionHeading()),
                SizedBox(width: 260, child: _buildSearchField()),
                const SizedBox(width: 10),
                SizedBox(width: 155, child: _buildFilter()),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        if (_controller.adminEnquiriesError != null &&  _controller.adminEnquiries.isEmpty)
          _buildErrorState(_controller.adminEnquiriesError!)
        else if (_controller.isLoadingAdminEnquiries &&  _controller.adminEnquiries.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 70),
            child: Center(
              child: CircularProgressIndicator(color: colours.burgundy),
            ),
          )
        else if (enquiries.isEmpty)
          _buildEmptyState()
        else
          ...enquiries.map(_buildEnquiryCard),
      ],
    );
  }

  Widget _sectionHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ENQUIRY MANAGEMENT',
          style: TextStyle(
            color: colours.gold,
            fontSize: 9,
            letterSpacing: 2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'All bulk enquiries',
          style: TextStyle(
            color: colours.burgundy,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_controller.adminEnquiries.length} customer request(s)',
          style: const TextStyle(color: colours.muted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search customer, product or ID',
        hintStyle: const TextStyle(fontSize: 11, color: colours.muted),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: colours.burgundy,
          size: 19,
        ),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close, size: 18),
              ),
        filled: true,
        fillColor: _surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: colours.gold, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildFilter() {
    return DropdownButtonFormField<String>(
      value: _filter,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: _surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(color: _border),
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'All', child: Text('All enquiries')),
        DropdownMenuItem(value: 'Pending', child: Text('Awaiting quote')),
        DropdownMenuItem(value: 'Quoted', child: Text('Quoted')),
      ],
      onChanged: (value) {
        if (value != null) setState(() => _filter = value);
      },
    );
  }

  Widget _buildEnquiryCard(AdminBulkOrderEnquiryModel item) {
    final quoted = _isQuoted(item);
    final firstProduct = item.products.isEmpty ? null : item.products.first;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(.035),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _showEnquiryDetails(item),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 600;
              final image = _productImage(firstProduct, size: 76);

              final details = Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'ENQUIRY #${item.enquiryId}',
                          style: const TextStyle(
                            color: colours.gold,
                            fontSize: 9,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        _statusChip(quoted),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      firstProduct?.productName.isNotEmpty == true
                          ? firstProduct!.productName
                          : '${item.products.length} requested product(s)',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: colours.burgundy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${item.name}  •  ${_formatDate(item.createdAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: colours.muted,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 9),
                    _paymentInfo(item),
                    if (item.comment.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        item.comment,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        image,
                        const SizedBox(width: 13),
                        details,
                      ],
                    ),
                    const SizedBox(height: 13),
                    _cardBottom(item, quoted, fullWidth: true),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  image,
                  const SizedBox(width: 17),
                  details,
                  const SizedBox(width: 16),
                  _cardBottom(item, quoted),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _paymentInfo(AdminBulkOrderEnquiryModel item) {
    final status = item.paymentStatus.toLowerCase();
    final paid = status == 'success';
    final failed = status == 'failed';
    final label = paid
        ? 'PAID'
        : failed
            ? 'PAYMENT FAILED'
            : 'PAYMENT PENDING';
    final color = paid
        ? const Color(0xFF34734D)
        : failed
            ? const Color(0xFFB33A4A)
            : const Color(0xFF9A5B31);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(.055),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withOpacity(.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'ORDER ID: ${item.orderId?.toString() ?? '—'}',
                style: const TextStyle(
                  color: colours.burgundy,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
              'Payment amount: ${_currency(_displayPaymentAmount(item))}',
              style: const TextStyle(
                color: colours.deepBurgundy,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (paid && item.paidAt != null) ...[
            const SizedBox(height: 5),
            Text(
              'Paid: ${_formatIstDate(item.paidAt)} • ${_formatIstTime(item.paidAt)} IST',
              style: const TextStyle(
                color: colours.muted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatIstDate(DateTime? date) {
    if (date == null) return '—';
    final ist = date.toUtc().add(const Duration(hours: 5, minutes: 30));
    final day = ist.day.toString().padLeft(2, '0');
    final month = ist.month.toString().padLeft(2, '0');
    return '$day/$month/${ist.year}';
  }

  String _formatIstTime(DateTime? date) {
    if (date == null) return '—';
    final ist = date.toUtc().add(const Duration(hours: 5, minutes: 30));
    final hour = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
    final minute = ist.minute.toString().padLeft(2, '0');
    final period = ist.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Widget _cardBottom(
    AdminBulkOrderEnquiryModel item,
    bool quoted, {
    bool fullWidth = false,
  }) {
    return SizedBox(
      width: fullWidth ? double.infinity : 185,
      child: Column(
        crossAxisAlignment:
            fullWidth ? CrossAxisAlignment.stretch : CrossAxisAlignment.end,
        children: [
          if (quoted) ...[
            const Text(
              'TOTAL QUOTATION',
              style: TextStyle(
                color: colours.muted,
                fontSize: 8,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _currency(item.quotedPrice!),
              style: const TextStyle(
                color: colours.burgundy,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
          ] else ...[
            const Text(
              'PRICE NOT SET',
              style: TextStyle(
                color: Color(0xFF9A5B31),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: .7,
              ),
            ),
            const SizedBox(height: 7),
          ],
          OutlinedButton(
            onPressed: () => _showEnquiryDetails(item),
            style: OutlinedButton.styleFrom(
              foregroundColor: colours.burgundy,
              side: const BorderSide(color: colours.gold),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            child: const Text(
              'VIEW DETAILS',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: .7,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEnquiryDetails(AdminBulkOrderEnquiryModel item) async {
    final notesController = TextEditingController(text: item.adminNotes ?? '');
    final priceController = TextEditingController(
      text: item.quotedPrice?.toStringAsFixed(2) ?? '',
    );

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          bool isSaving = false;

          return StatefulBuilder(
            builder: (context, setDialogState) {
              final quoted = _isQuoted(item);
              final paid = _isPaid(item);
              return Dialog(
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                  side: const BorderSide(color: colours.gold, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 700,
                    maxHeight: 850,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(22, 17, 12, 17),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colours.deepBurgundy, colours.burgundy],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BULK ORDER REQUEST',
                                    style: TextStyle(
                                      color: colours.gold,
                                      fontSize: 9,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Enquiry details',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: isSaving
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              icon: const Icon(Icons.close,
                                  color: Colors.white, size: 24),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle(
                                Icons.person_outline,
                                'CUSTOMER INFORMATION',
                              ),
                              const SizedBox(height: 10),
                              _detailRow(Icons.person_outline, 'Name', item.name),
                              _detailRow(Icons.alternate_email, 'Username',
                                  item.username),
                              _detailRow(Icons.phone_outlined, 'Phone', item.phone),
                              _detailRow(Icons.email_outlined, 'Email', item.email),
                              _detailRow(
                                Icons.calendar_today_outlined,
                                'Submitted',
                                _formatDate(item.createdAt),
                              ),
                              const SizedBox(height: 20),
                              _sectionTitle(
                                Icons.payment_outlined,
                                'PAYMENT INFORMATION',
                              ),
                              const SizedBox(height: 10),
                              _detailRow(
                                Icons.receipt_long_outlined,
                                'Order ID',
                                item.orderId?.toString() ?? 'Not available',
                              ),
                              _detailRow(
                                Icons.payments_outlined,
                                'Payment status',
                                item.paymentStatus.toUpperCase(),
                              ),
                              _detailRow(
                                Icons.currency_rupee,
                                'Payment amount',
                                _currency(_displayPaymentAmount(item)),
                              ),
                              if (item.razorpayOrderId != null &&
                                  item.razorpayOrderId!.trim().isNotEmpty)
                                _detailRow(
                                  Icons.receipt_outlined,
                                  'Razorpay order ID',
                                  item.razorpayOrderId!,
                                ),
                              if (item.razorpayPaymentId != null &&
                                  item.razorpayPaymentId!.trim().isNotEmpty)
                                _detailRow(
                                  Icons.verified_outlined,
                                  'Razorpay payment ID',
                                  item.razorpayPaymentId!,
                                ),
                              if (item.paidAt != null) ...[
                                _detailRow(
                                  Icons.calendar_today_outlined,
                                  'Paid date (IST)',
                                  _formatIstDate(item.paidAt),
                                ),
                                _detailRow(
                                  Icons.schedule_outlined,
                                  'Paid time (IST)',
                                  _formatIstTime(item.paidAt),
                                ),
                              ],
                              const SizedBox(height: 19),
                              _sectionTitle(
                                Icons.shopping_bag_outlined,
                                'REQUESTED PRODUCTS (${item.products.length})',
                              ),
                              const SizedBox(height: 9),
                              if (item.products.isEmpty)
                                const Text('No product details available.')
                              else
                                ...item.products.map(_buildProductRow),
                              const SizedBox(height: 18),
                              _sectionTitle(
                                Icons.location_on_outlined,
                                'DELIVERY ADDRESS',
                              ),
                              const SizedBox(height: 8),
                              _notePanel(
                                _addressText(item).isEmpty
                                    ? 'No delivery address provided.'
                                    : _addressText(item),
                              ),
                              if (item.comment.trim().isNotEmpty) ...[
                                const SizedBox(height: 18),
                                _sectionTitle(
                                  Icons.notes_outlined,
                                  'BULK ORDER REQUIREMENTS',
                                ),
                                const SizedBox(height: 8),
                                _notePanel(item.comment),
                              ],
                              if (item.referenceImage != null &&
                                  item.referenceImage!.trim().isNotEmpty) ...[
                                const SizedBox(height: 18),
                                _sectionTitle(
                                  Icons.image_outlined,
                                  'REFERENCE IMAGE',
                                ),
                                const SizedBox(height: 9),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    item.referenceImage!,
                                    width: 180,
                                    height: 150,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _imagePlaceholder(150),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              _sectionTitle(
                                Icons.edit_note,
                                'ADMIN NOTES / FINAL AGREED REQUIREMENTS',
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: notesController,
                                minLines: 3,
                                maxLines: 5,
                                enabled: !isSaving,
                                decoration: InputDecoration(
                                  hintText:
                                      'Enter the final requirements agreed with the customer...',
                                  filled: true,
                                  fillColor: _surface,
                                  contentPadding: const EdgeInsets.all(14),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: _border),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: _border),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: colours.gold,
                                      width: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 19),
                              _sectionTitle(
                                Icons.request_quote_outlined,
                                'TOTAL QUOTATION',
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Enter one final amount for the complete bulk enquiry, not a per-unit price.',
                                style: TextStyle(
                                  color: colours.muted,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 9),
                              TextField(
                                controller: priceController,
                                enabled: !isSaving && !paid,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: InputDecoration(
                                  hintText: paid
                                      ? 'Quotation locked after payment'
                                      : 'Enter total quotation',
                                  prefixText: '₹ ',
                                  filled: true,
                                  fillColor: _surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 15,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: _border),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: _border),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: colours.gold,
                                      width: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                              if (paid) ...[
                                const SizedBox(height: 8),
                                const Text(
                                  'Payment is completed. The agreed quotation amount is locked.',
                                  style: TextStyle(
                                    color: Color(0xFF34734D),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              if (quoted) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Current quotation: ${_currency(item.quotedPrice!)}',
                                  style: const TextStyle(
                                    color: colours.burgundy,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              Center(
  child: SizedBox(
    width: 280,
    child: ElevatedButton.icon(
                                  onPressed: isSaving
                                      ? null
                                      : () async {
                                          final notes =
                                              notesController.text.trim();
                                          final rawPrice =
                                              priceController.text.trim();
                                          final price = paid
                                              ? item.quotedPrice
                                              : double.tryParse(rawPrice);

                                          if (notes.isEmpty) {
                                            _showDialogError(
                                              dialogContext,
                                              'Please enter admin notes.',
                                            );
                                            return;
                                          }
                                          if (!paid &&
                                              (price == null ||
                                                  !price.isFinite ||
                                                  price <= 0 ||
                                                  price > 9999999999.99 ||
                                                  ((price * 100) -
                                                              (price * 100).round())
                                                          .abs() >
                                                      0.000001)) {
                                            _showDialogError(
                                              dialogContext,
                                              'Enter a valid quotation.',
                                            );
                                            return;
                                          }

                                          setDialogState(
                                              () => isSaving = true);

                                          final notesSaved = await _controller
                                              .updateAdminBulkOrderNotes(
                                            enquiryId: item.enquiryId,
                                            adminNotes: notes,
                                          );

                                          if (!dialogContext.mounted) return;
                                          if (!notesSaved) {
                                            setDialogState(
                                                () => isSaving = false);
                                            _showDialogError(
                                              dialogContext,
                                              _controller.adminUpdateError ??
                                                  'Unable to save admin notes.',
                                            );
                                            return;
                                          }

                                          if (!paid) {
                                            final priceSaved = await _controller
                                                .updateAdminBulkOrderPrice(
                                              enquiryId: item.enquiryId,
                                              quotedPrice: price!,
                                            );

                                            if (!dialogContext.mounted) return;
                                            if (!priceSaved) {
                                              setDialogState(
                                                  () => isSaving = false);
                                              _showDialogError(
                                                dialogContext,
                                                'Notes were saved, but quotation failed: ${_controller.adminUpdateError ?? 'Please retry the quotation.'}',
                                              );
                                              return;
                                            }
                                          }

                                         await _controller.fetchAdminBulkEnquiries(
  forceRefresh: true,
);

if (!dialogContext.mounted) return;

await showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (successContext) {
    return AlertDialog(
      backgroundColor: const Color(0xFFFFFEFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: colours.gold,
          width: 1.2,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF34734D),
            size: 55,
          ),
          const SizedBox(height: 15),
          Text(
            paid ? 'Admin Notes Saved Successfully!' : 'Quotation Saved Successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colours.burgundy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            paid
                ? 'Admin notes have been saved successfully. The paid quotation remains locked.'
                : 'Admin notes and quotation amount have been saved successfully.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colours.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.pop(successContext);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: colours.burgundy,
            foregroundColor: Colors.white,
          ),
          child: const Text('OK'),
        ),
      ],
    );
  },
);

if (!dialogContext.mounted) return;

Navigator.pop(dialogContext);
                                        },
                                  icon: isSaving
                                      ? const SizedBox(
                                          width: 17,
                                          height: 17,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: colours.burgundy,
                                          ),
                                        )
                                      : const Icon(Icons.save_outlined,
                                          size: 17),
                                  label: Text(
                                    isSaving
                                        ? 'SAVING...'
                                        : paid
                                            ? 'SAVE ADMIN NOTES'
                                            : 'SAVE NOTES & QUOTATION',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colours.gold,
                                    foregroundColor: colours.deepBurgundy,
                                    disabledBackgroundColor:
                                        colours.gold.withOpacity(.6),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 11,
                                      letterSpacing: .7,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),)
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      notesController.dispose();
      priceController.dispose();
    }
  }


  void _showDialogError(BuildContext dialogContext, String message) {
    _showSnack(message, success: false);
  }


  Widget _buildProductRow(AdminBulkOrderProductModel product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F1EB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          _productImage(product, size: 58),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  style: const TextStyle(
                    color: colours.burgundy,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Product ID: ${product.productId}',
                  style: const TextStyle(color: colours.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: colours.burgundy,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Column(
              children: [
                Text(
                  '${product.quantity}',
                  style: const TextStyle(
                    color: colours.gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'QTY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotationPanel(AdminBulkOrderEnquiryModel item) {
    final quoted = _isQuoted(item);
    final notes = item.adminNotes?.trim() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F1EB),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: colours.gold.withOpacity(.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.request_quote_outlined,
                color: colours.burgundy,
                size: 19,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Quotation & Admin Notes',
                  style: TextStyle(
                    color: colours.burgundy,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
              _statusChip(quoted),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'TOTAL QUOTED AMOUNT',
            style: TextStyle(
              color: colours.muted,
              fontSize: 9,
              letterSpacing: .8,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            quoted ? _currency(item.quotedPrice!) : 'Awaiting quotation',
            style: const TextStyle(
              color: colours.burgundy,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'ADMIN NOTES',
            style: TextStyle(
              color: colours.muted,
              fontSize: 9,
              letterSpacing: .8,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          _notePanel(notes.isNotEmpty ? notes : 'No admin notes added yet.'),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 390;
              final priceButton = OutlinedButton.icon(
                onPressed: (_controller.isUpdatingBulkPrice || _isPaid(item))
                    ? null
                    : () => _showPriceDialog(item),
                icon: const Icon(Icons.currency_rupee, size: 17),
                label: Text(_isPaid(item) ? 'Price Locked' : 'Update Price'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colours.burgundy,
                  side: const BorderSide(color: colours.burgundy),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              );
              final notesButton = ElevatedButton.icon(
                onPressed: _controller.isUpdatingBulkNotes
                    ? null
                    : () => _showNotesDialog(item),
                icon: const Icon(Icons.edit_note, size: 18),
                label: const Text('Update Notes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colours.burgundy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              );

              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    priceButton,
                    const SizedBox(height: 8),
                    notesButton,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: priceButton),
                  const SizedBox(width: 10),
                  Expanded(child: notesButton),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _notePanel(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: _border),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _ink,
          fontSize: 12,
          height: 1.55,
        ),
      ),
    );
  }

  Future<void> _showPriceDialog(AdminBulkOrderEnquiryModel enquiry) async {
    if (_isPaid(enquiry)) {
      _showSnack(
        'Payment is completed. The quotation amount is locked.',
        success: false,
      );
      return;
    }

    final priceController = TextEditingController(
      text: enquiry.quotedPrice?.toStringAsFixed(2) ?? '',
    );

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          bool isSaving = false;
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: const Text(
                  'Set Bulk Order Quotation',
                  style: TextStyle(
                    color: colours.burgundy,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                content: TextField(
                  controller: priceController,
                  autofocus: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Total quotation amount',
                    prefixText: '₹ ',
                    hintText: 'Enter total amount',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: colours.gold, width: 1.5),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed:
                        isSaving ? null : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            if (_isPaid(enquiry)) {
                              _showSnack(
                                'Payment is completed. The quotation amount is locked.',
                                success: false,
                              );
                              Navigator.pop(dialogContext);
                              return;
                            }

                            final raw = priceController.text.trim();
                            final price = double.tryParse(raw);
                            if (price == null ||
                                !price.isFinite ||
                                price <= 0 ||
                                price > 9999999999.99 ||
                                ((price * 100) - (price * 100).round()).abs() >
                                    0.000001) {
                              _showSnack(
                                'Enter a valid amount with up to 2 decimal places.',
                                success: false,
                              );
                              return;
                            }

                            setDialogState(() => isSaving = true);
                            final success =
                                await _controller.updateAdminBulkOrderPrice(
                              enquiryId: enquiry.enquiryId,
                              quotedPrice: price,
                            );

                            if (!dialogContext.mounted) return;
                            if (success) {
                              Navigator.pop(dialogContext);
                              _showSnack(
                                'Quotation amount updated successfully.',
                                success: true,
                              );
                            } else {
                              setDialogState(() => isSaving = false);
                              _showSnack(
                                _controller.adminUpdateError ??
                                    'Unable to update quotation amount.',
                                success: false,
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colours.burgundy,
                      foregroundColor: Colors.white,
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save Amount'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      priceController.dispose();
    }
  }

  Future<void> _showNotesDialog(AdminBulkOrderEnquiryModel enquiry) async {
    final notesController = TextEditingController(
      text: enquiry.adminNotes ?? '',
    );

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          bool isSaving = false;
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: const Text(
                  'Update Bulk Order Notes',
                  style: TextStyle(
                    color: colours.burgundy,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                content: TextField(
                  controller: notesController,
                  autofocus: true,
                  minLines: 3,
                  maxLines: 6,
                  decoration: InputDecoration(
                    hintText:
                        'Add delivery timeline, availability or other instructions...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: colours.gold, width: 1.5),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed:
                        isSaving ? null : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final notes = notesController.text.trim();
                            if (notes.isEmpty) {
                              _showSnack(
                                'Please enter admin notes.',
                                success: false,
                              );
                              return;
                            }

                            setDialogState(() => isSaving = true);
                            final success =
                                await _controller.updateAdminBulkOrderNotes(
                              enquiryId: enquiry.enquiryId,
                              adminNotes: notes,
                            );

                            if (!dialogContext.mounted) return;
                            if (success) {
                              Navigator.pop(dialogContext);
                              _showSnack(
                                'Admin notes updated successfully.',
                                success: true,
                              );
                            } else {
                              setDialogState(() => isSaving = false);
                              _showSnack(
                                _controller.adminUpdateError ??
                                    'Unable to update admin notes.',
                                success: false,
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colours.burgundy,
                      foregroundColor: Colors.white,
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save Notes'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      notesController.dispose();
    }
  }

  void _showSnack(String message, {required bool success}) {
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

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: colours.burgundy, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: colours.burgundy,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: colours.muted),
          const SizedBox(width: 9),
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(color: colours.muted, fontSize: 11),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: colours.deepBurgundy,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _productImage(AdminBulkOrderProductModel? product,
      {double size = 76}) {
    final imageUrl = product?.productImage?.trim();

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF2E8E0),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: _border),
      ),
      child: imageUrl == null || imageUrl.isEmpty
          ? Icon(
              Icons.image_outlined,
              color: colours.burgundy,
              size: size * .34,
            )
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(
                Icons.image_not_supported_outlined,
                color: colours.burgundy,
                size: size * .34,
              ),
            ),
    );
  }

  Widget _imagePlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFF2E8E0),
      child: const Icon(
        Icons.broken_image_outlined,
        color: colours.burgundy,
        size: 32,
      ),
    );
  }

  Widget _statusChip(bool quoted) {
    final color = quoted ? const Color(0xFF34734D) : const Color(0xFF9A5B31);
    final label = quoted ? 'QUOTED' : 'AWAITING QUOTE';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: .5,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasAny = _controller.adminEnquiries.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 38),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Icon(
            hasAny ? Icons.search_off_rounded : Icons.inbox_outlined,
            color: colours.muted,
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(
            hasAny ? 'No matching enquiries' : 'No bulk enquiries yet',
            style: const TextStyle(
              color: colours.burgundy,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            hasAny
                ? 'Try another search term or change the selected filter.'
                : 'New customer bulk order requests will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: colours.muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () {
              if (hasAny) {
                _searchController.clear();
                setState(() => _filter = 'All');
              } else {
                _refresh();
              }
            },
            child: Text(hasAny ? 'CLEAR FILTERS' : 'REFRESH'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: colours.burgundy, size: 38),
          const SizedBox(height: 12),
          const Text(
            'Could not load bulk enquiries',
            style: TextStyle(
              color: colours.burgundy,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: colours.muted, fontSize: 11),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _refresh,
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.refresh),
            label: const Text('TRY AGAIN'),
          ),
        ],
      ),
    );
  }

  String _addressText(AdminBulkOrderEnquiryModel enquiry) {
    return [
      enquiry.address,
      enquiry.city,
      enquiry.state,
      enquiry.country,
      enquiry.pincode,
    ].where((value) => value.trim().isNotEmpty).join(', ');
  }

  String _currency(double amount) => '₹${amount.toStringAsFixed(2)}';

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day-$month-${local.year}  $hour:$minute';
  }
}

class _SummaryData {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryData({
    required this.label,
    required this.value,
    required this.icon,
  });
}
