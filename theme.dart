import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens ported 1:1 from the React app's CSS.
class AppColors {
  static const bg = Color(0xFF0A0D1F);
  static const text = Color(0xFFEDF0FF);
  static const teal = Color(0xFF2DD4A8);
  static const tealDark = Color(0xFF1FA88A);
  static const gold = Color(0xFFF5B942);
  static const goldDark = Color(0xFFE09A1B);
  static const violet = Color(0xFF8B7CF6);
  static const violetDark = Color(0xFF5B4BD4);
  static const rose = Color(0xFFFF6B8A);
  static const blue = Color(0xFF5EC8F2);
  static const orange = Color(0xFFFF8A5C);
  static const urduText = Color(0xFFC9BEFF);
  static const glowBlueBlob = Color(0xFF23306B);
  static const glowGreenBlob = Color(0xFF1B3B34);
}

class AppText {
  static TextStyle display({
    double size = 20,
    FontWeight weight = FontWeight.w800,
    Color color = AppColors.text,
    double? letterSpacing,
  }) =>
      GoogleFonts.sora(
          fontSize: size,
          fontWeight: weight,
          color: color,
          letterSpacing: letterSpacing);

  static TextStyle body({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.text,
    double height = 1.6,
  }) =>
      GoogleFonts.inter(
          fontSize: size, fontWeight: weight, color: color, height: height);

  static TextStyle urdu({
    double size = 18,
    Color color = AppColors.urduText,
    FontWeight weight = FontWeight.w400,
  }) =>
      GoogleFonts.notoNastaliqUrdu(
          fontSize: size, color: color, height: 2.0, fontWeight: weight);

  static TextStyle label({Color color = AppColors.text, double size = 11}) =>
      GoogleFonts.inter(
          fontSize: size,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.8,
          color: color);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      brightness: Brightness.dark,
    ).copyWith(surface: AppColors.bg),
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
  );
}

/// Background with the two radial glow blobs from the CSS gradients.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg,
      child: Stack(
        children: [
          Positioned(
              top: -160, right: -120, child: _glow(AppColors.glowBlueBlob, 440)),
          Positioned(
              bottom: -160,
              left: -140,
              child: _glow(AppColors.glowGreenBlob, 400)),
          child,
        ],
      ),
    );
  }

  Widget _glow(Color c, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient:
              RadialGradient(colors: [c.withOpacity(0.55), c.withOpacity(0.0)]),
        ),
      );
}

/// Glassmorphism card (ports .glass / .glass-soft / .glow).
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool soft;
  final bool glow;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.soft = false,
    this.glow = false,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(soft ? 16 : 24);
    return Container(
      decoration: glow
          ? BoxDecoration(borderRadius: radius, boxShadow: [
              BoxShadow(
                  color: AppColors.teal.withOpacity(0.12),
                  blurRadius: 60,
                  spreadRadius: 2),
              const BoxShadow(
                  color: Colors.black45, blurRadius: 50, offset: Offset(0, 20)),
            ])
          : null,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(soft ? 0.035 : 0.055),
              borderRadius: radius,
              border: Border.all(
                  color:
                      borderColor ?? Colors.white.withOpacity(soft ? 0.08 : 0.12)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
