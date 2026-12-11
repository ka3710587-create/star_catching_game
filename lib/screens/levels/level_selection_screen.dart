import 'package:flutter/material.dart';
import '../../models/game_level.dart';
import '../../models/game_mode.dart';
import '../../services/progress_storage.dart';
import '../../widgets/neon_background.dart';
import '../environments/environment_selection_screen.dart';

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key, this.mode = GameMode.singlePlayer});
  final GameMode mode;
  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  final _storage = ProgressStorage();
  int _unlocked = 1;
  Map<int, Map<String, int>> _scores = {};
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unlocked = await _storage.unlockedLevel;
    final scores = await _storage.completed;
    if (mounted) {
      setState(() {
        _unlocked = unlocked;
        _scores = scores;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: NeonBackground(
      child: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                const Expanded(
                  child: Text(
                    'CHOOSE A LEVEL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            Text(
              widget.mode == GameMode.singlePlayer
                  ? 'Collect each target set to unlock the next level'
                  : 'Both players share targets. Match entry costs 100 coins.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 190,
                  mainAxisExtent: 166,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: 20,
                itemBuilder: (context, i) {
                  final level = GameLevel.byNumber(i + 1);
                  final unlocked = level.number <= _unlocked;
                  final saved = _scores[level.number];
                  final color = switch (level.tier) {
                    LevelTier.easy => const Color(0xff43df9b),
                    LevelTier.medium => const Color(0xff42c5ff),
                    LevelTier.hard => const Color(0xffffb347),
                    LevelTier.expert => const Color(0xffff668e),
                  };
                  return InkWell(
                    onTap: unlocked
                        ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EnvironmentSelectionScreen(
                                mode: widget.mode,
                                level: level,
                              ),
                            ),
                          ).then((_) => _load())
                        : null,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xff171d34),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: unlocked ? color : Colors.white24,
                        ),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                unlocked
                                    ? Icons.stars_rounded
                                    : Icons.lock_rounded,
                                color: unlocked ? color : Colors.white38,
                              ),
                              const Spacer(),
                              Text(
                                'LV ${level.number}',
                                style: TextStyle(
                                  color: unlocked
                                      ? Colors.white
                                      : Colors.white38,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            level.tier.name.toUpperCase(),
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            saved == null ? 'Best —' : 'Best ${saved['score']}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '🪙 ${level.targetCoins}  ⭐ ${level.targetStars}  💎 ${level.targetDiamonds}',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                            ),
                          ),
                          if (saved != null)
                            Text(
                              '${'★' * saved['stars']!}${'☆' * (3 - saved['stars']!)}',
                              style: const TextStyle(
                                color: Color(0xffffd740),
                                fontSize: 17,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
