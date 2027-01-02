import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';

/// Interactive hospitality TV remote navigation bar at the bottom of HomeView.
/// Supports both physical D-pad / keyboard navigation and direct tap/click on
/// the `◀`, `▶`, and `OK` controls.
class TvRemoteHintBar extends StatelessWidget {
  final double scale;
  final String focusedActionLabel;
  final VoidCallback onNavigateLeft;
  final VoidCallback onNavigateRight;
  final VoidCallback onActivate;

  const TvRemoteHintBar({
    super.key,
    required this.scale,
    required this.focusedActionLabel,
    required this.onNavigateLeft,
    required this.onNavigateRight,
    required this.onActivate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Interactive Left / Right arrow buttons
        _NavKeyButton(
          key: const Key('navLeftButton'),
          label: '◀',
          tooltip: 'Previous item',
          scale: scale,
          onTap: onNavigateLeft,
        ),
        (6 * scale).width,
        _NavKeyButton(
          key: const Key('navRightButton'),
          label: '▶',
          tooltip: 'Next item',
          scale: scale,
          onTap: onNavigateRight,
        ),
        (8 * scale).width,
        Text(
          'hint_navigate'.tr(),
          style: kfTvCaption(
            context,
            scale: scale * 0.88,
            color: kcFgMuted(context),
          ),
        ),
        (20 * scale).width,
        // Interactive OK button that opens/triggers the focused item
        InkWell(
          key: const Key('navOkButton'),
          onTap: onActivate,
          borderRadius: BorderRadius.circular(8 * scale),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 4 * scale,
              vertical: 2 * scale,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _KeyCap(keyLabel: 'OK', scale: scale, highlighted: true),
                (7 * scale).width,
                Text(
                  'hint_open'.tr(args: [focusedActionLabel]),
                  style: kfTvCaption(
                    context,
                    scale: scale * 0.88,
                    color: kcFgSecondary(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        Text(
          'footer_brand'.tr(),
          style: kfTvCaption(
            context,
            scale: scale * 0.88,
            color: kcFgMuted(context).withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

class _NavKeyButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final double scale;
  final VoidCallback onTap;

  const _NavKeyButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6 * scale),
          child: _KeyCap(keyLabel: label, scale: scale),
        ),
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  final String keyLabel;
  final double scale;
  final bool highlighted;

  const _KeyCap({
    required this.keyLabel,
    required this.scale,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final dark = isDarkTheme(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10 * scale,
        vertical: 4 * scale,
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? kcBrandGold.withValues(alpha: dark ? 0.22 : 0.16)
            : (dark
                ? kcWhite.withValues(alpha: 0.08)
                : kcLightTextPrimary.withValues(alpha: 0.07)),
        borderRadius: BorderRadius.circular(6 * scale),
        border: Border.all(
          color: highlighted
              ? kcBrandGold.withValues(alpha: 0.55)
              : (dark
                  ? kcWhite.withValues(alpha: 0.16)
                  : kcLightTextPrimary.withValues(alpha: 0.15)),
        ),
      ),
      child: Text(
        keyLabel,
        style: kfTvCaption(
          context,
          scale: scale * 0.84,
          color: highlighted ? kcBrandHeaderColor(context) : kcFgSecondary(context),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
