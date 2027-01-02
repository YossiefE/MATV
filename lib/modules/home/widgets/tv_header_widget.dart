import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/app/constants/icons.constant.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';

/// Top bar matching Slide 11, with theme toggle (Light default / Dark)
/// and Amharic / English language switcher.
class TvHeaderWidget extends StatelessWidget {
  final String roomLabel;
  final String timeLabel;
  final bool isGatewayOnline;
  final String languageCode;
  final bool isDark;
  final double scale;
  final VoidCallback onToggleClock;
  final VoidCallback onCycleLanguage;
  final VoidCallback onToggleTheme;
  final VoidCallback? onLogout;

  const TvHeaderWidget({
    super.key,
    required this.roomLabel,
    required this.timeLabel,
    required this.isGatewayOnline,
    required this.languageCode,
    required this.isDark,
    required this.scale,
    required this.onToggleClock,
    required this.onCycleLanguage,
    required this.onToggleTheme,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final pillBg = isDark
        ? kcTvBgSurface.withValues(alpha: 0.72)
        : kcLightBgSurface.withValues(alpha: 0.90);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Hotel Brand Identity
        Container(
          width: 4 * scale,
          height: 22 * scale,
          decoration: BoxDecoration(
            color: kcBrandGold,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        (12 * scale).width,
        Text(
          'hotel_brand_header'.tr(),
          style: kfTvBrandHeader(
            context,
            scale: scale,
            color: kcBrandHeaderColor(context),
          ),
        ),
        const Spacer(),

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

        // Light / Dark theme toggle pill
        InkWell(
          key: const Key('themeToggleButton'),
          onTap: onToggleTheme,
          borderRadius: BorderRadius.circular(kdPillRadius),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 11 * scale,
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
        ),
        (12 * scale).width,

        // Language toggle badge (EN / አማ)
        InkWell(
          key: const Key('languageToggleButton'),
          onTap: onCycleLanguage,
          borderRadius: BorderRadius.circular(kdPillRadius),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 11 * scale,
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
        ),
        (20 * scale).width,

        // Room & Clock — core Slide 11 right header
        InkWell(
          onTap: onToggleClock,
          borderRadius: BorderRadius.circular(8 * scale),
          child: Padding(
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
