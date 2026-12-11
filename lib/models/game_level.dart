import 'dart:math';

import '../core/config/level_config.dart';

export '../core/config/level_config.dart' show LevelTier;

class GameLevel {
  const GameLevel._(this.config);

  final LevelConfig config;
  int get number => config.number;
  LevelTier get tier => config.tier;
  int get targetCoins => config.coins;
  int get targetStars => config.stars;
  int get targetDiamonds => config.diamonds;
  double get spawnMultiplier => config.spawnMultiplier;
  double get speedMultiplier => config.speedMultiplier;

  bool isCompleted({
    required int coins,
    required int stars,
    required int diamonds,
  }) =>
      coins >= targetCoins &&
      stars >= targetStars &&
      diamonds >= targetDiamonds;

  int starsFor({
    required int coins,
    required int stars,
    required int diamonds,
  }) {
    final ratio = min(
      min(coins / targetCoins, stars / targetStars),
      diamonds / targetDiamonds,
    );
    if (ratio >= 2) return 3;
    if (ratio >= 1.5) return 2;
    return 1;
  }

  static List<GameLevel> get all =>
      LevelConfig.levels.map(GameLevel._).toList(growable: false);

  static GameLevel byNumber(int number) => all[number.clamp(1, 20) - 1];
}
