
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/login_controller.dart';
import '../Homepage/homepage.dart';
import '../aboutUs/about_us.dart';
import '../bulkOrders/bulk_order_page.dart';
import '../cart/cart_screen.dart';
import '../contactUs/contact_us_page.dart';
import '../shop/shop_page.dart';
import '../wishlist/wishlist_page.dart';
import '../widgets/appbar.dart';
import 'otp_verification_page.dart';
import 'forgot_reset_password_page.dart';

class ChristZoneLoginPage extends StatefulWidget {
  const ChristZoneLoginPage({
    super.key,
    this.returnToPreviousPage = false,
  });

  final bool returnToPreviousPage;

  @override
  State<ChristZoneLoginPage> createState() =>
      _ChristZoneLoginPageState();
}

class _ChristZoneLoginPageState extends State<ChristZoneLoginPage>
    with SingleTickerProviderStateMixin {

  // Text controllers
  final _usernameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  String? _backendFieldError(String field) {
    final errors = LoginController.instance.registrationFieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.join('\\n');
  }

  void _clearBackendFieldError(String field) {
    if (!LoginController.instance.registrationFieldErrors.containsKey(field)) {
      return;
    }
    setState(() {
      LoginController.instance.registrationFieldErrors.remove(field);
    });
  }

  void _clearAllBackendFieldErrors() {
    LoginController.instance.registrationFieldErrors.clear();
  }

  late final AnimationController _backgroundController;

  // Screen states
  bool _isRegister = false;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  static const _goldLight = Color(0xFFE8D2A5);
  static const _softCream = Color(0xFFFFFCF8);

  @override
  void initState() {
    super.initState();

    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _usernameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // NAVIGATION
  // --------------------------------------------------

  void _openHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneHomePage(),
      ),
      (route) => false,
    );
  }

  void _openShop() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ShopPage(),
      ),
    );
  }

  void _openBulkOrders() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneBulkOrdersPage(),
      ),
    );
  }

  void _openAboutUs() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneAboutUsPage(),
      ),
    );
  }

  void _openContactUs() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChristZoneContactUsPage(),
      ),
    );
  }

  void _openWishlist() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const WishlistPage(),
      ),
    );
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CartScreen(),
      ),
    );
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ForgotResetPasswordPage(),
      ),
    );
  }

Future<void> _login() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _isSubmitting = true;
  });

  try {
    final success = await LoginController.instance.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
if (success) {
  if (widget.returnToPreviousPage) {
    Navigator.of(context).pop(true);
  } else {
    _showMessage('Login successful.', success: true);
    _openHome();
  }
} else {
  _showMessage(
    LoginController.instance.errorMessage ??
        'Login failed. Please try again.',
  );
}}
   catch (e) {
    debugPrint('Login Page Error: $e');

    if (mounted) {
      _showMessage('Unable to login. Please try again.');
    }
  } finally {
    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
  }
}

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    _clearAllBackendFieldErrors();

    setState(() {
      _isSubmitting = true;
    });

    try {
      final success = await LoginController.instance.register(
        username: _usernameController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        mobile: _mobileController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
      );

      if (!mounted) return;

      if (success) {
        final email = _emailController.text.trim();

        final verified = await Navigator.push<bool>(
          context,
          MaterialPageRoute<bool>(
            builder: (_) => OtpVerificationPage(email: email),
          ),
        );

        if (!mounted) return;

        if (verified == true) {
          setState(() {
            _isRegister = false;
            _passwordController.clear();
            _confirmPasswordController.clear();
            _obscurePassword = true;
            _obscureConfirmPassword = true;
          });

          _formKey.currentState?.reset();
          _showMessage('Email verified successfully. Please login.', success: true);
        }
      } else {
        final fieldErrors =
            LoginController.instance.registrationFieldErrors;

        if (fieldErrors.isEmpty) {
          _showMessage(
            LoginController.instance.errorMessage ??
                'Registration failed. Please try again.',
          );
        } else {
          setState(() {});
        }
      }
    } catch (e) {
      debugPrint('Registration Page Error: $e');

      if (mounted) {
        final fieldErrors =
            LoginController.instance.registrationFieldErrors;

        if (fieldErrors.isEmpty) {
          _showMessage(
            LoginController.instance.errorMessage ??
                'Unable to register. Please try again.',
          );
        } else {
          setState(() {});
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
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
      body: Column(
        children: [
          ChristZoneAppBar(
            activePage: 'Login',
            onHomeTap: _openHome,
            onShopTap: _openShop,
            onBulkOrdersTap: _openBulkOrders,
            onAboutUsTap: _openAboutUs,
            onContactUsTap: _openContactUs,
            onWishlistTap: _openWishlist,
            onCartTap: _openCart,
            onSearchSubmitted: (value) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ShopPage(
                    initialSearch: value,
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              child: _buildLoginHero(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginHero() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMobile = width < 760;

        return AnimatedBuilder(
          animation: _backgroundController,
          builder: (context, child) {
            final t = _backgroundController.value;

            return Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                minHeight: 690,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF210B16),
                    Color(0xFF421426),
                    Color(0xFF682B43),
                    Color(0xFF2D101E),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: -110 + (t * 32),
                    top: 30 + (t * 42),
                    child: _glowCircle(
                      300,
                      colours.gold.withOpacity(.12),
                    ),
                  ),

                  Positioned(
                    right: -90 + (t * -24),
                    bottom: -100 + (t * 28),
                    child: _glowCircle(
                      360,
                      const Color(0xFFE6B7C7).withOpacity(.10),
                    ),
                  ),

                  Positioned(
                    right: isMobile ? 18 : 90,
                    top: 55 + (t * 14),
                    child: Icon(
                      Icons.auto_awesome,
                      color: _goldLight.withOpacity(.72),
                      size: isMobile ? 22 : 34,
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile
                          ? 20
                          : 7.5 * width / 100,
                      vertical: isMobile ? 38 : 72,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 1120,
                        ),
                        child: isMobile
                            ? Column(
                                children: [
                                  _buildWelcomeCopy(
                                    compact: true,
                                  ),
                                  const SizedBox(height: 28),
                                  _buildLoginCard(),
                                ],
                              )
                            : Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: 11,
                                    child: _buildWelcomeCopy(
                                      compact: false,
                                    ),
                                  ),
                                  const SizedBox(width: 55),
                                  Expanded(
                                    flex: 9,
                                    child: _buildLoginCard(),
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
      },
    );
  }
  Widget _glowCircle(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildWelcomeCopy({
    required bool compact,
  }) {
    return Column(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: _goldLight.withOpacity(.55),
            ),
            borderRadius: BorderRadius.circular(30),
            color: Colors.white.withOpacity(.045),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome,
                color: _goldLight,
                size: 13,
              ),
              SizedBox(width: 8),
              Text(
                'FAITH • STYLE • PURPOSE',
                style: TextStyle(
                  color: _goldLight,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        Text(
          _isRegister ? 'JOIN CHRIST ZONE' : 'WELCOME BACK',
          textAlign: compact
              ? TextAlign.center
              : TextAlign.left,
          style: const TextStyle(
            color: _goldLight,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 3.5,
          ),
        ),

        const SizedBox(height: 14),

        Text(
          _isRegister
              ? 'Your faith.\nYour style.\nYour CHRIST ZONE.'
              : 'Your faith.\nYour style.\nYour CHRIST ZONE.',
          textAlign: compact
              ? TextAlign.center
              : TextAlign.left,
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 34 : 48,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
        ),

        const SizedBox(height: 20),

        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 430,
          ),
          child: Text(
            _isRegister
                ? 'Create your account and discover meaningful pieces, '
                    'save your favourites and explore CHRIST ZONE.'
                : 'Sign in with your email to discover meaningful pieces, '
                    'save your favourites and keep your orders close.',
            textAlign: compact
                ? TextAlign.center
                : TextAlign.left,
            style: const TextStyle(
              color: Color(0xFFEADDE2),
              fontSize: 14,
              height: 1.9,
            ),
          ),
        ),

        const SizedBox(height: 32),

        if (!compact)
          const Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: _goldLight,
                size: 18,
              ),
              SizedBox(width: 10),
              Text(
                'A simple and secure account experience',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ],
          ),
      ],
    );
  }
  Widget _buildLoginCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        30,
        34,
        30,
        30,
      ),
      decoration: BoxDecoration(
        color: _softCream,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _goldLight.withOpacity(.75),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.22),
            blurRadius: 45,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ICON
            Center(
              child: Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      colours.gold,
                      Color(0xFFEAD8B6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  _isRegister
                      ? Icons.person_add_alt_1
                      : Icons.lock_outline_rounded,
                  color: colours.deepBurgundy,
                  size: 27,
                ),
              ),
            ),

            const SizedBox(height: 20),
            Center(
              child: Text(
                _isRegister
                    ? 'Create Your Account'
                    : 'Sign in to your account',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: colours.deepBurgundy,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.4,
                ),
              ),
            ),

            const SizedBox(height: 9),

            Center(
              child: Text(
                _isRegister
                    ? 'Join CHRIST ZONE and discover our collection.'
                    : 'Welcome back! Please enter your login details.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: colours.muted,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // USERNAME FIELD - REQUIRED
            if (_isRegister) ...[
              _fieldLabel('USERNAME'),
              const SizedBox(height: 9),

              TextFormField(
                controller: _usernameController,
                forceErrorText: _isRegister ? _backendFieldError('username') : null,
                onChanged: (_) => _clearBackendFieldError('username'),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a username.';
                  }

                  if (value.trim().length < 3) {
                    return 'Username must contain at least 3 characters.';
                  }

                  return null;
                },
                decoration: _inputDecoration(
                  hint: 'Enter your username',
                  icon: Icons.person_outline,
                ),
              ),

              const SizedBox(height: 20),

              // FIRST NAME - OPTIONAL
              _fieldLabel('FIRST NAME (OPTIONAL)'),
              const SizedBox(height: 9),

              TextFormField(
                controller: _firstNameController,
                forceErrorText: _isRegister ? _backendFieldError('first_name') : null,
                onChanged: (_) => _clearBackendFieldError('first_name'),
                keyboardType: TextInputType.name,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                ],
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  hint: 'Enter your first name',
                  icon: Icons.badge_outlined,
                ),
              ),

              const SizedBox(height: 20),

              // LAST NAME - OPTIONAL
              _fieldLabel('LAST NAME (OPTIONAL)'),
              const SizedBox(height: 9),

              TextFormField(
                controller: _lastNameController,
                forceErrorText: _isRegister ? _backendFieldError('last_name') : null,
                onChanged: (_) => _clearBackendFieldError('last_name'),
                keyboardType: TextInputType.name,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                ],
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  hint: 'Enter your last name',
                  icon: Icons.badge_outlined,
                ),
              ),

              const SizedBox(height: 20),
            ],

            // EMAIL FIELD
            _fieldLabel('EMAIL ADDRESS'),
            const SizedBox(height: 9),

            TextFormField(
              controller: _emailController,
              forceErrorText: _isRegister ? _backendFieldError('email') : null,
              onChanged: (_) => _clearBackendFieldError('email'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Please enter your email address.';
                }

                if (!RegExp(
                  r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*\.[A-Za-z]{2,4}$",
                ).hasMatch(email)) {
                  return 'Enter a valid email address.';
                }

                return null;
              },
              decoration: _inputDecoration(
                hint: 'you@example.com',
                icon: Icons.email_outlined,
              ),
            ),

            if (_isRegister) ...[
              const SizedBox(height: 20),

              _fieldLabel('MOBILE NUMBER'),
              const SizedBox(height: 9),

              TextFormField(
                controller: _mobileController,
                forceErrorText: _isRegister
                    ? _backendFieldError('mobile')
                    : null,
                onChanged: (_) => _clearBackendFieldError('mobile'),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                maxLength: 10,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final mobile = value?.trim() ?? '';

                  if (mobile.isEmpty) {
                    return 'Please enter your mobile number.';
                  }

                  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(mobile)) {
                    return 'Enter a valid 10-digit mobile number.';
                  }

                  return null;
                },
                decoration: _inputDecoration(
                  hint: 'Enter your mobile number',
                  icon: Icons.phone_android,
                ).copyWith(
                  counterText: '',
                ),
              ),
            ],

            const SizedBox(height: 20),

            // PASSWORD FIELD
            _fieldLabel('PASSWORD'),
            const SizedBox(height: 9),

            TextFormField(
              controller: _passwordController,
              forceErrorText: _isRegister ? _backendFieldError('password') : null,
              onChanged: (_) => _clearBackendFieldError('password'),
              obscureText: _obscurePassword,
              textInputAction: _isRegister
                  ? TextInputAction.next
                  : TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password.';
                }

                if (_isRegister && value.length < 8) {
                  return 'Password must contain at least 8 characters.';
                }

                return null;
              },
              decoration: _inputDecoration(
                hint: _isRegister ? 'At least 8 characters' : 'Enter your password',
                icon: Icons.lock_outline_rounded,
              ).copyWith(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: colours.burgundy,
                  ),
                ),
              ),
            ),

            // CONFIRM PASSWORD - REGISTER ONLY
            if (_isRegister) ...[
              const SizedBox(height: 20),

              _fieldLabel('CONFIRM PASSWORD'),
              const SizedBox(height: 9),

              TextFormField(
                controller: _confirmPasswordController,
                forceErrorText: _isRegister ? _backendFieldError('confirm_password') : null,
                onChanged: (_) => _clearBackendFieldError('confirm_password'),
                obscureText: _obscureConfirmPassword,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password.';
                  }

                  if (value != _passwordController.text) {
                    return 'Passwords do not match.';
                  }

                  return null;
                },
                decoration: _inputDecoration(
                  hint: 'Re-enter the same password to confirm',
                  icon: Icons.lock_outline_rounded,
                ).copyWith(
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword =
                            !_obscureConfirmPassword;
                      });
                    },
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: colours.burgundy,
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 28),

            // SUBMIT BUTTON
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : (_isRegister ? _register : _login),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colours.burgundy,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: colours.muted,
                  elevation: 4,
                  shadowColor: colours.burgundy.withOpacity(.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 21,
                        height: 21,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isRegister
                            ? 'CREATE ACCOUNT'
                            : 'LOGIN',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
              ),
            ),

            if (!_isRegister) ...[
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isSubmitting ? null : _openForgotPassword,
                  style: TextButton.styleFrom(
                    foregroundColor: colours.burgundy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            const Row(
              children: [
                Expanded(
                  child: Divider(
                    color: Color(0xFFE9DED5),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'SECURE ACCOUNT',
                    style: TextStyle(
                      color: colours.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    color: Color(0xFFE9DED5),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // SWITCH BETWEEN LOGIN AND REGISTER
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    _isRegister
                        ? 'Already have an account?'
                        : "Don't have an account?",
                    style: const TextStyle(
                      color: colours.muted,
                      fontSize: 11,
                    ),
                  ),
                ),

                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          setState(() {
                            _isRegister = !_isRegister;

                            _passwordController.clear();
                            _confirmPasswordController.clear();

                            _obscurePassword = true;
                            _obscureConfirmPassword = true;
                          });

                          _formKey.currentState?.reset();
                        },
                  child: Text(
                    _isRegister ? 'Login' : 'Register',
                    style: const TextStyle(
                      color: colours.burgundy,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: colours.gold,
                  size: 15,
                ),
                SizedBox(width: 7),
                Flexible(
                  child: Text(
                    'Your account details are protected.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colours.muted,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: colours.burgundy,
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.3,
      ),
    );
  }
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFAA9DA0),
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: colours.burgundy,
        size: 19,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 17,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: Color(0xFFE7DCD3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: colours.gold,
          width: 1.5,
        ),
      ),
      errorMaxLines: 3,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.4,
        ),
      ),
    );
  }
}
