import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/theme/app_colors.dart';
import '../../../shared/widgets/padding.dart';
import '../../../shared/widgets/svg_widget.dart';
import '../bottom_nav_extensions.dart';

class BottomNavBar extends StatelessWidget {
  final void Function(HomePageItem)? onTap;

  BottomNavBar({
    required int currentIndex,
    this.onTap,
    Key? key,
  }) : super(key: key) {
    var currentPage = HomePageItem.values[currentIndex];
    navigationItems = HomePageItem.values
        .map((e) => _NavItem(
            item: e, selectedPage: currentPage, onTap: () => onTap?.call(e)))
        .toList(growable: false);
  }

  late final List<Widget> navigationItems;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 86.h,
        margin: EdgeInsets.fromLTRB(18.w, 0, 18.w, 14.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: CONTAINER_COLOR,
          boxShadow: [
            BoxShadow(
              offset: Offset(0, 14.h),
              blurRadius: 34.r,
              color: PRIMARY_DARK_COLOR.withOpacity(0.16),
            ),
          ],
          border: Border.all(color: SURFACE_BORDER_COLOR),
          borderRadius: BorderRadius.circular(28.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: Row(children: navigationItems),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final HomePageItem selectedPage;
  final HomePageItem item;
  final VoidCallback onTap;
  late final bool isSelected;

  _NavItem({
    required this.item,
    required this.selectedPage,
    required this.onTap,
    Key? key,
  }) : super(key: key) {
    isSelected = selectedPage == item;
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = Theme.of(context).primaryColor;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: 2.w),
          decoration: BoxDecoration(
            color: isSelected ? PRIMARY_LIGHT_COLOR : Colors.transparent,
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgWidget(
                  imagePath:
                      isSelected ? item.activeIconPath : item.inactiveIconPath,
                  color: activeColor.withOpacity(
                        isSelected ? 1 : 0.5,
                      ),
                  width: 24.r,
                ),
                const VerticalSpace(space: 6),
                Text(
                  item.label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .headlineMedium!
                      .copyWith(
                        fontSize: 10.sp,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: activeColor.withOpacity(
                              isSelected ? 1 : 0.55,
                            ),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
