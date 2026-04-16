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
      ),
      body: scheduleAsync.when(
        data: (shifts) {
          if (shifts.isEmpty) {
            return const Center(
              child: Text('No duty plan assigned'),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $e'),
            ],
          ),
        ),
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
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                ),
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
                  style: TextStyle(color: SECONDARY_TEXT_COLOR),
                ),
              ),
            ],
          ),
          if (shift.notes != null && shift.notes!.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(shift.notes!, style: TextStyle(color: SECONDARY_TEXT_COLOR)),
          ],
        ],
      ),
    );
  }
}
