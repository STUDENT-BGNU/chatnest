// NOTE: despite the filename, this service is backed by Firebase
// Realtime Database (not Cloud Firestore) — kept the name so no other
// file's imports had to change after the Firestore -> RTDB switch.
import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../models/group_model.dart';
import '../models/doubt_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final Uuid _uuid = const Uuid();

  Map<String, dynamic> _asMap(Object? value) =>
      Map<String, dynamic>.from(value as Map);

  // ---------- Groups ----------
  Future<String> createGroup({
    required String name,
    required String subject,
    required List<String> members,
    required String createdBy,
  }) async {
    final id = _uuid.v4();
    final group = GroupModel(
      id: id,
      name: name,
      subject: subject,
      members: members,
      createdBy: createdBy,
      createdAt: DateTime.now(),
      lastMessageTime: DateTime.now(),
    );
    await _db.child('groups').child(id).set(group.toMap());
    return id;
  }

  Stream<List<GroupModel>> getUserGroups(String uid) {
    return _db.child('groups').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <GroupModel>[];

      final groupsMap = _asMap(data);
      final groups = groupsMap.entries
          .map((e) => GroupModel.fromMap(_asMap(e.value), e.key))
          .where((g) => g.members.contains(uid))
          .toList();

      groups.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
      return groups;
    });
  }

  // ---------- Messages ----------
  Future<void> sendMessage(MessageModel message) async {
    await _db
        .child('chats')
        .child(message.chatId)
        .child('messages')
        .child(message.id)
        .set(message.toMap());

    // Update last message preview on the group (ignored if not a group chat)
    await _db.child('groups').child(message.chatId).update({
      'lastMessage': message.text,
      'lastMessageTime': message.timestamp.toIso8601String(),
    }).catchError((_) {});
  }

  Stream<List<MessageModel>> getMessages(String chatId) {
    return _db.child('chats').child(chatId).child('messages').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <MessageModel>[];

      final messagesMap = _asMap(data);
      final messages = messagesMap.entries
          .map((e) => MessageModel.fromMap(_asMap(e.value), e.key))
          .toList();

      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    });
  }

  String newMessageId() => _uuid.v4();

  // ---------- Doubts ----------
  Future<String> createDoubt(DoubtModel doubt) async {
    final id = doubt.id.isEmpty ? _uuid.v4() : doubt.id;
    await _db.child('doubts').child(id).set(doubt.toMap());
    return id;
  }

  Future<void> addDoubtReply(String doubtId, DoubtReply reply) async {
    final snapshot = await _db.child('doubts').child(doubtId).get();
    if (!snapshot.exists) return;

    final doubt = DoubtModel.fromMap(_asMap(snapshot.value), doubtId);
    final updatedReplies = [...doubt.replies, reply];
    await _db.child('doubts').child(doubtId).update({
      'replies': updatedReplies.map((r) => r.toMap()).toList(),
    });
  }

  Future<void> markDoubtResolved(String doubtId) async {
    await _db.child('doubts').child(doubtId).update({'status': 'resolved'});
  }

  Stream<List<DoubtModel>> getGroupDoubts(String groupId) {
    return _db.child('doubts').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <DoubtModel>[];

      final doubtsMap = _asMap(data);
      final doubts = doubtsMap.entries
          .map((e) => DoubtModel.fromMap(_asMap(e.value), e.key))
          .where((d) => d.groupId == groupId)
          .toList();

      doubts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return doubts;
    });
  }

  // ---------- Users ----------
  Future<UserModel?> getUser(String uid) async {
    final snapshot = await _db.child('users').child(uid).get();
    if (!snapshot.exists) return null;
    return UserModel.fromMap(_asMap(snapshot.value), uid);
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.child('users').child(uid).update(data);
  }
}
