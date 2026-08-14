class DoubtReply {
  final String userId;
  final String userName;
  final String text;
  final DateTime timestamp;
  final bool isAI;
  final bool isBestAnswer;

  DoubtReply({
    required this.userId,
    required this.userName,
    required this.text,
    required this.timestamp,
    this.isAI = false,
    this.isBestAnswer = false,
  });

  factory DoubtReply.fromMap(Map<String, dynamic> map) {
    return DoubtReply(
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      text: map['text'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      isAI: map['isAI'] ?? false,
      isBestAnswer: map['isBestAnswer'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'isAI': isAI,
      'isBestAnswer': isBestAnswer,
    };
  }
}

class DoubtModel {
  final String id;
  final String groupId;
  final String askedBy;
  final String askedByName;
  final String questionText;
  final String status; // 'open' or 'resolved'
  final DateTime timestamp;
  final List<DoubtReply> replies;

  DoubtModel({
    required this.id,
    required this.groupId,
    required this.askedBy,
    required this.askedByName,
    required this.questionText,
    this.status = 'open',
    required this.timestamp,
    this.replies = const [],
  });

  factory DoubtModel.fromMap(Map<String, dynamic> map, String id) {
    return DoubtModel(
      id: id,
      groupId: map['groupId'] ?? '',
      askedBy: map['askedBy'] ?? '',
      askedByName: map['askedByName'] ?? '',
      questionText: map['questionText'] ?? '',
      status: map['status'] ?? 'open',
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      replies: (map['replies'] as List<dynamic>? ?? [])
          .map((r) => DoubtReply.fromMap(Map<String, dynamic>.from(r)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'askedBy': askedBy,
      'askedByName': askedByName,
      'questionText': questionText,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'replies': replies.map((r) => r.toMap()).toList(),
    };
  }
}
