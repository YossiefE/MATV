import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/app/constants/icons.constant.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';

/// Top bar featuring:
/// - Dynamic authenticated company name & city (hides city dot when city is empty)
/// - Theme & Language pills with animated TV D-pad/hover focus rings
/// - Exact live device time only (non-clickable, no static toggle)
/// - Logout button
class TvHeaderWidget extends StatelessWidget {
  final String companyName;
  final String companyCity;
  final String roomLabel;
  final String timeLabel;
  final bool isGatewayOnline;
  final String languageCode;
  final bool isDark;
  final bool isThemeFocused;
  final bool isLanguageFocused;
  final double scale;
  final VoidCallback onCycleLanguage;
  final VoidCallback onToggleTheme;
  final VoidCallback? onHoverTheme;
  final VoidCallback? onHoverLanguage;
  final VoidCallback? onLogout;

  const TvHeaderWidget({
    super.key,
    required this.companyName,
    required this.companyCity,
    required this.roomLabel,
    required this.timeLabel,
    required this.isGatewayOnline,
    required this.languageCode,
    required this.isDark,
    required this.isThemeFocused,
    required this.isLanguageFocused,
    required this.scale,
    required this.onCycleLanguage,
    required this.onToggleTheme,
    this.onHoverTheme,
    this.onHoverLanguage,
    this.onLogout,
  });

  String _formatBrandHeader() {
    final name = companyName.trim();
    final city = companyCity.trim();
    if (name.isEmpty) {
      return 'hotel_brand_header'.tr();
    }
    if (city.isEmpty) {
      return name.toUpperCase();
    }
    return '${name.toUpperCase()}  ·  ${city.toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final pillBg = isDark
        ? kcTvBgSurface.withValues(alpha: 0.72)
        : kcLightBgSurface.withValues(alpha: 0.90);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Dynamic Authenticated Company Brand Identity
        Container(
          width: 4 * scale,
          height: 22 * scale,
          decoration: BoxDecoration(
            color: kcBrandGold,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        (12 * scale).width,
        Expanded(
          child: Text(
            _formatBrandHeader(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: kfTvBrandHeader(
              context,
              scale: scale,
              color: kcBrandHeaderColor(context),
            ),
          ),
        ),
        (16 * scale).width,

        // Gateway / Headend health pill
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12 * scale,
            vertical: 6 * scale,
          ),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(kdPillRadius),
            border: Border.all(color: kcStrokeSubtle(context)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7 * scale,
                height: 7 * scale,
                decoration: BoxDecoration(
                  color: isGatewayOnline ? kcOnlineGreen : kcAlertRed,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isGatewayOnline ? kcOnlineGreen : kcAlertRed)
                          .withValues(alpha: 0.45),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              (8 * scale).width,
              Text(
                isGatewayOnline
                    ? 'status_connected'.tr()
                    : 'status_offline'.tr(),
                style: kfTvCaption(
                  context,
                  scale: scale * 0.92,
                  color: kcFgSecondary(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        (12 * scale).width,

        // Light / Dark theme toggle pill (TV focusable index 6)
        _FocusableHeaderPill(
          key: const Key('themeToggleButton'),
          isFocused: isThemeFocused,
          accentColor: kcBrandGold,
          pillBg: pillBg,
          scale: scale,
          onTap: onToggleTheme,
          onHover: onHoverTheme,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                size: 14 * scale,
                color: isDark ? kcBrandGoldLight : kcBrandGoldDark,
              ),
              (5 * scale).width,
              Text(
                isDark ? 'theme_dark'.tr() : 'theme_light'.tr(),
                style: kfTvCaption(
                  context,
                  scale: scale * 0.92,
                  color: kcFgPrimary(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        (12 * scale).width,

        // Language toggle badge (EN / አማ) (TV focusable index 7)
        _FocusableHeaderPill(
          key: const Key('languageToggleButton'),
          isFocused: isLanguageFocused,
          accentColor: kcBrandTeal,
          pillBg: pillBg,
          scale: scale,
          onTap: onCycleLanguage,
          onHover: onHoverLanguage,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.kiLanguage,
                size: 14 * scale,
                color: kcFgSecondary(context),
              ),
              (5 * scale).width,
              Text(
                languageCode,
                style: kfTvCaption(
                  context,
                  scale: scale * 0.92,
                  color: kcFgPrimary(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        (20 * scale).width,

        // Room & Exact Live Time (non-interactive display only)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 6 * scale,
            vertical: 4 * scale,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                roomLabel,
                style: kfTvTopMeta(
                  context,
                  scale: scale,
                  color: kcFgPrimary(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10 * scale),
                child: Text(
                  '·',
                  style: kfTvTopMeta(
                    context,
                    scale: scale,
                    color: kcFgMuted(context),
                  ),
                ),
              ),
              Text(
                timeLabel,
                key: const Key('liveClockText'),
                style: kfTvTopMeta(
                  context,
                  scale: scale,
                  color: kcFgPrimary(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (onLogout != null) ...[
          (12 * scale).width,
          InkWell(
            key: const Key('logoutButton'),
            onTap: onLogout,
            borderRadius: BorderRadius.circular(kdPillRadius),
            child: Tooltip(
              message: 'logout_label'.tr(),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10 * scale,
                  vertical: 6 * scale,
                ),
                decoration: BoxDecoration(
                  color: kcAlertRed.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(kdPillRadius),
                  border: Border.all(
                    color: kcAlertRed.withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 14 * scale,
                      color: kcAlertRed,
                    ),
                    (5 * scale).width,
                    Text(
                      'logout_label'.tr(),
                      style: kfTvCaption(
                        context,
                        scale: scale * 0.92,
                        color: kcAlertRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FocusableHeaderPill extends StatelessWidget {
  final bool isFocused;
  final Color accentColor;
  final Color pillBg;
  final double scale;
  final VoidCallback onTap;
  final VoidCallback? onHover;
  final Widget child;

  const _FocusableHeaderPill({
    super.key,
    required this.isFocused,
    required this.accentColor,
    required this.pillBg,
    required this.scale,
    required this.onTap,
    required this.child,
    this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover?.call(),
      child: AnimatedScale(
        scale: isFocused ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(kdPillRadius),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: EdgeInsets.symmetric(
                horizontal: 11 * scale,
                vertical: 6 * scale,
              ),
              decoration: BoxDecoration(
                color: isFocused
                    ? accentColor.withValues(alpha: 0.16)
                    : pillBg,
                borderRadius: BorderRadius.circular(kdPillRadius),
                border: Border.all(
                  color: isFocused
                      ? kcFocusRing(context)
                      : kcStrokeSubtle(context),
                  width: isFocused ? 2.0 : 1.0,
                ),
                boxShadow: isFocused
                    ? [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.35),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
