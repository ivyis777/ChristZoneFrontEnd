import 'package:christzone/data/controllers/login_controller.dart';
import 'package:flutter/material.dart';
import '../../../core/storage/colours.dart';
import '../../../services/login_service.dart';
import '../login/login_page.dart';
import '../../../data/controllers/customization_enquiry_controller.dart';
import '../../../data/models/customization_enquiry_model.dart';
import '../widgets/appbar.dart';
import '../orders/my_orders_page.dart';

/// Customized product enquiry page connected to the CHRIST ZONE backend.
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
  final _countryController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _colourController = TextEditingController();
  final _sizeController = TextEditingController();
  final _additionalController = TextEditingController();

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
    super.dispose();
  }

  Future<bool> _ensureLogin() async {
    if (LoginController.instance.isLoggedIn) return true;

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

    // Login returns to this form. The customer must tap Submit again.
    return loginResult == true && LoginController.instance.isLoggedIn;
  }

  Future<void> _submitRequirements() async {
    if (_isSubmitting || _enquirySubmitted) return;

    final loggedIn = await _ensureLogin();
    if (!loggedIn || !mounted) return;

    if (!_formKey.currentState!.validate()) return;

    final productId = widget.productId;
    if (productId == null || productId <= 0) {
      _showMessage(
        'Product ID is missing. Please open this form from a customised product.',
      );
      return;
    }

    final commentParts = <String>[
      'Quantity: $_quantity',
      'Requirement: ${_descriptionController.text.trim()}',
      if (_colourController.text.trim().isNotEmpty)
        'Preferred colours: ${_colourController.text.trim()}',
      if (_sizeController.text.trim().isNotEmpty)
        'Sizes: ${_sizeController.text.trim()}',
      if (_selectedOccasion != null)
        'Occasion: $_selectedOccasion',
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
      final success = await enquiryController.submit(enquiry);

      if (!mounted) return;

      if (!success) {
        _showMessage(
          enquiryController.errorMessage ??
              'Unable to submit your enquiry. Please try again.',
        );
        return;
      }

      _enquirySubmitted = true;
      _showMessage(
        'Your customization enquiry was submitted successfully.',
      );

      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      // Open My Orders after the backend confirms the enquiry was saved.
      // MyOrdersPage fetches the customer's customization enquiries on load.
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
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
                          const SizedBox(height: 28),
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
      padding: const EdgeInsets.all(22),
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
          const SizedBox(height: 20),
          _fieldLabel('Full name'),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(
              hint: 'Enter your full name',
              prefixIcon: Icons.person_outline,
            ),
          ),
          const SizedBox(height: 16),
          _fieldLabel('Phone number', required: true),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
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
          const SizedBox(height: 16),
          _fieldLabel('Email address', required: true),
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
          const SizedBox(height: 16),
          _fieldLabel('Address'),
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
          ),
          const SizedBox(height: 16),
          _fieldLabel('City'),
          TextFormField(
            controller: _cityController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(hint: 'Enter your city'),
          ),
          const SizedBox(height: 16),
          _fieldLabel('State'),
          TextFormField(
            controller: _stateController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(hint: 'Enter your state'),
          ),
          const SizedBox(height: 16),
          _fieldLabel('Country'),
          TextFormField(
            controller: _countryController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(hint: 'Enter your country'),
          ),
          const SizedBox(height: 16),
          _fieldLabel('Pincode'),
          TextFormField(
            controller: _pincodeController,
            keyboardType: TextInputType.number,
            maxLength: 20,
            decoration: _inputDecoration(
              hint: 'Enter your pincode',
            ).copyWith(counterText: ''),
          ),
          const SizedBox(height: 28),
          _sectionHeading('02', 'Product details',
              widget.productName == null
                  ? 'Choose what you would like us to customize.'
                  : 'Selected product: ${widget.productName}'),
          const SizedBox(height: 20),
          _fieldLabel('Describe your requirement', required: true),
          TextFormField(
            controller: _descriptionController,
            minLines: 4,
            maxLines: 6,
            decoration: _inputDecoration(
              hint: 'Describe the design, Bible verse, text, artwork or idea...',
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
          const SizedBox(height: 28),
          _sectionHeading('03', 'Your preferences',
              'Add details that will help us understand your idea.'),
          const SizedBox(height: 20),
          _fieldLabel('Quantity', required: true),
          _buildQuantitySelector(),
          const SizedBox(height: 20),
          _fieldLabel('Preferred colour'),
          TextFormField(
            controller: _colourController,
            decoration: _inputDecoration(
              hint: 'Example: Burgundy, cream, gold',
              prefixIcon: Icons.palette_outlined,
            ),
          ),
          const SizedBox(height: 20),
          _fieldLabel('Preferred size'),
          TextFormField(
            controller: _sizeController,
            decoration: _inputDecoration(
              hint: 'Example: S, M, L, XL or custom dimensions',
              prefixIcon: Icons.straighten_rounded,
            ),
          ),
          const SizedBox(height: 20),
          _fieldLabel('What is this for?'),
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
          const SizedBox(height: 28),
          // _sectionHeading('04', 'Reference and notes',
          //     'Have a sample design? Use it as a reference.'),
          const SizedBox(height: 20),
          // _fieldLabel('Reference image'),
          // _buildUploadPlaceholder(),
          const SizedBox(height: 20),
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

  Widget _fieldLabel(String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
      hintStyle: const TextStyle(color: Color(0xFFAAA0A0), fontSize: 12),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, color: colours.muted, size: 19),
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: const Color(0xFFFFFDFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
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
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDFC),
        border: Border.all(color: const Color(0xFFE9E0DA)),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          const Text('Number of pieces',
              style: TextStyle(color: colours.muted, fontSize: 12)),
          const Spacer(),
          _quantityButton(
            Icons.remove_rounded,
            () {
              if (_quantity > 1) setState(() => _quantity--);
            },
          ),
          SizedBox(
            width: 42,
            child: Text(
              '$_quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: colours.deepBurgundy,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          _quantityButton(
            Icons.add_rounded,
            () => setState(() => _quantity++),
          ),
        ],
      ),
    );
  }

  Widget _quantityButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF4EBDD),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: colours.burgundy, size: 17),
      ),
    );
  }

  // Widget _buildUploadPlaceholder() {
  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
  //     decoration: BoxDecoration(
  //       color: const Color(0xFFFFFDFC),
  //       border: Border.all(color: const Color(0xFFDCC9A8), width: 1.2),
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     child: Column(
  //       children: [
  //         Container(
  //           width: 48,
  //           height: 48,
  //           decoration: const BoxDecoration(
  //             color: Color(0xFFF4EBDD),
  //             shape: BoxShape.circle,
  //           ),
  //           child: const Icon(Icons.cloud_upload_outlined,
  //               color: colours.burgundy, size: 24),
  //         ),
  //         const SizedBox(height: 11),
  //         const Text(
  //           'Upload your reference design',
  //           style: TextStyle(
  //             color: colours.deepBurgundy,
  //             fontSize: 13,
  //             fontWeight: FontWeight.w700,
  //           ),
  //         ),
  //         const SizedBox(height: 5),
  //         const Text(
  //           'Add an image that shows the style or design you have in mind.',
  //           textAlign: TextAlign.center,
  //           style: TextStyle(color: colours.muted, fontSize: 11, height: 1.45),
  //         ),
  //         const SizedBox(height: 13),
  //         OutlinedButton.icon(
  //           onPressed: () => _showMessage('Reference image upload is not supported by the current enquiry API.'),
  //           icon: const Icon(Icons.add_photo_alternate_outlined, size: 17),
  //           label: const Text('Choose image'),
  //           style: OutlinedButton.styleFrom(
  //             foregroundColor: colours.burgundy,
  //             side: const BorderSide(color: colours.gold),
  //             shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(8)),
  //             textStyle:
  //                 const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
  //           ),
  //         ),
  //         const SizedBox(height: 5),
  //         const Text(
  //           'Image upload is not included in this API request',
  //           style: TextStyle(color: colours.muted, fontSize: 10),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 54,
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
