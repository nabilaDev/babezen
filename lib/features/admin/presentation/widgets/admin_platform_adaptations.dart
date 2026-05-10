import 'package:flutter/material.dart';
import '../../../../core/config/platform_config.dart';

class AdminPlatformAdaptations {
  static Widget buildAppBar({
    required String title,
    required List<Widget> actions,
    required bool isArabic,
  }) {
    if (PlatformConfig.isWeb) {
      return AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        actions: actions,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E293B), Color(0xFF334155)],
            ),
          ),
        ),
      );
    } else {
      return AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        actions: actions,
        centerTitle: PlatformConfig.isIOS,
      );
    }
  }
  
  static Widget buildTabBar({
    required TabController controller,
    required List<Tab> tabs,
  }) {
    if (PlatformConfig.isWeb) {
      return PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TabBar(
            controller: controller,
            isScrollable: true,
            indicator: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            labelColor: const Color(0xFF3B82F6),
            unselectedLabelColor: const Color(0xFF64748B),
            tabs: tabs,
          ),
        ),
      );
    } else {
      return TabBar(
        controller: controller,
        isScrollable: true,
        labelColor: const Color(0xFF3B82F6),
        unselectedLabelColor: const Color(0xFF64748B),
        indicatorColor: const Color(0xFF3B82F6),
        tabs: tabs,
      );
    }
  }
  
  static Widget buildCard({
    required Widget child,
    EdgeInsets? padding,
    Color? backgroundColor,
  }) {
    return Container(
      padding: padding ?? PlatformConfig.defaultPadding,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(PlatformConfig.defaultBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: PlatformConfig.isWeb ? 10 : 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
  
  static Widget buildButton({
    required String text,
    required VoidCallback onPressed,
    Color? backgroundColor,
    Color? textColor,
    IconData? icon,
  }) {
    if (PlatformConfig.isWeb) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon != null ? Icon(icon) : const SizedBox.shrink(),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? const Color(0xFF3B82F6),
          foregroundColor: textColor ?? Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    } else {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? const Color(0xFF3B82F6),
          foregroundColor: textColor ?? Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PlatformConfig.defaultBorderRadius),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon),
              const SizedBox(width: 8),
            ],
            Text(text),
          ],
        ),
      );
    }
  }
  
  static Widget buildInputField({
    required String label,
    required TextEditingController controller,
    IconData? prefixIcon,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformConfig.defaultBorderRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PlatformConfig.defaultBorderRadius),
          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
        ),
      ),
    );
  }
}
