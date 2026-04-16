import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:taxiapp_mobile/features/chat/providers/messages_provider.dart';
import 'package:taxiapp_mobile/features/profile/providers/profile_providers.dart';
import 'package:taxiapp_mobile/shared/providers/common_providers.dart';
import '../../../core/exceptions/coded_exception.dart';
import '../../../router/routes.dart';
import '../../../shared/helpers/app_assets.dart';
import '../../../shared/helpers/coded_exception_helper.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/widgets/bottom_modal.dart';
import '../../../shared/widgets/button.dart';
import '../../../shared/widgets/padding.dart';
import '../../../shared/widgets/placeholders/placeholder_content.dart';
import '../../../translations/locale_keys.g.dart';
import '../providers/get_notifications_providers.dart';
import '../providers/inspection_provider.dart';
import '../providers/time_logs_providers.dart';
import '../widgets/download_filter.dart';
import '../widgets/inspection.dart';
import '../widgets/time_tracker.dart';
import '../widgets/timeline_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeProvider = ref.watch(localizationProvider);
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 24.w,
            right: 24.w,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const VerticalSpace(space: 40),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LocaleKeys.bottom_nav_home.tr(),
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleMedium!
                              .copyWith(
                                fontWeight: FontWeight.w900,
                                color: PRIMARY_TEXT_COLOR,
                              ),
                        ),
                        const VerticalSpace(space: 4),
                        Text(
                          'Your shift overview',
                          style: Theme.of(context)
                              .primaryTextTheme
                              .bodyMedium!
                              .copyWith(color: SECONDARY_TEXT_COLOR),
                        ),
                      ],
                    ),
                  ),
                  _HomeActionButton(
                    iconPath: NOTIFICATION_ICON,
                    badgeText: ref.watch(notificationsProvider).maybeWhen(
                          data: (data) =>
                              data.data.isNotEmpty ? data.data.length.toString() : null,
                          orElse: () => null,
                        ),
                    onTap: () {
                      context.push(Routes.notifications);
                    },
                  ),
                  const HorizontalSpace(space: 10),
                  _HomeActionButton(
                    iconPath: INACTIVE_CHAT_ICON,
                    badgeText: ref.watch(unreadCountProvider).maybeWhen(
                          data: (data) => data != 0 ? data.toString() : null,
                          orElse: () => null,
                        ),
                    onTap: () {
                      context.push(Routes.chats);
                    },
                  ),
                  const HorizontalSpace(space: 10),
                  _HomeActionButton(
                    iconPath: LANGUAGE_ICON,
                    badgeText: localeProvider.languageCode,
                    onTap: () {
                      ref.read(localizationProvider.notifier).changeLocale(
                          localeProvider.languageCode == 'en'
                              ? const Locale('de')
                              : const Locale('en'),
                          context);
                    },
                  ),
                ],
              ),
              const VerticalSpace(space: 20),
              ref.watch(assignedVehicleProvider).when(
                data: (vehicle) {
                  if (vehicle != null) {
                    return const Column(
                      children: [
                        TimeTracker(),
                        VerticalSpace(space: 30),
                      ],
                    );
                  } else {
                    return Container(
                      height: 180.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: CONTAINER_COLOR,
                        borderRadius: BorderRadius.circular(28.r),
                        border: Border.all(color: SURFACE_BORDER_COLOR),
                        boxShadow: [
                          BoxShadow(
                            color: PRIMARY_DARK_COLOR.withOpacity(0.05),
                            blurRadius: 26.r,
                            offset: Offset(0, 12.h),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 54.w,
                                height: 54.w,
                                decoration: BoxDecoration(
                                  color: PRIMARY_LIGHT_COLOR,
                                  borderRadius: BorderRadius.circular(18.r),
                                ),
                                child: Icon(
                                  Icons.local_taxi_outlined,
                                  color: PRIMARY_COLOR,
                                  size: 28.w,
                                ),
                              ),
                              const VerticalSpace(space: 14),
                              Text(
                                LocaleKeys.no_vehicle_assigned.tr(),
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .displaySmall
                                    ?.copyWith(color: SECONDARY_TEXT_COLOR),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                },
                error: (error, stackTrace) {
                  return Text(error.toString());
                },
                loading: () {
                  return const Center(child: CircularProgressIndicator());
                },
              ),
              Consumer(
                builder: (_, ref, __) {
                  final inspection = ref.watch(hasInspectionProvider);

                  return inspection.maybeWhen(
                    data: (data) {
                      if (data == null || data.completed) {
                        return const SizedBox.shrink();
                      } else {
                        return Column(
                          children: [
                            Inspection(
                              inspectionId: data.id,
                              vehicleId: data.vehicleId,
                            ),
                            const VerticalSpace(space: 30),
                          ],
                        );
                      }
                    },
                    orElse: () => const SizedBox.shrink(),
                  );
                },
              ),
              Text(
                LocaleKeys.driver_logs.tr(),
                style: Theme.of(context).primaryTextTheme.displayMedium,
              ),
              const VerticalSpace(space: 15),
              Row(
                children: [
                  Flexible(
                    child: Button(
                      label: LocaleKeys.view_all.tr(),
                      onPressed: () {
                        context.push(Routes.driverHours);
                      },
                    ),
                  ),
                  const HorizontalSpace(space: 15),
                  Flexible(
                    child: Button(
                      label: LocaleKeys.download.tr(),
                      onPressed: () {
                        showBottomModal(
                          context: context,
                          height: 280.w,
                          child: const DownloadFilter(),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const VerticalSpace(space: 30),
              Text(
                LocaleKeys.today_hours.tr(),
                style: Theme.of(context).primaryTextTheme.displayMedium,
              ),
              const VerticalSpace(space: 20),
              const _TodayHours(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeActionButton extends StatelessWidget {
  final String iconPath;
  final String? badgeText;
  final VoidCallback onTap;

  const _HomeActionButton({
    required this.iconPath,
    required this.onTap,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18.r),
      onTap: onTap,
      child: SizedBox(
        width: 48.w,
        height: 48.w,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              padding: EdgeInsets.all(13.w),
              decoration: BoxDecoration(
                color: CONTAINER_COLOR,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: SURFACE_BORDER_COLOR),
                boxShadow: [
                  BoxShadow(
                    color: PRIMARY_DARK_COLOR.withOpacity(0.06),
                    blurRadius: 18.r,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: SvgPicture.asset(
                iconPath,
                colorFilter: const ColorFilter.mode(
                  PRIMARY_TEXT_COLOR,
                  BlendMode.srcATop,
                ),
              ),
            ),
            if (badgeText != null)
              Positioned(
                top: -4.h,
                right: -4.w,
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: 22.w,
                    minHeight: 22.w,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  decoration: BoxDecoration(
                    color: ERROR_COLOR,
                    borderRadius: BorderRadius.circular(999.r),
                    border: Border.all(color: CONTAINER_COLOR, width: 2.w),
                  ),
                  child: Center(
                    child: Text(
                      badgeText!,
                      style: Theme.of(context).primaryTextTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TodayHours extends ConsumerWidget {
  const _TodayHours({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayLog = ref.watch(todayLogProvider);

    return todayLog.when(
      data: (timeline) {
        if (timeline.isEmpty) {
          return Center(
            child: Text(
              LocaleKeys.not_started_working.tr(),
              style: Theme.of(context).primaryTextTheme.displaySmall!.copyWith(
                    color: Colors.grey,
                  ),
            ),
          );
        }

        return Column(
          children: List.generate(
            timeline.length,
            (index) => Column(
              children: [
                TimelineCard(
                  index: index,
                  length: timeline.length,
                  timeline: timeline[index],
                ),
                if (index < timeline.length - 1)
                  const VerticalSpace(space: 1),
              ],
            ),
          ),
        );
      },
      error: (error, stackTrace) {
        final e = error as CodedException;
        return PlaceholderContent(
          message: e.getString(context),
        );
      },
      loading: () {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }
}
