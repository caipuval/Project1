import 'package:flutter/material.dart';
import 'device_size_adapter.dart';

/// Extension methods for easier responsive design
extension ResponsiveExtension on BuildContext {
  /// Get responsive width
  double rw(double width) => DeviceSizeAdapter.getScaledWidth(this, width);
  
  /// Get responsive height
  double rh(double height) => DeviceSizeAdapter.getScaledHeight(this, height);
  
  /// Get responsive size (uses smaller scale factor)
  double rs(double size) => DeviceSizeAdapter.getScaledSize(this, size);
  
  /// Get responsive font size
  double rf(double fontSize) => DeviceSizeAdapter.getResponsiveFontSize(this, fontSize);
  
  /// Get responsive spacing
  double rsp(double spacing) => DeviceSizeAdapter.getResponsiveSpacing(this, spacing);
  
  /// Get responsive radius
  double rr(double radius) => DeviceSizeAdapter.getResponsiveRadius(this, radius);
  
  /// Get responsive icon size
  double ri(double iconSize) => DeviceSizeAdapter.getResponsiveIconSize(this, iconSize);
  
  /// Get responsive padding
  EdgeInsets rp([double? all]) {
    if (all != null) {
      return EdgeInsets.all(DeviceSizeAdapter.getScaledSize(this, all));
    }
    return DeviceSizeAdapter.getResponsivePadding(this);
  }
  
  /// Get responsive horizontal padding
  EdgeInsets rhp([double? horizontal]) {
    if (horizontal != null) {
      return EdgeInsets.symmetric(horizontal: DeviceSizeAdapter.getScaledWidth(this, horizontal));
    }
    return DeviceSizeAdapter.getResponsiveHorizontalPadding(this);
  }
  
  /// Get responsive vertical padding
  EdgeInsets rvp([double? vertical]) {
    if (vertical != null) {
      return EdgeInsets.symmetric(vertical: DeviceSizeAdapter.getScaledHeight(this, vertical));
    }
    return DeviceSizeAdapter.getResponsiveVerticalPadding(this);
  }
  
  /// Get responsive symmetric padding
  EdgeInsets rspad({double? horizontal, double? vertical}) {
    return EdgeInsets.symmetric(
      horizontal: horizontal != null ? DeviceSizeAdapter.getScaledWidth(this, horizontal) : 0,
      vertical: vertical != null ? DeviceSizeAdapter.getScaledHeight(this, vertical) : 0,
    );
  }
  
  /// Check if device is tablet or larger
  bool get isTablet => DeviceSizeAdapter.isTablet(this);
  
  /// Check if device is desktop or larger
  bool get isDesktop => DeviceSizeAdapter.isDesktop(this);
  
  /// Check if device is mobile
  bool get isMobile => DeviceSizeAdapter.isMobile(this);
}

/// Helper widget for responsive SizedBox
class ResponsiveSizedBox extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget? child;
  
  const ResponsiveSizedBox({
    Key? key,
    this.width,
    this.height,
    this.child,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width != null ? DeviceSizeAdapter.getScaledWidth(context, width!) : null,
      height: height != null ? DeviceSizeAdapter.getScaledHeight(context, height!) : null,
      child: child,
    );
  }
}
