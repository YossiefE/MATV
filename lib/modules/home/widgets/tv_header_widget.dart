import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/app/constants/icons.constant.dart';
import 'package:matv_app/core/config/app.config.dart';

/// Top bar matching Slide 11:
/// Left:  RAS HOTEL · HARAR (gold tracked header)
/// Right: Gateway status dot | Room 101 · 19:42 | Language chip
class TvHeaderWidget extends StatelessWidget {
  final String roomLabel;
  final String timeLabel;
  final bool isGatewayOnline;
  final String languageCode;
  final double scale;
  final VoidCallback onToggleClock;
  final VoidCallback onCycleLanguage;

  const TvHeaderWidget({
    super.key,
    required this.roomLabel,
    required this.timeLabel,
    required this.isGatewayOnline,
    required this.languageCode,
    required this.scale,
    required this.onToggleClock,
    required this.onCycleLanguage,
  });

  @override
  Widget build(BuildContext context) {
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
          AppConfig.hotelBrandHeader,
          style: kfTvBrandHeader(context, scale: scale),
        ),
        const Spacer(),

        // Subtle Gateway / Headend health pill
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12 * scale,
            vertical: 6 * scale,
          ),
          decoration: BoxDecoration(
            color: kcTvBgSurface.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(kdPillRadius),
            border: Border.all(color: kcBorderSubtle),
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
                          .withValues(alpha: 0.55),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              (8 * scale).width,
              Text(
                isGatewayOnline ? 'Connected' : 'Offline Mode',
                style: kfTvCaption(
                  context,
                  scale: scale * 0.92,
                  color: kcTextSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        (16 * scale).width,

        // Language toggle badge (EN / አማ per System Design doc)
        InkWell(
          onTap: onCycleLanguage,
          borderRadius: BorderRadius.circular(kdPillRadius),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 11 * scale,
              vertical: 6 * scale,
            ),
            decoration: BoxDecoration(
              color: kcTvBgSurface.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(kdPillRadius),
              border: Border.all(color: kcBorderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.kiLanguage,
                  size: 14 * scale,
                  color: kcTextSecondary,
                ),
                (5 * scale).width,
                Text(
                  languageCode,
                  style: kfTvCaption(
                    context,
                    scale: scale * 0.92,
                    color: kcTextPrimary,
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
                    color: kcTextPrimary,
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
                      color: kcTextMuted,
                    ),
                  ),
                ),
                Text(
                  timeLabel,
                  style: kfTvTopMeta(
                    context,
                    scale: scale,
                    color: kcTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
