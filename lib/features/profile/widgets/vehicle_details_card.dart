import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/entities/vehicle/vehicle.dart';
import '../../../router/routes.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/widgets/button.dart';
import '../../../shared/widgets/padding.dart';
import '../../../translations/locale_keys.g.dart';

class VehicleDetailsCard extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleDetailsCard({
    required this.vehicle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 20.h,
      ),
      decoration: BoxDecoration(
        color: CONTAINER_COLOR,
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: SURFACE_BORDER_COLOR),
        boxShadow: [
          BoxShadow(
            color: PRIMARY_DARK_COLOR.withOpacity(0.06),
            blurRadius: 26.r,
            offset: Offset(0, 12.h),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 70.w,
                  height: 70.w,
                  decoration: BoxDecoration(
                    color: PRIMARY_LIGHT_COLOR,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Icon(
                    Icons.local_taxi_outlined,
                    color: PRIMARY_COLOR,
                    size: 34.w,
                  ),
                ),
                const HorizontalSpace(space: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${vehicle.brand} ${vehicle.model}',
                        style: Theme.of(context).primaryTextTheme.displayMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      VerticalSpace(space: 5.h),
                      Text(
                        vehicle.vehicleNumber,
                        style: Theme.of(context)
                            .primaryTextTheme
                            .displaySmall!
                            .copyWith(
                              color: SECONDARY_TEXT_COLOR,
                            ),
                        overflow: TextOverflow.ellipsis,
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          Button(
            label: LocaleKeys.return_vehicle.tr(),
            width: 100.w,
            padding: EdgeInsets.symmetric(
              vertical: 10.h,
            ),
            textStyle: Theme.of(context).primaryTextTheme.bodySmall!.copyWith(
                  color: Colors.white,
                ),
            onPressed: () {
              context.push(
                Routes.returnVehicle,
                extra: vehicle.id,
              );
            },
          )
        ],
      ),
    );
  }
}
