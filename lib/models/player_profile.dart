import 'game_record.dart';

class PlayerProfile {
  const PlayerProfile({
    required this.id,
    required this.name,
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.gamesLost = 0,
    this.gamesDrawn = 0,
    this.totalCoins = 0,
    this.totalStars = 0,
    this.totalDiamonds = 0,
    this.highestScore = 0,
    this.history = const [],
  });

  final String id;
  final String name;
  final int gamesPlayed;
  final int gamesWon;
  final int gamesLost;
  final int gamesDrawn;
  final int totalCoins;
  final int totalStars;
  final int totalDiamonds;
  final int highestScore;
  final List<GameRecord> history;

  PlayerProfile withGame(GameRecord record) => PlayerProfile(
    id: id,
    name: name,
    gamesPlayed: gamesPlayed + 1,
    gamesWon: gamesWon + (record.result == 'win' ? 1 : 0),
    gamesLost: gamesLost + (record.result == 'loss' ? 1 : 0),
    gamesDrawn: gamesDrawn + (record.result == 'draw' ? 1 : 0),
    totalCoins: totalCoins + record.coins,
    totalStars: totalStars + record.stars,
    totalDiamonds: totalDiamonds + record.diamonds,
    highestScore: record.score > highestScore ? record.score : highestScore,
    history: [record, ...history].take(100).toList(growable: false),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'gamesPlayed': gamesPlayed,
    'gamesWon': gamesWon,
    'gamesLost': gamesLost,
    'gamesDrawn': gamesDrawn,
    'totalCoins': totalCoins,
    'totalStars': totalStars,
    'totalDiamonds': totalDiamonds,
    'highestScore': highestScore,
    'history': history.map((entry) => entry.toJson()).toList(),
  };

  factory PlayerProfile.fromJson(Map<String, Object?> json) => PlayerProfile(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? 'Player',
    gamesPlayed: json['gamesPlayed'] as int? ?? 0,
    gamesWon: json['gamesWon'] as int? ?? 0,
    gamesLost: json['gamesLost'] as int? ?? 0,
    gamesDrawn: json['gamesDrawn'] as int? ?? 0,
    totalCoins: json['totalCoins'] as int? ?? 0,
    totalStars: json['totalStars'] as int? ?? 0,
    totalDiamonds: json['totalDiamonds'] as int? ?? 0,
    highestScore: json['highestScore'] as int? ?? 0,
    history: (json['history'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(GameRecord.fromJson)
        .toList(growable: false),
  );
}
