import 'chat_message.dart';

class Conversation {
  const Conversation({
    required this.name,
    required this.role,
    required this.initials,
    required this.preview,
    required this.time,
    required this.avatarColorValue,
    required this.messages,
    this.online = false,
    this.unread = 0,
  });

  final String name;
  final String role;
  final String initials;
  final String preview;
  final String time;
  final int avatarColorValue;
  final bool online;
  final int unread;
  final List<ChatMessage> messages;

  Conversation copyWith({
    String? preview,
    String? time,
    int? unread,
    List<ChatMessage>? messages,
  }) {
    return Conversation(
      name: name,
      role: role,
      initials: initials,
      preview: preview ?? this.preview,
      time: time ?? this.time,
      avatarColorValue: avatarColorValue,
      online: online,
      unread: unread ?? this.unread,
      messages: messages ?? this.messages,
    );
  }
}
