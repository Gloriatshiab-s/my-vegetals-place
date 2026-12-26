import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';

void main() {
  test('assistant messages remain in their own discussion', () async {
    final provider = AgriProvider()..loadInitialData();
    expect(provider.messages, isEmpty);

    provider.startNewAssistantConversation();
    final firstId = provider.activeAssistantConversation!.id;
    await provider.addMessage('Comment arroser mes tomates ?');

    provider.startNewAssistantConversation();
    final secondId = provider.activeAssistantConversation!.id;
    expect(secondId, isNot(firstId));
    expect(provider.messages, isEmpty);

    await provider.addMessage('Quel pH convient au basilic ?');
    expect(provider.assistantConversations, hasLength(2));

    provider.selectAssistantConversation(firstId);
    expect(provider.messages.first.text, 'Comment arroser mes tomates ?');
    expect(
      provider.messages.where((message) => message.isUser),
      hasLength(1),
    );
  });
}
