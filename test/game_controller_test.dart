import 'package:flutter_test/flutter_test.dart';
import 'package:star_catching_game/controllers/game_controller.dart';
import 'package:star_catching_game/models/falling_object.dart';
import 'package:star_catching_game/models/game_participant.dart';
import 'package:star_catching_game/models/game_state.dart';
import 'package:star_catching_game/models/game_level.dart';
import 'package:star_catching_game/core/constants/game_constants.dart';
import 'package:star_catching_game/models/player.dart';

void main() {
  test('player reset restores the starting score and three lives', () {
    final player = Player(name: 'Ari')
      ..addPoints(40)
      ..loseLife();

    player.reset();

    expect(player.score, 0);
    expect(player.lives, 3);
  });

  test('stars and coins award their own rewards', () {
    final player = GameParticipant(name: 'Ari');
    final controller = GameController(players: [player])..start();
    addTearDown(controller.dispose);

    controller.applyCollision(FallingObjectType.star);
    controller.applyCollision(FallingObjectType.coin);

    expect(player.score, 10);
    expect(player.stars, 1);
    expect(player.coins, 1);
  });

  test('a round stays active until the player loses all lives', () {
    final player = GameParticipant(name: 'Ari');
    final controller = GameController(players: [player])..start();
    addTearDown(controller.dispose);

    for (var star = 0; star < 20; star++) {
      controller.applyCollision(FallingObjectType.star);
    }
    expect(controller.state, GameState.playing);
    expect(player.lives, 3);

    for (var hit = 0; hit < 3; hit++) {
      controller.applyCollision(FallingObjectType.fire);
    }
    expect(controller.state, GameState.finished);
    expect(player.lives, 0);
  });

  test('difficulty smoothly increases and obeys configured maximums', () {
    final controller = GameController(
      players: [GameParticipant(name: 'Ari')],
      level: GameLevel.byNumber(20),
      seed: 7,
    );
    addTearDown(controller.dispose);

    final initialSpeed = controller.obstacleSpeedFor(
      FallingObjectType.asteroid,
      0,
    );
    final laterSpeed = controller.obstacleSpeedFor(
      FallingObjectType.asteroid,
      30,
    );
    final maximumSpeed = controller.obstacleSpeedFor(
      FallingObjectType.asteroid,
      1000,
    );
    final initialSpawn = controller
        .spawnChancesAt(0)
        .values
        .fold<double>(0, (sum, chance) => sum + chance);
    final laterSpawn = controller
        .spawnChancesAt(30)
        .values
        .fold<double>(0, (sum, chance) => sum + chance);
    final maximumSpawn = controller
        .spawnChancesAt(1000)
        .values
        .fold<double>(0, (sum, chance) => sum + chance);

    expect(laterSpeed, greaterThan(initialSpeed));
    expect(maximumSpeed, GameConstants.maximumObstacleSpeed);
    expect(controller.difficultyAt(1000), GameConstants.maximumDifficulty);
    expect(laterSpawn, greaterThan(initialSpawn));
    expect(
      maximumSpawn,
      lessThanOrEqualTo(GameConstants.maximumTotalSpawnChance),
    );
  });

  test('all three collection goals complete a level and stop play', () {
    final player = GameParticipant(name: 'Ari');
    final controller = GameController(
      players: [player],
      level: GameLevel.byNumber(1),
    )..start();
    addTearDown(controller.dispose);

    for (var i = 0; i < 10; i++) {
      controller.applyCollision(FallingObjectType.coin);
    }
    for (var i = 0; i < 15; i++) {
      controller.applyCollision(FallingObjectType.star);
    }
    for (var i = 0; i < 4; i++) {
      controller.applyCollision(FallingObjectType.diamond);
    }
    expect(controller.state, GameState.playing);
    controller.applyCollision(FallingObjectType.diamond);

    expect(controller.state, GameState.finished);
    expect(controller.currentLevelCompleted, isTrue);
    expect(player.coinsCollected, 10);
    expect(player.stars, 15);
    expect(player.diamonds, 5);
  });

  test(
    'two players have independent target progress and reset fair difficulty',
    () {
      final first = GameParticipant(name: 'Ari');
      final second = GameParticipant(name: 'Bo');
      final level = GameLevel.byNumber(1);
      final controller = GameController(
        players: [first, second],
        level: level,
        seed: 99,
      )..start();
      addTearDown(controller.dispose);

      for (var i = 0; i < level.targetCoins; i++) {
        controller.applyCollision(FallingObjectType.coin);
      }
      for (var i = 0; i < level.targetStars; i++) {
        controller.applyCollision(FallingObjectType.star);
      }
      for (var i = 0; i < level.targetDiamonds; i++) {
        controller.applyCollision(FallingObjectType.diamond);
      }

      expect(controller.state, GameState.betweenTurns);
      expect(first.coinsCollected, level.targetCoins);
      controller.startNextTurn();
      expect(controller.currentPlayer, same(second));
      expect(second.coinsCollected, 0);
      expect(second.stars, 0);
      expect(second.diamonds, 0);
      expect(controller.elapsedSeconds, 0);
    },
  );

  test('diamonds grant bonus coins and hearts without exceeding max lives', () {
    final player = GameParticipant(name: 'Ari');
    final controller = GameController(players: [player])..start();
    addTearDown(controller.dispose);

    controller.applyCollision(FallingObjectType.fire);
    controller.applyCollision(FallingObjectType.diamond);
    controller.applyCollision(FallingObjectType.heart);

    expect(player.diamonds, 1);
    expect(player.coins, 5);
    expect(player.lives, 3);
  });

  test(
    'fire ends a round at zero lives and next player gets a clean round',
    () {
      final first = GameParticipant(name: 'Ari');
      final second = GameParticipant(name: 'Bo');
      final controller = GameController(players: [first, second])..start();
      addTearDown(controller.dispose);

      for (var life = 0; life < 3; life++) {
        controller.applyCollision(FallingObjectType.fire);
      }
      expect(controller.state, GameState.betweenTurns);

      controller.startNextTurn();
      expect(controller.currentPlayer, same(second));
      expect(second.score, 0);
      expect(second.lives, 3);
      expect(controller.state, GameState.ready);
    },
  );

  test('both players get independent rounds and a tied score stays tied', () {
    final first = GameParticipant(name: 'Ari');
    final second = GameParticipant(name: 'Bo');
    final controller = GameController(players: [first, second])..start();
    addTearDown(controller.dispose);

    controller.applyCollision(FallingObjectType.star);
    for (var hit = 0; hit < 3; hit++) {
      controller.applyCollision(FallingObjectType.fire);
    }
    expect(controller.state, GameState.betweenTurns);
    expect(first.score, 10);

    controller.startNextTurn();
    controller.start();
    expect(second.score, 0);
    expect(second.lives, 3);
    expect(controller.state, GameState.playing);
    controller.applyCollision(FallingObjectType.star);
    for (var hit = 0; hit < 3; hit++) {
      controller.applyCollision(FallingObjectType.fire);
    }

    expect(controller.state, GameState.finished);
    expect(first.score, second.score);
  });

  test('a session rejects more than two players', () {
    expect(
      () => GameController(
        players: [
          GameParticipant(name: 'A'),
          GameParticipant(name: 'B'),
          GameParticipant(name: 'C'),
        ],
      ),
      throwsArgumentError,
    );
  });
}
