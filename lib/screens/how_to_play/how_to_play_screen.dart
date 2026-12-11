import 'package:flutter/material.dart';
import '../../widgets/neon_background.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});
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
                    'HOW TO PLAY',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _rule(
                    '⭐',
                    'Catch stars',
                    'Each star adds 10 points to your score.',
                  ),
                  _rule(
                    '🪙',
                    'Collect coins',
                    'Coins add to your round total and permanent profile balance.',
                  ),
                  _rule(
                    '💎',
                    'Find diamonds',
                    'Diamonds add 5 bonus coins and restore one life, up to three.',
                  ),
                  _rule(
                    '❤️',
                    'Catch hearts',
                    'Hearts restore one life. You can hold up to three.',
                  ),
                  _rule(
                    '🔥',
                    'Avoid fire',
                    'Fire costs one life. The round ends when all three hearts are gone.',
                  ),
                  _rule(
                    '⏱️',
                    'Race the clock',
                    'Play until you lose all your lives. Multiplayer players take fair turns on one device.',
                  ),
                  _rule(
                    '🎮',
                    'Move your basket',
                    'Drag or tap anywhere in the play area to move in any direction, or use the four arrow buttons.',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('GOT IT'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _rule(String icon, String title, String description) => Card(
    color: const Color(0xff17142e),
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      leading: Text(icon, style: const TextStyle(fontSize: 28)),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        description,
        style: const TextStyle(color: Colors.white70),
      ),
    ),
  );
}
