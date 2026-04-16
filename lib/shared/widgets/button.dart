import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

class Button extends StatelessWidget {
  final Widget? leadingIcon;
  final String label;
  final bool isSecondary;
  final bool isDisabled;
  final double? width;
  final EdgeInsets? padding;
  final TextStyle? textStyle;
  final VoidCallback onPressed;

  const Button({
    this.leadingIcon,
    required this.label,
    this.isSecondary = false,
    this.isDisabled = false,
    this.width,
    this.padding,
    this.textStyle,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
            side: isSecondary
                ? BorderSide(
                    color: isDisabled ? PLACEHOLDER_COLOR : SURFACE_BORDER_COLOR,
                    width: 1.w,
                  )
                : BorderSide.none,
          ),
          elevation: isSecondary ? 0.0 : 12.0,
          shadowColor: PRIMARY_COLOR.withOpacity(0.22),
          backgroundColor: isSecondary ? CONTAINER_COLOR : PRIMARY_COLOR,
          disabledBackgroundColor: PLACEHOLDER_COLOR.withOpacity(0.35),
          foregroundColor: isSecondary ? PRIMARY_TEXT_COLOR : Colors.white,
          padding:
              padding ?? EdgeInsets.symmetric(vertical: 18.h, horizontal: 14.w),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              leadingIcon!,
              SizedBox(width: 8.w),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: textStyle ??
                    Theme.of(context).primaryTextTheme.displayMedium!.copyWith(
                          color: isSecondary ? PRIMARY_TEXT_COLOR : Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
