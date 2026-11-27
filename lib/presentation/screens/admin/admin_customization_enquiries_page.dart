
// import 'package:flutter/material.dart';

// import '../../../core/storage/colours.dart';
// import '../../../data/controllers/admin_customization_controller.dart';
// import '../../../data/models/admin_customization_model.dart';
// import '../widgets/appbar.dart';

// /// Admin screen for reviewing customisation enquiries and setting
// /// one total quotation price for each enquiry.
// ///
// /// Suggested location:
// /// lib/presentation/screens/admin/admin_customization_enquiries_page.dart
// class AdminCustomizationEnquiriesPage extends StatefulWidget {
//   const AdminCustomizationEnquiriesPage({super.key});

//   @override
//   State<AdminCustomizationEnquiriesPage> createState() =>
//       _AdminCustomizationEnquiriesPageState();
// }

// class _AdminCustomizationEnquiriesPageState
//     extends State<AdminCustomizationEnquiriesPage> {
//   static const Color _ink = Color(0xFF292329);
//   static const Color _cream = Color(0xFFFCF8F3);
//   static const Color _border = Color(0xFFE8D9CE);
//   static const Color _goldLight = Color(0xFFE4C98F);

//   final AdminCustomizationController _controller =
//       AdminCustomizationController.instance;

//   final TextEditingController _searchController = TextEditingController();
//   String _filter = 'All';

//   @override
//   void initState() {
//     super.initState();
//     _controller.addListener(_onControllerChanged);
//     _controller.fetchEnquiries();
//   }

//   @override
//   void dispose() {
//     _controller.removeListener(_onControllerChanged);
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _onControllerChanged() {
//     if (mounted) setState(() {});
//   }

//   List<AdminCustomizationEnquiryModel> get _filteredEnquiries {
//     final query = _searchController.text.trim().toLowerCase();

//     return _controller.enquiries.where((item) {
//       final matchesSearch = query.isEmpty ||
//           item.customerName.toLowerCase().contains(query) ||
//           item.productName.toLowerCase().contains(query) ||
//           item.email.toLowerCase().contains(query) ||
//           item.phone.toLowerCase().contains(query) ||
//           item.enquiryId.toString().contains(query);

//       final matchesFilter = switch (_filter) {
//         'Pending' => !item.hasQuotation,
//         'Quoted' => item.hasQuotation,
//         _ => true,
//       };

//       return matchesSearch && matchesFilter;
//     }).toList();
//   }

//   int get _pendingCount =>
//       _controller.enquiries.where((item) => !item.hasQuotation).length;

//   int get _quotedCount =>
//       _controller.enquiries.where((item) => item.hasQuotation).length;

//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.sizeOf(context).width;
//     final compact = width < 760;

//     return Scaffold(
//       backgroundColor: colours.cream,
//       body: Column(
//         children: [
//           const ChristZoneAppBar(),
//           Expanded(
//             child: SafeArea(
//               child: RefreshIndicator(
//           color: colours.burgundy,
//           onRefresh: () => _controller.fetchEnquiries(forceRefresh: true),
//           child: SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             child: Center(
//               child: ConstrainedBox(
//                 constraints: const BoxConstraints(maxWidth: 1500),
//                 child: Padding(
//                   padding: EdgeInsets.fromLTRB(
//                     compact ? 16 : 42,
//                     compact ? 20 : 34,
//                     compact ? 16 : 42,
//                     48,
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildTopBar(compact),
//                       const SizedBox(height: 26),
//                       _buildHero(compact),
//                       const SizedBox(height: 22),
//                       _buildSummaryCards(compact),
//                       const SizedBox(height: 30),
//                       _buildEnquirySection(compact),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTopBar(bool compact) {
//     return Row(
//       children: [
//         Container(
//           width: 44,
//           height: 44,
//           decoration: BoxDecoration(
//             color: colours.deepBurgundy,
//             borderRadius: BorderRadius.circular(9),
//             border: Border.all(color: colours.gold.withOpacity(.7)),
//           ),
//           child: const Icon(
//             Icons.auto_awesome,
//             color: _goldLight,
//             size: 22,
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'CHRIST ZONE',
//                 style: TextStyle(
//                   color: colours.burgundy,
//                   fontSize: compact ? 15 : 17,
//                   letterSpacing: 2,
//                   fontWeight: FontWeight.w900,
//                 ),
//               ),
//               const SizedBox(height: 2),
//               const Text(
//                 'ADMINISTRATION',
//                 style: TextStyle(
//                   color: colours.muted,
//                   fontSize: 9,
//                   letterSpacing: 1.8,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         IconButton(
//           tooltip: 'Refresh enquiries',
//           onPressed: _controller.isLoading
//               ? null
//               : () => _controller.fetchEnquiries(forceRefresh: true),
//           icon: const Icon(Icons.refresh_rounded),
//           color: colours.burgundy,
//         ),
//       ],
//     );
//   }

//   Widget _buildHero(bool compact) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(compact ? 22 : 34),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Color(0xFF32101F),
//             Color(0xFF50172D),
//             Color(0xFF67243F),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFC9A15B), width: 1.1),
//         boxShadow: [
//           BoxShadow(
//             color: colours.deepBurgundy.withOpacity(.12),
//             blurRadius: 22,
//             offset: const Offset(0, 9),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'CUSTOMER REQUESTS',
//                   style: TextStyle(
//                     color: _goldLight,
//                     fontSize: 10,
//                     letterSpacing: 2.4,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   'Customisation Enquiries',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: compact ? 23 : 31,
//                     height: 1.15,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//                 const SizedBox(height: 9),
//                 const Text(
//                   'Review customer requirements and prepare a total quotation '
//                   'for each enquiry.',
//                   style: TextStyle(
//                     color: Color(0xFFE9DDE1),
//                     fontSize: 12,
//                     height: 1.65,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (!compact) ...[
//             const SizedBox(width: 20),
//             Container(
//               width: 74,
//               height: 74,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withOpacity(.07),
//                 border: Border.all(color: colours.gold.withOpacity(.7)),
//               ),
//               child: const Icon(
//                 Icons.design_services_outlined,
//                 color: _goldLight,
//                 size: 34,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildSummaryCards(bool compact) {
//     final cards = [
//       _SummaryData(
//         label: 'Total enquiries',
//         value: _controller.enquiries.length.toString(),
//         icon: Icons.inbox_outlined,
//       ),
//       _SummaryData(
//         label: 'Awaiting quotation',
//         value: _pendingCount.toString(),
//         icon: Icons.hourglass_top_rounded,
//       ),
//       _SummaryData(
//         label: 'Quotation sent',
//         value: _quotedCount.toString(),
//         icon: Icons.price_check_rounded,
//       ),
//     ];

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final columns = constraints.maxWidth < 560 ? 1 : 3;
//         final itemWidth = columns == 1
//             ? constraints.maxWidth
//             : (constraints.maxWidth - 24) / 3;

//         return Wrap(
//           spacing: 12,
//           runSpacing: 12,
//           children: cards
//               .map(
//                 (item) => SizedBox(
//                   width: itemWidth,
//                   child: _summaryCard(item),
//                 ),
//               )
//               .toList(),
//         );
//       },
//     );
//   }

//   Widget _summaryCard(_SummaryData data) {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFFFEFC),
//         borderRadius: BorderRadius.circular(9),
//         border: Border.all(color: _border),
//         boxShadow: [
//           BoxShadow(
//             color: colours.deepBurgundy.withOpacity(.035),
//             blurRadius: 14,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 43,
//             height: 43,
//             decoration: BoxDecoration(
//               color: const Color(0xFFF2E8E0),
//               borderRadius: BorderRadius.circular(9),
//             ),
//             child: Icon(data.icon, color: colours.burgundy, size: 21),
//           ),
//           const SizedBox(width: 13),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   data.label,
//                   style: const TextStyle(
//                     color: colours.muted,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   data.value,
//                   style: const TextStyle(
//                     color: colours.burgundy,
//                     fontSize: 23,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEnquirySection(bool compact) {
//     final enquiries = _filteredEnquiries;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         LayoutBuilder(
//           builder: (context, constraints) {
//             if (constraints.maxWidth < 620) {
//               return Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _sectionHeading(),
//                   const SizedBox(height: 16),
//                   _buildSearchField(),
//                   const SizedBox(height: 12),
//                   _buildFilter(),
//                 ],
//               );
//             }

//             return Row(
//               children: [
//                 Expanded(child: _sectionHeading()),
//                 SizedBox(width: 260, child: _buildSearchField()),
//                 const SizedBox(width: 10),
//                 SizedBox(width: 145, child: _buildFilter()),
//               ],
//             );
//           },
//         ),
//         const SizedBox(height: 18),
//         if (_controller.errorMessage != null &&
//             _controller.enquiries.isEmpty)
//           _buildErrorState()
//         else if (_controller.isLoading && _controller.enquiries.isEmpty)
//           const Padding(
//             padding: EdgeInsets.symmetric(vertical: 70),
//             child: Center(
//               child: CircularProgressIndicator(color: colours.burgundy),
//             ),
//           )
//         else if (enquiries.isEmpty)
//           _buildEmptyState()
//         else
//           ...enquiries.map(_buildEnquiryCard),
//       ],
//     );
//   }

//   Widget _sectionHeading() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'ENQUIRY MANAGEMENT',
//           style: TextStyle(
//             color: colours.gold,
//             fontSize: 9,
//             letterSpacing: 2,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//         const SizedBox(height: 6),
//         const Text(
//           'All enquiries',
//           style: TextStyle(
//             color: colours.burgundy,
//             fontSize: 25,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           '${_controller.enquiries.length} customer request(s)',
//           style: const TextStyle(color: colours.muted, fontSize: 11),
//         ),
//       ],
//     );
//   }

//   Widget _buildSearchField() {
//     return TextField(
//       controller: _searchController,
//       onChanged: (_) => setState(() {}),
//       decoration: InputDecoration(
//         hintText: 'Search name, product, email or ID',
//         hintStyle: const TextStyle(fontSize: 11, color: colours.muted),
//         prefixIcon: const Icon(
//           Icons.search_rounded,
//           color: colours.burgundy,
//           size: 19,
//         ),
//         filled: true,
//         fillColor: const Color(0xFFFFFEFC),
//         contentPadding: const EdgeInsets.symmetric(vertical: 13),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(7),
//           borderSide: const BorderSide(color: _border),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(7),
//           borderSide: const BorderSide(color: _border),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(7),
//           borderSide: const BorderSide(color: colours.gold, width: 1.4),
//         ),
//       ),
//     );
//   }

//   Widget _buildFilter() {
//     return DropdownButtonFormField<String>(
//       value: _filter,
//       isExpanded: true,
//       decoration: InputDecoration(
//         filled: true,
//         fillColor: const Color(0xFFFFFEFC),
//         contentPadding:
//             const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(7),
//           borderSide: const BorderSide(color: _border),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(7),
//           borderSide: const BorderSide(color: _border),
//         ),
//       ),
//       items: const [
//         DropdownMenuItem(value: 'All', child: Text('All enquiries')),
//         DropdownMenuItem(value: 'Pending', child: Text('Awaiting quote')),
//         DropdownMenuItem(value: 'Quoted', child: Text('Quoted')),
//       ],
//       onChanged: (value) {
//         if (value != null) setState(() => _filter = value);
//       },
//     );
//   }

//   Widget _buildEnquiryCard(AdminCustomizationEnquiryModel item) {
//     final quoted = item.hasQuotation;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 13),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFFFEFC),
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _border),
//         boxShadow: [
//           BoxShadow(
//             color: colours.deepBurgundy.withOpacity(.035),
//             blurRadius: 13,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(10),
//         onTap: () => _showEnquiryDetails(item),
//         child: Padding(
//           padding: const EdgeInsets.all(15),
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final compact = constraints.maxWidth < 600;

//               final image = _productImage(item, size: 76);
//               final details = Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Wrap(
//                       spacing: 8,
//                       runSpacing: 6,
//                       crossAxisAlignment: WrapCrossAlignment.center,
//                       children: [
//                         Text(
//                           'ENQUIRY #${item.enquiryId}',
//                           style: const TextStyle(
//                             color: colours.gold,
//                             fontSize: 9,
//                             letterSpacing: 1,
//                             fontWeight: FontWeight.w900,
//                           ),
//                         ),
//                         _statusChip(quoted),
//                       ],
//                     ),
//                     const SizedBox(height: 7),
//                     Text(
//                       item.productName,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: colours.burgundy,
//                         fontSize: 15,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     Text(
//                       '${item.customerName}  •  ${_formatDate(item.createdAt)}',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: colours.muted,
//                         fontSize: 10,
//                       ),
//                     ),
//                     if (item.comment.isNotEmpty) ...[
//                       const SizedBox(height: 8),
//                       Text(
//                         item.comment,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           color: _ink,
//                           fontSize: 11,
//                           height: 1.5,
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               );

//               if (compact) {
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         image,
//                         const SizedBox(width: 13),
//                         details,
//                       ],
//                     ),
//                     const SizedBox(height: 13),
//                     _cardBottom(item, quoted, fullWidth: true),
//                   ],
//                 );
//               }

//               return Row(
//                 children: [
//                   image,
//                   const SizedBox(width: 17),
//                   details,
//                   const SizedBox(width: 16),
//                   _cardBottom(item, quoted),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _cardBottom(
//     AdminCustomizationEnquiryModel item,
//     bool quoted, {
//     bool fullWidth = false,
//   }) {
//     return SizedBox(
//       width: fullWidth ? double.infinity : 185,
//       child: Column(
//         crossAxisAlignment:
//             fullWidth ? CrossAxisAlignment.stretch : CrossAxisAlignment.end,
//         children: [
//           if (quoted) ...[
//             const Text(
//               'TOTAL QUOTATION',
//               style: TextStyle(
//                 color: colours.muted,
//                 fontSize: 8,
//                 letterSpacing: 1,
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//             const SizedBox(height: 3),
//             Text(
//               '₹${item.quotedPrice}',
//               style: const TextStyle(
//                 color: colours.burgundy,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w900,
//               ),
//             ),
//             const SizedBox(height: 7),
//           ] else ...[
//             const Text(
//               'PRICE NOT SET',
//               style: TextStyle(
//                 color: Color(0xFF9A5B31),
//                 fontSize: 9,
//                 fontWeight: FontWeight.w800,
//                 letterSpacing: .7,
//               ),
//             ),
//             const SizedBox(height: 7),
//           ],
//           OutlinedButton(
//             onPressed: () => _showEnquiryDetails(item),
//             style: OutlinedButton.styleFrom(
//               foregroundColor: colours.burgundy,
//               side: const BorderSide(color: colours.gold),
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(5),
//               ),
//             ),
//             child: const Text(
//               'VIEW DETAILS',
//               style: TextStyle(
//                 fontSize: 9,
//                 letterSpacing: .7,
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _productImage(
//     AdminCustomizationEnquiryModel item, {
//     double size = 100,
//   }) {
//     final imageUrl = item.productImage?.trim();

//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         color: const Color(0xFFF2E8E0),
//         borderRadius: BorderRadius.circular(7),
//         border: Border.all(color: _border),
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: imageUrl == null || imageUrl.isEmpty
//           ? const Icon(
//               Icons.image_outlined,
//               color: colours.burgundy,
//               size: 28,
//             )
//           : Image.network(
//               imageUrl,
//               fit: BoxFit.cover,
//               errorBuilder: (_, __, ___) => const Icon(
//                 Icons.image_not_supported_outlined,
//                 color: colours.burgundy,
//                 size: 28,
//               ),
//             ),
//     );
//   }

//   Widget _statusChip(bool quoted) {
//     final color = quoted ? const Color(0xFF34734D) : const Color(0xFF9A5B31);
//     final label = quoted ? 'QUOTED' : 'AWAITING QUOTE';

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
//       decoration: BoxDecoration(
//         color: color.withOpacity(.09),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color.withOpacity(.25)),
//       ),
//       child: Text(
//         label,
//         style: TextStyle(
//           color: color,
//           fontSize: 8,
//           fontWeight: FontWeight.w900,
//           letterSpacing: .5,
//         ),
//       ),
//     );
//   }

//   Widget _buildErrorState() {
//     return _messagePanel(
//       icon: Icons.cloud_off_outlined,
//       title: 'Could not load enquiries',
//       message: _controller.errorMessage ?? 'Please try again.',
//       actionLabel: 'TRY AGAIN',
//       onAction: () => _controller.fetchEnquiries(forceRefresh: true),
//     );
//   }

//   Widget _buildEmptyState() {
//     final hasAny = _controller.enquiries.isNotEmpty;

//     return _messagePanel(
//       icon: hasAny ? Icons.search_off_rounded : Icons.inbox_outlined,
//       title: hasAny ? 'No matching enquiries' : 'No enquiries yet',
//       message: hasAny
//           ? 'Try another search term or change the selected filter.'
//           : 'New customer customisation requests will appear here.',
//       actionLabel: hasAny ? 'CLEAR FILTERS' : 'REFRESH',
//       onAction: () {
//         if (hasAny) {
//           _searchController.clear();
//           setState(() => _filter = 'All');
//         } else {
//           _controller.fetchEnquiries(forceRefresh: true);
//         }
//       },
//     );
//   }

//   Widget _messagePanel({
//     required IconData icon,
//     required String title,
//     required String message,
//     required String actionLabel,
//     required VoidCallback onAction,
//   }) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 38),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFFFEFC),
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _border),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: colours.muted, size: 34),
//           const SizedBox(height: 12),
//           Text(
//             title,
//             style: const TextStyle(
//               color: colours.burgundy,
//               fontSize: 16,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//           const SizedBox(height: 7),
//           Text(
//             message,
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               color: colours.muted,
//               fontSize: 11,
//               height: 1.5,
//             ),
//           ),
//           const SizedBox(height: 15),
//           TextButton(
//             onPressed: onAction,
//             child: Text(
//               actionLabel,
//               style: const TextStyle(
//                 color: colours.burgundy,
//                 fontWeight: FontWeight.w900,
//                 letterSpacing: .8,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showEnquiryDetails(AdminCustomizationEnquiryModel item) {
//     showDialog<void>(
//       context: context,
//       builder: (dialogContext) {
//         return Dialog(
//           backgroundColor: _cream,
//           insetPadding: const EdgeInsets.all(16),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//             side: const BorderSide(color: colours.gold, width: 1),
//           ),
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 650, maxHeight: 780),
//             child: _EnquiryDetailsDialog(
//               item: item,
//               controller: _controller,
//               productImage: _productImage(item, size: 104),
//               statusChip: _statusChip(item.hasQuotation),
//               onSaved: () {
//                 if (mounted) setState(() {});
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }

//   String _formatDate(DateTime? date) {
//     if (date == null) return 'Date unavailable';
//     final local = date.toLocal();
//     final day = local.day.toString().padLeft(2, '0');
//     final month = local.month.toString().padLeft(2, '0');
//     return '$day/$month/${local.year}';
//   }
// }

// class _EnquiryDetailsDialog extends StatefulWidget {
//   const _EnquiryDetailsDialog({
//     required this.item,
//     required this.controller,
//     required this.productImage,
//     required this.statusChip,
//     required this.onSaved,
//   });

//   final AdminCustomizationEnquiryModel item;
//   final AdminCustomizationController controller;
//   final Widget productImage;
//   final Widget statusChip;
//   final VoidCallback onSaved;

//   @override
//   State<_EnquiryDetailsDialog> createState() => _EnquiryDetailsDialogState();
// }

// class _EnquiryDetailsDialogState extends State<_EnquiryDetailsDialog> {
//   late final TextEditingController _priceController;
//   late final TextEditingController _adminNotesController;
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _priceController = TextEditingController(
//       text: widget.item.quotedPrice ?? '',
//     );
//     _adminNotesController = TextEditingController(
//   text: widget.item.adminNotes ?? '',
// );
//   }
//   @override
//   void dispose() {
//     _priceController.dispose();
//     _adminNotesController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveQuotation() async {
//     if (!_formKey.currentState!.validate()) return;

//     final success = await widget.controller.updateQuotationPrice(
//       enquiryId: widget.item.enquiryId,
//       quotedPrice: _priceController.text.trim(),
//       adminNotes: _adminNotesController.text.trim(),
//     );

//     if (!mounted) return;

//     if (success) {
//       widget.onSaved();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             widget.controller.successMessage ??
//                 'Quotation saved successfully.',
//           ),
//           backgroundColor: const Color(0xFF34734D),
//         ),
//       );
//       Navigator.of(context).pop();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             widget.controller.errorMessage ?? 'Could not save quotation.',
//           ),
//           backgroundColor: colours.burgundy,
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final item = widget.item;
//     return AnimatedBuilder(
//       animation: widget.controller,
//       builder: (context, _) {
//         final saving = widget.controller.isUpdatingQuotation &&
//             widget.controller.updatingEnquiryId == item.enquiryId;

//         return Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.fromLTRB(22, 19, 12, 19),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF32101F), Color(0xFF67243F)],
//                 ),
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
//               ),
//               child: Row(
//                 children: [
//                   const Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'CUSTOMISATION REQUEST',
//                           style: TextStyle(
//                             color: Color(0xFFE4C98F),
//                             fontSize: 9,
//                             letterSpacing: 1.8,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                         SizedBox(height: 5),
//                         Text(
//                           'Enquiry details',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () => Navigator.of(context).pop(),
//                     icon: const Icon(Icons.close, color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(22),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           widget.productImage,
//                           const SizedBox(width: 15),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'ENQUIRY #${item.enquiryId}',
//                                   style: const TextStyle(
//                                     color: colours.gold,
//                                     fontSize: 9,
//                                     letterSpacing: 1,
//                                     fontWeight: FontWeight.w900,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 7),
//                                 Text(
//                                   item.productName,
//                                   style: const TextStyle(
//                                     color: colours.burgundy,
//                                     fontSize: 17,
//                                     fontWeight: FontWeight.w800,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 7),
//                                 widget.statusChip,
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 22),
//                       _detailSectionTitle('CUSTOMER INFORMATION'),
//                       const SizedBox(height: 10),
//                       _detailLine(Icons.person_outline, 'Name', item.customerName),
//                       _detailLine(Icons.phone_outlined, 'Phone', item.phone),
//                       _detailLine(Icons.email_outlined, 'Email', item.email),
//                       _detailLine(
//                         Icons.calendar_today_outlined,
//                         'Submitted',
//                         _formatDate(item.createdAt),
//                       ),
//                       const SizedBox(height: 20),
//                       _detailSectionTitle('CUSTOMISATION REQUIREMENTS'),
//                       const SizedBox(height: 9),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(15),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(7),
//                           border: Border.all(color: const Color(0xFFE8D9CE)),
//                         ),
//                         child: Text(
//                           item.comment.isEmpty
//                               ? 'No additional requirements were provided.'
//                               : item.comment,
//                           style: const TextStyle(
//                             color: Color(0xFF292329),
//                             fontSize: 12,
//                             height: 1.7,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 22),
//                       _detailSectionTitle('ADMIN NOTES / FINAL AGREED REQUIREMENTS'),
//                       const SizedBox(height: 9),
//                       TextFormField(
//                         controller: _adminNotesController,
//                         maxLines: 4,
//                         minLines: 3,
//                         textCapitalization: TextCapitalization.sentences,
//                         decoration: InputDecoration(
//                           hintText: 'Enter the final requirements agreed with the customer...',
//                           filled: true,
//                           fillColor: Colors.white,
//                           alignLabelWithHint: true,
//                           contentPadding: const EdgeInsets.all(14),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(7),
//                             borderSide: const BorderSide(color: Color(0xFFE8D9CE)),
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(7),
//                             borderSide: const BorderSide(color: Color(0xFFE8D9CE)),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(7),
//                             borderSide: const BorderSide(color: colours.gold, width: 1.5),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 22),
//                       _detailSectionTitle('TOTAL QUOTATION'),
//                       const SizedBox(height: 7),
//                       const Text(
//                         'Enter one final amount for the complete enquiry, '
//                         'not a per-unit price.',
//                         style: TextStyle(
//                           color: colours.muted,
//                           fontSize: 11,
//                           height: 1.5,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _priceController,
//                         keyboardType: const TextInputType.numberWithOptions(
//                           decimal: true,
//                         ),
//                         decoration: InputDecoration(
//                           prefixText: '₹  ',
//                           hintText: 'Enter total quotation',
//                           filled: true,
//                           fillColor: Colors.white,
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 14,
//                             vertical: 15,
//                           ),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(7),
//                             borderSide: const BorderSide(
//                               color: Color(0xFFE8D9CE),
//                             ),
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(7),
//                             borderSide: const BorderSide(
//                               color: Color(0xFFE8D9CE),
//                             ),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(7),
//                             borderSide: const BorderSide(
//                               color: colours.gold,
//                               width: 1.5,
//                             ),
//                           ),
//                         ),
//                         validator: (value) {
//                           final text = value?.trim() ?? '';
//                           final amount = double.tryParse(text);

//                           if (text.isEmpty) {
//                             return 'Enter the total quotation amount.';
//                           }
//                           if (amount == null ||
//                               !amount.isFinite ||
//                               amount <= 0) {
//                             return 'Enter an amount greater than zero.';
//                           }
//                           if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
//                             return 'Use up to two decimal places.';
//                           }
//                           return null;
//                         },
//                       ),
//                       const SizedBox(height: 18),
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton.icon(
//                           onPressed: saving ? null : _saveQuotation,
//                           icon: saving
//                               ? const SizedBox(
//                                   width: 16,
//                                   height: 16,
//                                   child: CircularProgressIndicator(
//                                     strokeWidth: 2,
//                                     color: colours.deepBurgundy,
//                                   ),
//                                 )
//                               : const Icon(Icons.save_outlined, size: 18),
//                           label: Text(
//                             saving ? 'SAVING...' : 'SAVE NOTES & QUOTATION',
//                           ),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: colours.gold,
//                             foregroundColor: colours.deepBurgundy,
//                             disabledBackgroundColor:
//                                 colours.gold.withOpacity(.55),
//                             padding: const EdgeInsets.symmetric(vertical: 16),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             textStyle: const TextStyle(
//                               fontSize: 10,
//                               letterSpacing: 1,
//                               fontWeight: FontWeight.w900,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _detailSectionTitle(String text) {
//     return Text(
//       text,
//       style: const TextStyle(
//         color: colours.gold,
//         fontSize: 9,
//         letterSpacing: 1.5,
//         fontWeight: FontWeight.w900,
//       ),
//     );
//   }

//   Widget _detailLine(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 9),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: colours.burgundy, size: 16),
//           const SizedBox(width: 9),
//           SizedBox(
//             width: 82,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 color: colours.muted,
//                 fontSize: 11,
//               ),
//             ),
//           ),
//           Expanded(
//             child: SelectableText(
//               value.isEmpty ? 'Not provided' : value,
//               style: const TextStyle(
//                 color: Color(0xFF292329),
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(DateTime? date) {
//     if (date == null) return 'Date unavailable';
//     final local = date.toLocal();
//     final day = local.day.toString().padLeft(2, '0');
//     final month = local.month.toString().padLeft(2, '0');
//     return '$day/$month/${local.year}';
//   }
// }

// class _SummaryData {
//   const _SummaryData({
//     required this.label,
//     required this.value,
//     required this.icon,
//   });

//   final String label;
//   final String value;
//   final IconData icon;
// }


import 'package:flutter/material.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/admin_customization_controller.dart';
import '../../../data/models/admin_customization_model.dart';
import '../widgets/appbar.dart';
import 'admin_bulk_orders_page.dart';

/// Admin screen for reviewing customisation enquiries and setting
/// one total quotation price for each enquiry.
///
/// Suggested location:
/// lib/presentation/screens/admin/admin_customization_enquiries_page.dart
class AdminCustomizationEnquiriesPage extends StatefulWidget {
  const AdminCustomizationEnquiriesPage({super.key});

  @override
  State<AdminCustomizationEnquiriesPage> createState() =>
      _AdminCustomizationEnquiriesPageState();
}

class _AdminCustomizationEnquiriesPageState
    extends State<AdminCustomizationEnquiriesPage> {
  static const Color _ink = Color(0xFF292329);
  static const Color _cream = Color(0xFFFCF8F3);
  static const Color _border = Color(0xFFE8D9CE);
  static const Color _goldLight = Color(0xFFE4C98F);

  final AdminCustomizationController _controller =
      AdminCustomizationController.instance;

  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _controller.fetchEnquiries();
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

  List<AdminCustomizationEnquiryModel> get _filteredEnquiries {
    final query = _searchController.text.trim().toLowerCase();

    return _controller.enquiries.where((item) {
      final matchesSearch = query.isEmpty ||
          item.customerName.toLowerCase().contains(query) ||
          item.productName.toLowerCase().contains(query) ||
          item.email.toLowerCase().contains(query) ||
          item.phone.toLowerCase().contains(query) ||
          item.enquiryId.toString().contains(query);

      final matchesFilter = switch (_filter) {
        'Pending' => !item.hasQuotation,
        'Quoted' => item.hasQuotation,
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get _pendingCount =>
      _controller.enquiries.where((item) => !item.hasQuotation).length;

  int get _quotedCount =>
      _controller.enquiries.where((item) => item.hasQuotation).length;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 760;

    return Scaffold(
      backgroundColor: colours.cream,
      body: Column(
        children: [
          const ChristZoneAppBar(),
          Expanded(
            child: SafeArea(
              child: RefreshIndicator(
          color: colours.burgundy,
          onRefresh: () => _controller.fetchEnquiries(forceRefresh: true),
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
                      _buildSummaryCards(compact),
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
          tooltip: 'Refresh enquiries',
          onPressed: _controller.isLoading
              ? null
              : () => _controller.fetchEnquiries(forceRefresh: true),
          icon: const Icon(Icons.refresh_rounded),
          color: colours.burgundy,
        ),
      ],
    );
  }

  Widget _buildOrderNavigation(bool compact) {
    final cards = [
      _buildOrderNavCard(
        title: 'Regular Orders',
        subtitle: 'Manage customer purchases',
        icon: Icons.receipt_long_rounded,
        active: false,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const _RegularOrdersComingSoonPage(),
            ),
          );
        },
      ),
      _buildOrderNavCard(
        title: 'Bulk Orders',
        subtitle: 'Review bulk enquiries',
        icon: Icons.inventory_2_rounded,
        active: false,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AdminBulkOrdersPage(),
            ),
          );
        },
      ),
      _buildOrderNavCard(
        title: 'Customised Orders',
        subtitle: 'Manage custom requests',
        icon: Icons.tune_rounded,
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
                  'Customisation Enquiries',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 23 : 31,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Review customer requirements and prepare a total quotation '
                  'for each enquiry.',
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
                Icons.design_services_outlined,
                color: _goldLight,
                size: 34,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCards(bool compact) {
    final cards = [
      _SummaryData(
        label: 'Total enquiries',
        value: _controller.enquiries.length.toString(),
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
        color: const Color(0xFFFFFEFC),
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
                SizedBox(width: 145, child: _buildFilter()),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        if (_controller.errorMessage != null &&
            _controller.enquiries.isEmpty)
          _buildErrorState()
        else if (_controller.isLoading && _controller.enquiries.isEmpty)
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
          'All enquiries',
          style: TextStyle(
            color: colours.burgundy,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_controller.enquiries.length} customer request(s)',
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
        hintText: 'Search name, product, email or ID',
        hintStyle: const TextStyle(fontSize: 11, color: colours.muted),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: colours.burgundy,
          size: 19,
        ),
        filled: true,
        fillColor: const Color(0xFFFFFEFC),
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
        fillColor: const Color(0xFFFFFEFC),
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

  Widget _buildEnquiryCard(AdminCustomizationEnquiryModel item) {
    final quoted = item.hasQuotation;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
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

              final image = _productImage(item, size: 76);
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
                      item.productName,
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
                      '${item.customerName}  •  ${_formatDate(item.createdAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: colours.muted,
                        fontSize: 10,
                      ),
                    ),
                    if (item.comment.isNotEmpty) ...[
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

  Widget _cardBottom(
    AdminCustomizationEnquiryModel item,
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
              '₹${item.quotedPrice}',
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

  Widget _productImage(
    AdminCustomizationEnquiryModel item, {
    double size = 100,
  }) {
    final imageUrl = item.productImage?.trim();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF2E8E0),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: _border),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl == null || imageUrl.isEmpty
          ? const Icon(
              Icons.image_outlined,
              color: colours.burgundy,
              size: 28,
            )
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.image_not_supported_outlined,
                color: colours.burgundy,
                size: 28,
              ),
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

  Widget _buildErrorState() {
    return _messagePanel(
      icon: Icons.cloud_off_outlined,
      title: 'Could not load enquiries',
      message: _controller.errorMessage ?? 'Please try again.',
      actionLabel: 'TRY AGAIN',
      onAction: () => _controller.fetchEnquiries(forceRefresh: true),
    );
  }

  Widget _buildEmptyState() {
    final hasAny = _controller.enquiries.isNotEmpty;

    return _messagePanel(
      icon: hasAny ? Icons.search_off_rounded : Icons.inbox_outlined,
      title: hasAny ? 'No matching enquiries' : 'No enquiries yet',
      message: hasAny
          ? 'Try another search term or change the selected filter.'
          : 'New customer customisation requests will appear here.',
      actionLabel: hasAny ? 'CLEAR FILTERS' : 'REFRESH',
      onAction: () {
        if (hasAny) {
          _searchController.clear();
          setState(() => _filter = 'All');
        } else {
          _controller.fetchEnquiries(forceRefresh: true);
        }
      },
    );
  }

  Widget _messagePanel({
    required IconData icon,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 38),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Icon(icon, color: colours.muted, size: 34),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: colours.burgundy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: colours.muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: const TextStyle(
                color: colours.burgundy,
                fontWeight: FontWeight.w900,
                letterSpacing: .8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEnquiryDetails(AdminCustomizationEnquiryModel item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _cream,
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: colours.gold, width: 1),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650, maxHeight: 780),
            child: _EnquiryDetailsDialog(
              item: item,
              controller: _controller,
              productImage: _productImage(item, size: 104),
              statusChip: _statusChip(item.hasQuotation),
              onSaved: () {
                if (mounted) setState(() {});
              },
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }
}

class _EnquiryDetailsDialog extends StatefulWidget {
  const _EnquiryDetailsDialog({
    required this.item,
    required this.controller,
    required this.productImage,
    required this.statusChip,
    required this.onSaved,
  });

  final AdminCustomizationEnquiryModel item;
  final AdminCustomizationController controller;
  final Widget productImage;
  final Widget statusChip;
  final VoidCallback onSaved;

  @override
  State<_EnquiryDetailsDialog> createState() => _EnquiryDetailsDialogState();
}

class _EnquiryDetailsDialogState extends State<_EnquiryDetailsDialog> {
  late final TextEditingController _priceController;
  late final TextEditingController _adminNotesController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: widget.item.quotedPrice ?? '',
    );
    _adminNotesController = TextEditingController(
  text: widget.item.adminNotes ?? '',
);
  }
  @override
  void dispose() {
    _priceController.dispose();
    _adminNotesController.dispose();
    super.dispose();
  }

  Future<void> _saveQuotation() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await widget.controller.updateQuotationPrice(
      enquiryId: widget.item.enquiryId,
      quotedPrice: _priceController.text.trim(),
      adminNotes: _adminNotesController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.successMessage ??
                'Quotation saved successfully.',
          ),
          backgroundColor: const Color(0xFF34734D),
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ?? 'Could not save quotation.',
          ),
          backgroundColor: colours.burgundy,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final saving = widget.controller.isUpdatingQuotation &&
            widget.controller.updatingEnquiryId == item.enquiryId;

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(22, 19, 12, 19),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF32101F), Color(0xFF67243F)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CUSTOMISATION REQUEST',
                          style: TextStyle(
                            color: Color(0xFFE4C98F),
                            fontSize: 9,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Enquiry details',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          widget.productImage,
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                const SizedBox(height: 7),
                                Text(
                                  item.productName,
                                  style: const TextStyle(
                                    color: colours.burgundy,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                widget.statusChip,
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _detailSectionTitle('CUSTOMER INFORMATION'),
                      const SizedBox(height: 10),
                      _detailLine(Icons.person_outline, 'Name', item.customerName),
                      _detailLine(Icons.phone_outlined, 'Phone', item.phone),
                      _detailLine(Icons.email_outlined, 'Email', item.email),
                      _detailLine(
                        Icons.calendar_today_outlined,
                        'Submitted',
                        _formatDate(item.createdAt),
                      ),
                      const SizedBox(height: 20),
                      _detailSectionTitle('CUSTOMISATION REQUIREMENTS'),
                      const SizedBox(height: 9),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: const Color(0xFFE8D9CE)),
                        ),
                        child: Text(
                          item.comment.isEmpty
                              ? 'No additional requirements were provided.'
                              : item.comment,
                          style: const TextStyle(
                            color: Color(0xFF292329),
                            fontSize: 12,
                            height: 1.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _detailSectionTitle('ADMIN NOTES / FINAL AGREED REQUIREMENTS'),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: _adminNotesController,
                        maxLines: 4,
                        minLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Enter the final requirements agreed with the customer...',
                          filled: true,
                          fillColor: Colors.white,
                          alignLabelWithHint: true,
                          contentPadding: const EdgeInsets.all(14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(color: Color(0xFFE8D9CE)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(color: Color(0xFFE8D9CE)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(color: colours.gold, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _detailSectionTitle('TOTAL QUOTATION'),
                      const SizedBox(height: 7),
                      const Text(
                        'Enter one final amount for the complete enquiry, '
                        'not a per-unit price.',
                        style: TextStyle(
                          color: colours.muted,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          prefixText: '₹  ',
                          hintText: 'Enter total quotation',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 15,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(
                              color: Color(0xFFE8D9CE),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(
                              color: Color(0xFFE8D9CE),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                            borderSide: const BorderSide(
                              color: colours.gold,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          final amount = double.tryParse(text);

                          if (text.isEmpty) {
                            return 'Enter the total quotation amount.';
                          }
                          if (amount == null ||
                              !amount.isFinite ||
                              amount <= 0) {
                            return 'Enter an amount greater than zero.';
                          }
                          if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
                            return 'Use up to two decimal places.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: saving ? null : _saveQuotation,
                          icon: saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colours.deepBurgundy,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(
                            saving ? 'SAVING...' : 'SAVE NOTES & QUOTATION',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colours.gold,
                            foregroundColor: colours.deepBurgundy,
                            disabledBackgroundColor:
                                colours.gold.withOpacity(.55),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 10,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _detailSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: colours.gold,
        fontSize: 9,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _detailLine(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colours.burgundy, size: 16),
          const SizedBox(width: 9),
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                color: colours.muted,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value.isEmpty ? 'Not provided' : value,
              style: const TextStyle(
                color: Color(0xFF292329),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }
}

class _SummaryData {
  const _SummaryData({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}



/// Temporary destination until the Regular Orders admin module is built.
class _RegularOrdersComingSoonPage extends StatelessWidget {
  const _RegularOrdersComingSoonPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF8F3),
      appBar: AppBar(
        title: const Text('Regular Orders'),
        backgroundColor: const Color(0xFF50172D),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1E4D2),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: Color(0xFF50172D),
                  size: 38,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Regular Orders',
                style: TextStyle(
                  color: Color(0xFF50172D),
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This admin section will be added next.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF81747A), fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
