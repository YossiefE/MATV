import 'package:flutter/material.dart';

// Ras Hotel · Harar — Smart Guest TV Brand Palette
// Derived from Presentation Round 1.pptx (Slide 1 & Slide 11)

/// Deep hospitality navy canvas
const kcTvBgDeep = Color(0xFF060B1E);
const kcTvBgCanvas = Color(0xFF0B122E);
const kcTvBgSurface = Color(0xFF141D3F);
const kcTvBgElevated = Color(0xFF1B264F);
const kcTvBgGlass = Color(0xCC131C3E);

/// Primary brand accents (aligned with presentation color code)
const kcBrandGold = Color(0xFFF5A623); // TV signal / Live TV / Brand header
const kcBrandGoldLight = Color(0xFFFFC14D);
const kcBrandTeal = Color(0xFF008E86); // IP network / Hotel guide / Messages
const kcBrandTealLight = Color(0xFF14B8A6);
const kcBrandPurple = Color(0xFF7342DB); // Hotel data (CNET) / Restaurant / Room service
const kcBrandPurpleLight = Color(0xFF8B5CF6);
const kcBrandSlate = Color(0xFF607085); // My bill / neutral utility
const kcBrandSlateLight = Color(0xFF7B8CA3);

/// Functional colors
const kcAlertRed = Color(0xFFE53935);
const kcOnlineGreen = Color(0xFF22C55E);
const kcWhite = Colors.white;
const kcTextPrimary = Color(0xFFF8FAFC);
const kcTextSecondary = Color(0xFFCBD5E1);
const kcTextMuted = Color(0xFF94A3B8);
const kcBorderSubtle = Color(0x28FFFFFF);
const kcBorderFocus = Color(0xFFFFFFFF);
const kcDarkIconOnGold = Color(0xFF111827);

/// Theme-aware helpers (cndroidPOS convention)
Color kcPrimary(BuildContext context) => Theme.of(context).colorScheme.primary;
Color kcOnPrimary(BuildContext context) =>
    Theme.of(context).colorScheme.onPrimary;
Color kcBackground(BuildContext context) =>
    Theme.of(context).colorScheme.surface;
Color kcOnBackground(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;
Color kcSurfaceElevated(BuildContext context) => kcTvBgElevated;
Color kcDivider(BuildContext context) => kcWhite.withValues(alpha: 0.12);
