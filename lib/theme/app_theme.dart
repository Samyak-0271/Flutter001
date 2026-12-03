import 'package:flutter/material.dart';

/// Centralized design tokens and shared widgets for the ChatBox messaging UI.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFEEF1F7);
  static const Color border = Color(0xFFE5E9F2);

  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF6366F1);
  static const Color accent = Color(0xFF7C3AED);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color online = Color(0xFF10B981);
  static const Color danger = Color(0xFFEF4444);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

/// Circular contact avatar with an optional online presence dot and Hero tag.
class UserAvatar extends StatelessWidget {
  final String image;
  final double radius;
  final bool isOnline;
  final bool showBorderRing;
  final String? heroTag;

  const UserAvatar({
    super.key,
    required this.image,
    this.radius = 26,
    this.isOnline = false,
    this.showBorderRing = false,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    Widget avatar = Container(
      padding: showBorderRing ? const EdgeInsets.all(2.2) : EdgeInsets.zero,
      decoration: showBorderRing
          ? const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient,
            )
          : null,
      child: Container(
        padding: showBorderRing ? const EdgeInsets.all(2) : EdgeInsets.zero,
        decoration: showBorderRing
            ? const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
              )
            : null,
        child: CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.surfaceMuted,
          backgroundImage: AssetImage(image),
        ),
      ),
    );

    if (heroTag != null) {
      avatar = Hero(tag: heroTag!, child: avatar);
    }

    if (!isOnline) {
      return avatar;
    }

    final dotSize = (radius * 0.48).clamp(11.0, 15.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              color: AppColors.online,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface, width: 2.2),
            ),
          ),
        ),
      ],
    );
  }
}
