import 'package:shared_preferences/shared_preferences.dart';

import '../core/game_preferences.dart';

class SettingsStorage {
  static const _soundKey = 'settings_sound_v1';
  static const _hapticsKey = 'settings_haptics_v1';

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    GamePreferences.sound = preferences.getBool(_soundKey) ?? true;
    GamePreferences.haptics = preferences.getBool(_hapticsKey) ?? true;
  }

  Future<void> saveSound(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_soundKey, enabled);
  }

  Future<void> saveHaptics(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_hapticsKey, enabled);
  }
}
