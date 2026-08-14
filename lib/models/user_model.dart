class UserModel {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String classOrSubject;
  final String bio;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.classOrSubject = '',
    this.bio = '',
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      classOrSubject: map['classOrSubject'] ?? '',
      bio: map['bio'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'classOrSubject': classOrSubject,
      'bio': bio,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
