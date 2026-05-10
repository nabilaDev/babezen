import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PlatformConfig {
  static bool get isWeb => kIsWeb;
  static bool get isMobile => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
  static bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  static bool get isDesktop => !kIsWeb && (defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.linux);
  
  // Responsive breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
  
  // Get current screen type
  static ScreenType getScreenType(double width) {
    if (width < mobileBreakpoint) {
      return ScreenType.mobile;
    } else if (width < tabletBreakpoint) {
      return ScreenType.tablet;
    } else {
      return ScreenType.desktop;
    }
  }
  
  // Platform-specific configurations
  static EdgeInsets get defaultPadding {
    if (isWeb) {
      return const EdgeInsets.all(24);
    } else if (isMobile) {
      return const EdgeInsets.all(16);
    } else {
      return const EdgeInsets.all(32);
    }
  }
  
  static double get defaultBorderRadius {
    if (isWeb) {
      return 12;
    } else if (isMobile) {
      return 16;
    } else {
      return 20;
    }
  }
  
  static double get defaultIconSize {
    if (isWeb) {
      return 20;
    } else if (isMobile) {
      return 24;
    } else {
      return 28;
    }
  }
  
  // Platform-specific colors
  static Color get primaryColor {
    if (isAndroid) {
      return const Color(0xFF3B82F6); // Material Blue
    } else if (isIOS) {
      return const Color(0xFF007AFF); // iOS Blue
    } else {
      return const Color(0xFF4A4A4A); // Custom
    }
  }
  
  // Platform-specific animations
  static Duration get defaultAnimationDuration {
    if (isWeb) {
      return const Duration(milliseconds: 200);
    } else {
      return const Duration(milliseconds: 300);
    }
  }
}

enum ScreenType {
  mobile,
  tablet,
  desktop,
}

// Platform-specific widgets
class PlatformWidget extends StatelessWidget {
  final Widget android;
  final Widget ios;
  final Widget web;
  final Widget? fallback;
  
  const PlatformWidget({
    super.key,
    required this.android,
    required this.ios,
    required this.web,
    this.fallback,
  });
  
  @override
  Widget build(BuildContext context) {
    if (PlatformConfig.isWeb) {
      return web;
    } else if (PlatformConfig.isAndroid) {
      return android;
    } else if (PlatformConfig.isIOS) {
      return ios;
    } else {
      return fallback ?? android;
    }
  }
}
