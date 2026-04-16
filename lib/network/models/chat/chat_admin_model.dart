import '../../../core/entities/chat/chat_admin.dart';
import '../../../shared/helpers/app_assets.dart';

class ChatAdminModel extends ChatAdmin {
  const ChatAdminModel._({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.organizationId,
    required super.avatar,
  });

  factory ChatAdminModel.fromJson(Map<String, dynamic> json) {
    return ChatAdminModel._(
      id: json["id"]?.toString() ?? '',
      firstName: json["firstName"]?.toString() ?? '',
      lastName: json["lastName"]?.toString() ?? '',
      email: json["email"]?.toString() ?? '',
      organizationId: json["organizationId"]?.toString() ?? '',
      avatar: json["avatar"]?.toString() ?? USER_PLACEHOLDER_IMAGE,
    );
  }
}
