import '../../core/entities/user.dart';
import 'role_model.dart';

class UserModel extends User {
  const UserModel._({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.avatar,
    required super.organizationId,
    required super.organizationName,
    required super.isSubUser,
    required super.domain,
    required super.locationId,
    required super.locationName,
    required super.roles,
    required super.permissions,
    required super.departmentId,
    required super.organizationLogo,
    required super.createdAt,
    required super.updatedAt,
    required super.fcmToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> data) {
    final roles = data['roles'];
    final permissions = data['permissions'];

    return UserModel._(
      id: data['id']?.toString() ?? '',
      firstName: data['firstName']?.toString() ?? '',
      lastName: data['lastName']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      avatar: data['avatar']?.toString() ?? '',
      organizationId: data['organizationId']?.toString() ?? '',
      organizationName: data['organizationName']?.toString() ?? '',
      isSubUser: _toBool(data['isSubUser']),
      domain: data['domain']?.toString() ?? '',
      locationId: data['locationId']?.toString() ?? '',
      locationName: data['locationName']?.toString() ?? '',
      fcmToken: data['fcmToken']?.toString() ?? '',
      roles: roles is List
          ? roles
              .whereType<Map>()
              .map((role) => RoleModel.fromJson(
                    Map<String, dynamic>.from(role),
                  ))
              .toList(growable: false)
          : [],
      permissions: permissions is List
          ? permissions.map((permission) => permission.toString()).toList()
          : [],
      departmentId: data['departmentId']?.toString() ?? '',
      organizationLogo: data['organizationLogo']?.toString() ?? '',
      createdAt:
          data['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      updatedAt:
          data['updatedAt']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }
}

bool _toBool(dynamic value) {
  if (value is bool) return value;
  return value?.toString().toLowerCase() == 'true';
}
