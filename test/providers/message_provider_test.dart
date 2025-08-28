import 'package:flutter_test/flutter_test.dart';
import 'package:meshtastic_ui/providers/message_provider.dart';
import 'package:meshtastic_ui/models/message.dart';

void main() {
  group('MessageProvider', () {
    late MessageProvider provider;

    setUp(() {
      provider = MessageProvider();
    });

    test('should start with empty messages', () {
      expect(provider.messages, isEmpty);
      expect(provider.conversations, isEmpty);
      expect(provider.currentMessages, isEmpty);
      expect(provider.selectedConversation, isNull);
      expect(provider.selectedConversationName, isNull);
    });

    test('should add message correctly', () {
      final message = Message(
        id: 'msg-1',
        text: 'Hello',
        fromId: 'node-001',
        fromName: 'Alice',
        timestamp: DateTime.now(),
        isIncoming: true,
      );

      provider.addMessage(message);

      expect(provider.messages.length, 1);
      expect(provider.messages.first.id, 'msg-1');
      expect(provider.messages.first.text, 'Hello');
    });

    test('should create conversations from messages', () {
      final now = DateTime.now();
      
      provider.addMessage(Message(
        id: 'msg-1',
        text: 'Hello',
        fromId: 'node-001',
        fromName: 'Alice',
        timestamp: now.subtract(Duration(minutes: 10)),
        isIncoming: true,
      ));
      
      provider.addMessage(Message(
        id: 'msg-2',
        text: 'Hi there',
        fromId: 'node-001',
        fromName: 'Alice',
        timestamp: now.subtract(Duration(minutes: 5)),
        isIncoming: true,
      ));
      
      provider.addMessage(Message(
        id: 'msg-3',
        text: 'How are you?',
        fromId: 'node-002',
        fromName: 'Bob',
        timestamp: now,
        isIncoming: true,
      ));

      final conversations = provider.conversations;
      
      expect(conversations.length, 2);
      expect(conversations[0]['id'], 'node-002'); // Most recent first
      expect(conversations[0]['name'], 'Bob');
      expect(conversations[0]['lastMessage'], 'How are you?');
      
      expect(conversations[1]['id'], 'node-001');
      expect(conversations[1]['name'], 'Alice');
      expect(conversations[1]['lastMessage'], 'Hi there'); // Latest message from Alice
    });

    test('should select conversation and filter messages', () {
      final now = DateTime.now();
      
      provider.addMessage(Message(
        id: 'msg-1',
        text: 'From Alice',
        fromId: 'node-001',
        fromName: 'Alice',
        timestamp: now,
        isIncoming: true,
      ));
      
      provider.addMessage(Message(
        id: 'msg-2',
        text: 'From Bob',
        fromId: 'node-002',
        fromName: 'Bob',
        timestamp: now,
        isIncoming: true,
      ));
      
      provider.addMessage(Message(
        id: 'msg-3',
        text: 'To Alice',
        fromId: 'self',
        toId: 'node-001',
        toName: 'Alice',
        timestamp: now,
        isIncoming: false,
      ));

      provider.selectConversation('node-001');

      expect(provider.selectedConversation, 'node-001');
      expect(provider.selectedConversationName, 'Alice');
      expect(provider.currentMessages.length, 2); // Messages from and to Alice
      expect(provider.currentMessages.any((m) => m.text == 'From Alice'), true);
      expect(provider.currentMessages.any((m) => m.text == 'To Alice'), true);
      expect(provider.currentMessages.any((m) => m.text == 'From Bob'), false);
    });

    test('should send message correctly', () {
      provider.sendMessage('Test message', 'node-001');

      expect(provider.messages.length, 1);
      final message = provider.messages.first;
      expect(message.text, 'Test message');
      expect(message.fromId, 'self');
      expect(message.fromName, 'You');
      expect(message.toId, 'node-001');
      expect(message.isIncoming, false);
      expect(message.type, MessageType.direct);
    });

    test('should sort current messages by timestamp (newest first)', () {
      final now = DateTime.now();
      
      provider.addMessage(Message(
        id: 'msg-1',
        text: 'Oldest',
        fromId: 'node-001',
        timestamp: now.subtract(Duration(hours: 2)),
        isIncoming: true,
      ));
      
      provider.addMessage(Message(
        id: 'msg-2',
        text: 'Middle',
        fromId: 'node-001',
        timestamp: now.subtract(Duration(hours: 1)),
        isIncoming: true,
      ));
      
      provider.addMessage(Message(
        id: 'msg-3',
        text: 'Newest',
        fromId: 'node-001',
        timestamp: now,
        isIncoming: true,
      ));

      provider.selectConversation('node-001');
      final currentMessages = provider.currentMessages;

      expect(currentMessages.length, 3);
      expect(currentMessages[0].text, 'Newest');
      expect(currentMessages[1].text, 'Middle');
      expect(currentMessages[2].text, 'Oldest');
    });

    test('should handle broadcast messages in conversations', () {
      provider.addMessage(Message(
        id: 'msg-1',
        text: 'Broadcast to all',
        fromId: 'self',
        timestamp: DateTime.now(),
        isIncoming: false,
        type: MessageType.broadcast,
      ));

      final conversations = provider.conversations;
      expect(conversations.length, 1);
      expect(conversations[0]['id'], 'broadcast');
      expect(conversations[0]['lastMessage'], 'Broadcast to all');
    });

    test('should clear conversation selection', () {
      provider.selectConversation('node-001');
      expect(provider.selectedConversation, 'node-001');
      
      provider.selectConversation(null);
      expect(provider.selectedConversation, isNull);
      expect(provider.currentMessages, isEmpty);
    });

    test('should handle conversations with no name', () {
      provider.addMessage(Message(
        id: 'msg-1',
        text: 'Hello',
        fromId: 'node-unknown',
        timestamp: DateTime.now(),
        isIncoming: true,
      ));

      final conversations = provider.conversations;
      expect(conversations.length, 1);
      expect(conversations[0]['name'], 'node-unknown');
    });
  });
}