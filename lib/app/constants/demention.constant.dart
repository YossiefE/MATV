import 'package:flutter/material.dart';

// Spacing constants (matching cndroidPOS naming convention)
const double kdSpaceTiny = 4;
const double kdSpaceSmall = 8;
const double kdSpace = 12;
const double kdSpaceLarge = 16;
const double kdSpaceXLarge = 24;
const double kdSpaceXXLarge = 32;
const double kdSpaceXXXLarge = 48;

// Padding and margin
const double kdPaddingTiny = 4;
const double kdPaddingSmall = 8;
const double kdPadding = 12;
const double kdPaddingLarge = 20;
const double kdPaddingXLarge = 28;
const double kdTvSafeHorizontal = 48;
const double kdTvSafeVertical = 32;

// Radii
const double kdCardRadius = 10;
const double kdContainerRadius = 14;
const double kdTileRadius = 18;
const double kdBannerRadius = 14;
const double kdPillRadius = 999;

// TV tile dimensions
const double kdTileFocusBorderWidth = 3.5;
const double kdBadgeSize = 30;
const double kdInfoIconSize = 30;

// Spacing extension (matching cndroidPOS convention)
extension KdSpace on num {
  SizedBox get width => SizedBox(width: toDouble());
  SizedBox get height => SizedBox(height: toDouble());
}

double kdScreenWidth(BuildContext context) => MediaQuery.sizeOf(context).width;
double kdScreenHeight(BuildContext context) => MediaQuery.sizeOf(context).height;

/// Computes responsive scale factor for 10-foot TV & desktop/tablet screens.
double kdTvScale(BuildContext context) {
  final width = kdScreenWidth(context);
  final height = kdScreenHeight(context);
  final wScale = width / 1280.0;
  final hScale = height / 720.0;
  return (wScale < hScale ? wScale : hScale).clamp(0.62, 1.45);
}
