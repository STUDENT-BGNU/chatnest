import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  Future<String> uploadChatMedia(File file, String chatId) async {
    final fileName = '${_uuid.v4()}_${file.path.split('/').last}';
    final ref = _storage.ref().child('chat_media/$chatId/$fileName');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }

  Future<String> uploadProfilePhoto(File file, String uid) async {
    final ref = _storage.ref().child('profile_photos/$uid.jpg');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }
}
