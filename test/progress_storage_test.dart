import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_catching_game/models/game_environment.dart';
import 'package:star_catching_game/models/game_level.dart';
import 'package:star_catching_game/services/progress_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('there are exactly twenty levels with the requested tier bands', () {
    final levels = GameLevel.all;
    expect(levels, hasLength(20));
    expect(
      levels.take(5).every((level) => level.tier == LevelTier.easy),
      isTrue,
    );
    expect(
      levels.skip(5).take(5).every((level) => level.tier == LevelTier.medium),
      isTrue,
    );
    expect(
      levels.skip(10).take(5).every((level) => level.tier == LevelTier.hard),
      isTrue,
    );
    expect(
      levels.skip(15).every((level) => level.tier == LevelTier.expert),
      isTrue,
    );
  });

  test('completing levels saves best score, stars and next unlock', () async {
    final storage = ProgressStorage();
    expect(await storage.unlockedLevel, 1);
    await storage.completeLevel(1, 80, 2);
    await storage.completeLevel(1, 60, 1);
    expect(await storage.unlockedLevel, 2);
    expect((await storage.completed)[1], {'score': 80, 'stars': 2});
  });

  test(
    'two player match entry charges once and rejects insufficient balance',
    () async {
      final storage = ProgressStorage();
      expect(await storage.spendCoins(100), isFalse);
      await storage.addRewards(150, 0);
      expect(await storage.spendCoins(100), isTrue);
      expect(await storage.coins, 50);
    },
  );

  test(
    'environment purchases use wallet currency and persist selection',
    () async {
      final storage = ProgressStorage();
      expect(
        await storage.purchaseEnvironment(GameEnvironment.dinosaurJungle),
        isFalse,
      );
      await storage.addRewards(300, 0);
      expect(
        await storage.purchaseEnvironment(GameEnvironment.dinosaurJungle),
        isTrue,
      );
      expect(
        await storage.purchaseEnvironment(GameEnvironment.dinosaurJungle),
        isTrue,
      );
      await storage.selectEnvironment(GameEnvironment.dinosaurJungle);
      expect(
        (await storage.environments).contains(GameEnvironment.dinosaurJungle),
        isTrue,
      );
      expect(await storage.selectedEnvironment, GameEnvironment.dinosaurJungle);
      expect(await storage.coins, 0);
    },
  );
}
