import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/signin.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/questions/gender_screen.dart';
import 'package:fitness_app/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/sign_screen.dart';
import 'package:fitness_app/core/utils/device_size_adapter.dart';

class ResetScreen extends StatefulWidget {
  final String email;

  const ResetScreen({
    super.key,
    required this.email,
  });

  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final AuthService _auth = AuthServiceFactory.getAuthService();
  bool _isVerified = false;
  bool _isChecking = false;
  bool _showErrorMessage = false;
  Timer? _timer;
  int _resendCountdown = 30;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    // Store the email in the mock service when the screen loads
    _initializeUser();
    // Start countdown immediately
    _resendCountdown = 30;
    _startResendCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startResendCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          _countdownTimer?.cancel();
        }
      });
    });
  }

  void _resetResendCountdown() {
    setState(() {
      _resendCountdown = 30;
    });
    _countdownTimer?.cancel();
    _startResendCountdown();
  }

  Future<void> _resendResetEmail() async {
    try {
      setState(() {
        _isChecking = true;
      });

      // Send password reset email
      await _auth.sendPasswordResetEmail(widget.email);
      _resetResendCountdown();

      // No SnackBar notification to avoid unwanted popups
    } catch (e) {
      debugPrint('Failed to resend: ${e.toString()}');
      // No SnackBar notification to avoid unwanted popups
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _initializeUser() async {
    // If we're using the mock service, make sure the email is registered
    if (AuthServiceFactory.useMockAuth) {
      final mockAuth = _auth as MockAuthService;
      await mockAuth.ensureUserExists(widget.email);
    }
  }

  Future<void> _verifyAndProceed() async {
    setState(() {
      _isChecking = true;
      _showErrorMessage = false;
    });

    try {
      // For testing purposes in mock mode, force verification and proceed
      if (AuthServiceFactory.useMockAuth) {
        debugPrint('TEST MODE: Forcing verification and proceeding');

        // Force the email to be verified in the mock service
        final mockAuth = _auth as MockAuthService;
        await mockAuth.forceVerifyEmail(widget.email);

        // Navigate to sign in screen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const SignInScreen(),
            ),
          );
        }
      } else {
        // In real mode, check if the password reset was completed
        // This would typically involve checking if the user has set a new password

        // Navigate to sign in screen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const SignInScreen(),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error during verification: ${e.toString()}');
      if (mounted) {
        setState(() {
          _showErrorMessage = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if we're using the mock service
    final bool isTestMode = AuthServiceFactory.useMockAuth;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background gradient (matching sign_screen)
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Colors.grey[100]!.withValues(alpha: 0.9),
                ],
              ),
            ),
          ),

          // Header content - updated to match sign_screen.dart
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.07)),
                Padding(
                  padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(horizontal: 24)),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back,
                            color: Colors.black, size: DeviceSizeAdapter.getResponsiveIconSize(context, 24)),
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignInScreen(),
                          ),
                        ),
                      ),
                      SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 16)),
                      Expanded(
                        child: Padding(
                          padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.only(right: 40)),
                          child: LinearProgressIndicator(
                            value: 1 / 13,
                            minHeight: DeviceSizeAdapter.getScaledSize(context, 2),
                            backgroundColor: const Color(0xFFE5E5EA),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 21.2)),
                Padding(
                  padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(horizontal: 24)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Password Reset',
                        style: TextStyle(
                          fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 34),
                          fontWeight: FontWeight.w700,
                          height: 1.21,
                          fontFamily: '.SF Pro Display',
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 12)),
                      Text(
                        'Check your email & reset your password.',
                        style: TextStyle(
                          fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 17),
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                          fontFamily: '.SF Pro Display',
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Content area with centered white card
          Positioned(
            top: DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.07) + 
                 DeviceSizeAdapter.getResponsiveSpacing(context, 21.2) + 
                 DeviceSizeAdapter.getResponsiveSpacing(context, 12) +
                 DeviceSizeAdapter.getResponsiveFontSize(context, 34) * 1.21 +
                 DeviceSizeAdapter.getResponsiveSpacing(context, 12) +
                 DeviceSizeAdapter.getResponsiveFontSize(context, 17) * 1.3,
            left: 0,
            right: 0,
            bottom: DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.148887) +
                    DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.0689) +
                    DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.06),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Verification card - centered vertically
                    Container(
                      width: DeviceSizeAdapter.getScaledWidth(context, MediaQuery.of(context).size.width * 0.8),
                      margin: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(vertical: 24)),
                      padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(vertical: 20, horizontal: 24)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 24)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            spreadRadius: 0,
                            blurRadius: DeviceSizeAdapter.getScaledSize(context, 12),
                            offset: Offset(0, DeviceSizeAdapter.getScaledSize(context, 4)),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "We've sent an email to:",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 17),
                              fontWeight: FontWeight.w400,
                              fontFamily: '.SF Pro Display',
                              color: const Color(0xFF666666),
                            ),
                          ),
                          SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 5.4)),
                          Text(
                            widget.email,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 17),
                              fontWeight: FontWeight.bold,
                              fontFamily: '.SF Pro Display',
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 20)),
                          Image.asset(
                            'assets/images/email.png',
                            width: DeviceSizeAdapter.getScaledSize(context, 70),
                            height: DeviceSizeAdapter.getScaledSize(context, 70),
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 20)),
                          Text(
                            "Didn't get the email?",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 17),
                              fontWeight: FontWeight.w400,
                              fontFamily: '.SF Pro Display',
                              color: const Color(0xFF666666),
                            ),
                          ),
                          SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 5.4)),
                          TextButton(
                            onPressed:
                                _resendCountdown == 0 ? _resendResetEmail : null,
                            style: ButtonStyle(
                              padding: WidgetStateProperty.all(EdgeInsets.zero),
                              minimumSize: WidgetStateProperty.all(Size.zero),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              splashFactory: NoSplash.splashFactory,
                              overlayColor:
                                  WidgetStateProperty.all(Colors.transparent),
                              foregroundColor:
                                  WidgetStateProperty.resolveWith<Color>(
                                      (states) {
                                return _resendCountdown == 0
                                    ? Colors.black
                                    : const Color(0xFF666666);
                              }),
                            ),
                            child: _isChecking
                                ? SizedBox(
                                    height: DeviceSizeAdapter.getScaledSize(context, 15),
                                    width: DeviceSizeAdapter.getScaledSize(context, 15),
                                    child: CircularProgressIndicator(
                                      strokeWidth: DeviceSizeAdapter.getScaledSize(context, 2),
                                      color: Colors.black,
                                    ),
                                  )
                                : Text(
                                    _resendCountdown > 0
                                        ? "Resend in ${_resendCountdown}s"
                                        : "Resend",
                                    style: TextStyle(
                                      fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 17),
                                      fontWeight: FontWeight.bold,
                                      fontFamily: '.SF Pro Display',
                                      color: _resendCountdown == 0
                                          ? Colors.black
                                          : const Color(0xFF666666),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Error message
                    Visibility(
                      visible: _showErrorMessage,
                      child: Padding(
                        padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(horizontal: 24)),
                        child: Text(
                          'Please check your inbox for the password reset link.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFFFF6565),
                            fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 15),
                            fontWeight: FontWeight.w500,
                            fontFamily: '.SF Pro Display',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // White box at bottom - OUTSIDE of SafeArea
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.148887),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),

          // Next button - OUTSIDE of SafeArea
          Positioned(
            left: DeviceSizeAdapter.getScaledWidth(context, 24),
            right: DeviceSizeAdapter.getScaledWidth(context, 24),
            bottom: DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.06),
            child: Container(
              width: double.infinity,
              height: DeviceSizeAdapter.getScaledHeight(context, MediaQuery.of(context).size.height * 0.0689),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 28)),
              ),
              child: TextButton(
                onPressed: _isChecking
                    ? null
                    : () {
                        _verifyAndProceed();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 28)),
                  ),
                  minimumSize: Size(double.infinity, DeviceSizeAdapter.getScaledHeight(context, 56)),
                ),
                child: _isChecking
                    ? SizedBox(
                        width: DeviceSizeAdapter.getScaledSize(context, 24),
                        height: DeviceSizeAdapter.getScaledSize(context, 24),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: DeviceSizeAdapter.getScaledSize(context, 2),
                        ),
                      )
                    : Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 17),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
