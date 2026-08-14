import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../models/doubt_model.dart';
import '../services/firestore_service.dart';
import '../services/ai_service.dart';

class ChatProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final AIService _aiService = AIService();

  bool _isSending = false;
  bool get isSending => _isSending;

  Future<void> sendTextMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;
    _isSending = true;
    notifyListeners();

    final message = MessageModel(
      id: _firestoreService.newMessageId(),
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      text: text.trim(),
      timestamp: DateTime.now(),
    );
    await _firestoreService.sendMessage(message);

    _isSending = false;
    notifyListeners();
  }

  /// Marks a message as a doubt, creates a Doubt Board entry,
  /// and immediately requests an AI-generated suggested answer.
  Future<void> markAsDoubtAndGetAIAnswer({
    required String groupId,
    required String subject,
    required String askedBy,
    required String askedByName,
    required String questionText,
  }) async {
    final doubt = DoubtModel(
      id: '',
      groupId: groupId,
      askedBy: askedBy,
      askedByName: askedByName,
      questionText: questionText,
      timestamp: DateTime.now(),
    );
    final doubtId = await _firestoreService.createDoubt(doubt);

    final aiAnswer = await _aiService.getDoubtAnswer(questionText, subject);
    await _firestoreService.addDoubtReply(
      doubtId,
      DoubtReply(
        userId: 'ai_assistant',
        userName: 'AI Suggestion',
        text: aiAnswer,
        timestamp: DateTime.now(),
        isAI: true,
      ),
    );
  }

  Future<void> replyToDoubt({
    required String doubtId,
    required String userId,
    required String userName,
    required String text,
  }) async {
    await _firestoreService.addDoubtReply(
      doubtId,
      DoubtReply(
        userId: userId,
        userName: userName,
        text: text,
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> resolveDoubt(String doubtId) async {
    await _firestoreService.markDoubtResolved(doubtId);
  }

  /// StudyBot: send user message, get AI reply, save both to chat history.
  Future<void> sendMessageToStudyBot({
    required String uid,
    required String userName,
    required String text,
    required List<String> recentHistory,
  }) async {
    final chatId = 'studybot_$uid';

    final userMessage = MessageModel(
      id: _firestoreService.newMessageId(),
      chatId: chatId,
      senderId: uid,
      senderName: userName,
      text: text,
      timestamp: DateTime.now(),
    );
    await _firestoreService.sendMessage(userMessage);

    final aiReply = await _aiService.chatWithBot(text, recentHistory);

    final botMessage = MessageModel(
      id: _firestoreService.newMessageId(),
      chatId: chatId,
      senderId: 'studybot',
      senderName: 'StudyBot',
      text: aiReply,
      timestamp: DateTime.now(),
      isAI: true,
    );
    await _firestoreService.sendMessage(botMessage);
  }

  Stream<List<MessageModel>> messagesStream(String chatId) {
    return _firestoreService.getMessages(chatId);
  }

  Stream<List<DoubtModel>> doubtsStream(String groupId) {
    return _firestoreService.getGroupDoubts(groupId);
  }
}
