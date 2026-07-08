import 'package:flutter/material.dart';

/// Central design tokens for Ledger.
///
/// Every color, radius, and spacing value used in the app lives here so the
/// UI stays cohesive. Widgets should never hard-code hex values directly.
abstract final class AppColors {
  // Surfaces
  static const Color background = Color(0xFF0D0F12);
  static const Color surface = Color(0xFF1A1D23);
  static const Color surfaceRaised = Color(0xFF22262E);
  static const Color border = Color(0xFF2A2E37);

  // Accent — emerald/mint. Positive actions, balances, highlights.
  static const Color accent = Color(0xFF34D399);
  static const Color accentDim = Color(0x2634D399); // 15% for tinted fills
  static const Color onAccent = Color(0xFF06281B);

  // Semantic
  static const Color expense = Color(0xFFF87171);
  static const Color expenseDim = Color(0x26F87171);
  static const Color warning = Color(0xFFFBBF24);

  // Text
  static const Color textPrimary = Color(0xFFF4F5F7);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textTertiary = Color(0xFF6B7280);

  // Category palette — muted but distinct hues for chart segments and icons.
  static const Color catFood = Color(0xFFF59E0B);
  static const Color catTransport = Color(0xFF60A5FA);
  static const Color catBills = Color(0xFFA78BFA);
  static const Color catShopping = Color(0xFFF472B6);
  static const Color catEntertainment = Color(0xFF22D3EE);
  static const Color catHealth = Color(0xFF4ADE80);
  static const Color catSalary = Color(0xFF34D399);
  static const Color catOther = Color(0xFF9CA3AF);
}

/// Spacing scale (4px base grid).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Default horizontal screen padding.
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: lg);
}

/// Corner radii.
abstract final class AppRadius {
  static const double card = 16;
  static const double chip = 10;
  static const double sheet = 24;

  static final BorderRadius cardRadius = BorderRadius.circular(card);
  static final BorderRadius chipRadius = BorderRadius.circular(chip);
}
