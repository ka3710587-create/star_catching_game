import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/game_environment.dart';
import '../../models/game_level.dart';
import '../../models/game_participant.dart';
import '../game/game_screen.dart';
import '../../widgets/neon_background.dart';
import '../../widgets/neon_card.dart';

class LevelProgressScreen extends StatelessWidget {
  const LevelProgressScreen({
    super.key,
    required this.player,
    required this.level,
    required this.environment,
    required this.completed,
    required this.starsAwarded,
  });

  final GameParticipant player;
  final GameLevel level;
  final GameEnvironment environment;
  final bool completed;
  final int starsAwarded;

  GameParticipant _freshPlayer() =>
      GameParticipant(name: player.name, profileId: player.profileId);

  void _retry(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen.withParticipants(
          players: [_freshPlayer()],
          level: level,
          environment: environment,
        ),
      ),
    );
  }

  void _next(BuildContext context) {
    if (level.number >= GameLevel.all.length) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen.withParticipants(
          players: [_freshPlayer()],
          level: GameLevel.byNumber(level.number + 1),
          environment: environment,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextCoins = (level.targetCoins - player.coinsCollected).clamp(
      0,
      level.targetCoins,
    );
    final nextStars = (level.targetStars - player.stars).clamp(
      0,
      level.targetStars,
    );
    final nextDiamonds = (level.targetDiamonds - player.diamonds).clamp(
      0,
      level.targetDiamonds,
    );
    final isFinal = level.number == GameLevel.all.length;

    return Scaffold(
      body: NeonBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      completed
                          ? Icons.emoji_events_rounded
                          : Icons.favorite_border_rounded,
                      size: 72,
                      color: completed
                          ? AppColors.neonYellow
                          : AppColors.neonPink,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      completed
                          ? (isFinal ? 'CAMPAIGN COMPLETE!' : 'LEVEL COMPLETE!')
                          : 'GAME OVER',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'LEVEL ${level.number} · ${level.tier.name.toUpperCase()}  •  ${environment.title}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    if (completed) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${'★' * starsAwarded}${'☆' * (3 - starsAwarded)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.neonYellow,
                          fontSize: 28,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    NeonCard(
                      borderColor: completed
                          ? AppColors.neonGreen
                          : AppColors.neonPurple,
                      child: Column(
                        children: [
                          const Text(
                            'COLLECTION PROGRESS',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ProgressRow(
                            icon: Icons.monetization_on_rounded,
                            label: 'Coins',
                            collected: player.coinsCollected,
                            target: level.targetCoins,
                            remaining: nextCoins,
                            color: const Color(0xffffc857),
                          ),
                          _ProgressRow(
                            icon: Icons.star_rounded,
                            label: 'Stars',
                            collected: player.stars,
                            target: level.targetStars,
                            remaining: nextStars,
                            color: AppColors.neonYellow,
                          ),
                          _ProgressRow(
                            icon: Icons.diamond_rounded,
                            label: 'Diamonds',
                            collected: player.diamonds,
                            target: level.targetDiamonds,
                            remaining: nextDiamonds,
                            color: AppColors.neonBlue,
                          ),
                          const Divider(color: Colors.white24, height: 20),
                          Text(
                            '${player.score} score  ·  ${player.lives} lives remaining',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 54,
                      child: FilledButton.icon(
                        onPressed: () =>
                            completed ? _next(context) : _retry(context),
                        icon: Icon(
                          completed
                              ? (isFinal
                                    ? Icons.home_rounded
                                    : Icons.arrow_forward_rounded)
                              : Icons.replay_rounded,
                        ),
                        label: Text(
                          completed
                              ? (isFinal
                                    ? 'FINISH CAMPAIGN'
                                    : 'NEXT LEVEL ${level.number + 1}')
                              : 'RETRY LEVEL ${level.number}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                      child: const Text('RETURN TO HOME'),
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
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.icon,
    required this.label,
    required this.collected,
    required this.target,
    required this.remaining,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int collected;
  final int target;
  final int remaining;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Icon(icon, color: color, size: 21),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: const TextStyle(color: Colors.white70)),
        ),
        Text(
          '$collected / $target',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        Text(
          remaining == 0 ? '✓' : 'Need $remaining',
          style: TextStyle(
            color: remaining == 0 ? AppColors.neonGreen : Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}
