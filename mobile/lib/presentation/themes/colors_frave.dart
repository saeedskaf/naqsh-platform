import 'package:flutter/material.dart';

/// Modern color palette for Naqsh Al-Ibtikar
/// Theme: Organic Modernism - Sophisticated greens with warm neutrals
class ColorsFrave {
  // Primary Colors - Modern Green Palette
  static const Color primaryColor = Color(0xFF2D5F4F); // Deep Forest Green
  static const Color primaryLight = Color(0xFF4A8B76); // Sage Green
  static const Color primaryDark = Color(0xFF1A3D32); // Dark Emerald

  // Secondary Colors - Warm Neutrals
  static const Color secondaryColor = Color(0xFFF5F0E8); // Warm Cream
  static const Color secondaryLight = Color(0xFFFFFBF5); // Soft Ivory
  static const Color secondaryDark = Color(0xFFE8DCC8); // Warm Beige

  // Accent Colors
  static const Color accentGreen = Color(0xFF7FB89A); // Soft Mint
  static const Color accentGold = Color(0xFFD4AF7A); // Warm Gold
  static const Color accentCoral = Color(0xFFE89C8A); // Soft Coral

  // Functional Colors
  static const Color backgroundColor = Color(0xFFFAFAFA); // Off White
  static const Color surfaceColor = Color(0xFFFFFFFF); // Pure White
  static const Color cardColor = Color(0xFFFFFFFF); // Pure White

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A); // Near Black
  static const Color textSecondary = Color(0xFF6B6B6B); // Medium Gray
  static const Color textTertiary = Color(0xFF9E9E9E); // Light Gray
  static const Color textOnPrimary = Color(0xFFFFFFFF); // White

  // Service Category Colors (Modern, Vibrant)
  static const Color jobsColor = Color(0xFF5B7C99); // Steel Blue
  static const Color trainingColor = Color(0xFFB47EB3); // Soft Purple
  static const Color eventsColor = Color(0xFFE8956F); // Coral Orange
  static const Color articlesColor = Color(0xFF6B9FAE); // Teal Blue
  static const Color volunteerColor = Color(0xFF8FB996); // Fresh Green
  static const Color adsColor = Color(0xFFD4879C); // Rose Pink

  // Shadows & Overlays
  static Color shadowLight = const Color(0xFF2D5F4F).withOpacity(0.08);
  static Color shadowMedium = const Color(0xFF2D5F4F).withOpacity(0.12);
  static Color shadowDark = const Color(0xFF2D5F4F).withOpacity(0.2);
  static Color overlay = const Color(0xFF000000).withOpacity(0.4);

  // Gradients
  static LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryColor, primaryLight],
  );

  static LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [secondaryLight, backgroundColor],
  );

  static LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceColor, secondaryLight.withOpacity(0.5)],
  );

  // Service Gradients
  static LinearGradient serviceGradient(Color color) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
    );
  }
}
