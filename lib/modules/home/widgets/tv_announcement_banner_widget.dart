import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/modules/_common/widgets/glass_container_widget.dart';

/// Bottom announcement bar matching Slide 11:
/// Amber circular info icon + "Hotel announcements and front-desk messages appear here"
class TvAnnouncementBannerWidget extends StatelessWidget {
  final String message;
  final double scale;

  const TvAnnouncementBannerWidget({
    super.key,
    required this.message,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainerWidget(
      borderRadius: kdBannerRadius * scale,
      backgroundColor: kcTvBgSurface.withValues(alpha: 0.72),
      borderColor: kcWhite.withValues(alpha: 0.11),
      padding: EdgeInsets.symmetric(
        horizontal: 22 * scale,
        vertical: 17 * scale,
      ),
      child: Row(
        children: [
          Container(
            width: 34 * scale,
            height: 34 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kcBrandGold.withValues(alpha: 0.14),
              border: Border.all(
                color: kcBrandGold,
                width: 2.2 * scale,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.info_rounded,
              size: 19 * scale,
              color: kcBrandGold,
            ),
          ),
          (18 * scale).width,
          Expanded(
            child: Text(
              message,
              style: kfTvBannerText(context, scale: scale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          (14 * scale).width,
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 10 * scale,
              vertical: 4 * scale,
            ),
            decoration: BoxDecoration(
              color: kcBrandGold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(kdPillRadius),
              border: Border.all(
                color: kcBrandGold.withValues(alpha: 0.30),
              ),
            ),
            child: Text(
              'FRONT DESK',
              style: kfTvCaption(
                context,
                scale: scale * 0.8,
                color: kcBrandGoldLight,
                fontWeight: FontWeight.w700,
              ).copyWith(letterSpacing: 1.0),
            ),
          ),
        ],
      ),
    );
  }
}
