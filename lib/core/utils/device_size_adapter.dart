import 'package:flutter/material.dart';

/// A utility class that provides methods to adapt UI elements to maintain
/// consistent layouts across different device sizes.
class DeviceSizeAdapter {
  // iPhone 13 dimensions (reference device)
  static const double referenceWidth = 390.0;
  static const double referenceHeight = 844.0;

  /// Returns a fixed height that maintains the same proportions as on iPhone 13
  static double getScaledHeight(BuildContext context, double height) {
    final screenHeight = MediaQuery.of(context).size.height;
    return height * (screenHeight / referenceHeight);
  }

  /// Returns a fixed width that maintains the same proportions as on iPhone 13
  static double getScaledWidth(BuildContext context, double width) {
    final screenWidth = MediaQuery.of(context).size.width;
    return width * (screenWidth / referenceWidth);
  }

  /// Returns a fixed size that maintains the same proportions as on iPhone 13
  static double getScaledSize(BuildContext context, double size) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Use the smaller scale factor to ensure the UI fits on the screen
    final widthScale = screenWidth / referenceWidth;
    final heightScale = screenHeight / referenceHeight;
    final scale = widthScale < heightScale ? widthScale : heightScale;

    return size * scale;
  }

  /// Returns a fixed padding that maintains the same proportions as on iPhone 13
  static EdgeInsets getScaledPadding(BuildContext context, EdgeInsets padding) {
    return EdgeInsets.only(
      left: getScaledWidth(context, padding.left),
      top: getScaledHeight(context, padding.top),
      right: getScaledWidth(context, padding.right),
      bottom: getScaledHeight(context, padding.bottom),
    );
  }

  /// Returns a fixed position that maintains the same proportions as on iPhone 13
  static double getScaledPositionY(BuildContext context, double position) {
    return getScaledHeight(context, position);
  }

  /// Returns a fixed position that maintains the same proportions as on iPhone 13
  static double getScaledPositionX(BuildContext context, double position) {
    return getScaledWidth(context, position);
  }

  /// Returns a MediaQuery that uses the reference device size
  static MediaQueryData getFixedMediaQuery(BuildContext context) {
    return MediaQuery.of(context).copyWith(
      size: const Size(referenceWidth, referenceHeight),
    );
  }

  /// Returns responsive padding based on screen width
  /// Uses 16px on mobile, scales up on larger screens
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final basePadding = width < 600 ? 16.0 : (width < 1200 ? 24.0 : 32.0);
    return EdgeInsets.symmetric(
      horizontal: getScaledWidth(context, basePadding),
      vertical: getScaledHeight(context, basePadding),
    );
  }

  /// Returns responsive horizontal padding
  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final basePadding = width < 600 ? 16.0 : (width < 1200 ? 24.0 : 32.0);
    return EdgeInsets.symmetric(
      horizontal: getScaledWidth(context, basePadding),
    );
  }

  /// Returns responsive vertical padding
  static EdgeInsets getResponsiveVerticalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final basePadding = width < 600 ? 16.0 : (width < 1200 ? 24.0 : 32.0);
    return EdgeInsets.symmetric(
      vertical: getScaledHeight(context, basePadding),
    );
  }

  /// Returns responsive font size
  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    final scale = width < 600 ? 1.0 : (width < 1200 ? 1.1 : 1.2);
    return getScaledSize(context, baseSize * scale);
  }

  /// Returns responsive spacing (for SizedBox height/width)
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    return getScaledSize(context, baseSpacing);
  }

  /// Returns responsive border radius
  static double getResponsiveRadius(BuildContext context, double baseRadius) {
    return getScaledSize(context, baseRadius);
  }

  /// Returns responsive icon size
  static double getResponsiveIconSize(BuildContext context, double baseSize) {
    return getScaledSize(context, baseSize);
  }

  /// Returns the scale factor for the current device
  static double getScaleFactor(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final widthScale = screenWidth / referenceWidth;
    final heightScale = screenHeight / referenceHeight;
    return widthScale < heightScale ? widthScale : heightScale;
  }

  /// Returns true if the device is a tablet or larger
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600;
  }

  /// Returns true if the device is a desktop or larger
  static bool isDesktop(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 1200;
  }

  /// Returns true if the device is mobile
  static bool isMobile(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width < 600;
  }
}
