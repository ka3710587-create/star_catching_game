import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_catching_game/models/game_record.dart';
import 'package:star_catching_game/services/profile_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('profiles and local game history survive a storage reload', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = ProfileStorage();
    final profile = await storage.createProfile('Mina');

    await storage.recordGame(
      profile.id,
      GameRecord(
        playedAt: DateTime(2026, 11, 2),
        score: 120,
        stars: 8,
        coins: 5,
        diamonds: 1,
        remainingLives: 2,
        result: 'win',
      ),
    );

    final restored = (await storage.loadProfiles()).single;
    expect(restored.name, 'Mina');
    expect(restored.gamesPlayed, 1);
    expect(restored.gamesWon, 1);
    expect(restored.totalCoins, 5);
    expect(restored.totalStars, 8);
    expect(restored.totalDiamonds, 1);
    expect(restored.highestScore, 120);
    expect(restored.history.single.remainingLives, 2);
  });
}
