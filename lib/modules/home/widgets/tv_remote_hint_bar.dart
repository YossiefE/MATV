import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/core/config/app.config.dart';

/// Ultra-subtle hospitality TV remote navigation hint bar.
class TvRemoteHintBar extends StatelessWidget {
  final double scale;
  final String focusedTileTitle;

  const TvRemoteHintBar({
    super.key,
    required this.scale,
    required this.focusedTileTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _KeyHint(keyLabel: '◀ ▶', label: 'Navigate', scale: scale),
        (20 * scale).width,
        _KeyHint(keyLabel: 'OK', label: 'Open $focusedTileTitle', scale: scale),
        const Spacer(),
        Text(
          '${AppConfig.providerBrand}  ·  Smart Guest TV',
          style: kfTvCaption(
            context,
            scale: scale * 0.88,
            color: kcTextMuted.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}

class _KeyHint extends StatelessWidget {
  final String keyLabel;
  final String label;
  final double scale;

  const _KeyHint({
    required this.keyLabel,
    required this.label,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 8 * scale,
            vertical: 3 * scale,
          ),
          decoration: BoxDecoration(
            color: kcWhite.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(5 * scale),
            border: Border.all(color: kcWhite.withValues(alpha: 0.16)),
          ),
          child: Text(
            keyLabel,
            style: kfTvCaption(
              context,
              scale: scale * 0.84,
              color: kcTextSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        (7 * scale).width,
        Text(
          label,
          style: kfTvCaption(
            context,
            scale: scale * 0.88,
            color: kcTextMuted,
          ),
        ),
      ],
    );
  }
}
