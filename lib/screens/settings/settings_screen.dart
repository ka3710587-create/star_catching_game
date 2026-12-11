import 'package:flutter/material.dart';
import '../../widgets/neon_background.dart';
import '../../core/game_preferences.dart';
import '../../services/settings_storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsStorage _storage = SettingsStorage();
  late bool _soundEnabled = GamePreferences.sound;
  late bool _hapticsEnabled = GamePreferences.haptics;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: NeonBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IconButton(
                    alignment: Alignment.centerLeft,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'SETTINGS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: const Color(0xff17142e),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text(
                            'Sound effects',
                            style: TextStyle(color: Colors.white),
                          ),
                          subtitle: const Text(
                            'Game audio',
                            style: TextStyle(color: Colors.white60),
                          ),
                          value: _soundEnabled,
                          onChanged: (v) async {
                            setState(() {
                              _soundEnabled = v;
                              GamePreferences.sound = v;
                            });
                            await _storage.saveSound(v);
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text(
                            'Haptics',
                            style: TextStyle(color: Colors.white),
                          ),
                          subtitle: const Text(
                            'Vibration feedback',
                            style: TextStyle(color: Colors.white60),
                          ),
                          value: _hapticsEnabled,
                          onChanged: (v) async {
                            setState(() {
                              _hapticsEnabled = v;
                              GamePreferences.haptics = v;
                            });
                            await _storage.saveHaptics(v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your preferences are saved on this device. The game works offline.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
