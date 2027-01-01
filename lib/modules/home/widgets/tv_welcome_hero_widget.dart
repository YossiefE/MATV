import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';

/// Hero greeting matching Slide 11, adapting cleanly to Light and Dark themes.
class TvWelcomeHeroWidget extends StatelessWidget {
  final String greetingTitle;
  final String subtitle;
  final double scale;

  const TvWelcomeHeroWidget({
    super.key,
    required this.greetingTitle,
    required this.subtitle,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greetingTitle,
          style: kfTvHeroTitle(
            context,
            scale: scale,
            color: kcFgPrimary(context),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        (12 * scale).height,
        Text(
          subtitle,
          style: kfTvHeroSubtitle(
            context,
            scale: scale,
            color: kcFgSecondary(context),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
