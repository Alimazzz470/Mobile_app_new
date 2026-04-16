import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

ThemeData appTheme = ThemeData(
  primaryColor: PRIMARY_COLOR,
  canvasColor: Colors.transparent,
  primaryTextTheme: textTheme,
  textSelectionTheme: TextSelectionThemeData(
    selectionColor: PRIMARY_COLOR.withOpacity(0.2),
    cursorColor: PRIMARY_COLOR,
  ),
  fontFamily: 'Inter',
  scaffoldBackgroundColor: BACKGROUND_COLOR,
  colorScheme: ColorScheme.fromSeed(
    seedColor: PRIMARY_COLOR,
    error: ERROR_COLOR,
    primary: PRIMARY_COLOR,
    secondary: ACCENT_COLOR,
    surface: CONTAINER_COLOR,
    background: BACKGROUND_COLOR,
  ),
  useMaterial3: true,
  brightness: Brightness.light,
  appBarTheme: AppBarTheme(
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    backgroundColor: BACKGROUND_COLOR,
    foregroundColor: PRIMARY_TEXT_COLOR,
    titleTextStyle: TextStyle(
      fontFamily: 'Inter',
      fontSize: 18.sp,
      fontWeight: FontWeight.w800,
      color: PRIMARY_TEXT_COLOR,
    ),
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: CONTAINER_COLOR,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(28.r),
      ),
    ),
  ),
  dividerTheme: DividerThemeData(
    color: SURFACE_BORDER_COLOR,
    thickness: 1.w,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: CONTAINER_COLOR,
    contentPadding: EdgeInsets.symmetric(
      horizontal: 18.w,
      vertical: 18.h,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18.r),
      borderSide: const BorderSide(color: SURFACE_BORDER_COLOR),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18.r),
      borderSide: const BorderSide(color: SURFACE_BORDER_COLOR),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18.r),
      borderSide: BorderSide(color: PRIMARY_COLOR, width: 1.5.w),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18.r),
      borderSide: const BorderSide(color: ERROR_COLOR),
    ),
  ),
);

TextTheme textTheme = TextTheme(
  titleLarge: TextStyle(
    fontSize: 45.sp,
    fontWeight: FontWeight.w700,
    color: PRIMARY_TEXT_COLOR,
  ),
  titleMedium: TextStyle(
    fontSize: 30.sp,
    fontWeight: FontWeight.w700,
    color: PRIMARY_TEXT_COLOR,
  ),
  // Headline 1
  displayLarge: TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: PRIMARY_TEXT_COLOR,
  ),
  // Headline 2
  displayMedium: TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: PRIMARY_TEXT_COLOR,
  ),
  // Headline 3
  displaySmall: TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: PRIMARY_TEXT_COLOR,
  ),
  // Headline 4
  headlineMedium: TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: PRIMARY_TEXT_COLOR,
  ),
  // Headline 5
  headlineSmall: TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: PRIMARY_TEXT_COLOR,
  ),
  bodyLarge: TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: PRIMARY_TEXT_COLOR,
  ),
  bodyMedium: TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: PRIMARY_TEXT_COLOR,
  ),
  bodySmall: TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w500,
    color: PRIMARY_TEXT_COLOR,
  ),
  labelSmall: TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w800,
    color: PRIMARY_TEXT_COLOR,
  ),
);
