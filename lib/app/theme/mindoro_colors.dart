import 'package:flutter/material.dart';

/// Mindoro Design System — Colors & Gradients
///
/// Inspired by Linear, Arc Browser, Headspace, and Apple HIG.
abstract final class MindoroColors {
  // ── Dark Theme Backgrounds ──
  static const Color navy = Color(0xFF070B1A);
  static const Color navyLight = Color(0xFF0B1023);
  static const Color navySurface = Color(0xFF111631);
  static const Color navyCard = Color(0xFF151A30);
  static const Color navyCardHover = Color(0xFF1A2040);

  // ── Light Theme Backgrounds ──
  static const Color lightBg = Color(0xFFF8F9FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF0F2FF);

  // ── Neon Purple Theme Backgrounds ──
  static const Color neonBg = Color(0xFF0D0A2E);
  static const Color neonSurface = Color(0xFF150F40);
  static const Color neonCard = Color(0xFF1A1350);

  // ── Primary (Soft Indigo) ──
  static const Color indigo = Color(0xFFA5B4FC);
  static const Color indigoLight = Color(0xFFC7D2FE);
  static const Color indigoDark = Color(0xFF818CF8);
  static const Color indigoMuted = Color(0xFF6366F1);

  // ── Accent (Purple) ──
  static const Color purple = Color(0xFF8B5CF6);
  static const Color purpleLight = Color(0xFFA78BFA);
  static const Color purpleDark = Color(0xFF7C3AED);

  // ── Semantic ──
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFEF4444);

  // ── Text (Dark theme) ──
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // ── Text (Light theme) ──
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // ── Borders ──
  static const Color borderDark = Color(0xFF1E293B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderGlow = Color(0x40A5B4FC);

  // ── Glass ──
  static const Color glassDark = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x20FFFFFF);
  static const Color glassLight = Color(0x80FFFFFF);
  static const Color glassBorderLight = Color(0x30000000);

  // ── Gradients ──
  static const LinearGradient accentGradient = LinearGradient(
    colors: [purple, indigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradientVertical = LinearGradient(
    colors: [purple, indigo],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkBgGradient = LinearGradient(
    colors: [navy, navyLight],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glowGradient = LinearGradient(
    colors: [Color(0x30A5B4FC), Color(0x008B5CF6)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient neonGradient = LinearGradient(
    colors: [purpleDark, purple, indigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shadows ──
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get glowShadow => [
        BoxShadow(
          color: indigo.withValues(alpha: 0.2),
          blurRadius: 32,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get purpleGlowShadow => [
        BoxShadow(
          color: purple.withValues(alpha: 0.25),
          blurRadius: 32,
          offset: const Offset(0, 4),
        ),
      ];
}
