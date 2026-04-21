import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:taxiapp_mobile/shared/theme/app_colors.dart';
import 'package:taxiapp_mobile/network/models/roster_model.dart';
import '../providers/roster_providers.dart';

class RosterPage extends ConsumerWidget {
  const RosterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync = ref.watch(rosterScheduleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Duty Roster'),
        backgroundColor: PRIMARY_COLOR,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh roster',
            onPressed: () => ref.invalidate(rosterScheduleProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: scheduleAsync.when(
        data: (shifts) {
          if (shifts.isEmpty) {
            return _RosterEmptyState(
              onRetry: () => ref.invalidate(rosterScheduleProvider),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: shifts.length,
            itemBuilder: (context, index) {
              final shift = shifts[index];
              return _ShiftCard(shift: shift);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: _RosterErrorState(
            error: e,
            onRetry: () => ref.invalidate(rosterScheduleProvider),
          ),
        ),
      ),
    );
  }
}

class _RosterEmptyState extends StatelessWidget {
  final VoidCallback onRetry;

  const _RosterEmptyState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 48.w,
              color: SECONDARY_TEXT_COLOR,
            ),
            SizedBox(height: 14.h),
            Text(
              'No duty plan assigned',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 8.h),
            Text(
              'If your roster was just created, refresh once to load the latest schedule.',
              textAlign: TextAlign.center,
              style: TextStyle(color: SECONDARY_TEXT_COLOR, fontSize: 13.sp),
            ),
            SizedBox(height: 18.h),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RosterErrorState extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _RosterErrorState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48.w, color: Colors.red.shade600),
          SizedBox(height: 14.h),
          Text(
            'Roster could not load',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8.h),
          Text(
            error.toString(),
            textAlign: TextAlign.center,
            style: TextStyle(color: SECONDARY_TEXT_COLOR, fontSize: 12.sp),
          ),
          SizedBox(height: 18.h),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  final RosterShift shift;
  const _ShiftCard({required this.shift});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${shift.date.day}/${shift.date.month}/${shift.date.year}',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
              ),
              const Spacer(),
              if (shift.isPublicHoliday)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'Holiday',
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            shift.timeRange,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: PRIMARY_COLOR,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Icon(Icons.location_on, size: 16.w, color: SECONDARY_TEXT_COLOR),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  shift.location,
                  style: const TextStyle(color: SECONDARY_TEXT_COLOR),
                ),
              ),
            ],
          ),
          if (shift.notes != null && shift.notes!.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              shift.notes!,
              style: const TextStyle(color: SECONDARY_TEXT_COLOR),
            ),
          ],
        ],
      ),
    );
  }
}
