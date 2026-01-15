import 'package:flutter/material.dart';
import 'package:fitness_app/Features/onboarding_screen.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/signin.dart';
import 'package:fitness_app/Features/onboarding/presentation/screens/verification_screen.dart';
import 'package:fitness_app/services/auth_service.dart';
import 'package:fitness_app/core/utils/device_size_adapter.dart';

class SignScreen extends StatefulWidget {
  const SignScreen({super.key});

  @override
  State<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends State<SignScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;
  final AuthService _auth = AuthServiceFactory.getAuthService();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateInputs);
    _passwordController.addListener(_validateInputs);
  }

  void _validateInputs() {
    setState(() {
      // Validation logic if needed
    });
  }

  @override
  void dispose() {
    _emailController.removeListener(_validateInputs);
    _passwordController.removeListener(_validateInputs);
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.isEmpty
        ? "test@example.com"
        : _emailController.text.trim();

    final password = _passwordController.text.isEmpty
        ? "password123"
        : _passwordController.text.trim();

    try {
      final emailExists = await _auth.checkIfEmailExists(email);

      if (emailExists) {
        try {
          await _auth.signInWithEmailAndPassword(email, password);
          await _auth.sendEmailVerification();
          debugPrint('Verification email sent to existing user: $email');
        } catch (signInError) {
          debugPrint('Could not sign in to resend: $signInError');
        }

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => VerificationScreen(email: email),
            ),
          );
        }
      } else {
        await _auth.createUserWithEmailAndPassword(email, password);
        await _auth.sendEmailVerification();
        debugPrint('Account created and verification email sent to: $email');

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => VerificationScreen(email: email),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error during sign up: ${e.toString()}');
    } finally {
      if (mounted) {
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
    final screenHeight = MediaQuery.of(context).size.height;

    return Theme(
      data: Theme.of(context).copyWith(
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: Colors.grey.withValues(alpha: 0.3),
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Background gradient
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

            // Form content - wrap in SingleChildScrollView for scrollability
            Positioned.fill(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Space for header
                    SizedBox(height: screenHeight * 0.322),

                    // Form elements container
                    _buildResponsiveFormContainer(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              DeviceSizeAdapter.getScaledWidth(context, 24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Email input
                            _buildEmailInput(),
                            SizedBox(
                                height: DeviceSizeAdapter.getResponsiveSpacing(
                                    context, 16)),

                            // Password input
                            _buildPasswordInput(),
                            SizedBox(
                                height: DeviceSizeAdapter.getResponsiveSpacing(
                                    context, 24)),

                            // OR divider
                            Padding(
                              padding: DeviceSizeAdapter.getScaledPadding(
                                  context,
                                  EdgeInsets.symmetric(vertical: 19.2)),
                              child: Text(
                                'OR',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize:
                                      DeviceSizeAdapter.getResponsiveFontSize(
                                          context, 15.3),
                                  fontWeight: FontWeight.w700,
                                  fontFamily: '.SF Pro Display',
                                ),
                              ),
                            ),

                            // Social login buttons
                            _buildSocialButton(
                              'Continue with Google',
                              'assets/images/google.png',
                              () {},
                            ),
                            SizedBox(
                                height: DeviceSizeAdapter.getResponsiveSpacing(
                                    context, 12)),
                            _buildSocialButton(
                              'Continue with Apple',
                              'assets/images/apple.png',
                              () {},
                            ),
                            SizedBox(
                                height: DeviceSizeAdapter.getResponsiveSpacing(
                                    context, 12)),
                            _buildSocialButton(
                              'Continue with Facebook',
                              'assets/images/facebook.png',
                              () {},
                            ),
                            SizedBox(
                                height: DeviceSizeAdapter.getResponsiveSpacing(
                                    context, 26)),

                            // Already have an account text
                            Center(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const SignInScreen(),
                                    ),
                                  );
                                },
                                child: RichText(
                                  text: TextSpan(
                                    text: "Already have an account? ",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: DeviceSizeAdapter
                                          .getResponsiveFontSize(context, 13.6),
                                      fontFamily: '.SF Pro Display',
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Login',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: DeviceSizeAdapter
                                              .getResponsiveFontSize(
                                                  context, 13.6),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // SizedBox to create space below the text
                            SizedBox(height: screenHeight * 0.05),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // White box at bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: screenHeight * 0.148887,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ),

            // Sign Up button
            Positioned(
              left: 24,
              right: 24,
              bottom: screenHeight * 0.06,
              child: Container(
                width: double.infinity,
                height: screenHeight * 0.0689,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: TextButton(
                  onPressed: _isLoading ? null : _signUp,
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: DeviceSizeAdapter.getScaledSize(context, 20),
                          width: DeviceSizeAdapter.getScaledSize(context, 20),
                          child: const CircularProgressIndicator(
                              color: Colors.white),
                        )
                      : Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: DeviceSizeAdapter.getResponsiveFontSize(
                                context, 17),
                            fontWeight: FontWeight.w500,
                            fontFamily: '.SF Pro Display',
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),

            // Terms of service text with bold terms
            Positioned(
              left: 24,
              right: 24,
              bottom: screenHeight * 0.032,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: DeviceSizeAdapter.getResponsiveFontSize(
                            context, 11),
                        color: Colors.grey[600],
                        fontFamily: '.SF Pro Display',
                      ),
                      children: const [
                        TextSpan(text: 'By signing up, you agree to our '),
                        TextSpan(
                          text: 'Terms of Service',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Header content - moved to be the last item in the Stack to ensure it's on top
            _buildHeaderPositioned(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderPositioned() {
    final screenHeight = MediaQuery.of(context).size.height;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: screenHeight * 0.07),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: DeviceSizeAdapter.getScaledWidth(context, 24),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Colors.black,
                    size: DeviceSizeAdapter.getResponsiveIconSize(context, 24),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OnboardingScreen(),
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
          SizedBox(
              height: DeviceSizeAdapter.getResponsiveSpacing(context, 21.2)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: DeviceSizeAdapter.getScaledWidth(context, 24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign Up',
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
                    height:
                        DeviceSizeAdapter.getResponsiveSpacing(context, 12)),
                Text(
                  "Let's customize Fitly for your goals!",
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
      ),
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

  Widget _buildPasswordInput() {
    return Stack(
      children: [
        // Password field container
        Column(
          children: [
            Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: DeviceSizeAdapter.getScaledSize(context, 1),
                    color: Colors.grey[300],
                  ),
                ),
                SizedBox(
                  height: DeviceSizeAdapter.getScaledHeight(context, 24),
                  child: Transform.translate(
                    offset:
                        Offset(0, -DeviceSizeAdapter.getScaledSize(context, 8)),
                    child: TextField(
                      cursorColor: Colors.black,
                      cursorWidth: 1.2,
                      showCursor: true,
                      style: TextStyle(
                        fontSize: DeviceSizeAdapter.getResponsiveFontSize(
                            context, 13.6),
                        fontFamily: '.SF Pro Display',
                        color: Colors.black,
                      ),
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: TextStyle(
                          color: Colors.grey[600]!.withValues(alpha: 0.7),
                          fontSize: DeviceSizeAdapter.getResponsiveFontSize(
                              context, 13.6),
                          fontFamily: '.SF Pro Display',
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        suffixIcon: Transform.translate(
                          offset: Offset(
                              0, DeviceSizeAdapter.getScaledSize(context, 1)),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.black.withValues(alpha: 0.7),
                              size: DeviceSizeAdapter.getResponsiveIconSize(
                                  context, 17),
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                          ),
                        ),
                      ),
                      controller: _passwordController,
                    ),
                  ),
                ),
              ],
            ),
            // Fixed space after password field
            SizedBox(
                height: DeviceSizeAdapter.getResponsiveSpacing(context, 24)),
          ],
        ),

        // Password strength indicator overlaid
        if (_passwordController.text.isNotEmpty)
          Positioned(
            left: 0,
            top: DeviceSizeAdapter.getScaledHeight(
                context, 24), // Position it right below the password field
            child: Container(
              padding: DeviceSizeAdapter.getScaledPadding(
                  context, EdgeInsets.only(top: 4)),
              child: _buildPasswordStrengthIndicator(),
            ),
          ),
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    final password = _passwordController.text;
    final length = password.length;

    String strengthText;
    Color strengthColor;

    if (length < 6) {
      strengthText = 'Too short';
      strengthColor = const Color(0xFFFF3B30);
    } else if (length >= 12) {
      strengthText = 'Very strong';
      strengthColor = const Color(0xFF00522E);
    } else if (length >= 10) {
      strengthText = 'Strong';
      strengthColor = const Color(0xFF4CAF50);
    } else if (length >= 8) {
      strengthText = 'Okay';
      strengthColor = const Color(0xFFFFD60A);
    } else {
      strengthText = 'Weak';
      strengthColor = const Color(0xFFFF9500);
    }

    return Text(
      strengthText,
      style: TextStyle(
        color: strengthColor,
        fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 12),
        fontWeight: FontWeight.w500,
        fontFamily: '.SF Pro Display',
      ),
    );
  }

  Widget _buildSocialButton(
      String text, String iconPath, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: DeviceSizeAdapter.getScaledHeight(context, 48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
            DeviceSizeAdapter.getResponsiveRadius(context, 20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            spreadRadius: 0,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: TextButton(
        onPressed: onPressed,
        style: ButtonStyle(
          padding: WidgetStateProperty.all(EdgeInsets.zero),
          backgroundColor: WidgetStateProperty.all(Colors.white),
          foregroundColor: WidgetStateProperty.all(Colors.black),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                  DeviceSizeAdapter.getResponsiveRadius(context, 20)),
            ),
          ),
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<MaterialState> states) {
              if (states.contains(MaterialState.pressed)) {
                return Colors.grey.withValues(alpha: 0.2);
              }
              if (states.contains(MaterialState.hovered)) {
                return Colors.grey.withValues(alpha: 0.1);
              }
              return null;
            },
          ),
        ),
        child: Padding(
          padding: DeviceSizeAdapter.getScaledPadding(
              context, EdgeInsets.only(left: 50, right: 24)),
          child: Row(
            children: [
              SizedBox(
                width: DeviceSizeAdapter.getResponsiveIconSize(context, 24),
                child: Image.asset(iconPath,
                    height:
                        DeviceSizeAdapter.getResponsiveIconSize(context, 24)),
              ),
              SizedBox(
                  width: DeviceSizeAdapter.getResponsiveSpacing(context, 17)),
              Expanded(
                child: Container(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    text,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: DeviceSizeAdapter.getResponsiveFontSize(
                          context, 13.5),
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
    );
  }
}
