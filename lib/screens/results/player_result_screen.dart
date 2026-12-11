import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/game_result.dart';
import '../../models/game_level.dart';

class PlayerResultCard extends StatelessWidget {
  const PlayerResultCard({super.key, required this.result, this.level});

  final PlayerRoundResult result;
  final GameLevel? level;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (result.status) {
      'win' => AppColors.neonYellow,
      'draw' => AppColors.neonBlue,
      'loss' => AppColors.neonPink,
      _ => AppColors.neonGreen,
    };
    return Card(
      color: const Color(0xff171d34),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: statusColor.withValues(alpha: .7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    result.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  result.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${result.score}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.neonYellow,
                fontSize: 44,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Text(
              'FINAL SCORE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 14,
              runSpacing: 8,
              children: [
                _Reward(
                  '⭐',
                  level == null
                      ? '${result.stars} stars'
                      : '${result.stars}/${level!.targetStars} stars',
                ),
                _Reward(
                  '🪙',
                  level == null
                      ? '${result.coins} coins'
                      : '${result.coinsCollected}/${level!.targetCoins} coins',
                ),
                _Reward(
                  '💎',
                  level == null
                      ? '${result.diamonds} diamonds'
                      : '${result.diamonds}/${level!.targetDiamonds} diamonds',
                ),
                _Reward('❤️', '${result.remainingLives} lives left'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Reward extends StatelessWidget {
  const _Reward(this.icon, this.label);

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(icon),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: AppColors.textSecondary)),
    ],
  );
}
