import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/game_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/game_constants.dart';
import '../../core/game_preferences.dart';
import '../../models/falling_object.dart';
import '../../models/game_participant.dart';
import '../../models/game_record.dart';
import '../../models/game_state.dart';
import '../../models/game_level.dart';
import '../../models/game_environment.dart';
import '../../services/profile_storage.dart';
import '../../services/progress_storage.dart';
import '../../services/game_audio_service.dart';
import '../../widgets/neon_background.dart';
import '../results/final_result_screen.dart';
import '../results/level_progress_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.playerNames,
    this.participants,
    this.level,
    this.environment = GameEnvironment.classic,
  });

  GameScreen.withParticipants({
    super.key,
    required List<GameParticipant> players,
    this.level,
    this.environment = GameEnvironment.classic,
  }) : participants = players,
       playerNames = players.map((player) => player.name).toList();

  final List<String> playerNames;
  final List<GameParticipant>? participants;
  final GameLevel? level;
  final GameEnvironment environment;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameController _game;
  late final GameAudioService _audio;
  int _lastEventSequence = 0;
  bool _resultShown = false;
  double _areaWidth = 360;
  double _areaHeight = 500;
  late final AnimationController _environmentAnimation;

  @override
  void initState() {
    super.initState();
    _environmentAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    final participants =
        widget.participants ??
        [for (final name in widget.playerNames) GameParticipant(name: name)];
    _audio = GameAudioService();
    _game = GameController(
      players: participants,
      level: widget.level,
      environment: widget.environment,
    )..addListener(_onGameChanged);
  }

  void _onGameChanged() {
    if (!mounted) return;
    if (_game.eventSequence != _lastEventSequence) {
      _lastEventSequence = _game.eventSequence;
      if (GamePreferences.haptics) HapticFeedback.lightImpact();
      if (_game.state != GameState.finished) {
        final cue = switch (_game.lastCollision!) {
          FallingObjectType.star => GameAudioCue.star,
          FallingObjectType.coin => GameAudioCue.coin,
          FallingObjectType.diamond => GameAudioCue.diamond,
          FallingObjectType.heart => GameAudioCue.heart,
          FallingObjectType.fire => GameAudioCue.fire,
          FallingObjectType.rock ||
          FallingObjectType.bubble ||
          FallingObjectType.asteroid => GameAudioCue.fire,
        };
        unawaited(_audio.play(cue));
      }
    }
    if (_game.isFinished && !_resultShown) {
      _resultShown = true;
      final result = _game.result!;
      unawaited(
        _audio.play(result.isDraw ? GameAudioCue.gameOver : GameAudioCue.win),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showResults();
      });
    }
    setState(() {});
  }

  Future<void> _showResults() async {
    final result = _game.result;
    if (result == null) return;
    final storage = ProfileStorage();
    final progress = ProgressStorage();
    final levelCompleted =
        widget.level != null && _game.allPlayersCompletedLevel;
    var levelStars = 0;
    if (widget.level != null && levelCompleted) {
      for (final player in _game.players) {
        final stars = widget.level!.starsFor(
          coins: player.coinsCollected,
          stars: player.stars,
          diamonds: player.diamonds,
        );
        if (stars > levelStars) levelStars = stars;
      }
      final bestScore = result.players
          .map((player) => player.score)
          .reduce((a, b) => a > b ? a : b);
      await progress.completeLevel(widget.level!.number, bestScore, levelStars);
    }
    await progress.addRewards(
      result.players.fold<int>(0, (sum, player) => sum + player.coins),
      result.players.fold<int>(0, (sum, player) => sum + player.diamonds),
      wins:
          result.players.where((player) => player.status == 'win').length +
          (result.isSinglePlayer && levelCompleted ? 1 : 0),
    );
    for (final player in result.players) {
      final profileId = player.profileId;
      if (profileId == null) continue;
      await storage.recordGame(
        profileId,
        GameRecord(
          playedAt: DateTime.now(),
          score: player.score,
          stars: player.stars,
          coins: player.coins,
          diamonds: player.diamonds,
          remainingLives: player.remainingLives,
          result: widget.level != null && result.isSinglePlayer
              ? (levelCompleted ? 'win' : 'loss')
              : player.status,
        ),
      );
    }
    if (!mounted) return;
    if (widget.level != null && result.isSinglePlayer) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LevelProgressScreen(
            player: _game.players.first,
            level: widget.level!,
            environment: widget.environment,
            completed: levelCompleted,
            starsAwarded: levelStars,
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => FinalResultScreen(
          result: result,
          level: widget.level,
          environment: widget.level == null ? null : widget.environment,
          participants: widget.level == null ? null : _game.players,
          levelCompleted: levelCompleted,
        ),
      ),
    );
  }

  void _move(double dx, double dy) =>
      _game.moveBasket(dx / _areaWidth, dy / _areaHeight);

  void _setBasket(Offset localPosition) => _game.setBasketPosition(
    localPosition.dx / _areaWidth,
    localPosition.dy / _areaHeight,
  );

  String get _environmentDecoration => switch (widget.environment) {
    GameEnvironment.classic => '✨',
    GameEnvironment.dinosaurJungle => '🌿',
    GameEnvironment.underwater => '🪸',
    GameEnvironment.volcano => '🌋',
    GameEnvironment.galaxy => '🪐',
  };

  String get _hazardDescription => switch (widget.environment) {
    GameEnvironment.classic => 'fire',
    GameEnvironment.dinosaurJungle || GameEnvironment.volcano => 'rocks',
    GameEnvironment.underwater => 'bubbles',
    GameEnvironment.galaxy => 'asteroids',
  };

  @override
  void dispose() {
    _game
      ..removeListener(_onGameChanged)
      ..dispose();
    unawaited(_audio.dispose());
    _environmentAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: NeonBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final compact = bounds.maxHeight < 640;
            return Padding(
              padding: EdgeInsets.all(compact ? 10 : 18),
              child: Column(
                children: [
                  _buildHeader(compact),
                  const SizedBox(height: 8),
                  _buildHud(compact),
                  const SizedBox(height: 10),
                  Expanded(child: _buildPlayArea()),
                  const SizedBox(height: 8),
                  Text(
                    'Drag or tap the field to move your basket in any direction.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: compact ? 11 : 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  _buildControls(),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _buildHeader(bool compact) => Row(
    children: [
      IconButton(
        tooltip: 'Exit game',
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close, color: Colors.white70),
      ),
      Expanded(
        child: Text(
          '${_game.currentPlayer.name.toUpperCase()} · PLAYER ${_game.currentPlayerIndex + 1}',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 13 : 15,
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      IconButton(
        tooltip: _game.state == GameState.playing ? 'Pause' : 'Resume',
        onPressed: _game.state == GameState.playing
            ? _game.pause
            : _game.state == GameState.paused
            ? _game.resume
            : null,
        icon: Icon(
          _game.state == GameState.playing
              ? Icons.pause_rounded
              : Icons.play_arrow_rounded,
          color: Colors.white70,
        ),
      ),
    ],
  );

  Widget _buildHud(bool compact) {
    final player = _game.currentPlayer;
    final level = widget.level;
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: compact ? 8 : 16,
      runSpacing: 4,
      children: [
        Text(
          widget.level == null
              ? widget.environment.title.toUpperCase()
              : 'LEVEL ${widget.level!.number} · ${widget.level!.tier.name.toUpperCase()}',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: .7,
          ),
        ),
        _HudValue(
          icon: Icons.star_rounded,
          value: '${player.score}',
          color: AppColors.neonYellow,
        ),
        if (level != null) ...[
          _CollectionValue(
            icon: Icons.monetization_on_rounded,
            label: 'COINS',
            current: player.coinsCollected,
            target: level.targetCoins,
            color: const Color(0xFFFFC857),
          ),
          _CollectionValue(
            icon: Icons.star_outline_rounded,
            label: 'STARS',
            current: player.stars,
            target: level.targetStars,
            color: AppColors.neonYellow,
          ),
          _CollectionValue(
            icon: Icons.diamond_rounded,
            label: 'DIAMONDS',
            current: player.diamonds,
            target: level.targetDiamonds,
            color: AppColors.neonBlue,
          ),
        ] else ...[
          _HudValue(
            icon: Icons.monetization_on_rounded,
            value: '${player.coins}',
            color: const Color(0xFFFFC857),
          ),
          _HudValue(
            icon: Icons.diamond_rounded,
            value: '${player.diamonds}',
            color: AppColors.neonBlue,
          ),
        ],
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            GameConstants.maximumLives,
            (index) => Icon(
              Icons.favorite_rounded,
              size: compact ? 17 : 20,
              color: index < player.lives ? AppColors.neonPink : Colors.white24,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayArea() => GestureDetector(
    onPanUpdate: (details) {
      if (_game.state == GameState.playing) {
        _move(details.delta.dx, details.delta.dy);
      }
    },
    onTapDown: (details) {
      if (_game.state == GameState.playing) _setBasket(details.localPosition);
    },
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _areaWidth = constraints.maxWidth;
          _areaHeight = constraints.maxHeight;
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  widget.environment.topColor.withValues(alpha: .92),
                  widget.environment.bottomColor.withValues(alpha: .98),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _environmentAnimation,
                    builder: (context, _) => CustomPaint(
                      painter: _EnvironmentEffectsPainter(
                        widget.environment,
                        _environmentAnimation.value,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 14,
                  top: 12,
                  child: Text(
                    widget.environment.preview,
                    style: TextStyle(
                      fontSize: 42,
                      color: Colors.white.withValues(alpha: .18),
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  bottom: 12,
                  child: Text(
                    _environmentDecoration,
                    style: TextStyle(
                      fontSize: 52,
                      color: Colors.white.withValues(alpha: .14),
                    ),
                  ),
                ),
                for (final object in _game.objects)
                  Positioned(
                    left: object.x * _areaWidth - 17,
                    top: object.y * _areaHeight,
                    child: Icon(
                      object.icon,
                      size: 34,
                      color: object.color,
                      shadows: [
                        Shadow(
                          color: object.color.withValues(alpha: .55),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  left: _game.basketX * _areaWidth - 30,
                  top: _game.basketY * _areaHeight - 30,
                  child: const Icon(
                    Icons.shopping_basket_rounded,
                    size: 60,
                    color: AppColors.neonBlue,
                  ),
                ),
                if (_game.state != GameState.playing) _buildStateOverlay(),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _buildStateOverlay() {
    final betweenTurns = _game.state == GameState.betweenTurns;
    final paused = _game.state == GameState.paused;
    final title = betweenTurns
        ? 'Pass to ${_game.nextPlayerName}'
        : paused
        ? 'Round paused'
        : 'Ready, ${_game.currentPlayer.name}?';
    final actionLabel = betweenTurns
        ? 'START NEXT TURN'
        : paused
        ? 'RESUME'
        : 'START ROUND';
    return Positioned.fill(
      child: Container(
        color: const Color(0xB5100D24),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  paused ? Icons.pause_circle_outline : Icons.auto_awesome,
                  size: 48,
                  color: AppColors.neonPurple,
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.level == null
                      ? '⭐ Catch stars  ·  🪙 Coins  ·  💎 Bonus life  ·  Avoid $_hazardDescription'
                      : 'Collect ${widget.level!.targetCoins} coins, ${widget.level!.targetStars} stars and ${widget.level!.targetDiamonds} diamonds. Avoid $_hazardDescription.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    if (betweenTurns) {
                      _game.startNextTurn();
                      _game.start();
                    } else {
                      _game.start();
                    }
                  },
                  icon: Icon(
                    betweenTurns
                        ? Icons.skip_next_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(actionLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton.filledTonal(
        tooltip: 'Move left',
        onPressed: _game.state == GameState.playing
            ? () => _move(-math.min(_areaWidth * .08, 36).toDouble(), 0)
            : null,
        icon: const Icon(Icons.arrow_left_rounded),
      ),
      IconButton.filledTonal(
        tooltip: 'Move up',
        onPressed: _game.state == GameState.playing
            ? () => _move(0, -math.min(_areaHeight * .08, 36).toDouble())
            : null,
        icon: const Icon(Icons.arrow_upward_rounded),
      ),
      IconButton.filledTonal(
        tooltip: 'Move down',
        onPressed: _game.state == GameState.playing
            ? () => _move(0, math.min(_areaHeight * .08, 36).toDouble())
            : null,
        icon: const Icon(Icons.arrow_downward_rounded),
      ),
      IconButton.filledTonal(
        tooltip: 'Move right',
        onPressed: _game.state == GameState.playing
            ? () => _move(math.min(_areaWidth * .08, 36).toDouble(), 0)
            : null,
        icon: const Icon(Icons.arrow_right_rounded),
      ),
    ],
  );
}

class _HudValue extends StatelessWidget {
  const _HudValue({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 19, color: color),
      const SizedBox(width: 3),
      Text(
        value,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    ],
  );
}

class _CollectionValue extends StatelessWidget {
  const _CollectionValue({
    required this.icon,
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int current;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 3),
      Text(
        '$label $current/$target',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    ],
  );
}

class _EnvironmentEffectsPainter extends CustomPainter {
  const _EnvironmentEffectsPainter(this.environment, this.progress);
  final GameEnvironment environment;
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final color = switch (environment) {
      GameEnvironment.classic => const Color(0xff9c8cff),
      GameEnvironment.dinosaurJungle => const Color(0xff82d875),
      GameEnvironment.underwater => const Color(0xff74eaff),
      GameEnvironment.volcano => const Color(0xffff7749),
      GameEnvironment.galaxy => const Color(0xffe5c2ff),
    };
    final paint = Paint()..color = color.withValues(alpha: .16);
    for (var i = 0; i < 22; i++) {
      final x = ((i * 139 + 17) % 997) / 997 * size.width;
      final base = ((i * 83 + 13) % 991) / 991;
      final direction = environment == GameEnvironment.underwater ? -1.0 : 1.0;
      final y =
          ((base + direction * progress * (.12 + (i % 4) * .04)) % 1) *
          size.height;
      final radius = 2.0 + (i % 3) * 1.4;
      if (environment == GameEnvironment.underwater) {
        canvas.drawCircle(
          Offset(x, y),
          radius + 2,
          paint..style = PaintingStyle.stroke,
        );
        paint.style = PaintingStyle.fill;
      } else if (environment == GameEnvironment.dinosaurJungle) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate((i % 2 == 0 ? 1 : -1) * .55);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius * 2.8,
            height: radius,
          ),
          paint,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EnvironmentEffectsPainter oldDelegate) =>
      oldDelegate.environment != environment ||
      oldDelegate.progress != progress;
}
