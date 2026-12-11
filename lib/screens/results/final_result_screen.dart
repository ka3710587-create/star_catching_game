import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/game_result.dart';
import '../../models/game_level.dart';
import '../../models/game_environment.dart';
import '../../models/game_participant.dart';
import '../../core/constants/game_constants.dart';
import '../../services/progress_storage.dart';
import '../game/game_screen.dart';
import '../../widgets/neon_background.dart';
import 'player_result_screen.dart';

class FinalResultScreen extends StatefulWidget {
  const FinalResultScreen({
    super.key,
    required this.result,
    this.levelNumber,
    this.levelStars = 0,
    this.levelCompleted = false,
    this.level,
    this.environment,
    this.participants,
  });

  final GameResult result;
  final int? levelNumber;
  final int levelStars;
  final bool levelCompleted;
  final GameLevel? level;
  final GameEnvironment? environment;
  final List<GameParticipant>? participants;

  Future<void> _continueLevel(BuildContext context) async {
    final level = this.level;
    final participants = this.participants;
    if (level == null || participants == null) return;
    final retry = !levelCompleted;
    if (retry && participants.length > 1) {
      final paid = await ProgressStorage().spendCoins(
        GameConstants.twoPlayerMatchCost,
      );
      if (!paid) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('A new two-player match needs 100 coins.'),
            ),
          );
        }
        return;
      }
    }
    if (!context.mounted) return;
    final nextNumber = retry ? level.number : level.number + 1;
    if (nextNumber > GameLevel.all.length) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen.withParticipants(
          players: [
            for (final player in participants)
              GameParticipant(name: player.name, profileId: player.profileId),
          ],
          level: GameLevel.byNumber(nextNumber),
          environment: environment ?? GameEnvironment.classic,
        ),
      ),
    );
  }

  @override
  State<FinalResultScreen> createState() => _FinalResultScreenState();
}

class _FinalResultScreenState extends State<FinalResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _celebration;

  @override
  void initState() {
    super.initState();
    _celebration = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _celebration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final winner = result.isSinglePlayer
        ? null
        : result.isDraw
        ? null
        : result.winner;
    final title = result.isSinglePlayer
        ? 'ROUND COMPLETE'
        : result.isDraw
        ? 'IT’S A DRAW!'
        : 'CONGRATULATIONS!';
    final subtitle = result.isSinglePlayer
        ? 'Great run, ${result.players.first.name}!'
        : result.isDraw
        ? 'Both players finished with the same score.'
        : '$winner wins the star challenge!';

    return Scaffold(
      body: NeonBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, bounds) => Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _celebration,
                    builder: (context, _) => CustomPaint(
                      painter: _CelebrationPainter(_celebration.value),
                    ),
                  ),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        children: [
                          Icon(
                            result.isDraw
                                ? Icons.handshake_rounded
                                : result.isSinglePlayer
                                ? Icons.stars_rounded
                                : Icons.emoji_events_rounded,
                            size: 76,
                            color: result.isDraw
                                ? AppColors.neonBlue
                                : AppColors.neonYellow,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                          if (widget.level != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              widget.levelCompleted
                                  ? 'LEVEL ${widget.level!.number} CLEARED'
                                  : 'LEVEL ${widget.level!.number} NOT CLEARED',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              widget.levelCompleted
                                  ? 'Both players met all collection targets.'
                                  : 'Every player must collect all three targets to pass.',
                              style: const TextStyle(
                                color: Color(0xffffd740),
                                fontSize: 20,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          if (bounds.maxWidth > 560 &&
                              result.players.length == 2)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < result.players.length; i++)
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: i == 0 ? 8 : 0,
                                        left: i == 1 ? 8 : 0,
                                      ),
                                      child: PlayerResultCard(
                                        result: result.players[i],
                                        level: widget.level,
                                      ),
                                    ),
                                  ),
                              ],
                            )
                          else
                            for (final player in result.players)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PlayerResultCard(
                                  result: player,
                                  level: widget.level,
                                ),
                              ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: FilledButton.icon(
                              onPressed: widget.level == null
                                  ? () => Navigator.of(
                                      context,
                                    ).popUntil((route) => route.isFirst)
                                  : widget.levelCompleted &&
                                        widget.level!.number ==
                                            GameLevel.all.length
                                  ? () => Navigator.of(
                                      context,
                                    ).popUntil((route) => route.isFirst)
                                  : () => widget._continueLevel(context),
                              icon: Icon(
                                widget.level == null ||
                                        (widget.levelCompleted &&
                                            widget.level!.number ==
                                                GameLevel.all.length)
                                    ? Icons.home_rounded
                                    : widget.levelCompleted
                                    ? Icons.arrow_forward_rounded
                                    : Icons.replay_rounded,
                              ),
                              label: Text(
                                widget.level == null
                                    ? 'PLAY AGAIN'
                                    : widget.levelCompleted &&
                                          widget.level!.number ==
                                              GameLevel.all.length
                                    ? 'FINISH CAMPAIGN'
                                    : widget.levelCompleted
                                    ? 'NEXT LEVEL ${widget.level!.number + 1}'
                                    : (result.players.length > 1
                                          ? 'RETRY MATCH · 100 COINS'
                                          : 'RETRY LEVEL ${widget.level!.number}'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.neonYellow.withValues(alpha: .45);
    for (var i = 0; i < 24; i++) {
      final x = ((i * 83) % 997) / 997 * size.width;
      final initialY = ((i * 137) % 991) / 991;
      final y =
          ((initialY + progress * (.2 + (i % 5) * .08)) % 1) * size.height;
      final radius = 2.0 + (i % 4).toDouble();
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
