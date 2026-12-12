import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/gemini_service.dart';
import '../services/storage_service.dart';

class ChatProvider extends ChangeNotifier {
  List<ChatMessage> _messages = [];
  bool _isTyping = false;

  ChatProvider() {
    _loadHistory();
  }

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;

  void _loadHistory() {
    _messages = StorageService.loadChatHistory();
    if (_messages.isEmpty) {
      final welcome = ChatMessage(
        text:
            'Hey there! I\'m Peachy 🍊✨ Your personal Preply buddy! Ask me to plan your day, check what\'s due soon, or help prep for your next quiz!',
        isUser: false,
      );
      _messages.add(welcome);
      StorageService.saveChatMessage(welcome);
    }
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isTyping) return;

    final userMsg = ChatMessage(text: trimmed, isUser: true);
    _messages.add(userMsg);
    await StorageService.saveChatMessage(userMsg);

    _isTyping = true;
    notifyListeners();

    final replyText = await GeminiService.askPeachy(trimmed);

    final peachyMsg = ChatMessage(text: replyText, isUser: false);
    _messages.add(peachyMsg);
    await StorageService.saveChatMessage(peachyMsg);

    _isTyping = false;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await StorageService.clearChatHistory();
    _messages.clear();
    _loadHistory();
  }
}
