// import 'package:christzone/data/controllers/login_controller.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import '../../../core/storage/colours.dart';
// import '../login/login_page.dart';
// import '../../../data/controllers/customization_enquiry_controller.dart';
// import '../../../data/models/customization_enquiry_model.dart';
// import '../widgets/appbar.dart';
// import '../orders/my_orders_page.dart';

// class CustomizedRequirementPage extends StatefulWidget {
//   const CustomizedRequirementPage({
//     super.key,
//     this.onBackToShop,
//     this.onSubmit,
//     this.productId,
//     this.productName,
//   });

//   final VoidCallback? onBackToShop;
//   final VoidCallback? onSubmit;
//   final int? productId;
//   final String? productName;

//   @override
//   State<CustomizedRequirementPage> createState() =>
//       _CustomizedRequirementPageState();
// }

// class _CustomizedRequirementPageState
//     extends State<CustomizedRequirementPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _addressController = TextEditingController();
//   final _cityController = TextEditingController();
//   final _stateController = TextEditingController();
//   final _countryController = TextEditingController(text: 'India');
//   final _pincodeController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final _colourController = TextEditingController();
//   final _sizeController = TextEditingController();
//   final _additionalController = TextEditingController();
//   final _quantityController = TextEditingController(text: '1');

//   String? _selectedOccasion;
//   int _quantity = 1;
//   bool _isSubmitting = false;
//   bool _enquirySubmitted = false;

//   static const _occasions = [
//     'Personal use',
//     'Birthday',
//     'Wedding',
//     'Church event',
//     'Gift',
//     'Other',
//   ];

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _phoneController.dispose();
//     _emailController.dispose();
//     _addressController.dispose();
//     _cityController.dispose();
//     _stateController.dispose();
//     _countryController.dispose();
//     _pincodeController.dispose();
//     _descriptionController.dispose();
//     _colourController.dispose();
//     _sizeController.dispose();
//     _additionalController.dispose();
//     _quantityController.dispose();
//     super.dispose();
//   }

//   Future<bool> _ensureLogin() async {
//     if (LoginController.instance.isLoggedIn) return true;

//     final shouldLogin = await showDialog<bool>(
//       context: context,
//       barrierDismissible: true,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Login Required'),
//         content: const Text(
//           'Please login to submit your customization requirements.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(dialogContext).pop(false),
//             child: const Text('CANCEL'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.of(dialogContext).pop(true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: colours.burgundy,
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('LOGIN'),
//           ),
//         ],
//       ),
//     );

//     if (shouldLogin != true || !mounted) return false;

//     // The form remains underneath the login page, preserving entered values.
//     final loginResult = await Navigator.of(context).push<bool>(
//       MaterialPageRoute<bool>(
//         builder: (_) => const ChristZoneLoginPage(
//           returnToPreviousPage: true,
//         ),
//       ),
//     );

//     if (!mounted) return false;
//     return loginResult == true && LoginController.instance.isLoggedIn;
//   }

//   Future<void> _submitRequirements() async {
//     if (_isSubmitting || _enquirySubmitted) return;
//     if (!_formKey.currentState!.validate()) {
//       _showMessage('Please fill in all required fields correctly.');
//       return;
//     }

//     final loggedIn = await _ensureLogin();
//     if (!loggedIn || !mounted) return;

//     final productId = widget.productId;
//     if (productId == null || productId <= 0) {
//       _showMessage(
//         'Product ID is missing. Please open this form from a customised product.',
//       );
//       return;
//     }

//     final commentParts = <String>[
//       'Quantity: $_quantity',
//       'Requirement: ${_descriptionController.text.trim()}',
//       if (_colourController.text.trim().isNotEmpty)
//         'Preferred colours: ${_colourController.text.trim()}',
//       if (_sizeController.text.trim().isNotEmpty)
//         'Sizes: ${_sizeController.text.trim()}',
//       if (_selectedOccasion != null)
//         'Occasion: $_selectedOccasion',
//       if (_additionalController.text.trim().isNotEmpty)
//         'Additional instructions: ${_additionalController.text.trim()}',
//     ];

//     final enquiry = CustomizationEnquiryModel(
//       productId: productId,
//       phone: _phoneController.text.trim(),
//       email: _emailController.text.trim(),
//       comment: commentParts.join('\n'),
//       name: _nameController.text.trim(),
//       address: _addressController.text.trim(),
//       city: _cityController.text.trim(),
//       state: _stateController.text.trim(),
//       country: _countryController.text.trim(),
//       pincode: _pincodeController.text.trim(),
//     );

//     setState(() => _isSubmitting = true);

//     try {
//       final enquiryController = CustomizationEnquiryController.instance;
//       final success = await enquiryController.submit(enquiry);

//       if (!mounted) return;

//       if (!success) {
//         _showMessage(
//           enquiryController.errorMessage ??
//               'Unable to submit your enquiry. Please try again.',
//         );
//         return;
//       }

//       _enquirySubmitted = true;

//       await showDialog<void>(
//         context: context,
//         barrierDismissible: false,
//         builder: (dialogContext) => AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(18),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(
//                 Icons.check_circle_rounded,
//                 color: Color(0xFF2E7654),
//                 size: 54,
//               ),
//               const SizedBox(height: 16),
//               const Text(
//                 'Customization enquiry submitted successfully!',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: colours.deepBurgundy,
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Thank you. We have received your customization requirements.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: colours.muted,
//                   fontSize: 13,
//                   height: 1.5,
//                 ),
//               ),
//             ],
//           ),
//           actionsAlignment: MainAxisAlignment.center,
//           actions: [
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: colours.burgundy,
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               onPressed: () => Navigator.of(dialogContext).pop(),
//               child: const Text('VIEW MY ORDERS'),
//             ),
//           ],
//         ),
//       );

//       if (!mounted) return;
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute<void>(
//           builder: (_) => const MyOrdersPage(),
//         ),
//       );
//     } catch (e, stackTrace) {
//       debugPrint('Customization Enquiry Error: $e');
//       debugPrintStack(stackTrace: stackTrace);
//       if (mounted) {
//         _showMessage('Unable to submit enquiry. Please try again.');
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isSubmitting = false);
//       }
//     }
//   }
//   void _showMessage(String message, {bool success = false}) {
//     if (!mounted) return;

//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         SnackBar(
//           content: Center(
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 420),
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 13,
//                 ),
//                 decoration: BoxDecoration(
//                   color: success
//                       ? const Color(0xFF2E7D32)
//                       : const Color(0xFF9D3030),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   message,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           behavior: SnackBarBehavior.floating,
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
//           padding: EdgeInsets.zero,
//         ),
//       );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: colours.cream,
//       body: SafeArea(
//         child: Column(
//           children: [
//             ChristZoneAppBar(
//               activePage: 'Shop',
//               onHomeTap: widget.onBackToShop,
//               onShopTap: widget.onBackToShop,
//             ),
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.fromLTRB(20, 28, 20, 48),
//                 child: Center(
//                   child: ConstrainedBox(
//                     constraints: const BoxConstraints(maxWidth: 900),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildBreadcrumb(),
//                           const SizedBox(height: 22),
//                           _buildHeading(),
//                           const SizedBox(height: 22),
//                           _buildFormCard(),
//                           const SizedBox(height: 22),
//                           _buildActions(),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBreadcrumb() {
//     return Wrap(
//       crossAxisAlignment: WrapCrossAlignment.center,
//       spacing: 8,
//       children: [
//         InkWell(
//           onTap: widget.onBackToShop ?? () => Navigator.maybePop(context),
//           child: const Text(
//             'Shop',
//             style: TextStyle(
//               color: colours.muted,
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//         const Icon(Icons.chevron_right_rounded, size: 17, color: colours.muted),
//         const Text(
//           'Customized',
//           style: TextStyle(
//             color: colours.burgundy,
//             fontSize: 13,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildHeading() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//           decoration: BoxDecoration(
//             color: const Color(0xFFF1E5D8),
//             borderRadius: BorderRadius.circular(30),
//           ),
//           child: const Text(
//             'MADE TO YOUR VISION',
//             style: TextStyle(
//               color: colours.burgundy,
//               fontSize: 10,
//               fontWeight: FontWeight.w800,
//               letterSpacing: 1.4,
//             ),
//           ),
//         ),
//         const SizedBox(height: 14),
//         const Text(
//           'Create something meaningful.',
//           style: TextStyle(
//             color: colours.deepBurgundy,
//             fontSize: 30,
//             height: 1.15,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//         const SizedBox(height: 9),
//         const Text(
//           'Share your idea with us. Add the details below so we can understand '
//           'the customized product you have in mind.',
//           style: TextStyle(color: colours.muted, fontSize: 14, height: 1.6),
//         ),
//       ],
//     );
//   }

//   Widget _buildFormCard() {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: const Color(0xFFEDE3DC)),
//         boxShadow: [
//           BoxShadow(
//             color: colours.deepBurgundy.withOpacity(.045),
//             blurRadius: 24,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _sectionHeading('01', 'Your contact details',
//               'We will use these details to respond to your enquiry.'),
//           const SizedBox(height: 14),
//           _buildFieldPair(
//             _buildLabeledField(
//               'Full name',
//               TextFormField(
//                 controller: _nameController,
//                 textCapitalization: TextCapitalization.words,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
//                 ],
//                 decoration: _inputDecoration(
//                   hint: 'Enter your full name',
//                   prefixIcon: Icons.person_outline,
//                 ),
//                 validator: (value) {
//                   if (value == null || value.trim().isEmpty) {
//                     return 'Please enter your full name';
//                   }
//                   if (value.trim().length < 2) {
//                     return 'Name must contain at least 2 characters';
//                   }
//                   if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value.trim())) {
//                     return 'Name can contain only letters';
//                   }
//                   return null;
//                 },
//               ),
//               required: true,
//             ),
//             _buildLabeledField(
//               'Phone number',
//               TextFormField(
//                 controller: _phoneController,
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   LengthLimitingTextInputFormatter(10),
//                 ],
//                 maxLength: 10,
//                 decoration: _inputDecoration(
//                   hint: 'Enter your 10-digit mobile number',
//                   prefixIcon: Icons.phone_outlined,
//                 ).copyWith(counterText: ''),
//                 validator: (value) {
//                   final phone = value?.trim() ?? '';
//                   if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
//                     return 'Enter a valid 10-digit mobile number';
//                   }
//                   return null;
//                 },
//               ),
//               required: true,
//             ),
//           ),
//           const SizedBox(height: 11),
//           _buildFieldPair(
//             _buildLabeledField(
//               'Email address',
//               TextFormField(
//                 controller: _emailController,
//                 keyboardType: TextInputType.emailAddress,
//                 decoration: _inputDecoration(
//                   hint: 'you@example.com',
//                   prefixIcon: Icons.email_outlined,
//                 ),
//                 validator: (value) {
//                   final email = value?.trim() ?? '';
//                   if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
//                     return 'Enter a valid email address';
//                   }
//                   return null;
//                 },
//               ),
//               required: true,
//             ),
//             _buildLabeledField(
//               'Pincode',
//               TextFormField(
//                 controller: _pincodeController,
//                 keyboardType: TextInputType.number,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   LengthLimitingTextInputFormatter(6),
//                 ],
//                 maxLength: 6,
//                 decoration: _inputDecoration(
//                   hint: 'Enter your 6-digit pincode',
//                 ).copyWith(counterText: ''),
//                 validator: (value) {
//                   final pincode = value?.trim() ?? '';
//                   if (!RegExp(r'^\d{6}$').hasMatch(pincode)) {
//                     return 'Enter a valid 6-digit pincode';
//                   }
//                   return null;
//                 },
//               ),
//               required: true,
//             ),
//           ),
//           const SizedBox(height: 11),
//           _buildLabeledField(
//             'Address',
//             TextFormField(
//               controller: _addressController,
//               minLines: 2,
//               maxLines: 3,
//               textCapitalization: TextCapitalization.sentences,
//               decoration: _inputDecoration(
//                 hint: 'Enter your street, area and house details',
//                 prefixIcon: Icons.home_outlined,
//                 alignLabelWithHint: true,
//               ),
//               validator: (value) =>
//                   value == null || value.trim().isEmpty
//                       ? 'Please enter your address'
//                       : null,
//             ),
//             required: true,
//           ),
//           const SizedBox(height: 11),
//           _buildFieldPair(
//             _buildLabeledField(
//               'City',
//               TextFormField(
//                 controller: _cityController,
//                 textCapitalization: TextCapitalization.words,
//                 decoration: _inputDecoration(hint: 'Enter your city'),
//                 validator: (value) =>
//                     value == null || value.trim().isEmpty
//                         ? 'Please enter your city'
//                         : null,
//               ),
//               required: true,
//             ),
//             _buildLabeledField(
//               'State',
//               TextFormField(
//                 controller: _stateController,
//                 textCapitalization: TextCapitalization.words,
//                 decoration: _inputDecoration(hint: 'Enter your state'),
//                 validator: (value) =>
//                     value == null || value.trim().isEmpty
//                         ? 'Please enter your state'
//                         : null,
//               ),
//               required: true,
//             ),
//           ),
//           const SizedBox(height: 11),
//           _buildLabeledField(
//             'Country',
//             TextFormField(
//               controller: _countryController,
//               textCapitalization: TextCapitalization.words,
//               decoration: _inputDecoration(hint: 'Enter your country'),
//               validator: (value) =>
//                   value == null || value.trim().isEmpty
//                       ? 'Please enter your country'
//                       : null,
//             ),
//             required: true,
//           ),
//           const SizedBox(height: 22),
//           _sectionHeading('02', 'Product details',
//               widget.productName == null
//                   ? 'Choose what you would like us to customize.'
//                   : 'Selected product: ${widget.productName}'),
//           const SizedBox(height: 14),
//           _fieldLabel('Describe your requirement', required: true),
//           TextFormField(
//             controller: _descriptionController,
//             minLines: 4,
//             maxLines: 6,
//             decoration: _inputDecoration(
//               hint: 'Describe the design, Bible verse, text, artwork or idea...',
//               alignLabelWithHint: true,
//             ),
//             validator: (value) {
//               if (value == null || value.trim().isEmpty) {
//                 return 'Please describe what you want';
//               }
//               if (value.trim().length < 10) {
//                 return 'Please provide a little more detail';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 22),
//           _sectionHeading('03', 'Your preferences',
//               'Add details that will help us understand your idea.'),
//           const SizedBox(height: 14),
//           _buildFieldPair(
//             _buildLabeledField(
//               'Quantity',
//               _buildQuantitySelector(),
//               required: true,
//             ),
//             _buildLabeledField(
//               'What is this for?',
//               DropdownButtonFormField<String>(
//                 value: _selectedOccasion,
//                 isExpanded: true,
//                 decoration: _inputDecoration(
//                   hint: 'Select an occasion (optional)',
//                   prefixIcon: Icons.celebration_outlined,
//                 ),
//                 items: _occasions
//                     .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//                     .toList(),
//                 onChanged: (value) => setState(() => _selectedOccasion = value),
//               ),
//             ),
//           ),
//           const SizedBox(height: 11),
//           _buildFieldPair(
//             _buildLabeledField(
//               'Preferred colour',
//               TextFormField(
//                 controller: _colourController,
//                 decoration: _inputDecoration(
//                   hint: 'Example: Burgundy, cream, gold',
//                   prefixIcon: Icons.palette_outlined,
//                 ),
//               ),
//             ),
//             _buildLabeledField(
//               'Preferred size',
//               TextFormField(
//                 controller: _sizeController,
//                 decoration: _inputDecoration(
//                   hint: 'Example: S, M, L, XL or custom dimensions',
//                   prefixIcon: Icons.straighten_rounded,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 22),
//           // _sectionHeading('04', 'Reference and notes',
//           //     'Have a sample design? Use it as a reference.'),
//           const SizedBox(height: 14),
//           // _fieldLabel('Reference image'),
//           // _buildUploadPlaceholder(),
//           const SizedBox(height: 14),
//           _fieldLabel('Additional instructions'),
//           TextFormField(
//             controller: _additionalController,
//             minLines: 3,
//             maxLines: 5,
//             decoration: _inputDecoration(
//               hint: 'Any other details, special instructions or preferences...',
//               alignLabelWithHint: true,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _sectionHeading(String number, String title, String subtitle) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: 36,
//           height: 36,
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             color: const Color(0xFFF4EBDD),
//             borderRadius: BorderRadius.circular(11),
//           ),
//           child: Text(
//             number,
//             style: const TextStyle(
//               color: colours.burgundy,
//               fontSize: 12,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: const TextStyle(
//                   color: colours.deepBurgundy,
//                   fontSize: 17,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 subtitle,
//                 style: const TextStyle(
//                   color: colours.muted,
//                   fontSize: 12,
//                   height: 1.45,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   // Places two fields side by side on wider screens and stacks them on mobile.
//   Widget _buildFieldPair(Widget first, Widget second) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         if (constraints.maxWidth < 620) {
//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               first,
//               const SizedBox(height: 11),
//               second,
//             ],
//           );
//         }

//         return Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(child: first),
//             const SizedBox(width: 18),
//             Expanded(child: second),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildLabeledField(
//     String label,
//     Widget field, {
//     bool required = false,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _fieldLabel(label, required: required),
//         field,
//       ],
//     );
//   }

//   Widget _fieldLabel(String label, {bool required = false}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 5),
//       child: Row(
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               color: colours.deepBurgundy,
//               fontSize: 13,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           if (required) ...[
//             const SizedBox(width: 4),
//             const Text('*',
//                 style: TextStyle(
//                     color: Color(0xFFB33A4A), fontWeight: FontWeight.w800)),
//           ],
//         ],
//       ),
//     );
//   }

//   InputDecoration _inputDecoration({
//     required String hint,
//     IconData? prefixIcon,
//     bool alignLabelWithHint = false,
//   }) {
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: const TextStyle(color: Color(0xFFAAA0A0), fontSize: 11),
//       prefixIcon: prefixIcon == null
//           ? null
//           : Icon(prefixIcon, color: colours.muted, size: 17),
//       alignLabelWithHint: alignLabelWithHint,
//       filled: true,
//       fillColor: const Color(0xFFFFFDFC),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(11),
//         borderSide: const BorderSide(color: Color(0xFFE9E0DA)),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(11),
//         borderSide: const BorderSide(color: Color(0xFFE9E0DA)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(11),
//         borderSide: const BorderSide(color: colours.gold, width: 1.4),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(11),
//         borderSide: const BorderSide(color: Color(0xFFB33A4A)),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(11),
//         borderSide: const BorderSide(color: Color(0xFFB33A4A), width: 1.3),
//       ),
//     );
//   }

//   Widget _buildQuantitySelector() {
//     return TextFormField(
//       controller: _quantityController,
//       keyboardType: TextInputType.number,
//       inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//       decoration: _inputDecoration(
//         hint: 'Enter number of pieces',
//         prefixIcon: Icons.numbers_rounded,
//       ),
//       validator: (value) {
//         final quantity = int.tryParse(value?.trim() ?? '');
//         if (quantity == null || quantity < 1) {
//           return 'Enter a quantity of at least 1';
//         }
//         if (quantity > 99999) {
//           return 'Quantity cannot exceed 99,999';
//         }
//         return null;
//       },
//       onChanged: (value) {
//         _quantity = int.tryParse(value) ?? 0;
//       },
//     );
//   }
//   Widget _buildActions() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: 280,
//           height: 46,
//           child: ElevatedButton(
//             onPressed: _isSubmitting ? null : _submitRequirements,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: colours.burgundy,
//               foregroundColor: Colors.white,
//               elevation: 0,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(11)),
//             ),
//             child: _isSubmitting
//                 ? const SizedBox(
//                     height: 22,
//                     width: 22,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                 : const Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         'Submit Requirements',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w800,
//                           letterSpacing: .2,
//                         ),
//                       ),
//                       SizedBox(width: 10),
//                       Icon(Icons.arrow_forward_rounded, size: 18),
//                     ],
//                   ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         TextButton(
//           onPressed: widget.onBackToShop ?? () => Navigator.maybePop(context),
//           child: const Text(
//             'Back to Shop',
//             style: TextStyle(
//               color: colours.burgundy,
//               fontWeight: FontWeight.w700,
//               fontSize: 13,
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//         const Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.lock_outline_rounded, size: 13, color: colours.muted),
//             SizedBox(width: 6),
//             Text(
//               'Your requirements will be handled with care.',
//               style: TextStyle(color: colours.muted, fontSize: 10),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }


import 'package:christzone/data/controllers/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/storage/colours.dart';
import '../login/login_page.dart';
import '../../../data/controllers/customization_enquiry_controller.dart';
import '../../../data/models/customization_enquiry_model.dart';
import '../widgets/appbar.dart';
import '../orders/my_orders_page.dart';

class CustomizedRequirementPage extends StatefulWidget {
  const CustomizedRequirementPage({
    super.key,
    this.onBackToShop,
    this.onSubmit,
    this.productId,
    this.productName,
  });

  final VoidCallback? onBackToShop;
  final VoidCallback? onSubmit;
  final int? productId;
  final String? productName;

  @override
  State<CustomizedRequirementPage> createState() =>
      _CustomizedRequirementPageState();
}

class _CustomizedRequirementPageState
    extends State<CustomizedRequirementPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController(text: 'India');
  final _pincodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _colourController = TextEditingController();
  final _sizeController = TextEditingController();
  final _additionalController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  String? _selectedOccasion;
  int _quantity = 1;
  bool _isSubmitting = false;
  bool _enquirySubmitted = false;

  static const _occasions = [
    'Personal use',
    'Birthday',
    'Wedding',
    'Church event',
    'Gift',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _pincodeController.dispose();
    _descriptionController.dispose();
    _colourController.dispose();
    _sizeController.dispose();
    _additionalController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<bool> _ensureLogin() async {
    final alreadyLoggedIn = LoginController.instance.isLoggedIn &&
        (LoginController.instance.accessToken ?? '').trim().isNotEmpty;
    if (alreadyLoggedIn) return true;

    final shouldLogin = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text(
          'Please login to submit your customization requirements.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
            ),
            child: const Text('LOGIN'),
          ),
        ],
      ),
    );

    if (shouldLogin != true || !mounted) return false;

    // The form remains underneath the login page, preserving entered values.
    final loginResult = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const ChristZoneLoginPage(
          returnToPreviousPage: true,
        ),
      ),
    );

    if (!mounted) return false;
    return loginResult == true &&
        LoginController.instance.isLoggedIn &&
        (LoginController.instance.accessToken ?? '').trim().isNotEmpty;
  }

  Future<void> _submitRequirements() async {
    if (_isSubmitting || _enquirySubmitted) return;

    if (!_formKey.currentState!.validate()) {
      _showMessage('Please fill in all required fields correctly.');
      return;
    }

    final productId = widget.productId;
    if (productId == null || productId <= 0) {
      _showMessage(
        'Product ID is missing. Please open this form from a customised product.',
      );
      return;
    }

    final loggedIn = LoginController.instance.isLoggedIn &&
        (LoginController.instance.accessToken ?? '').trim().isNotEmpty;

    final commentParts = <String>[
      'Quantity: $_quantity',
      'Requirement: ${_descriptionController.text.trim()}',
      if (_colourController.text.trim().isNotEmpty)
        'Preferred colours: ${_colourController.text.trim()}',
      if (_sizeController.text.trim().isNotEmpty)
        'Sizes: ${_sizeController.text.trim()}',
      if (_selectedOccasion != null) 'Occasion: $_selectedOccasion',
      if (_additionalController.text.trim().isNotEmpty)
        'Additional instructions: ${_additionalController.text.trim()}',
    ];

    final enquiry = CustomizationEnquiryModel(
      productId: productId,
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      comment: commentParts.join('\n'),
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      country: _countryController.text.trim(),
      pincode: _pincodeController.text.trim(),
    );

    setState(() => _isSubmitting = true);

    try {
      final enquiryController = CustomizationEnquiryController.instance;
      final success = await enquiryController.submit(
        enquiry,
        isGuest: !loggedIn,
      );

      if (!mounted) return;

      if (!success) {
        _showMessage(
          enquiryController.errorMessage ??
              'Unable to submit your enquiry. Please try again.',
        );
        return;
      }

      // Guest submission is completed first. Login is requested afterwards.
      // Keep the form values so the customer can submit again after login.
      if (!loggedIn) {
        await _ensureLogin();
        return;
      }

      _enquirySubmitted = true;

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
                'Customization enquiry submitted successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colours.deepBurgundy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Thank you. We have received your customization requirements.',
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
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const MyOrdersPage(),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Customization Enquiry Error: $e');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        _showMessage('Unable to submit enquiry. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showMessage(String message, {bool success = false}) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      body: SafeArea(
        child: Column(
          children: [
            ChristZoneAppBar(
              activePage: 'Shop',
              onHomeTap: widget.onBackToShop,
              onShopTap: widget.onBackToShop,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 48),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBreadcrumb(),
                          const SizedBox(height: 22),
                          _buildHeading(),
                          const SizedBox(height: 22),
                          _buildFormCard(),
                          const SizedBox(height: 22),
                          _buildActions(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreadcrumb() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        InkWell(
          onTap: widget.onBackToShop ?? () => Navigator.maybePop(context),
          child: const Text(
            'Shop',
            style: TextStyle(
              color: colours.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Icon(Icons.chevron_right_rounded, size: 17, color: colours.muted),
        const Text(
          'Customized',
          style: TextStyle(
            color: colours.burgundy,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFF1E5D8),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'MADE TO YOUR VISION',
            style: TextStyle(
              color: colours.burgundy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Create something meaningful.',
          style: TextStyle(
            color: colours.deepBurgundy,
            fontSize: 30,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'Share your idea with us. Add the details below so we can understand '
          'the customized product you have in mind.',
          style: TextStyle(color: colours.muted, fontSize: 14, height: 1.6),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDE3DC)),
        boxShadow: [
          BoxShadow(
            color: colours.deepBurgundy.withOpacity(.045),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading('01', 'Your contact details',
              'We will use these details to respond to your enquiry.'),
          const SizedBox(height: 14),
          _buildFieldPair(
            _buildLabeledField(
              'Full name',
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                ],
                decoration: _inputDecoration(
                  hint: 'Enter your full name',
                  prefixIcon: Icons.person_outline,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your full name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must contain at least 2 characters';
                  }
                  if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value.trim())) {
                    return 'Name can contain only letters';
                  }
                  return null;
                },
              ),
              required: true,
            ),
            _buildLabeledField(
              'Phone number',
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                maxLength: 10,
                decoration: _inputDecoration(
                  hint: 'Enter your 10-digit mobile number',
                  prefixIcon: Icons.phone_outlined,
                ).copyWith(counterText: ''),
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
                    return 'Enter a valid 10-digit mobile number';
                  }
                  return null;
                },
              ),
              required: true,
            ),
          ),
          const SizedBox(height: 11),
          _buildFieldPair(
            _buildLabeledField(
              'Email address',
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(
                  hint: 'you@example.com',
                  prefixIcon: Icons.email_outlined,
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              required: true,
            ),
            _buildLabeledField(
              'Pincode',
              TextFormField(
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                maxLength: 6,
                decoration: _inputDecoration(
                  hint: 'Enter your 6-digit pincode',
                ).copyWith(counterText: ''),
                validator: (value) {
                  final pincode = value?.trim() ?? '';
                  if (!RegExp(r'^\d{6}$').hasMatch(pincode)) {
                    return 'Enter a valid 6-digit pincode';
                  }
                  return null;
                },
              ),
              required: true,
            ),
          ),
          const SizedBox(height: 11),
          _buildLabeledField(
            'Address',
            TextFormField(
              controller: _addressController,
              minLines: 2,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(
                hint: 'Enter your street, area and house details',
                prefixIcon: Icons.home_outlined,
                alignLabelWithHint: true,
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Please enter your address'
                      : null,
            ),
            required: true,
          ),
          const SizedBox(height: 11),
          _buildFieldPair(
            _buildLabeledField(
              'City',
              TextFormField(
                controller: _cityController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(hint: 'Enter your city'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter your city'
                        : null,
              ),
              required: true,
            ),
            _buildLabeledField(
              'State',
              TextFormField(
                controller: _stateController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(hint: 'Enter your state'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Please enter your state'
                        : null,
              ),
              required: true,
            ),
          ),
          const SizedBox(height: 11),
          _buildLabeledField(
            'Country',
            TextFormField(
              controller: _countryController,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDecoration(hint: 'Enter your country'),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Please enter your country'
                      : null,
            ),
            required: true,
          ),
          const SizedBox(height: 22),
          _sectionHeading('02', 'Product details',
              widget.productName == null
                  ? 'Choose what you would like us to customize.'
                  : 'Selected product: ${widget.productName}'),
          const SizedBox(height: 14),
          _fieldLabel('Describe your requirement', required: true),
          TextFormField(
            controller: _descriptionController,
            minLines: 4,
            maxLines: 6,
            decoration: _inputDecoration(
              hint: 'Describe (minimum 10 characters): the design, Bible verse, text, artwork or idea...',
              alignLabelWithHint: true,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please describe what you want';
              }
              if (value.trim().length < 10) {
                return 'Please provide a little more detail';
              }
              return null;
            },
          ),
          const SizedBox(height: 22),
          _sectionHeading('03', 'Your preferences',
              'Add details that will help us understand your idea.'),
          const SizedBox(height: 14),
          _buildFieldPair(
            _buildLabeledField(
              'Quantity',
              _buildQuantitySelector(),
              required: true,
            ),
            _buildLabeledField(
              'What is this for?',
              DropdownButtonFormField<String>(
                value: _selectedOccasion,
                isExpanded: true,
                decoration: _inputDecoration(
                  hint: 'Select an occasion (optional)',
                  prefixIcon: Icons.celebration_outlined,
                ),
                items: _occasions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedOccasion = value),
              ),
            ),
          ),
          const SizedBox(height: 11),
          _buildFieldPair(
            _buildLabeledField(
              'Preferred colour',
              TextFormField(
                controller: _colourController,
                decoration: _inputDecoration(
                  hint: 'Example: Burgundy, cream, gold',
                  prefixIcon: Icons.palette_outlined,
                ),
              ),
            ),
            _buildLabeledField(
              'Preferred size',
              TextFormField(
                controller: _sizeController,
                decoration: _inputDecoration(
                  hint: 'Example: S, M, L, XL or custom dimensions',
                  prefixIcon: Icons.straighten_rounded,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          // _sectionHeading('04', 'Reference and notes',
          //     'Have a sample design? Use it as a reference.'),
          const SizedBox(height: 14),
          // _fieldLabel('Reference image'),
          // _buildUploadPlaceholder(),
          const SizedBox(height: 14),
          _fieldLabel('Additional instructions'),
          TextFormField(
            controller: _additionalController,
            minLines: 3,
            maxLines: 5,
            decoration: _inputDecoration(
              hint: 'Any other details, special instructions or preferences...',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String number, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF4EBDD),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: colours.burgundy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: colours.deepBurgundy,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: colours.muted,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Places two fields side by side on wider screens and stacks them on mobile.
  Widget _buildFieldPair(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: 11),
              second,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 18),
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

  Widget _fieldLabel(String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: colours.deepBurgundy,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (required) ...[
            const SizedBox(width: 4),
            const Text('*',
                style: TextStyle(
                    color: Color(0xFFB33A4A), fontWeight: FontWeight.w800)),
          ],
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    IconData? prefixIcon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFAAA0A0), fontSize: 11),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, color: colours.muted, size: 17),
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: const Color(0xFFFFFDFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFE9E0DA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFE9E0DA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: colours.gold, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFB33A4A)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFB33A4A), width: 1.3),
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return TextFormField(
      controller: _quantityController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: _inputDecoration(
        hint: 'Enter number of pieces',
        prefixIcon: Icons.numbers_rounded,
      ),
      validator: (value) {
        final quantity = int.tryParse(value?.trim() ?? '');
        if (quantity == null || quantity < 1) {
          return 'Enter a quantity of at least 1';
        }
        if (quantity > 99999) {
          return 'Quantity cannot exceed 99,999';
        }
        return null;
      },
      onChanged: (value) {
        _quantity = int.tryParse(value) ?? 0;
      },
    );
  }
  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 280,
          height: 46,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitRequirements,
            style: ElevatedButton.styleFrom(
              backgroundColor: colours.burgundy,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11)),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Submit Requirements',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .2,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: widget.onBackToShop ?? () => Navigator.maybePop(context),
          child: const Text(
            'Back to Shop',
            style: TextStyle(
              color: colours.burgundy,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline_rounded, size: 13, color: colours.muted),
            SizedBox(width: 6),
            Text(
              'Your requirements will be handled with care.',
              style: TextStyle(color: colours.muted, fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }
}
