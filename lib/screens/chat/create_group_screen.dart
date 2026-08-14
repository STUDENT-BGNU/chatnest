import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firestore_service.dart';
import '../../widgets/custom_text_field.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _firestoreService = FirestoreService();
  bool _isCreating = false;

  Future<void> _createGroup() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || _nameController.text.trim().isEmpty) return;

    setState(() => _isCreating = true);

    await _firestoreService.createGroup(
      name: _nameController.text.trim(),
      subject: _subjectController.text.trim(),
      members: [uid],
      createdBy: uid,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Study Group')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CustomTextField(
              controller: _nameController,
              hintText: 'Group name (e.g. Data Structures Group)',
              icon: Icons.group_outlined,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _subjectController,
              hintText: 'Subject (used for AI doubt answers)',
              icon: Icons.menu_book_outlined,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCreating ? null : _createGroup,
                child: _isCreating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child:
                            CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Create Group'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
