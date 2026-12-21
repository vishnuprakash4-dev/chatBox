import 'package:flutter_test/flutter_test.dart';

import 'package:chatbox/data/repositories/chat_repository.dart';
import 'package:chatbox/presentation/viewmodels/chat_view_model.dart';

void main() {
  late ChatViewModel viewModel;

  setUp(() {
    viewModel = ChatViewModel(repository: LocalChatRepository());
  });

  tearDown(() {
    viewModel.dispose();
  });

  test('filters conversations through the ViewModel', () {
    viewModel.setSearchQuery('marketing');

    expect(viewModel.filteredConversations, hasLength(1));
    expect(viewModel.filteredConversations.single.name, 'Lena Patel');
  });

  test('sending a message updates the selected conversation', () {
    viewModel.sendMessage('Hello from the ViewModel');

    expect(viewModel.selectedConversation.preview, 'Hello from the ViewModel');
    expect(
      viewModel.selectedConversation.messages.last.text,
      'Hello from the ViewModel',
    );
    expect(viewModel.selectedConversation.messages.last.isMine, isTrue);
  });
}
