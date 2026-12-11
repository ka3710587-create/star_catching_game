class GameRecord {
  const GameRecord({
    required this.playedAt,
    required this.score,
    required this.stars,
    required this.coins,
    required this.diamonds,
    required this.remainingLives,
    required this.result,
  });

  final DateTime playedAt;
  final int score;
  final int stars;
  final int coins;
  final int diamonds;
  final int remainingLives;
  final String result;

  Map<String, Object?> toJson() => {
    'playedAt': playedAt.toIso8601String(),
    'score': score,
    'stars': stars,
    'coins': coins,
    'diamonds': diamonds,
    'remainingLives': remainingLives,
    'result': result,
  };

  factory GameRecord.fromJson(Map<String, Object?> json) => GameRecord(
    playedAt:
        DateTime.tryParse(json['playedAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    score: json['score'] as int? ?? 0,
    stars: json['stars'] as int? ?? 0,
    coins: json['coins'] as int? ?? 0,
    diamonds: json['diamonds'] as int? ?? 0,
    remainingLives: json['remainingLives'] as int? ?? 0,
    result: json['result'] as String? ?? 'completed',
  );
}
