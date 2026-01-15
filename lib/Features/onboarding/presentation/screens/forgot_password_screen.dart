import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fitness_app/services/auth_service.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/reset.dart';
import 'package:fitness_app/core/utils/device_size_adapter.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/signin.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  final AuthService _auth = AuthServiceFactory.getAuthService();
  bool _isValidEmail = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateEmail);
  }

  @override
  void dispose() {
    _emailController.removeListener(_validateEmail);
    _emailController.dispose();
    super.dispose();
  }

  void _validateEmail() {
    final email = _emailController.text.trim();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    setState(() {
      _isValidEmail = emailRegex.hasMatch(email);
    });
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();

    if (!_isValidEmail) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _auth.sendPasswordResetEmail(email);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResetScreen(email: email),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildResponsiveFormContainer({required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxWidth: DeviceSizeAdapter.getScaledWidth(context, 342),
          ),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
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
        child: SafeArea(
          child: Column(
            children: [
              // Header section
              _buildHeader(),

              // Scrollable form content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: DeviceSizeAdapter.getScaledWidth(context, 24),
                  ),
                  child: _buildResponsiveFormContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                            height: DeviceSizeAdapter.getResponsiveSpacing(
                                context, 60)),

                        // Email input
                        _buildEmailInput(),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom button section - pinned to bottom
              _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: DeviceSizeAdapter.getScaledPadding(
              context, EdgeInsets.symmetric(horizontal: 24)),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: DeviceSizeAdapter.getResponsiveIconSize(context, 24),
                ),
                onPressed: () {
                  debugPrint("BACK BUTTON PRESSED in ForgotPasswordScreen");
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignInScreen(),
                    ),
                  );
                },
              ),
              SizedBox(
                  width: DeviceSizeAdapter.getResponsiveSpacing(context, 16)),
              Expanded(
                child: Padding(
                  padding: DeviceSizeAdapter.getScaledPadding(
                      context, EdgeInsets.only(right: 40)),
                  child: LinearProgressIndicator(
                    value: 1 / 13,
                    minHeight: DeviceSizeAdapter.getScaledSize(context, 2),
                    backgroundColor: const Color(0xFFE5E5EA),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 21.2)),
        Padding(
          padding: DeviceSizeAdapter.getScaledPadding(
              context, EdgeInsets.symmetric(horizontal: 24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Forgot your password?',
                style: TextStyle(
                  fontSize:
                      DeviceSizeAdapter.getResponsiveFontSize(context, 34),
                  fontWeight: FontWeight.w700,
                  height: 1.21,
                  fontFamily: '.SF Pro Display',
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(
                  height: DeviceSizeAdapter.getResponsiveSpacing(context, 12)),
              Text(
                "No worries! Enter your email to recover access.",
                style: TextStyle(
                  fontSize:
                      DeviceSizeAdapter.getResponsiveFontSize(context, 17),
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
    );
  }

  Widget _buildEmailInput() {
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: DeviceSizeAdapter.getScaledSize(context, 4),
          child: Container(
            height: DeviceSizeAdapter.getScaledSize(context, 1),
            color: Colors.grey[300],
          ),
        ),
        SizedBox(
          height: DeviceSizeAdapter.getScaledHeight(context, 24),
          child: Transform.translate(
            offset: Offset(0, -DeviceSizeAdapter.getScaledSize(context, 8)),
            child: TextField(
              cursorColor: Colors.black,
              cursorWidth: 1.2,
              showCursor: true,
              style: TextStyle(
                fontSize:
                    DeviceSizeAdapter.getResponsiveFontSize(context, 13.6),
                fontFamily: '.SF Pro Display',
                color: Colors.black,
              ),
              decoration: InputDecoration(
                hintText: 'Email',
                hintStyle: TextStyle(
                  color: Colors.grey[600]!.withValues(alpha: 0.7),
                  fontSize:
                      DeviceSizeAdapter.getResponsiveFontSize(context, 13.6),
                  fontFamily: '.SF Pro Display',
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              controller: _emailController,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.only(
        left: DeviceSizeAdapter.getScaledWidth(context, 24),
        right: DeviceSizeAdapter.getScaledWidth(context, 24),
        top: DeviceSizeAdapter.getScaledHeight(context, 16),
        bottom: DeviceSizeAdapter.getScaledHeight(context, 16),
      ),
      child: Container(
        height: DeviceSizeAdapter.getScaledHeight(context, 56),
        decoration: BoxDecoration(
          color: _isValidEmail
              ? Colors.black
              : Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(
              DeviceSizeAdapter.getResponsiveRadius(context, 28)),
        ),
        child: TextButton(
          onPressed: (_isLoading || !_isValidEmail) ? null : _resetPassword,
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                  DeviceSizeAdapter.getResponsiveRadius(context, 28)),
            ),
          ),
          child: _isLoading
              ? SizedBox(
                  height: DeviceSizeAdapter.getScaledSize(context, 20),
                  width: DeviceSizeAdapter.getScaledSize(context, 20),
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Text(
                  'Reset Password',
                  style: TextStyle(
                    fontSize:
                        DeviceSizeAdapter.getResponsiveFontSize(context, 17),
                    fontWeight: FontWeight.w500,
                    fontFamily: '.SF Pro Display',
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
