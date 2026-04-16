import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../shared/theme/app_colors.dart';
import '../dto/today_log.dart';

class TimelineCard extends StatelessWidget {
  final int index;
  final int length;
  final TodayLogDto timeline;

  const TimelineCard({
    super.key,
    required this.timeline,
    required this.index,
    required this.length,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        bottom: 15.h,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 18.h,
      ),
      decoration: BoxDecoration(
        color: CONTAINER_COLOR,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: SURFACE_BORDER_COLOR),
        boxShadow: [
          BoxShadow(
            color: PRIMARY_DARK_COLOR.withOpacity(0.05),
            blurRadius: 22.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        children: [
          if (timeline.startTime != null && index == 0) ...[
            _TimeText(
              label: "Work Initiated",
              time: timeline.startTimeString,
            ),
          ],
          if (timeline.endTime != null && index == length - 1) ...[
            _TimeText(
              label: "Work Completed",
              time: timeline.endTimeString,
            ),
          ],
          if (timeline.breakStarted != null) ...[
            _TimeText(
              label: "Break Started",
              time: timeline.breakStartedString,
            ),
          ],
          if (timeline.breakEnded != null) ...[
            Padding(
              padding: timeline.breakStarted != null ? EdgeInsets.only(top: 10.h) : EdgeInsets.zero,
              child: _TimeText(
                label: "Break Ended",
                time: timeline.breakEndedString,
              ),
            ),
          ],
          if (timeline.startTime != null && timeline.endTime == null && index != 0) ...[
            _TimeText(
              label: "Work Started",
              time: timeline.startTimeString,
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeText extends StatelessWidget {
  final String label;
  final String time;

  const _TimeText({
    Key? key,
    required this.label,
    required this.time,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: PRIMARY_LIGHT_COLOR,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.schedule_outlined,
                  color: PRIMARY_COLOR,
                  size: 18.w,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .displayLarge!
                      .copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: Theme.of(context).primaryTextTheme.displayMedium!.copyWith(
                color: PRIMARY_DARK_COLOR,
                fontWeight: FontWeight.w900,
              ),
        ),
      ],
    );
  }
}
