import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../widgets/padding.dart';

/// Shared spacing constants for consistent UI layout.
/// Use these instead of magic numbers for padding, margin, and gaps.
class AppSpacing {
  // Vertical spacing
  static const vs4 = VerticalSpace(space: 4);
  static const vs8 = VerticalSpace(space: 8);
  static const vs12 = VerticalSpace(space: 12);
  static const vs14 = VerticalSpace(space: 14);
  static const vs18 = VerticalSpace(space: 18);
  static const vs20 = VerticalSpace(space: 20);
  static const vs22 = VerticalSpace(space: 22);
  static const vs24 = VerticalSpace(space: 24);
  static const vs28 = VerticalSpace(space: 28);
  static const vs30 = VerticalSpace(space: 30);
  static const vs40 = VerticalSpace(space: 40);

  // Horizontal spacing
  static const hs8 = HorizontalSpace(space: 8);
  static const hs10 = HorizontalSpace(space: 10);
  static const hs12 = HorizontalSpace(space: 12);
  static const hs14 = HorizontalSpace(space: 14);
  static const hs15 = HorizontalSpace(space: 15);
  static const hs24 = HorizontalSpace(space: 24);

  // Common padding values
  static const double paddingSm = 12;
  static const double paddingMd = 16;
  static const double paddingLg = 24;
  static const double paddingXl = 30;

  // Common border radius values
  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 28;
  static const double radiusXl = 30;

  // Common icon sizes
  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double iconLg = 28;
  static const double iconXl = 54;
}
