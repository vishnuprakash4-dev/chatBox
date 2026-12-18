import 'package:flutter/material.dart';

void main() {
  runApp(const ChatboxApp());
}

const _ink = Color(0xFF182230);
const _muted = Color(0xFF778196);
const _line = Color(0xFFE7EAF0);
const _canvas = Color(0xFFF7F8FC);
const _violet = Color(0xFF5B5FEF);
const _violetSoft = Color(0xFFEEEDFF);

class ChatboxApp extends StatelessWidget {
  const ChatboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chatbox',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: _violet,
              brightness: Brightness.light,
            ).copyWith(
              primary: _violet,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: _ink, fontSize: 14),
          titleMedium: TextStyle(
            color: _ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      home: const ChatHomePage(),
    );
  }
}

enum MessageKind { text, file }

class ChatMessage {
  ChatMessage({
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

class Conversation {
  Conversation({
    required this.name,
    required this.role,
    required this.initials,
    required this.preview,
    required this.time,
    required this.accent,
    required this.messages,
    this.online = false,
    this.unread = 0,
  });

  final String name;
  final String role;
  final String initials;
  String preview;
  String time;
  final Color accent;
  final bool online;
  int unread;
  final List<ChatMessage> messages;
}

class ChatHomePage extends StatefulWidget {
  const ChatHomePage({super.key});

  @override
  State<ChatHomePage> createState() => _ChatHomePageState();
}

class _ChatHomePageState extends State<ChatHomePage> {
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  final _composerFocusNode = FocusNode();
  final _conversations = _seedConversations();

  int _selectedIndex = 0;
  int _selectedNav = 0;
  bool _mobileShowsChat = false;
  String _searchQuery = '';

  Conversation get _selectedConversation => _conversations[_selectedIndex];

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    _composerFocusNode.dispose();
    super.dispose();
  }

  void _selectConversation(int index, {bool showChat = false}) {
    setState(() {
      _selectedIndex = index;
      _conversations[index].unread = 0;
      _mobileShowsChat = showChat;
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _selectedConversation.messages.add(
        ChatMessage(text: text, time: 'Just now', isMine: true),
      );
      _selectedConversation.preview = text;
      _selectedConversation.time = 'now';
      _selectedConversation.unread = 0;
      _messageController.clear();
    });
    _composerFocusNode.requestFocus();
  }

  void _showActionMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          width: 320,
          duration: const Duration(milliseconds: 1800),
        ),
      );
  }

  List<Conversation> get _filteredConversations {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _conversations;
    return _conversations
        .where(
          (conversation) =>
              conversation.name.toLowerCase().contains(query) ||
              conversation.role.toLowerCase().contains(query) ||
              conversation.preview.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return _buildMobileLayout();
        }

        return _buildDesktopLayout(constraints.maxWidth);
      },
    );
  }

  Widget _buildDesktopLayout(double width) {
    final showDetails = width >= 1180;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            _NavigationRail(
              selectedIndex: _selectedNav,
              onSelected: (index) {
                setState(() => _selectedNav = index);
                if (index != 0) {
                  _showActionMessage('That workspace is coming soon');
                }
              },
            ),
            SizedBox(
              width: width >= 980 ? 350 : 310,
              child: _buildConversationPanel(),
            ),
            Expanded(child: _buildChatPanel()),
            if (showDetails) SizedBox(width: 282, child: _buildDetailsPanel()),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      body: SafeArea(
        child: _mobileShowsChat
            ? _buildChatPanel(isMobile: true)
            : _buildConversationPanel(isMobile: true),
      ),
    );
  }

  Widget _buildConversationPanel({bool isMobile = false}) {
    final conversations = _filteredConversations;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: isMobile ? null : const Border(right: BorderSide(color: _line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(isMobile ? 22 : 28, 24, 20, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Messages',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                ),
                _RoundIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'New message',
                  onPressed: () =>
                      _showActionMessage('New message composer opened'),
                  filled: true,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search conversations',
                hintStyle: const TextStyle(color: _muted, fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 17),
                      )
                    : null,
                filled: true,
                fillColor: _canvas,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 20, 8),
            child: Row(
              children: [
                const Text(
                  'All conversations',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const Spacer(),
                Text(
                  '${conversations.length}',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: conversations.isEmpty
                ? const Center(
                    child: Text(
                      'No conversations found',
                      style: TextStyle(color: _muted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    itemCount: conversations.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final conversation = conversations[index];
                      final sourceIndex = _conversations.indexOf(conversation);
                      return _ConversationTile(
                        conversation: conversation,
                        selected: sourceIndex == _selectedIndex,
                        onTap: () => _selectConversation(
                          sourceIndex,
                          showChat: isMobile,
                        ),
                      );
                    },
                  ),
          ),
          if (!isMobile)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: _UpgradeCard(
                onPressed: () =>
                    _showActionMessage('You are already on the best plan'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChatPanel({bool isMobile = false}) {
    final conversation = _selectedConversation;
    return Container(
      color: _canvas,
      child: Column(
        children: [
          _ChatHeader(
            conversation: conversation,
            isMobile: isMobile,
            onBack: isMobile
                ? () => setState(() => _mobileShowsChat = false)
                : null,
            onCall: () =>
                _showActionMessage('Starting a call with ${conversation.name}'),
            onMore: () => _showActionMessage('Conversation options opened'),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 18 : 38,
                28,
                isMobile ? 18 : 38,
                24,
              ),
              itemCount: conversation.messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const _DateDivider(label: 'Today');
                }
                final message = conversation.messages[index - 1];
                return _MessageBubble(
                  message: message,
                  accent: conversation.accent,
                );
              },
            ),
          ),
          _MessageComposer(
            controller: _messageController,
            focusNode: _composerFocusNode,
            onSend: _sendMessage,
            onAttachment: () => _showActionMessage('Attachment picker opened'),
            onEmoji: () => _showActionMessage('Emoji picker opened'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsPanel() {
    final conversation = _selectedConversation;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(22, 32, 22, 20),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: _RoundIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'More options',
              onPressed: () => _showActionMessage('More options opened'),
            ),
          ),
          const SizedBox(height: 8),
          _Avatar(
            initials: conversation.initials,
            color: conversation.accent,
            radius: 39,
            online: conversation.online,
          ),
          const SizedBox(height: 14),
          Text(
            conversation.name,
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            conversation.role,
            style: const TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ProfileAction(
                icon: Icons.call_outlined,
                label: 'Call',
                onTap: () => _showActionMessage(
                  'Starting a call with ${conversation.name}',
                ),
              ),
              const SizedBox(width: 20),
              _ProfileAction(
                icon: Icons.videocam_outlined,
                label: 'Video',
                onTap: () => _showActionMessage(
                  'Starting video with ${conversation.name}',
                ),
              ),
              const SizedBox(width: 20),
              _ProfileAction(
                icon: Icons.person_add_alt_1_outlined,
                label: 'Profile',
                onTap: () => _showActionMessage('Profile opened'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Divider(color: _line, height: 1),
          const SizedBox(height: 20),
          _InfoRow(
            icon: Icons.photo_library_outlined,
            label: 'Shared media',
            value: '12',
            onTap: () => _showActionMessage('Shared media opened'),
          ),
          _InfoRow(
            icon: Icons.link_rounded,
            label: 'Shared links',
            value: '4',
            onTap: () => _showActionMessage('Shared links opened'),
          ),
          _InfoRow(
            icon: Icons.notifications_none_rounded,
            label: 'Notifications',
            value: 'On',
            onTap: () => _showActionMessage('Notification settings opened'),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: () =>
                _showActionMessage('This conversation was archived'),
            icon: const Icon(Icons.archive_outlined, size: 17),
            label: const Text('Archive conversation'),
            style: TextButton.styleFrom(foregroundColor: _muted),
          ),
        ],
      ),
    );
  }
}

class _NavigationRail extends StatelessWidget {
  const _NavigationRail({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _violet,
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x295B5FEF),
                  blurRadius: 16,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: const Icon(
              Icons.forum_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(height: 48),
          _RailItem(
            icon: Icons.chat_bubble_rounded,
            label: 'Chats',
            active: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          _RailItem(
            icon: Icons.people_alt_outlined,
            label: 'People',
            active: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
          _RailItem(
            icon: Icons.star_border_rounded,
            label: 'Saved',
            active: selectedIndex == 2,
            onTap: () => onSelected(2),
          ),
          const Spacer(),
          _RailItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            active: selectedIndex == 3,
            onTap: () => onSelected(3),
          ),
          const SizedBox(height: 12),
          const _Avatar(initials: 'AR', color: Color(0xFFEF9D65), radius: 17),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 58,
          height: 59,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: active ? _violetSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: active ? _violet : _muted, size: 22),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.selected,
    required this.onTap,
  });

  final Conversation conversation;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _violetSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(
            children: [
              _Avatar(
                initials: conversation.initials,
                color: conversation.accent,
                radius: 22,
                online: conversation.online,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _ink,
                              fontSize: 13,
                              fontWeight: conversation.unread > 0
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          conversation.time,
                          style: TextStyle(
                            color: conversation.unread > 0 ? _violet : _muted,
                            fontSize: 10,
                            fontWeight: conversation.unread > 0
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: conversation.unread > 0 ? _ink : _muted,
                              fontSize: 11,
                              fontWeight: conversation.unread > 0
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (conversation.unread > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 18,
                            height: 18,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: _violet,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${conversation.unread}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.conversation,
    required this.isMobile,
    required this.onBack,
    required this.onCall,
    required this.onMore,
  });

  final Conversation conversation;
  final bool isMobile;
  final VoidCallback? onBack;
  final VoidCallback onCall;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 18 : 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            _RoundIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back to conversations',
              onPressed: onBack!,
            ),
            const SizedBox(width: 10),
          ],
          _Avatar(
            initials: conversation.initials,
            color: conversation.accent,
            radius: 22,
            online: conversation.online,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conversation.name,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: conversation.online
                            ? const Color(0xFF43C47A)
                            : _muted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      conversation.online ? 'Active now' : 'Offline',
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _RoundIconButton(
            icon: Icons.phone_outlined,
            tooltip: 'Call',
            onPressed: onCall,
          ),
          const SizedBox(width: 7),
          _RoundIconButton(
            icon: Icons.videocam_outlined,
            tooltip: 'Video call',
            onPressed: () => _showSnack(context, 'Starting video call'),
          ),
          const SizedBox(width: 7),
          _RoundIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: 'More options',
            onPressed: onMore,
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.accent});

  final ChatMessage message;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = message.isMine ? _violet : Colors.white;
    final textColor = message.isMine ? Colors.white : _ink;
    return Align(
      alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 17),
        child: Row(
          mainAxisAlignment: message.isMine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!message.isMine) ...[
              _Avatar(initials: 'JM', color: accent, radius: 15),
              const SizedBox(width: 9),
            ],
            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: message.kind == MessageKind.file
                    ? const EdgeInsets.all(10)
                    : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(17),
                    topRight: const Radius.circular(17),
                    bottomLeft: Radius.circular(message.isMine ? 17 : 4),
                    bottomRight: Radius.circular(message.isMine ? 4 : 17),
                  ),
                  boxShadow: message.isMine
                      ? null
                      : const [
                          BoxShadow(
                            color: Color(0x08000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                ),
                child: message.kind == MessageKind.file
                    ? _FileAttachment(message: message, dark: message.isMine)
                    : Text(
                        message.text,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
              ),
            ),
            if (message.isMine) ...[
              const SizedBox(width: 8),
              Icon(
                message.read ? Icons.done_all_rounded : Icons.check_rounded,
                color: message.read ? _violet : _muted,
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FileAttachment extends StatelessWidget {
  const _FileAttachment({required this.message, required this.dark});

  final ChatMessage message;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : _ink;
    final secondary = dark ? const Color(0xC8FFFFFF) : _muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: dark ? const Color(0x38FFFFFF) : _violetSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.description_outlined,
            color: dark ? Colors.white : _violet,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.fileName ?? 'Attachment',
              style: TextStyle(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              message.fileSize ?? 'File',
              style: TextStyle(color: secondary, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(width: 18),
        Icon(Icons.download_outlined, color: secondary, size: 18),
      ],
    );
  }
}

class _DateDivider extends StatelessWidget {
  const _DateDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Row(
        children: [
          const Expanded(child: Divider(color: _line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              label,
              style: const TextStyle(
                color: _muted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Expanded(child: Divider(color: _line)),
        ],
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onAttachment,
    required this.onEmoji,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final VoidCallback onAttachment;
  final VoidCallback onEmoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
      color: _canvas,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _RoundIconButton(
            icon: Icons.add_rounded,
            tooltip: 'Add attachment',
            onPressed: onAttachment,
            filled: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Write a message...',
                hintStyle: const TextStyle(color: _muted, fontSize: 13),
                suffixIcon: IconButton(
                  onPressed: onEmoji,
                  icon: const Icon(
                    Icons.sentiment_satisfied_alt_outlined,
                    size: 20,
                  ),
                  color: _muted,
                  tooltip: 'Add emoji',
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: onSend,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _violet,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x315B5FEF),
                    blurRadius: 13,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_upward_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B5FEF), Color(0xFF7E6BF2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFFFFD785),
            size: 18,
          ),
          const SizedBox(height: 9),
          const Text(
            'Make space for\nbetter conversations.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 11),
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _violet,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Explore Plus',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.initials,
    required this.color,
    required this.radius,
    this.online = false,
  });

  final String initials;
  final Color color;
  final double radius;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: color.withAlpha(38),
          child: Text(
            initials,
            style: TextStyle(
              color: color,
              fontSize: radius * 0.42,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (online)
          Positioned(
            right: -1,
            bottom: 0,
            child: Container(
              width: radius * 0.42,
              height: radius * 0.42,
              decoration: BoxDecoration(
                color: const Color(0xFF43C47A),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? _violetSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: filled ? _violet : _muted, size: 19),
          ),
        ),
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Icon(icon, color: _violet, size: 19),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Icon(icon, color: _muted, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: _ink, fontSize: 12),
              ),
            ),
            Text(value, style: const TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(width: 3),
            const Icon(Icons.chevron_right_rounded, color: _muted, size: 18),
          ],
        ),
      ),
    );
  }
}

void _showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        width: 280,
        duration: const Duration(milliseconds: 1600),
      ),
    );
}

List<Conversation> _seedConversations() {
  return [
    Conversation(
      name: 'Jamie Morgan',
      role: 'Product Designer',
      initials: 'JM',
      preview: 'The new flows are looking great!',
      time: '10:42 AM',
      accent: const Color(0xFFE683B8),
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
    Conversation(
      name: 'Theo Wilson',
      role: 'Engineering Lead',
      initials: 'TW',
      preview: 'Let’s ship it 🚀',
      time: '9:18 AM',
      accent: const Color(0xFF5C9DDB),
      online: true,
      unread: 0,
      messages: [
        ChatMessage(
          text: 'The build is green on my end.',
          time: '9:05 AM',
          isMine: false,
        ),
        ChatMessage(text: 'Let’s ship it 🚀', time: '9:18 AM', isMine: false),
      ],
    ),
    Conversation(
      name: 'Lena Patel',
      role: 'Marketing',
      initials: 'LP',
      preview: 'Can you review the launch copy?',
      time: 'Yesterday',
      accent: const Color(0xFFE5A354),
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
    Conversation(
      name: 'Studio Team',
      role: '8 members',
      initials: 'ST',
      preview: 'Mina shared 3 photos',
      time: 'Yesterday',
      accent: const Color(0xFF7C73E6),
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
    Conversation(
      name: 'Alex Rivera',
      role: 'Founder',
      initials: 'AR',
      preview: 'Thanks for jumping on that.',
      time: 'Mon',
      accent: const Color(0xFFEF9D65),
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
    Conversation(
      name: 'Nora Kim',
      role: 'Research',
      initials: 'NK',
      preview: 'The interview notes are ready.',
      time: 'Mon',
      accent: const Color(0xFF5BC2B0),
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
