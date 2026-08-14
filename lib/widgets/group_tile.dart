import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/group_model.dart';
import '../utils/app_theme.dart';

class GroupTile extends StatelessWidget {
  final GroupModel group;
  final VoidCallback onTap;

  const GroupTile({super.key, required this.group, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: AppColors.primaryBlue.withOpacity(0.15),
        child: Text(
          group.name.isNotEmpty ? group.name[0].toUpperCase() : '?',
          style: const TextStyle(
              color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        group.lastMessage.isEmpty ? group.subject : group.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        DateFormat('h:mm a').format(group.lastMessageTime),
        style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
      ),
    );
  }
}
