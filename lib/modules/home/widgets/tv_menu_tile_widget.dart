import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/core/entities/tv_menu_tile.dart';

/// Commercial-grade animated TV launcher tile matching Slide 11.
/// Uses adaptive focus ring and shadows for both Light (default) and Dark themes.
class TvMenuTileWidget extends StatelessWidget {
  final TvMenuTile tile;
  final bool isFocused;
  final double scale;
  final VoidCallback onTap;
  final VoidCallback onHover;

  const TvMenuTileWidget({
    super.key,
    required this.tile,
    required this.isFocused,
    required this.scale,
    required this.onTap,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = kdTileRadius * scale;
    final focusScale = isFocused ? 1.045 : 1.0;
    final dark = isDarkTheme(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHover(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: focusScale,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              // Main tile body
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tile.baseColor,
                      tile.gradientEndColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(
                    color: isFocused
                        ? kcFocusRing(context)
                        : Colors.white.withValues(alpha: dark ? 0.08 : 0.25),
                    width: isFocused ? kdTileFocusBorderWidth * scale : 1.0,
                  ),
                  boxShadow: [
                    if (isFocused) ...[
                      BoxShadow(
                        color: tile.baseColor
                            .withValues(alpha: dark ? 0.48 : 0.40),
                        blurRadius: 28 * scale,
                        spreadRadius: 1.5 * scale,
                        offset: Offset(0, 10 * scale),
                      ),
                      BoxShadow(
                        color: dark
                            ? Colors.white.withValues(alpha: 0.16)
                            : const Color(0xFF0F172A).withValues(alpha: 0.12),
                        blurRadius: 14 * scale,
                        spreadRadius: 0.5 * scale,
                      ),
                    ] else
                      BoxShadow(
                        color: dark
                            ? Colors.black.withValues(alpha: 0.30)
                            : const Color(0xFF0F172A).withValues(alpha: 0.10),
                        blurRadius: 16 * scale,
                        offset: Offset(0, 6 * scale),
                      ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    borderRadius - (isFocused ? 2 : 0),
                  ),
                  child: Stack(
                    children: [
                      // Subtle top specular highlight
                      Positioned(
                        top: -32 * scale,
                        right: -24 * scale,
                        child: Container(
                          width: 110 * scale,
                          height: 110 * scale,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(
                              alpha: isFocused ? 0.16 : 0.09,
                            ),
                          ),
                        ),
                      ),

                      // Centered Icon + Label
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10 * scale,
                            vertical: 16 * scale,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildIcon(scale),
                              (18 * scale).height,
                              Text(
                                tile.title,
                                style: kfTvTileTitle(
                                  context,
                                  scale: scale,
                                  color: tile.foregroundColor,
                                  focused: isFocused,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                child: isFocused
                                    ? Padding(
                                        padding: EdgeInsets.only(top: 5 * scale),
                                        child: Text(
                                          tile.subtitle,
                                          style: kfTvTileSubtitle(
                                            context,
                                            scale: scale,
                                            color: tile.foregroundColor
                                                .withValues(alpha: 0.85),
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Notification badge (e.g., Messages "1")
              if (tile.unreadCount > 0)
                Positioned(
                  top: -11 * scale,
                  right: -8 * scale,
                  child: Container(
                    width: kdBadgeSize * scale * 1.15,
                    height: kdBadgeSize * scale * 1.15,
                    decoration: BoxDecoration(
                      color: kcAlertRed,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: kcBgCanvas(context),
                        width: 2.5 * scale,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: kcAlertRed.withValues(alpha: 0.45),
                          blurRadius: 12 * scale,
                          offset: Offset(0, 3 * scale),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      tile.unreadCount > 9 ? '9+' : '${tile.unreadCount}',
                      style: kfTvTopMeta(
                        context,
                        scale: scale * 0.88,
                        color: kcWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(double scale) {
    final iconSize = 54 * scale;

    if (tile.type == TvMenuTileType.hotelGuide) {
      return Icon(
        Icons.info_outline_rounded,
        size: iconSize,
        color: tile.foregroundColor,
      );
    }

    return Icon(
      tile.icon,
      size: iconSize,
      color: tile.foregroundColor,
    );
  }
}
