import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/entities/leaves/leave_type.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../translations/locale_keys.g.dart';

class LeaveTypeCard extends StatelessWidget {
  final LeaveType leaveType;

  const LeaveTypeCard({
    required this.leaveType,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120.w,
      height: 120.w,
      decoration: BoxDecoration(
        color: CONTAINER_COLOR,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: SURFACE_BORDER_COLOR),
        boxShadow: [
          BoxShadow(
            color: PRIMARY_DARK_COLOR.withOpacity(0.05),
            blurRadius: 22.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: PRIMARY_LIGHT_COLOR,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.event_available_outlined,
              color: PRIMARY_COLOR,
              size: 20.w,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${leaveType.type.availableDays != null ? leaveType.availableDays : leaveType.appliedDays}",
            style: Theme.of(context).primaryTextTheme.titleMedium!.copyWith(
                  color: PRIMARY_DARK_COLOR,
                  height: 1,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            "${leaveType.type.name}\n${leaveType.type.name == "Overtime" ? LocaleKeys.available.tr() : LocaleKeys.leave.tr()}",
            style: Theme.of(context).primaryTextTheme.bodySmall!.copyWith(
                  color: SECONDARY_TEXT_COLOR,
                  height: 1.2,
                ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
