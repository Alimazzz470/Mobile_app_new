import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

class PrimaryCard extends StatelessWidget {
  final double? width;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const PrimaryCard({
    this.width,
    required this.child,
    this.padding,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 24.h,
          ),
      decoration: BoxDecoration(
        color: CONTAINER_COLOR,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: SURFACE_BORDER_COLOR),
        boxShadow: [
          BoxShadow(
            color: PRIMARY_DARK_COLOR.withOpacity(0.06),
            blurRadius: 28.r,
            offset: Offset(0, 12.h),
          ),
        ],
      ),
      child: child,
    );
  }
}
