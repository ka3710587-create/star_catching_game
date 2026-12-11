class GameConstants {
  static const int startingLives = 3;
  static const int maximumLives = 3;
  static const int starPoints = 10;
  static const int coinValue = 1;
  static const int diamondBonusCoins = 5;
  static const int totalPlayers = 2;
  static const int twoPlayerMatchCost = 100;
  static const int frameMilliseconds = 40;
  static const double maximumDifficulty = 1.8;
  static const double difficultyIncreasePerSecond = .025;
  static const double initialObstacleSpeedMultiplier = .88;
  static const double speedIncreasePerDifficulty = .35;
  static const double maximumObstacleSpeed = .014;
  static const double initialSpawnChanceMultiplier = .72;
  static const double spawnIncreasePerDifficulty = .28;
  static const double maximumTotalSpawnChance = .10;
  static const double catchRadiusX = .105;
  static const double catchRadiusY = .075;

  // Spawn chance is checked once per 40 ms frame. The rare rewards stay rare.
  static const double starSpawnChance = .028;
  static const double coinSpawnChance = .008;
  static const double diamondSpawnChance = .002;
  static const double heartSpawnChance = .004;
  static const double fireSpawnChance = .013;

  static const Map<String, double> fallSpeeds = {
    'star': .007,
    'coin': .0075,
    'diamond': .006,
    'heart': .0065,
    'fire': .009,
    'rock': .010,
    'bubble': .008,
    'asteroid': .011,
  };
}
