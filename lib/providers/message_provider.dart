import 'package:flutter/foundation.dart';
import '../models/message.dart';

class MessageProvider extends ChangeNotifier {
  List<Message> _messages = [];
  String? _selectedConversation;
  
  List<Message> get messages => _messages;
  String? get selectedConversation => _selectedConversation;
  
  List<Map<String, dynamic>> get conversations {
    final Map<String, Map<String, dynamic>> convMap = {};
    
    for (final message in _messages) {
      final conversationId = message.isIncoming ? message.fromId : message.toId ?? 'broadcast';
      final conversationName = message.isIncoming ? message.fromName : message.toName;
      
      if (!convMap.containsKey(conversationId)) {
        convMap[conversationId] = {
          'id': conversationId,
          'name': conversationName ?? conversationId,
          'lastMessage': message.text,
          'timestamp': message.timestamp,
        };
      } else {
        final existing = convMap[conversationId]!;
        if (message.timestamp.isAfter(existing['timestamp'] as DateTime)) {
          existing['lastMessage'] = message.text;
          existing['timestamp'] = message.timestamp;
        }
      }
    }
    
    return convMap.values.toList()
      ..sort((a, b) => (b['timestamp'] as DateTime)
          .compareTo(a['timestamp'] as DateTime));
  }
  
  List<Message> get currentMessages {
    if (_selectedConversation == null) return [];
    return _messages
        .where((msg) => 
            msg.fromId == _selectedConversation || 
            msg.toId == _selectedConversation)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
  
  String? get selectedConversationName {
    if (_selectedConversation == null) return null;
    final conv = conversations.firstWhere(
      (c) => c['id'] == _selectedConversation,
      orElse: () => {'name': _selectedConversation},
    );
    return conv['name'] as String?;
  }
  
  void selectConversation(String? conversationId) {
    _selectedConversation = conversationId;
    notifyListeners();
  }
  
  void sendMessage(String text, String toId) {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      fromId: 'self',
      fromName: 'You',
      toId: toId,
      timestamp: DateTime.now(),
      type: MessageType.direct,
      isIncoming: false,
    );
    
    _messages.add(message);
    notifyListeners();
  }
  
  void addMessage(Message message) {
    _messages.add(message);
    notifyListeners();
  }
}