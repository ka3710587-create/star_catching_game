import 'package:flutter/material.dart';
import '../../models/game_environment.dart';
import '../../models/game_level.dart';
import '../../models/game_mode.dart';
import '../../services/progress_storage.dart';
import '../../widgets/neon_background.dart';
import '../player_setup/player_setup_screen.dart';

class EnvironmentSelectionScreen extends StatefulWidget {
  const EnvironmentSelectionScreen({
    super.key,
    required this.mode,
    this.level,
    this.shopOnly = false,
  });
  final GameMode mode;
  final GameLevel? level;
  final bool shopOnly;
  @override
  State<EnvironmentSelectionScreen> createState() =>
      _EnvironmentSelectionScreenState();
}

class _EnvironmentSelectionScreenState
    extends State<EnvironmentSelectionScreen> {
  final _storage = ProgressStorage();
  Set<GameEnvironment> _unlocked = {GameEnvironment.classic};
  GameEnvironment _selected = GameEnvironment.classic;
  int _coins = 0, _diamonds = 0;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unlocked = await _storage.environments;
    final selected = await _storage.selectedEnvironment;
    final coins = await _storage.coins;
    final diamonds = await _storage.diamonds;
    if (mounted) {
      setState(() {
        _unlocked = unlocked;
        _selected = selected;
        _coins = coins;
        _diamonds = diamonds;
      });
    }
  }

  void _begin(GameEnvironment environment) {
    if (widget.shopOnly) {
      Navigator.pop(context);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerSetupScreen(
          mode: widget.mode,
          level: widget.level,
          environment: environment,
          paidMatch: widget.mode == GameMode.multiplayer,
        ),
      ),
    );
  }

  Future<void> _purchase(GameEnvironment env) async {
    final success = await _storage.purchaseEnvironment(env);
    if (!success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Not enough coins or diamonds. Earn them by playing first.',
            ),
          ),
        );
      }
      return;
    }
    await _load();
  }

  String _price(GameEnvironment e) => e == GameEnvironment.classic
      ? 'FREE'
      : e.coinPrice > 0
      ? '${e.coinPrice} COINS'
      : '${e.diamondPrice} DIAMONDS';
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
                Expanded(
                  child: Text(
                    widget.shopOnly ? 'SHOP · ENVIRONMENTS' : 'PICK YOUR WORLD',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!widget.shopOnly)
                  IconButton(
                    tooltip: 'Open shop',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EnvironmentSelectionScreen(
                          mode: widget.mode,
                          level: widget.level,
                          shopOnly: true,
                        ),
                      ),
                    ).then((_) => _load()),
                    icon: const Icon(Icons.shopping_bag_outlined),
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
            Text(
              '🪙 $_coins     💎 $_diamonds',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
                children: [
                  for (final env in GameEnvironment.values) _card(env),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _card(GameEnvironment env) {
    final isUnlocked = _unlocked.contains(env);
    final isSelected = env == _selected;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [env.topColor, env.bottomColor],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? Colors.amberAccent : Colors.white24,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    env.preview,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
                Chip(
                  label: Text(
                    isUnlocked
                        ? (isSelected ? 'SELECTED' : 'UNLOCKED')
                        : 'LOCKED',
                  ),
                  backgroundColor: Colors.black26,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            Text(
              env.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              env.description,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  isUnlocked ? 'OWNED' : _price(env),
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (!isUnlocked)
                  FilledButton.icon(
                    onPressed: () => _purchase(env),
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('BUY'),
                  )
                else if (widget.shopOnly)
                  OutlinedButton(
                    onPressed: () async {
                      await _storage.selectEnvironment(env);
                      await _load();
                    },
                    child: Text(isSelected ? 'SELECTED' : 'SELECT'),
                  )
                else
                  FilledButton(
                    onPressed: () async {
                      await _storage.selectEnvironment(env);
                      if (mounted) _begin(env);
                    },
                    child: Text(isSelected ? 'PLAY' : 'SELECT'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
