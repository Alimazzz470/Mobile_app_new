import 'package:taxiapp_mobile/core/entities/todo_tasks/todo_tasks.dart';
import 'package:taxiapp_mobile/shared/pagination/model.dart';

class LeaveListModel extends PaginatedResponse<TodoTaskModel> {
  LeaveListModel(Map<String, dynamic> json) : super(json: json);

  @override
  TodoTaskModel parserFunction(Map<String, dynamic> json) =>
      TodoTaskModel.fromJson(json);
}

class TodoTaskModel extends TodoTasks {
  const TodoTaskModel({
    required String id,
    required String title,
    required String description,
    required List<String> urls,
    required String userId,
    required String priority,
    required List<String> departments,
    required List<TaskUserStatus> taskUserStatus,
    required String status,
    required String createdAt,
  }) : super(
          id: id,
          title: title,
          description: description,
          urls: urls,
          userId: userId,
          priority: priority,
          taskUserStatus: taskUserStatus,
          departments: departments,
          status: status,
          createdAt: createdAt,
        );

  factory TodoTaskModel.fromJson(Map<String, dynamic> data) {
    final urls = data['urls'];
    final departments = data['departments'];
    final taskUserStatus = data['taskUserStatus'];

    return TodoTaskModel(
      id: data['id']?.toString() ?? '',
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      urls: urls is List
          ? urls.map((e) => e.toString()).toList(growable: false)
          : const [],
      userId: data['userId']?.toString() ?? '',
      priority: data['priority']?.toString() ?? '',
      departments: departments is List
          ? departments.map((e) => e.toString()).toList(growable: false)
          : const [],
      taskUserStatus: taskUserStatus is List
          ? taskUserStatus
              .whereType<Map>()
              .map((e) => TaskUserStatusModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .toList(growable: false)
          : const [],
      status: data['status']?.toString() ?? '',
      createdAt: data['createdAt']?.toString() ?? '',
    );
  }
}

class TaskUserStatusModel extends TaskUserStatus {
  const TaskUserStatusModel({
    required TaskUser taskUser,
    required String status,
  }) : super(
          taskUser: taskUser,
          status: status,
        );

  factory TaskUserStatusModel.fromJson(Map<String, dynamic> data) {
    final user = data['user'];

    return TaskUserStatusModel(
      taskUser: user is Map
          ? TaskUserModel.fromJson(Map<String, dynamic>.from(user))
          : TaskUserModel.empty(),
      status: data['status']?.toString() ?? '',
    );
  }
}

class TaskUserModel extends TaskUser {
  const TaskUserModel({
    required String userId,
    required String createdAt,
    required String updatedAt,
  }) : super(
          userId: userId,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  factory TaskUserModel.fromJson(Map<String, dynamic> data) {
    return TaskUserModel(
      userId: data['id']?.toString() ?? '',
      createdAt: data['createdAt']?.toString() ?? '',
      updatedAt: data['updatedAt']?.toString() ?? '',
    );
  }

  factory TaskUserModel.empty() {
    return const TaskUserModel(
      userId: '',
      createdAt: '',
      updatedAt: '',
    );
  }
}
