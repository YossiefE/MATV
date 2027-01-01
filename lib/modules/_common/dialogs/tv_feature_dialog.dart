import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/core/entities/tv_menu_tile.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';
import 'package:stacked_services/stacked_services.dart';

/// Hospitality TV modal dialog displayed when selecting a launcher tile.
/// Adapts to Light (default) and Dark themes and uses `LocalizationService`.
class TvFeatureDialog extends StatelessWidget {
  final DialogRequest request;
  final Function(DialogResponse) completer;

  const TvFeatureDialog({
    super.key,
    required this.request,
    required this.completer,
  });

  @override
  Widget build(BuildContext context) {
    final tile = request.data as TvMenuTile?;
    final scale = kdTvScale(context);
    final dark = isDarkTheme(context);

    if (tile == null) {
      return const SizedBox.shrink();
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: 80 * scale,
        vertical: 48 * scale,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 620 * scale),
        child: Container(
          decoration: BoxDecoration(
            color: kcBgSurface(context),
            borderRadius: BorderRadius.circular(24 * scale),
            border: Border.all(
              color: tile.baseColor.withValues(alpha: dark ? 0.65 : 0.45),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: tile.baseColor.withValues(alpha: dark ? 0.18 : 0.12),
                blurRadius: 48,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.55 : 0.14),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          padding: EdgeInsets.all(28 * scale),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 58 * scale,
                    height: 58 * scale,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [tile.baseColor, tile.gradientEndColor],
                      ),
                      borderRadius: BorderRadius.circular(16 * scale),
                    ),
                    child: Icon(
                      tile.icon,
                      color: tile.foregroundColor,
                      size: 30 * scale,
                    ),
                  ),
                  (16 * scale).width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tile.title,
                          style: kfTvHeroSubtitle(
                            context,
                            scale: scale,
                            color: kcFgPrimary(context),
                          ).copyWith(fontWeight: FontWeight.w800),
                        ),
                        (4 * scale).height,
                        Text(
                          tile.sourceLabel,
                          style: kfTvCaption(
                            context,
                            scale: scale,
                            color: dark ? tile.baseColor : kcBrandGoldDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => completer(DialogResponse(confirmed: false)),
                    icon: Icon(
                      Icons.close_rounded,
                      color: kcFgSecondary(context),
                      size: 26 * scale,
                    ),
                  ),
                ],
              ),
              (20 * scale).height,
              Divider(color: kcDivider(context), height: 1),
              (18 * scale).height,
              ...tile.previewItems.map(
                (item) => Padding(
                  padding: EdgeInsets.only(bottom: 10 * scale),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 6 * scale),
                        child: Container(
                          width: 7 * scale,
                          height: 7 * scale,
                          decoration: BoxDecoration(
                            color: tile.baseColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      (12 * scale).width,
                      Expanded(
                        child: Text(
                          item,
                          style: kfTvBannerText(
                            context,
                            scale: scale * 0.94,
                            color: kcFgSecondary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              (14 * scale).height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'dialog_preview_note'.tr(),
                    style: kfTvCaption(
                      context,
                      scale: scale,
                      color: kcFgMuted(context),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => completer(DialogResponse(confirmed: true)),
                    style: FilledButton.styleFrom(
                      backgroundColor: tile.baseColor,
                      foregroundColor: tile.foregroundColor,
                      padding: EdgeInsets.symmetric(
                        horizontal: 22 * scale,
                        vertical: 12 * scale,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12 * scale),
                      ),
                    ),
                    icon: Icon(Icons.arrow_back_rounded, size: 18 * scale),
                    label: Text(
                      'dialog_back_home'.tr(),
                      style: kfTvCaption(
                        context,
                        scale: scale * 1.05,
                        color: tile.foregroundColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
