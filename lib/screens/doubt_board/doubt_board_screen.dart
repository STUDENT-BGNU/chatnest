import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../models/doubt_model.dart';
import '../../providers/chat_provider.dart';
import '../../utils/app_theme.dart';

class DoubtBoardScreen extends StatelessWidget {
  final String groupId;
  final String subject;

  const DoubtBoardScreen({super.key, required this.groupId, required this.subject});

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Doubt Board')),
      body: StreamBuilder<List<DoubtModel>>(
        stream: chatProvider.doubtsStream(groupId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final doubts = snapshot.data ?? [];
          if (doubts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No doubts yet.\nLong-press any chat message and choose "Mark as Doubt" to post one here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textGrey),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: doubts.length,
            itemBuilder: (context, index) => _DoubtCard(doubt: doubts[index]),
          );
        },
      ),
    );
  }
}

class _DoubtCard extends StatefulWidget {
  final DoubtModel doubt;
  const _DoubtCard({required this.doubt});

  @override
  State<_DoubtCard> createState() => _DoubtCardState();
}

class _DoubtCardState extends State<_DoubtCard> {
  final _replyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final doubt = widget.doubt;
    final chatProvider = context.read<ChatProvider>();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final userName = FirebaseAuth.instance.currentUser?.displayName ?? 'Student';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.help_outline, color: AppColors.doubtAccent, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('${doubt.askedByName} asked:',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
                if (doubt.status == 'resolved')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Resolved',
                        style: TextStyle(fontSize: 11, color: Colors.green)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(doubt.questionText, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 10),
            ...doubt.replies.map((reply) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: reply.isAI
                        ? AppColors.aiAccent.withOpacity(0.08)
                        : AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(10),
                    border: reply.isBestAnswer
                        ? Border.all(color: Colors.green, width: 1.4)
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            reply.isAI ? '🤖 AI Suggestion' : reply.userName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: reply.isAI ? AppColors.aiAccent : AppColors.textDark,
                            ),
                          ),
                          if (reply.isBestAnswer) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.check_circle, size: 14, color: Colors.green),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(reply.text, style: const TextStyle(fontSize: 13.5)),
                    ],
                  ),
                )),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    decoration: const InputDecoration(
                      hintText: 'Write a reply...',
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, size: 18, color: AppColors.primaryBlue),
                  onPressed: () {
                    if (_replyController.text.trim().isEmpty) return;
                    chatProvider.replyToDoubt(
                      doubtId: doubt.id,
                      userId: uid,
                      userName: userName,
                      text: _replyController.text.trim(),
                    );
                    _replyController.clear();
                  },
                ),
                if (doubt.status != 'resolved')
                  TextButton(
                    onPressed: () => chatProvider.resolveDoubt(doubt.id),
                    child: const Text('Mark Solved', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
