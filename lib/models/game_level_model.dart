enum GameType { sudoku, iqChallenge }
enum Difficulty { easy, medium, hard, expert }

class GameLevel {
  final String id;
  final String title;
  final GameType type;
  final Difficulty difficulty;
  final int levelNumber;
  final bool isUnlocked;
  final int starsEarned;
  final int maxStars;
  final int targetScore;
  final Duration timeLimit;
  final Map<String, dynamic> gameData;
  final List<String> requirements;

  GameLevel({
    required this.id,
    required this.title,
    required this.type,
    required this.difficulty,
    required this.levelNumber,
    this.isUnlocked = false,
    this.starsEarned = 0,
    this.maxStars = 3,
    this.targetScore = 0,
    this.timeLimit = const Duration(minutes: 10),
    this.gameData = const {},
    this.requirements = const [],
  });

  factory GameLevel.fromJson(Map<String, dynamic> json) {
    return GameLevel(
      id: json['id'] as String,
      title: json['title'] as String,
      type: GameType.values.firstWhere(
        (e) => e.toString() == 'GameType.${json['type']}',
      ),
      difficulty: Difficulty.values.firstWhere(
        (e) => e.toString() == 'Difficulty.${json['difficulty']}',
      ),
      levelNumber: json['levelNumber'] as int,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      starsEarned: json['starsEarned'] as int? ?? 0,
      maxStars: json['maxStars'] as int? ?? 3,
      targetScore: json['targetScore'] as int? ?? 0,
      timeLimit: Duration(minutes: json['timeLimitMinutes'] as int? ?? 10),
      gameData: json['gameData'] as Map<String, dynamic>? ?? {},
      requirements: List<String>.from(json['requirements'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.toString().split('.').last,
      'difficulty': difficulty.toString().split('.').last,
      'levelNumber': levelNumber,
      'isUnlocked': isUnlocked,
      'starsEarned': starsEarned,
      'maxStars': maxStars,
      'targetScore': targetScore,
      'timeLimitMinutes': timeLimit.inMinutes,
      'gameData': gameData,
      'requirements': requirements,
    };
  }

  GameLevel copyWith({
    String? id,
    String? title,
    GameType? type,
    Difficulty? difficulty,
    int? levelNumber,
    bool? isUnlocked,
    int? starsEarned,
    int? maxStars,
    int? targetScore,
    Duration? timeLimit,
    Map<String, dynamic>? gameData,
    List<String>? requirements,
  }) {
    return GameLevel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      levelNumber: levelNumber ?? this.levelNumber,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      starsEarned: starsEarned ?? this.starsEarned,
      maxStars: maxStars ?? this.maxStars,
      targetScore: targetScore ?? this.targetScore,
      timeLimit: timeLimit ?? this.timeLimit,
      gameData: gameData ?? this.gameData,
      requirements: requirements ?? this.requirements,
    );
  }

  bool get isCompleted => starsEarned > 0;
  bool get isPerfect => starsEarned == maxStars;
}
