enum MessageKind { text, file }

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.time,
    required this.isMine,
    this.read = true,
    this.kind = MessageKind.text,
    this.fileName,
    this.fileSize,
  });

  final String text;
  final String time;
  final bool isMine;
  final bool read;
  final MessageKind kind;
  final String? fileName;
  final String? fileSize;
}
