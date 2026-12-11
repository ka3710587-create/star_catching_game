import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_catching_game/core/game_preferences.dart';
import 'package:star_catching_game/services/settings_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'sound and haptic preferences are restored from local settings',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SettingsStorage();

      await storage.saveSound(false);
      await storage.saveHaptics(false);
      GamePreferences.sound = true;
      GamePreferences.haptics = true;
      await storage.load();

      expect(GamePreferences.sound, isFalse);
      expect(GamePreferences.haptics, isFalse);
    },
  );
}
