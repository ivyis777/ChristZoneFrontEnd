
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/storage/colours.dart';
import '../../../data/controllers/login_controller.dart';

class OtpVerificationPage extends StatefulWidget {
  final String email;

  const OtpVerificationPage({
    super.key,
    required this.email,
  });

  @override
  State<OtpVerificationPage> createState() =>
      _OtpVerificationPageState();
}

class _OtpVerificationPageState
    extends State<OtpVerificationPage> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Timer? _timer;
  int _remainingSeconds = 60;

  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();

    setState(() {
      _remainingSeconds = 60;
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_remainingSeconds <= 1) {
          timer.cancel();

          if (mounted) {
            setState(() {
              _remainingSeconds = 0;
            });
          }
        } else {
          setState(() {
            _remainingSeconds--;
          });
        }
      },
    );
  }

  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isVerifying = true;
    });

    final success = await LoginController.instance.verifyOtp(
      email: widget.email,
      otp: _otpController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      _isVerifying = false;
    });

    if (success) {
      _timer?.cancel();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email verified successfully.'),
          backgroundColor: colours.deepBurgundy,
        ),
      );

      Navigator.of(context).pop(true);
    } else {
      _showMessage(
        LoginController.instance.errorMessage ??
            'Invalid OTP. Please try again.',
      );
    }
  }

  Future<void> _resendOtp() async {
    if (_remainingSeconds > 0 || _isResending) return;

    setState(() {
      _isResending = true;
    });

    final success = await LoginController.instance.resendOtp(
      email: widget.email,
    );

    if (!mounted) return;

    setState(() {
      _isResending = false;
    });

    if (success) {
      _otpController.clear();
      _startTimer();
      _showMessage('A new OTP has been sent to your email.');
    } else {
      _showMessage(
        LoginController.instance.errorMessage ??
            'Unable to resend OTP. Please try again.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: colours.deepBurgundy,
          behavior: SnackBarBehavior.floating,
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
        elevation: 0,
        title: const Text(
          'Email Verification',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Card(
              color: Colors.white,
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: colours.gold.withOpacity(.5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.mark_email_read_outlined,
                        color: colours.gold,
                        size: 58,
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Verify Your Email',
                        style: TextStyle(
                          color: colours.deepBurgundy,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'We have sent a 6-digit verification code to:',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colours.muted,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        widget.email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: colours.burgundy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 28),

                      TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          letterSpacing: 12,
                          fontWeight: FontWeight.bold,
                          color: colours.deepBurgundy,
                        ),
                        decoration: InputDecoration(
                          hintText: '------',
                          counterText: '',
                          filled: true,
                          fillColor: colours.cream,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: colours.gold,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: colours.burgundy,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter the OTP.';
                          }

                          if (!RegExp(r'^\d{6}$').hasMatch(value)) {
                            return 'Enter a valid 6-digit OTP.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed:
                              _isVerifying ? null : _verifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colours.burgundy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: _isVerifying
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'VERIFY EMAIL',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (_remainingSeconds > 0)
                        Text(
                          'Resend OTP in $_remainingSeconds seconds',
                          style: const TextStyle(
                            color: colours.muted,
                            fontSize: 12,
                          ),
                        )
                      else
                        TextButton(
                          onPressed:
                              _isResending ? null : _resendOtp,
                          child: _isResending
                              ? const CircularProgressIndicator()
                              : const Text(
                                  'Resend OTP',
                                  style: TextStyle(
                                    color: colours.burgundy,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
