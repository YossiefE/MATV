import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';
import 'package:matv_app/modules/_common/widgets/glass_container_widget.dart';

/// Bottom announcement bar matching Slide 11, adapting cleanly to Light and Dark themes.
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
    final dark = isDarkTheme(context);

    return GlassContainerWidget(
      borderRadius: kdBannerRadius * scale,
      backgroundColor: dark
          ? kcTvBgSurface.withValues(alpha: 0.72)
          : kcLightBgSurface.withValues(alpha: 0.96),
      borderColor: kcStrokeSubtle(context),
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
              color: kcBrandGold.withValues(alpha: dark ? 0.14 : 0.16),
              border: Border.all(
                color: dark ? kcBrandGold : kcBrandGoldDark,
                width: 2.2 * scale,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.info_rounded,
              size: 19 * scale,
              color: dark ? kcBrandGold : kcBrandGoldDark,
            ),
          ),
          (18 * scale).width,
          Expanded(
            child: Text(
              message,
              style: kfTvBannerText(
                context,
                scale: scale,
                color: kcFgPrimary(context).withValues(alpha: 0.92),
              ),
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
              color: kcBrandGold.withValues(alpha: dark ? 0.12 : 0.14),
              borderRadius: BorderRadius.circular(kdPillRadius),
              border: Border.all(
                color: (dark ? kcBrandGold : kcBrandGoldDark)
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              'front_desk_badge'.tr(),
              style: kfTvCaption(
                context,
                scale: scale * 0.8,
                color: dark ? kcBrandGoldLight : kcBrandGoldDark,
                fontWeight: FontWeight.w700,
              ).copyWith(letterSpacing: 1.0),
            ),
          ),
        ],
      ),
    );
  }
}
