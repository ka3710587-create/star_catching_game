import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/game_mode.dart';
import '../../models/game_level.dart';
import '../../models/game_environment.dart';
import '../../core/constants/game_constants.dart';
import '../../services/progress_storage.dart';
import '../../models/game_participant.dart';
import '../../models/player_profile.dart';
import '../../services/profile_storage.dart';
import '../../widgets/neon_background.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/neon_card.dart';
import '../../widgets/neon_text.dart';
import '../game/game_screen.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({
    super.key,
    this.mode = GameMode.multiplayer,
    this.level,
    this.environment = GameEnvironment.classic,
    this.paidMatch = false,
  });

  final GameMode mode;
  final GameLevel? level;
  final GameEnvironment environment;
  final bool paidMatch;

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  final ProfileStorage _storage = ProfileStorage();
  final List<PlayerProfile?> _selectedProfiles = [null, null];
  List<PlayerProfile> _profiles = [];
  bool _loading = true;
  int _balance = 0;
  bool _starting = false;

  int get _playerCount => widget.mode == GameMode.singlePlayer ? 1 : 2;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
    ProgressStorage().coins.then((value) {
      if (mounted) setState(() => _balance = value);
    });
  }

  Future<void> _loadProfiles() async {
    final profiles = await _storage.loadProfiles();
    if (!mounted) return;
    setState(() {
      _profiles = profiles;
      _loading = false;
    });
  }

  Future<void> _choosePlayer(int index) async {
    final unavailableId = _selectedProfiles[index == 0 ? 1 : 0]?.id;
    final choice = await showModalBottomSheet<_PlayerChoice>(
      context: context,
      backgroundColor: const Color(0xff15132b),
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(
                Icons.person_outline,
                color: AppColors.neonBlue,
              ),
              title: Text(
                'Continue as Guest · Player ${index + 1}',
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'This round will not be saved to a profile.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              onTap: () =>
                  Navigator.pop(sheetContext, const _PlayerChoice.guest()),
            ),
            const Divider(color: AppColors.divider),
            ListTile(
              leading: const Icon(
                Icons.person_add_alt_1,
                color: AppColors.neonGreen,
              ),
              title: const Text(
                'Create a permanent profile',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () => Navigator.pop(
                sheetContext,
                const _PlayerChoice.createProfile(),
              ),
            ),
            if (_profiles.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  'EXISTING PROFILES',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              for (final profile in _profiles)
                if (profile.id != unavailableId)
                  ListTile(
                    leading: const Icon(
                      Icons.account_circle,
                      color: AppColors.neonPurple,
                    ),
                    title: Text(
                      profile.name,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      '${profile.gamesPlayed} games · best ${profile.highestScore}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: () => Navigator.pop(
                      sheetContext,
                      _PlayerChoice.profile(profile),
                    ),
                    onLongPress: () {
                      Navigator.pop(sheetContext);
                      _showProfile(profile);
                    },
                  ),
            ],
          ],
        ),
      ),
    );

    if (!mounted || choice == null) return;
    if (choice.create) {
      await _createProfile(index);
    } else {
      setState(() => _selectedProfiles[index] = choice.profile);
    }
  }

  Future<void> _createProfile(int index) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xff15132b),
        title: const Text(
          'New player profile',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 24,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Player name',
            counterStyle: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('CREATE'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty || !mounted) return;
    try {
      final profile = await _storage.createProfile(name);
      if (!mounted) return;
      setState(() {
        _profiles.add(profile);
        _selectedProfiles[index] = profile;
      });
    } on ArgumentError catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message.toString())));
    }
  }

  Future<void> _showProfile(PlayerProfile profile) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xff15132b),
        title: Text(profile.name, style: const TextStyle(color: Colors.white)),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Games ${profile.gamesPlayed}  ·  Wins ${profile.gamesWon}  ·  Losses ${profile.gamesLost}  ·  Draws ${profile.gamesDrawn}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Best ${profile.highestScore}  ·  Stars ${profile.totalStars}  ·  Coins ${profile.totalCoins}  ·  Diamonds ${profile.totalDiamonds}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                const Text(
                  'RECENT GAMES',
                  style: TextStyle(
                    color: AppColors.neonBlue,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                if (profile.history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'No games recorded yet.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                for (final record in profile.history.take(10))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${record.result.toUpperCase()} · ${record.score} pts',
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      '${record.playedAt.toLocal().toString().split('.').first} · ${record.stars} stars · ${record.coins} coins · ${record.diamonds} diamonds',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
          TextButton(
            onPressed: () async {
              final shouldDelete = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xff15132b),
                  title: const Text(
                    'Delete profile?',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: Text(
                    'Delete ${profile.name} and its local history?',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('CANCEL'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('DELETE'),
                    ),
                  ],
                ),
              );
              if (shouldDelete == true && mounted) {
                await _storage.deleteProfile(profile.id);
                setState(() {
                  _profiles.removeWhere((item) => item.id == profile.id);
                  for (var i = 0; i < _selectedProfiles.length; i++) {
                    if (_selectedProfiles[i]?.id == profile.id) {
                      _selectedProfiles[i] = null;
                    }
                  }
                });
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('DELETE PROFILE'),
          ),
        ],
      ),
    );
  }

  Future<void> _startGame() async {
    if (_starting) return;
    setState(() => _starting = true);
    if (widget.paidMatch) {
      final paid = await ProgressStorage().spendCoins(
        GameConstants.twoPlayerMatchCost,
      );
      if (!paid) {
        if (mounted) setState(() => _starting = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Insufficient balance. A full match needs 100 coins.',
              ),
            ),
          );
        }
        return;
      }
    }
    if (!mounted) return;
    final players = List<GameParticipant>.generate(_playerCount, (index) {
      final profile = _selectedProfiles[index];
      return GameParticipant(
        name: profile?.name ?? 'Player ${index + 1}',
        profileId: profile?.id,
      );
    });
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen.withParticipants(
          players: players,
          level: widget.level,
          environment: widget.environment,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: NeonBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingMD),
                  NeonText(
                    text: widget.mode == GameMode.singlePlayer
                        ? 'SINGLE PLAYER'
                        : 'CHOOSE PLAYERS',
                    fontSize: 28,
                  ),
                  const SizedBox(height: AppSizes.spacingSM),
                  Text(
                    widget.mode == GameMode.singlePlayer
                        ? 'Choose a profile or continue as a guest.'
                        : 'Choose a profile or guest for each turn.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spacingXL),
                  if (_loading)
                    const Center(child: CircularProgressIndicator())
                  else
                    for (var i = 0; i < _playerCount; i++) ...[
                      _buildPlayerCard(i),
                      if (i + 1 < _playerCount)
                        const SizedBox(height: AppSizes.spacingMD),
                    ],
                  const SizedBox(height: AppSizes.spacingXL),
                  NeonButton(
                    text: widget.mode == GameMode.singlePlayer
                        ? (widget.level == null
                              ? 'START GAME'
                              : 'START LEVEL ${widget.level!.number}')
                        : (_starting
                              ? 'STARTING…'
                              : widget.paidMatch
                              ? 'PAY 100 COINS · START'
                              : 'START CHALLENGE'),
                    icon: Icons.play_arrow_rounded,
                    onPressed: _loading ? () {} : () => _startGame(),
                  ),
                  if (widget.paidMatch)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'Wallet: $_balance coins · charged once for both players',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildPlayerCard(int index) {
    final profile = _selectedProfiles[index];
    final guestName = 'Player ${index + 1}';
    return NeonCard(
      borderColor: index == 0 ? AppColors.neonPurple : AppColors.neonBlue,
      child: Row(
        children: [
          Icon(
            profile == null
                ? Icons.person_outline_rounded
                : Icons.badge_rounded,
            color: index == 0 ? AppColors.neonPurple : AppColors.neonBlue,
            size: 34,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PLAYER ${index + 1}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.name ?? '$guestName · Guest',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  profile == null
                      ? 'This round will stay temporary.'
                      : 'Profile · best ${profile.highestScore} · ${profile.gamesPlayed} games',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (profile != null)
            IconButton(
              tooltip: 'View profile and history',
              onPressed: () => _showProfile(profile),
              icon: const Icon(Icons.insights, color: AppColors.neonYellow),
            ),
          IconButton(
            tooltip: 'Choose player',
            onPressed: () => _choosePlayer(index),
            icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _PlayerChoice {
  const _PlayerChoice._({this.profile, this.create = false});

  const _PlayerChoice.guest() : this._();
  const _PlayerChoice.createProfile() : this._(create: true);
  const _PlayerChoice.profile(PlayerProfile profile) : this._(profile: profile);

  final PlayerProfile? profile;
  final bool create;
}
