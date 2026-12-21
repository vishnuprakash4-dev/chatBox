import '../models/chat_message.dart';
import '../models/conversation.dart';

abstract interface class ChatRepository {
  List<Conversation> fetchConversations();
}

class LocalChatRepository implements ChatRepository {
  @override
  List<Conversation> fetchConversations() {
    return [
      const Conversation(
        name: 'Jamie Morgan',
        role: 'Product Designer',
        initials: 'JM',
        preview: 'The new flows are looking great!',
        time: '10:42 AM',
        avatarColorValue: 0xFFE683B8,
        online: true,
        unread: 2,
        messages: [
          ChatMessage(
            text:
                'Hey! I just finished the first pass on the onboarding flows. Would love your eyes on it when you have a minute.',
            time: '10:30 AM',
            isMine: false,
          ),
          ChatMessage(
            text:
                'Absolutely, sending you my notes now. The direction feels really clear so far.',
            time: '10:35 AM',
            isMine: true,
          ),
          ChatMessage(
            text:
                'The new flows are looking great! I tightened up the empty states and added the motion specs.',
            time: '10:42 AM',
            isMine: false,
          ),
          ChatMessage(
            text: 'onboarding-flows-v2.fig',
            time: '10:42 AM',
            isMine: false,
            kind: MessageKind.file,
            fileName: 'onboarding-flows-v2.fig',
            fileSize: '4.8 MB',
          ),
        ],
      ),
      const Conversation(
        name: 'Theo Wilson',
        role: 'Engineering Lead',
        initials: 'TW',
        preview: 'Let’s ship it 🚀',
        time: '9:18 AM',
        avatarColorValue: 0xFF5C9DDB,
        online: true,
        messages: [
          ChatMessage(
            text: 'The build is green on my end.',
            time: '9:05 AM',
            isMine: false,
          ),
          ChatMessage(text: 'Let’s ship it 🚀', time: '9:18 AM', isMine: false),
        ],
      ),
      const Conversation(
        name: 'Lena Patel',
        role: 'Marketing',
        initials: 'LP',
        preview: 'Can you review the launch copy?',
        time: 'Yesterday',
        avatarColorValue: 0xFFE5A354,
        unread: 1,
        messages: [
          ChatMessage(
            text: 'Can you review the launch copy?',
            time: 'Yesterday',
            isMine: false,
          ),
          ChatMessage(
            text: 'I will take a look this afternoon.',
            time: 'Yesterday',
            isMine: true,
          ),
        ],
      ),
      const Conversation(
        name: 'Studio Team',
        role: '8 members',
        initials: 'ST',
        preview: 'Mina shared 3 photos',
        time: 'Yesterday',
        avatarColorValue: 0xFF7C73E6,
        messages: [
          ChatMessage(
            text: 'Mina shared 3 photos',
            time: 'Yesterday',
            isMine: false,
          ),
          ChatMessage(
            text: 'These are beautiful. Adding them to the board.',
            time: 'Yesterday',
            isMine: true,
          ),
        ],
      ),
      const Conversation(
        name: 'Alex Rivera',
        role: 'Founder',
        initials: 'AR',
        preview: 'Thanks for jumping on that.',
        time: 'Mon',
        avatarColorValue: 0xFFEF9D65,
        messages: [
          ChatMessage(
            text: 'Thanks for jumping on that.',
            time: 'Mon',
            isMine: false,
          ),
          ChatMessage(
            text: 'Of course — happy to help.',
            time: 'Mon',
            isMine: true,
          ),
        ],
      ),
      const Conversation(
        name: 'Nora Kim',
        role: 'Research',
        initials: 'NK',
        preview: 'The interview notes are ready.',
        time: 'Mon',
        avatarColorValue: 0xFF5BC2B0,
        messages: [
          ChatMessage(
            text: 'The interview notes are ready.',
            time: 'Mon',
            isMine: false,
          ),
        ],
      ),
    ];
  }
}
