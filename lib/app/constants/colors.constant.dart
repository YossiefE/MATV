import 'package:flutter/material.dart';

// Ras Hotel · Harar — Smart Guest TV Brand Palette
// Supports Light Theme (default) and Dark Theme, derived from Presentation Round 1.pptx.

/// Dark hospitality navy canvas
const kcTvBgDeep = Color(0xFF060B1E);
const kcTvBgCanvas = Color(0xFF0B122E);
const kcTvBgSurface = Color(0xFF141D3F);
const kcTvBgElevated = Color(0xFF1B264F);
const kcTvBgGlass = Color(0xCC131C3E);

/// Light hospitality pearl-slate canvas (Default Theme)
const kcLightBgDeep = Color(0xFFECEFF6);
const kcLightBgCanvas = Color(0xFFF6F8FC);
const kcLightBgSurface = Color(0xFFFFFFFF);
const kcLightBgElevated = Color(0xFFFFFFFF);
const kcLightTextPrimary = Color(0xFF0F172A);
const kcLightTextSecondary = Color(0xFF475569);
const kcLightTextMuted = Color(0xFF64748B);
const kcLightBorderSubtle = Color(0x1A0F172A);
const kcLightFocusBorder = Color(0xFF0F172A);

/// Primary brand accents (aligned with presentation color code)
const kcBrandGold = Color(0xFFF5A623); // TV signal / Live TV / Brand header
const kcBrandGoldDark = Color(0xFFB46900); // High-contrast gold for light bg
const kcBrandGoldLight = Color(0xFFFFC14D);
const kcBrandTeal = Color(0xFF008E86); // IP network / Hotel guide / Messages
const kcBrandTealLight = Color(0xFF14B8A6);
const kcBrandPurple = Color(0xFF7342DB); // Hotel data (CNET) / Restaurant / Room service
const kcBrandPurpleLight = Color(0xFF8B5CF6);
const kcBrandSlate = Color(0xFF607085); // My bill / neutral utility
const kcBrandSlateLight = Color(0xFF7B8CA3);

/// Functional colors
const kcAlertRed = Color(0xFFE53935);
const kcOnlineGreen = Color(0xFF16A34A);
const kcWhite = Colors.white;
const kcTextPrimary = Color(0xFFF8FAFC);
const kcTextSecondary = Color(0xFFCBD5E1);
const kcTextMuted = Color(0xFF94A3B8);
const kcBorderSubtle = Color(0x28FFFFFF);
const kcBorderFocus = Color(0xFFFFFFFF);
const kcDarkIconOnGold = Color(0xFF111827);

/// Theme-aware helpers (cndroidPOS convention)
bool isDarkTheme(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color kcPrimary(BuildContext context) => Theme.of(context).colorScheme.primary;
Color kcOnPrimary(BuildContext context) =>
    Theme.of(context).colorScheme.onPrimary;
Color kcBackground(BuildContext context) =>
    Theme.of(context).colorScheme.surface;
Color kcOnBackground(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;

Color kcBgDeep(BuildContext context) =>
    isDarkTheme(context) ? kcTvBgDeep : kcLightBgDeep;

Color kcBgCanvas(BuildContext context) =>
    isDarkTheme(context) ? kcTvBgCanvas : kcLightBgCanvas;

Color kcBgSurface(BuildContext context) =>
    isDarkTheme(context) ? kcTvBgSurface : kcLightBgSurface;

Color kcSurfaceElevated(BuildContext context) =>
    isDarkTheme(context) ? kcTvBgElevated : kcLightBgElevated;

Color kcFgPrimary(BuildContext context) =>
    isDarkTheme(context) ? kcTextPrimary : kcLightTextPrimary;

Color kcFgSecondary(BuildContext context) =>
    isDarkTheme(context) ? kcTextSecondary : kcLightTextSecondary;

Color kcFgMuted(BuildContext context) =>
    isDarkTheme(context) ? kcTextMuted : kcLightTextMuted;

Color kcStrokeSubtle(BuildContext context) =>
    isDarkTheme(context) ? kcBorderSubtle : kcLightBorderSubtle;

Color kcFocusRing(BuildContext context) =>
    isDarkTheme(context) ? kcBorderFocus : kcLightFocusBorder;

Color kcBrandHeaderColor(BuildContext context) =>
    isDarkTheme(context) ? kcBrandGold : kcBrandGoldDark;

Color kcDivider(BuildContext context) => isDarkTheme(context)
    ? kcWhite.withValues(alpha: 0.12)
    : kcLightTextPrimary.withValues(alpha: 0.10);
