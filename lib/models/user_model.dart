class UserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final int totalScore;
  final int completedLevels;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final Map<String, dynamic> progress;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.totalScore = 0,
    this.completedLevels = 0,
    required this.createdAt,
    required this.lastLoginAt,
    this.progress = const {},
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      totalScore: json['totalScore'] as int? ?? 0,
      completedLevels: json['completedLevels'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastLoginAt: DateTime.parse(json['lastLoginAt'] as String),
      progress: json['progress'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'totalScore': totalScore,
      'completedLevels': completedLevels,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt.toIso8601String(),
      'progress': progress,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    int? totalScore,
    int? completedLevels,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? progress,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      totalScore: totalScore ?? this.totalScore,
      completedLevels: completedLevels ?? this.completedLevels,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      progress: progress ?? this.progress,
    );
  }
}
