import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matv_app/app/constants/colors.constant.dart';

// Typography helpers matching cndroidPOS naming convention,
// tuned for crisp 10-foot hospitality TV legibility.

TextStyle kfTvBrandHeader(BuildContext context,
    {double scale = 1.0, Color? color}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: 16 * scale,
    fontWeight: FontWeight.w800,
    letterSpacing: 3.0 * scale,
    color: color ?? kcBrandGold,
  );
}

TextStyle kfTvTopMeta(BuildContext context,
    {double scale = 1.0, Color? color, FontWeight? fontWeight}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: 16 * scale,
    fontWeight: fontWeight ?? FontWeight.w600,
    color: color ?? kcTextPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

TextStyle kfTvHeroTitle(BuildContext context,
    {double scale = 1.0, Color? color}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: 54 * scale,
    fontWeight: FontWeight.w800,
    height: 1.08,
    letterSpacing: -1.0 * scale,
    color: color ?? kcTextPrimary,
  );
}

TextStyle kfTvHeroSubtitle(BuildContext context,
    {double scale = 1.0, Color? color}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: 22 * scale,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: color ?? kcTextSecondary,
  );
}

TextStyle kfTvTileTitle(BuildContext context,
    {double scale = 1.0, Color? color, bool focused = false}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: (focused ? 17.5 : 16.5) * scale,
    fontWeight: focused ? FontWeight.w800 : FontWeight.w700,
    letterSpacing: 0.1 * scale,
    color: color ?? kcWhite,
  );
}

TextStyle kfTvTileSubtitle(BuildContext context,
    {double scale = 1.0, Color? color}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: 12 * scale,
    fontWeight: FontWeight.w500,
    color: color ?? kcWhite.withValues(alpha: 0.85),
  );
}

TextStyle kfTvBannerText(BuildContext context,
    {double scale = 1.0, Color? color}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: 17 * scale,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: color ?? kcTextPrimary.withValues(alpha: 0.92),
  );
}

TextStyle kfTvCaption(BuildContext context,
    {double scale = 1.0, Color? color, FontWeight? fontWeight}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: 12.5 * scale,
    fontWeight: fontWeight ?? FontWeight.w500,
    color: color ?? kcTextMuted,
  );
}
