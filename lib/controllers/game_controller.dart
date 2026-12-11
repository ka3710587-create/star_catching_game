import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/constants/game_constants.dart';
import '../models/falling_object.dart';
import '../models/game_participant.dart';
import '../models/game_result.dart';
import '../models/game_state.dart';
import '../models/game_level.dart';
import '../models/game_environment.dart';

class GameController extends ChangeNotifier {
  GameController({
    required List<GameParticipant> players,
    Random? random,
    int? seed,
    this.level,
    this.environment = GameEnvironment.classic,
  }) : players = players,
       _seed = seed ?? DateTime.now().microsecondsSinceEpoch {
    if (players.isEmpty || players.length > GameConstants.totalPlayers) {
      throw ArgumentError('A game must have one or two players.');
    }
    _random = random ?? Random(_seed);
    _levelCompletions = List<bool>.filled(players.length, false);
    for (final player in players) {
      player.resetRound();
    }
  }

  final List<GameParticipant> players;
  final int _seed;
  late Random _random;
  final GameLevel? level;
  final GameEnvironment environment;
  final List<FallingObject> _objects = [];
  late final List<bool> _levelCompletions;
  int _elapsedFrames = 0;
  Timer? _timer;
  GameState state = GameState.ready;
  int currentPlayerIndex = 0;
  int eventSequence = 0;
  FallingObjectType? lastCollision;
  double basketX = .5;
  double basketY = .88;
  int _nextObjectId = 0;

  GameParticipant get currentPlayer => players[currentPlayerIndex];
  String? get nextPlayerName => currentPlayerIndex + 1 < players.length
      ? players[currentPlayerIndex + 1].name
      : null;
  List<FallingObject> get objects => List.unmodifiable(_objects);
  bool get isFinished => state == GameState.finished;
  GameResult? get result =>
      isFinished ? GameResult.fromParticipants(players) : null;
  double get elapsedSeconds =>
      _elapsedFrames * GameConstants.frameMilliseconds / 1000;
  bool get currentTargetsComplete =>
      level?.isCompleted(
        coins: currentPlayer.coinsCollected,
        stars: currentPlayer.stars,
        diamonds: currentPlayer.diamonds,
      ) ??
      false;
  bool get currentLevelCompleted => _levelCompletions[currentPlayerIndex];
  bool get allPlayersCompletedLevel =>
      _levelCompletions.isNotEmpty && _levelCompletions.every((done) => done);

  double difficultyAt(double seconds) =>
      (seconds * GameConstants.difficultyIncreasePerSecond).clamp(
        0,
        GameConstants.maximumDifficulty,
      );

  double obstacleSpeedFor(FallingObjectType type, double seconds) {
    final base = GameConstants.fallSpeeds[type.name] ?? .009;
    final difficulty = difficultyAt(seconds);
    final speed =
        base *
        (level?.speedMultiplier ?? 1) *
        GameConstants.initialObstacleSpeedMultiplier *
        (1 + difficulty * GameConstants.speedIncreasePerDifficulty);
    return min(speed, GameConstants.maximumObstacleSpeed);
  }

  Map<FallingObjectType, double> spawnChancesAt(double seconds) {
    final chances = <FallingObjectType, double>{
      FallingObjectType.star: GameConstants.starSpawnChance,
      FallingObjectType.coin: GameConstants.coinSpawnChance,
      FallingObjectType.diamond: GameConstants.diamondSpawnChance,
      FallingObjectType.heart: GameConstants.heartSpawnChance,
    };
    final hazard = switch (environment) {
      GameEnvironment.classic => FallingObjectType.fire,
      GameEnvironment.dinosaurJungle ||
      GameEnvironment.volcano => FallingObjectType.rock,
      GameEnvironment.underwater => FallingObjectType.bubble,
      GameEnvironment.galaxy => FallingObjectType.asteroid,
    };
    chances[hazard] = environment == GameEnvironment.volcano
        ? .016
        : GameConstants.fireSpawnChance;
    final difficulty = difficultyAt(seconds);
    final multiplier =
        (GameConstants.initialSpawnChanceMultiplier +
            difficulty * GameConstants.spawnIncreasePerDifficulty) *
        (level?.spawnMultiplier ?? 1);
    final scaled = chances.map(
      (type, chance) => MapEntry(type, chance * multiplier),
    );
    final total = scaled.values.fold<double>(0, (sum, chance) => sum + chance);
    if (total > GameConstants.maximumTotalSpawnChance) {
      final cap = GameConstants.maximumTotalSpawnChance / total;
      scaled.updateAll((_, chance) => chance * cap);
    }
    return scaled;
  }

  void start() {
    if (state != GameState.ready && state != GameState.paused) return;
    state = GameState.playing;
    _timer ??= Timer.periodic(
      const Duration(milliseconds: GameConstants.frameMilliseconds),
      (_) => _tick(),
    );
    notifyListeners();
  }

  void pause() {
    if (state != GameState.playing) return;
    _timer?.cancel();
    _timer = null;
    state = GameState.paused;
    notifyListeners();
  }

  void resume() => start();

  void setBasketPosition(double x, double y) {
    basketX = x.clamp(.08, .92);
    basketY = y.clamp(.08, .92);
    notifyListeners();
  }

  void moveBasket(double dx, double dy) =>
      setBasketPosition(basketX + dx, basketY + dy);

  void startNextTurn() {
    if (state != GameState.betweenTurns || nextPlayerName == null) return;
    currentPlayerIndex++;
    currentPlayer.resetRound();
    _resetRoundState();
    // Replay the same spawn sequence so turn-based matches share fair conditions.
    _random = Random(_seed);
    _elapsedFrames = 0;
    state = GameState.ready;
    notifyListeners();
  }

  /// Applies a caught or hit object. The frame loop calls the same rule path.
  void applyCollision(FallingObjectType type) {
    if (state != GameState.playing) return;
    _applyReward(type);
    lastCollision = type;
    eventSequence++;
    if (currentTargetsComplete) {
      _finishRound(completed: true);
      return;
    } else if (currentPlayer.lives <= 0) {
      _finishRound();
      return;
    }
    notifyListeners();
  }

  void _tick() {
    if (state != GameState.playing) return;
    _elapsedFrames++;
    _spawnObject();
    final remaining = <FallingObject>[];
    for (final object in _objects) {
      final moved = object.moveDown();
      final caught =
          (moved.x - basketX).abs() <= GameConstants.catchRadiusX &&
          (moved.y - basketY).abs() <= GameConstants.catchRadiusY;
      if (caught) {
        _applyReward(moved.type);
        lastCollision = moved.type;
        eventSequence++;
        if (currentTargetsComplete || currentPlayer.lives <= 0) break;
      } else if (moved.y <= 1.05) {
        remaining.add(moved);
      }
    }
    _objects
      ..clear()
      ..addAll(remaining);

    if (currentTargetsComplete) {
      _finishRound(completed: true);
    } else if (currentPlayer.lives <= 0) {
      _finishRound();
    } else {
      notifyListeners();
    }
  }

  void _spawnObject() {
    final roll = _random.nextDouble();
    var accumulatedChance = 0.0;
    final chances = spawnChancesAt(elapsedSeconds);
    for (final entry in chances.entries) {
      accumulatedChance += entry.value;
      if (roll < accumulatedChance) {
        final speed = obstacleSpeedFor(entry.key, elapsedSeconds);
        _objects.add(
          FallingObject(
            id: _nextObjectId++,
            type: entry.key,
            x: .06 + _random.nextDouble() * .88,
            speed: speed,
          ),
        );
        return;
      }
    }
  }

  void _applyReward(FallingObjectType type) {
    switch (type) {
      case FallingObjectType.star:
        currentPlayer.score += GameConstants.starPoints;
        currentPlayer.stars++;
        break;
      case FallingObjectType.coin:
        currentPlayer.coins += GameConstants.coinValue;
        currentPlayer.coinsCollected++;
        break;
      case FallingObjectType.diamond:
        currentPlayer.diamonds++;
        currentPlayer.coins += GameConstants.diamondBonusCoins;
        currentPlayer.lives = min(
          GameConstants.maximumLives,
          currentPlayer.lives + 1,
        );
        break;
      case FallingObjectType.heart:
        currentPlayer.lives = min(
          GameConstants.maximumLives,
          currentPlayer.lives + 1,
        );
        break;
      case FallingObjectType.fire:
      case FallingObjectType.rock:
      case FallingObjectType.bubble:
      case FallingObjectType.asteroid:
        if (currentPlayer.lives > 0) currentPlayer.lives--;
        break;
    }
  }

  void _finishRound({bool completed = false}) {
    if (state != GameState.playing) return;
    _levelCompletions[currentPlayerIndex] = completed;
    _timer?.cancel();
    _timer = null;
    state = nextPlayerName == null
        ? GameState.finished
        : GameState.betweenTurns;
    notifyListeners();
  }

  void _resetRoundState() {
    _objects.clear();
    basketX = .5;
    basketY = .88;
    _nextObjectId = 0;
    _elapsedFrames = 0;
    lastCollision = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
