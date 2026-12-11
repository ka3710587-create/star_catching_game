import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/game_mode.dart';
import '../levels/level_selection_screen.dart';
import '../../widgets/neon_background.dart';
import '../how_to_play/how_to_play_screen.dart';
import '../settings/settings_screen.dart';

class ModeSelectionScreen extends StatelessWidget {
  const ModeSelectionScreen({super.key});

  void _select(BuildContext context, GameMode mode) {
    if (mode == GameMode.singlePlayer) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LevelSelectionScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LevelSelectionScreen(mode: mode)),
      );
    }
  }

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
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'How to play',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HowToPlayScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.help_outline_rounded),
                      ),
                      IconButton(
                        tooltip: 'Settings',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.settings_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'CHOOSE YOUR GAME',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Play solo or challenge a friend on this device.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 28),
                  _ModeCard(
                    icon: Icons.person_rounded,
                    title: 'SINGLE PLAYER',
                    subtitle: 'Catch as many stars as you can.',
                    color: AppColors.neonBlue,
                    onTap: () => _select(context, GameMode.singlePlayer),
                  ),
                  const SizedBox(height: 16),
                  _ModeCard(
                    icon: Icons.people_alt_rounded,
                    title: 'MULTIPLAYER',
                    subtitle:
                        'Take turns. Entry costs 100 earned coins per match.',
                    color: AppColors.neonPurple,
                    onTap: () => _select(context, GameMode.multiplayer),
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

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xff171d34),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: color.withValues(alpha: .7)),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            Icon(icon, size: 42, color: color),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white70),
          ],
        ),
      ),
    ),
  );
}
