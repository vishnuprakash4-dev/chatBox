import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../presentation/viewmodels/chat_view_model.dart';
import '../widgets/chat_widgets.dart';

class ChatHomeScreen extends StatefulWidget {
  const ChatHomeScreen({super.key});

  @override
  State<ChatHomeScreen> createState() => _ChatHomeScreenState();
}

class _ChatHomeScreenState extends State<ChatHomeScreen> {
  final _searchController = TextEditingController();
  final _messageController = TextEditingController();
  final _composerFocusNode = FocusNode();
  late final ChatViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChatViewModel();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    _composerFocusNode.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _viewModel.sendMessage(text);
    _messageController.clear();
    _composerFocusNode.requestFocus();
  }

  void _showActionMessage(String message) {
    showActionSnack(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 760) {
              return _buildMobileLayout();
            }
            return _buildDesktopLayout(constraints.maxWidth);
          },
        );
      },
    );
  }

  Widget _buildDesktopLayout(double width) {
    final showDetails = width >= 1180;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            AppNavigationRail(
              selectedIndex: _viewModel.selectedNav,
              onSelected: (index) {
                _viewModel.selectNavigation(index);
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
        child: _viewModel.mobileShowsChat
            ? _buildChatPanel(isMobile: true)
            : _buildConversationPanel(isMobile: true),
      ),
    );
  }

  Widget _buildConversationPanel({bool isMobile = false}) {
    final conversations = _viewModel.filteredConversations;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: isMobile
            ? null
            : const Border(right: BorderSide(color: AppColors.line)),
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
                      color: AppColors.ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                ),
                RoundIconButton(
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
              onChanged: _viewModel.setSearchQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search conversations',
                hintStyle: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _viewModel.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close_rounded, size: 17),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.canvas,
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
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const Spacer(),
                Text(
                  '${conversations.length}',
                  style: const TextStyle(
                    color: AppColors.muted,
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
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    itemCount: conversations.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final conversation = conversations[index];
                      final sourceIndex = _viewModel.conversations.indexWhere(
                        (item) => item.name == conversation.name,
                      );
                      return ConversationTile(
                        conversation: conversation,
                        selected: sourceIndex == _viewModel.selectedIndex,
                        onTap: () => _viewModel.selectConversation(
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
              child: UpgradeCard(
                onPressed: () =>
                    _showActionMessage('You are already on the best plan'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChatPanel({bool isMobile = false}) {
    final conversation = _viewModel.selectedConversation;
    return Container(
      color: AppColors.canvas,
      child: Column(
        children: [
          ChatHeader(
            conversation: conversation,
            isMobile: isMobile,
            onBack: isMobile ? _viewModel.showConversationListOnMobile : null,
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
                if (index == 0) return const DateDivider(label: 'Today');
                return MessageBubble(
                  message: conversation.messages[index - 1],
                  accent: Color(conversation.avatarColorValue),
                );
              },
            ),
          ),
          MessageComposer(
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
    final conversation = _viewModel.selectedConversation;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(22, 32, 22, 20),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: RoundIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'More options',
              onPressed: () => _showActionMessage('More options opened'),
            ),
          ),
          const SizedBox(height: 8),
          Avatar(
            initials: conversation.initials,
            color: Color(conversation.avatarColorValue),
            radius: 39,
            online: conversation.online,
          ),
          const SizedBox(height: 14),
          Text(
            conversation.name,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            conversation.role,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ProfileAction(
                icon: Icons.call_outlined,
                label: 'Call',
                onTap: () => _showActionMessage(
                  'Starting a call with ${conversation.name}',
                ),
              ),
              const SizedBox(width: 20),
              ProfileAction(
                icon: Icons.videocam_outlined,
                label: 'Video',
                onTap: () => _showActionMessage(
                  'Starting video with ${conversation.name}',
                ),
              ),
              const SizedBox(width: 20),
              ProfileAction(
                icon: Icons.person_add_alt_1_outlined,
                label: 'Profile',
                onTap: () => _showActionMessage('Profile opened'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Divider(color: AppColors.line, height: 1),
          const SizedBox(height: 20),
          InfoRow(
            icon: Icons.photo_library_outlined,
            label: 'Shared media',
            value: '12',
            onTap: () => _showActionMessage('Shared media opened'),
          ),
          InfoRow(
            icon: Icons.link_rounded,
            label: 'Shared links',
            value: '4',
            onTap: () => _showActionMessage('Shared links opened'),
          ),
          InfoRow(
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
            style: TextButton.styleFrom(foregroundColor: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
