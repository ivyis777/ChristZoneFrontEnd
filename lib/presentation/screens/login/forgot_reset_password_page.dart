import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/login_controller.dart';

class ForgotResetPasswordPage extends StatefulWidget {
  const ForgotResetPasswordPage({super.key});

  @override
  State<ForgotResetPasswordPage> createState() =>
      _ForgotResetPasswordPageState();
}

class _ForgotResetPasswordPageState extends State<ForgotResetPasswordPage> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Timer? _timer;
  bool _otpStep = false;
  bool _isSendingOtp = false;
  bool _isResendingOtp = false;
  bool _isResettingPassword = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  int _remainingSeconds = 0;

  String get _email => _emailController.text.trim();

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _remainingSeconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _sendOtp() async {
    if (!_emailFormKey.currentState!.validate()) return;

    setState(() => _isSendingOtp = true);
    final success = await LoginController.instance.forgotPassword(
      email: _email,
    );
    if (!mounted) return;

    setState(() => _isSendingOtp = false);
    if (success) {
      setState(() => _otpStep = true);
      _startResendTimer();
      _showMessage(
        'If the account exists, a password reset OTP will be sent to your email.',
        success: true,
      );
    } else {
      _showMessage(
        LoginController.instance.errorMessage ??
            'Unable to request an OTP. Please try again.',
      );
    }
  }

  Future<void> _resendOtp() async {
    if (_remainingSeconds > 0 || _isResendingOtp || _isResettingPassword) {
      return;
    }

    setState(() => _isResendingOtp = true);
    final success = await LoginController.instance.forgotPassword(
      email: _email,
    );
    if (!mounted) return;

    setState(() => _isResendingOtp = false);
    if (success) {
      _otpController.clear();
      _startResendTimer();
      _showMessage(
        'If the account exists, a new password reset OTP will be sent.',
        success: true,
      );
    } else {
      _showMessage(
        LoginController.instance.errorMessage ??
            'Unable to resend OTP. Please try again.',
      );
    }
  }

  Future<void> _resetPassword() async {
    if (!_resetFormKey.currentState!.validate()) return;

    setState(() => _isResettingPassword = true);
    final success = await LoginController.instance.resetPassword(
      email: _email,
      otp: _otpController.text.trim(),
      newPassword: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
    if (!mounted) return;

    setState(() => _isResettingPassword = false);
    if (success) {
      _timer?.cancel();
      _showMessage(
        'Password reset successfully. Please log in.',
        success: true,
      );
      Navigator.of(context).pop(true);
    } else {
      _showMessage(
        LoginController.instance.errorMessage ??
            'Unable to reset password. Please try again.',
      );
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

  InputDecoration _decoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: colours.burgundy),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: colours.cream,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE7DCD3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: colours.gold, width: 1.5),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 51,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colours.burgundy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: colours.muted,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
      ),
    );
  }

  Widget _buildEmailForm() {
    return Form(
      key: _emailFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_reset_rounded, size: 58, color: colours.gold),
          const SizedBox(height: 18),
          const Text(
            'Reset your password',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: colours.deepBurgundy,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Enter the email address linked to your CHRIST ZONE account. We will send a 6-digit reset code if the account exists.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colours.muted, height: 1.5),
          ),
          const SizedBox(height: 26),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            decoration: _decoration(
              label: 'Email address',
              icon: Icons.email_outlined,
            ),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return 'Please enter your email address.';
              if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                return 'Enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          _primaryButton(
            label: 'SEND RESET OTP',
            isLoading: _isSendingOtp,
            onPressed: _sendOtp,
          ),
        ],
      ),
    );
  }

  Widget _buildResetForm() {
    return Form(
      key: _resetFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 56,
            color: colours.gold,
          ),
          const SizedBox(height: 16),
          const Text(
            'Create a new password',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: colours.deepBurgundy,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Enter the 6-digit OTP sent to:',
            textAlign: TextAlign.center,
            style: TextStyle(color: colours.muted),
          ),
          const SizedBox(height: 5),
          Text(
            _email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: colours.burgundy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              letterSpacing: 10,
              fontWeight: FontWeight.bold,
              color: colours.deepBurgundy,
            ),
            decoration: _decoration(
              label: '6-digit OTP',
              icon: Icons.password_outlined,
            ).copyWith(counterText: ''),
            validator: (value) {
              if (value == null || !RegExp(r'^\d{6}$').hasMatch(value.trim())) {
                return 'Enter a valid 6-digit OTP.';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: _decoration(
              label: 'New password',
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                onPressed: () => setState(
                  () => _obscurePassword = !_obscurePassword,
                ),
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Enter your new password.';
              }
              if (value.length < 8) {
                return 'Password must contain at least 8 characters.';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            decoration: _decoration(
              label: 'Confirm new password',
              icon: Icons.lock_reset,
              suffixIcon: IconButton(
                onPressed: () => setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword,
                ),
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Confirm your new password.';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match.';
              }
              return null;
            },
          ),
          const SizedBox(height: 22),
          _primaryButton(
            label: 'RESET PASSWORD',
            isLoading: _isResettingPassword,
            onPressed: _resetPassword,
          ),
          const SizedBox(height: 14),
          if (_remainingSeconds > 0)
            Text(
              'Resend OTP in $_remainingSeconds seconds',
              style: const TextStyle(color: colours.muted, fontSize: 12),
            )
          else
            TextButton(
              onPressed: _isResendingOtp || _isResettingPassword
                  ? null
                  : _resendOtp,
              child: _isResendingOtp
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Resend OTP',
                      style: TextStyle(
                        color: colours.burgundy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          TextButton(
            onPressed: _isResettingPassword
                ? null
                : () {
                    _timer?.cancel();
                    setState(() {
                      _otpStep = false;
                      _remainingSeconds = 0;
                    });
                  },
            child: const Text(
              'Change email address',
              style: TextStyle(color: colours.burgundy),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colours.cream,
      appBar: AppBar(
        backgroundColor: colours.deepBurgundy,
        foregroundColor: colours.gold,
        title: Text(_otpStep ? 'Reset Password' : 'Forgot Password'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              color: Colors.white,
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: colours.gold.withOpacity(.55)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _otpStep
                      ? _buildResetForm()
                      : _buildEmailForm(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
