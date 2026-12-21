import 'package:flutter/foundation.dart';

import '../../data/models/chat_message.dart';
import '../../data/models/conversation.dart';
import '../../data/repositories/chat_repository.dart';

class ChatViewModel extends ChangeNotifier {
  ChatViewModel({ChatRepository? repository})
    : _repository = repository ?? LocalChatRepository(),
      _conversations = [] {
    _conversations = _repository.fetchConversations();
  }

  final ChatRepository _repository;
  List<Conversation> _conversations;
  int _selectedIndex = 0;
  int _selectedNav = 0;
  bool _mobileShowsChat = false;
  String _searchQuery = '';

  List<Conversation> get conversations => List.unmodifiable(_conversations);
  Conversation get selectedConversation => _conversations[_selectedIndex];
  int get selectedIndex => _selectedIndex;
  int get selectedNav => _selectedNav;
  bool get mobileShowsChat => _mobileShowsChat;

  List<Conversation> get filteredConversations {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return conversations;

    return _conversations
        .where(
          (conversation) =>
              conversation.name.toLowerCase().contains(query) ||
              conversation.role.toLowerCase().contains(query) ||
              conversation.preview.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectConversation(int index, {bool showChat = false}) {
    if (index < 0 || index >= _conversations.length) return;

    final conversation = _conversations[index];
    _conversations[index] = conversation.copyWith(unread: 0);
    _selectedIndex = index;
    _mobileShowsChat = showChat;
    notifyListeners();
  }

  void selectNavigation(int index) {
    _selectedNav = index;
    notifyListeners();
  }

  void showConversationListOnMobile() {
    _mobileShowsChat = false;
    notifyListeners();
  }

  void sendMessage(String text) {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    final conversation = selectedConversation;
    final messages = [
      ...conversation.messages,
      ChatMessage(text: trimmedText, time: 'Just now', isMine: true),
    ];
    _conversations[_selectedIndex] = conversation.copyWith(
      preview: trimmedText,
      time: 'now',
      unread: 0,
      messages: messages,
    );
    notifyListeners();
  }

  ChatRepository get repository => _repository;
}
