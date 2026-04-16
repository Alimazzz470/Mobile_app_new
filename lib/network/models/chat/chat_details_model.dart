import '../../../core/entities/chat/chat_details.dart';
import '../../../features/chat/chat_extensions.dart';

class ChatDetailsModel extends ChatDetails {
  const ChatDetailsModel._({
    required super.id,
    required super.adminId,
    required super.userId,
    required super.adminName,
    required super.userName,
    required super.adminAvatar,
    required super.userAvatar,
    required super.type,
    required super.lastSenderId,
    required super.lastMessage,
    required super.createdAt,
    required super.updatedAt,
    required super.userUnreadCount,
    required super.adminUnreadCount,
  });

  factory ChatDetailsModel.fromJson(Map<String, dynamic> json) {
    return ChatDetailsModel._(
      id: json["id"]?.toString() ?? '',
      adminId: json["adminId"]?.toString() ?? '',
      userId: json["userId"]?.toString() ?? '',
      adminName: json["adminName"]?.toString() ?? '',
      userName: json["userName"]?.toString() ?? '',
      adminAvatar: json["adminAvatar"]?.toString(),
      userAvatar: json["userAvatar"]?.toString(),
      type: json["type"] != null
          ? getMessageType(json["type"].toString())
          : MessageType.TEXT,
      lastSenderId: json["lastSenderId"]?.toString(),
      lastMessage: json["lastMessage"]?.toString(),
      createdAt: _tryDate(json["createdAt"]),
      updatedAt: _tryDate(json["updatedAt"]),
      userUnreadCount: _toInt(json["userUnreadCount"]),
      adminUnreadCount: _toInt(json["adminUnreadCount"]),
    );
  }

  static ChatDetailsModel? tryParse(Map<String, dynamic> json) {
    try {
      return ChatDetailsModel.fromJson(json);
    } catch (e, _) {
      return null;
    }
  }
}

DateTime _tryDate(dynamic value) {
  return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
}

int _toInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
