import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:taxiapp_mobile/core/entities/todo_tasks/todo_tasks.dart';
import 'package:taxiapp_mobile/shared/theme/app_colors.dart';

class TodoTasksWidget extends StatelessWidget {
  final TodoTasks todoTaskModel;

  const TodoTasksWidget({super.key, required this.todoTaskModel});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 20.h,
        ),
        decoration: BoxDecoration(
          color: CONTAINER_COLOR,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: SURFACE_BORDER_COLOR),
          boxShadow: [
            BoxShadow(
              color: PRIMARY_DARK_COLOR.withOpacity(0.05),
              blurRadius: 24.r,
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
                    width: 46.w,
                    height: 46.w,
                    decoration: BoxDecoration(
                      color: PRIMARY_LIGHT_COLOR,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(
                      Icons.task_alt_outlined,
                      color: PRIMARY_COLOR,
                      size: 24.w,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          todoTaskModel.title,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .displaySmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          todoTaskModel.description,
                          style:
                              Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                                    color: SECONDARY_TEXT_COLOR,
                                    height: 1.35,
                                  ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 8.h,
              ),
              decoration: BoxDecoration(
                color: getPriorityColor(priority: todoTaskModel.priority)
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(999.r),
                border: Border.all(
                  color: getPriorityColor(priority: todoTaskModel.priority)
                      .withOpacity(0.35),
                  width: 1.w,
                ),
              ),
              child: Text(
                todoTaskModel.priority,
                style: Theme.of(context)
                    .primaryTextTheme
                    .headlineMedium
                    ?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: getPriorityColor(
                            priority: todoTaskModel.priority)),
              ),
            )
          ],
        ));
  }
}

// create a function that uses a case statement to return the priority color
Color getPriorityColor({required String priority}) {
  switch (priority) {
    case 'IMPORTANT':
      return Colors.red;
    case 'URGENT':
      return Colors.orange;
    case 'NORMAL':
      return Colors.green;
    default:
      return PRIMARY_COLOR;
  }
}
