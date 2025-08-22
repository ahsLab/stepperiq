import 'game_level_model.dart';

enum ChallengeStatus { pending, accepted, declined, completed, expired }

class ChallengeRequest {
  final String id;
  final String senderId;
  final String receiverId;
  final String gameId;
  final GameType gameType;
  final ChallengeStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? completedAt;
  final DateTime expiresAt;
  final int? senderScore;
  final int? receiverScore;
  final String? winnerId;

  ChallengeRequest({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.gameId,
    required this.gameType,
    this.status = ChallengeStatus.pending,
    required this.createdAt,
    this.acceptedAt,
    this.completedAt,
    required this.expiresAt,
    this.senderScore,
    this.receiverScore,
    this.winnerId,
  });

  factory ChallengeRequest.fromJson(Map<String, dynamic> json) {
    return ChallengeRequest(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      gameId: json['gameId'] as String,
      gameType: GameType.values.firstWhere(
        (e) => e.toString() == 'GameType.${json['gameType']}',
      ),
      status: ChallengeStatus.values.firstWhere(
        (e) => e.toString() == 'ChallengeStatus.${json['status']}',
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      acceptedAt: json['acceptedAt'] != null
          ? DateTime.parse(json['acceptedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      senderScore: json['senderScore'] as int?,
      receiverScore: json['receiverScore'] as int?,
      winnerId: json['winnerId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'gameId': gameId,
      'gameType': gameType.toString().split('.').last,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'acceptedAt': acceptedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'senderScore': senderScore,
      'receiverScore': receiverScore,
      'winnerId': winnerId,
    };
  }

  ChallengeRequest copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? gameId,
    GameType? gameType,
    ChallengeStatus? status,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? completedAt,
    DateTime? expiresAt,
    int? senderScore,
    int? receiverScore,
    String? winnerId,
  }) {
    return ChallengeRequest(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      gameId: gameId ?? this.gameId,
      gameType: gameType ?? this.gameType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      completedAt: completedAt ?? this.completedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      senderScore: senderScore ?? this.senderScore,
      receiverScore: receiverScore ?? this.receiverScore,
      winnerId: winnerId ?? this.winnerId,
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isActive => status == ChallengeStatus.accepted && !isExpired;
  bool get isCompleted => status == ChallengeStatus.completed;
}
