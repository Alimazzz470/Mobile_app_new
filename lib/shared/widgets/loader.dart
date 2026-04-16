import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

class Loader extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final double? progress;
  final String message;

  const Loader({
    required this.child,
    required this.isLoading,
    this.progress,
    this.message = '',
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 10,
                  sigmaY: 10,
                ),
                child: Container(
                  alignment: Alignment.center,
                  color: PRIMARY_COLOR.withValues(alpha: 0.18),
                  child: Container(
                    constraints: BoxConstraints(maxWidth: 240.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 22.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 30.r,
                          offset: Offset(0, 18.h),
                        ),
                      ],
                    ),
                    child: progress != null
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (progress! > 0.0 && progress! < 1.0)
                                CircularProgressIndicator(
                                  value: progress,
                                  color: PRIMARY_COLOR,
                                ),
                              if (message.isNotEmpty) ...[
                                SizedBox(height: 14.h),
                                Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .bodyMedium,
                                ),
                              ],
                              if (progress == 1.0)
                                Icon(
                                  Icons.done,
                                  color: PRIMARY_COLOR,
                                  size: 32.w,
                                ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 34.w,
                                height: 34.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: PRIMARY_COLOR,
                                ),
                              ),
                              if (message.isNotEmpty) ...[
                                SizedBox(height: 14.h),
                                Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .primaryTextTheme
                                      .bodyMedium,
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ),
            ),
          )
      ],
    );
  }
}
