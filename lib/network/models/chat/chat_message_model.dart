import '../../../core/entities/chat/chat_message.dart';
import '../../../features/chat/chat_extensions.dart';
import '../../../shared/pagination/model.dart';

class ChatMessageListModel extends PaginatedResponse<ChatMessage> {
  ChatMessageListModel(Map<String, dynamic> json) : super(json: json);

  @override
  ChatMessageModel parserFunction(Map<String, dynamic> json) => ChatMessageModel.fromJson(json);
}

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel._({
    required super.id,
    required super.message,
    required super.senderId,
    required super.type,
    required super.attachmentUrls,
    required super.messageDateTime,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final attachmentUrls = json["attachmentUrls"];

    return ChatMessageModel._(
      id: json["id"]?.toString() ?? '',
      message: json["message"]?.toString() ?? '',
      senderId: json["senderId"]?.toString() ?? '',
      type: json["type"] != null
          ? getMessageType(json["type"].toString())
          : MessageType.TEXT,
      attachmentUrls: attachmentUrls is List
          ? attachmentUrls.map((e) => e.toString()).toList(growable: false)
          : const [],
      messageDateTime: (DateTime.tryParse(json["createdAt"]?.toString() ?? '') ??
              DateTime.now())
          .toLocal(),
    );
  }

  static ChatMessageModel? tryParse(Map<String, dynamic> json) {
    try {
      return ChatMessageModel.fromJson(json);
    } catch (e, _) {
      return null;
    }
  }
}
