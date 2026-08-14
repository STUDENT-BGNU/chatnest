import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/message_model.dart';
import '../../providers/chat_provider.dart';
import '../../services/storage_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/chat_bubble.dart';
import '../doubt_board/doubt_board_screen.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String chatName;
  final String subject;
  final bool isGroup;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.chatName,
    this.subject = 'General',
    this.isGroup = false,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _storageService = StorageService();
  final _firestoreService = FirestoreService();
  final _picker = ImagePicker();

  Future<void> _sendMessage() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final chatProvider = context.read<ChatProvider>();
    final text = _messageController.text;
    _messageController.clear();

    await chatProvider.sendTextMessage(
      chatId: widget.chatId,
      senderId: uid,
      senderName: FirebaseAuth.instance.currentUser?.displayName ?? 'Student',
      text: text,
    );
  }

  Future<void> _pickAndSendImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    await _uploadAndSend(File(picked.path), 'image');
  }

  Future<void> _pickAndSendFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.single.path == null) return;
    await _uploadAndSend(File(result.files.single.path!), 'file');
  }

  Future<void> _uploadAndSend(File file, String type) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final url = await _storageService.uploadChatMedia(file, widget.chatId);

    final message = MessageModel(
      id: _firestoreService.newMessageId(),
      chatId: widget.chatId,
      senderId: uid,
      senderName: FirebaseAuth.instance.currentUser?.displayName ?? 'Student',
      text: type == 'image' ? '📷 Photo' : '📎 File',
      mediaUrl: url,
      mediaType: type,
      timestamp: DateTime.now(),
    );
    await _firestoreService.sendMessage(message);
  }

  Future<void> _markAsDoubt(MessageModel message) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final userName = FirebaseAuth.instance.currentUser?.displayName ?? 'Student';
    final chatProvider = context.read<ChatProvider>();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Doubt posted — AI is generating an answer...')),
    );

    await chatProvider.markAsDoubtAndGetAIAnswer(
      groupId: widget.chatId,
      subject: widget.subject,
      askedBy: uid,
      askedByName: userName,
      questionText: message.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final chatProvider = context.watch<ChatProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chatName),
        actions: [
          if (widget.isGroup)
            IconButton(
              icon: const Icon(Icons.help_outline, color: AppColors.doubtAccent),
              tooltip: 'Doubt Board',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DoubtBoardScreen(
                    groupId: widget.chatId,
                    subject: widget.subject,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: chatProvider.messagesStream(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return const Center(
                    child: Text('No messages yet. Say hello! 👋',
                        style: TextStyle(color: AppColors.textGrey)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return ChatBubble(
                      message: message,
                      isMe: message.senderId == uid,
                      onMarkAsDoubt: widget.isGroup && !message.isAI
                          ? () => _markAsDoubt(message)
                          : null,
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.image_outlined),
                    onPressed: _pickAndSendImage,
                  ),
                  IconButton(
                    icon: const Icon(Icons.attach_file),
                    onPressed: _pickAndSendFile,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message... (long-press to mark as doubt)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.primaryBlue,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
