import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/message_model.dart';
import '../utils/app_theme.dart';

class ChatBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback? onMarkAsDoubt;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onMarkAsDoubt,
  });

  @override
  Widget build(BuildContext context) {
    final bubbleColor = message.isAI
        ? AppColors.aiAccent.withOpacity(0.12)
        : (isMe ? AppColors.primaryBlue : Colors.white);
    final textColor = message.isAI
        ? AppColors.textDark
        : (isMe ? Colors.white : AppColors.textDark);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onMarkAsDoubt,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(16),
            border: message.isAI
                ? Border.all(color: AppColors.aiAccent.withOpacity(0.4))
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMe)
                Text(
                  message.isAI ? '🤖 ${message.senderName}' : message.senderName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: message.isAI ? AppColors.aiAccent : AppColors.textGrey,
                  ),
                ),
              if (message.isDoubt)
                Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.doubtAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('❓ Marked as Doubt',
                      style: TextStyle(fontSize: 10)),
                ),
              Text(message.text, style: TextStyle(color: textColor, fontSize: 15)),
              const SizedBox(height: 2),
              Text(
                DateFormat('h:mm a').format(message.timestamp),
                style: TextStyle(
                  fontSize: 10,
                  color: isMe ? Colors.white70 : AppColors.textGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
