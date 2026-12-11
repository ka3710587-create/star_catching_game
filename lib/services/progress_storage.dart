import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_environment.dart';

class ProgressStorage {
  static const _key = 'star_game_progress_v1';
  Future<Map<String, dynamic>> _read() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) {
      return {
        'unlockedLevel': 1,
        'completed': <String, dynamic>{},
        'coins': 0,
        'diamonds': 0,
        'environments': ['classic'],
        'selected': 'classic',
        'games': 0,
        'wins': 0,
      };
    }
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {
        'unlockedLevel': 1,
        'completed': <String, dynamic>{},
        'coins': 0,
        'diamonds': 0,
        'environments': ['classic'],
        'selected': 'classic',
        'games': 0,
        'wins': 0,
      };
    }
  }

  Future<void> _write(Map<String, dynamic> data) async =>
      (await SharedPreferences.getInstance()).setString(_key, jsonEncode(data));
  Future<int> get unlockedLevel async =>
      ((await _read())['unlockedLevel'] as int? ?? 1).clamp(1, 20);
  Future<Map<int, Map<String, int>>> get completed async {
    final data = await _read();
    final raw = data['completed'] as Map<String, dynamic>? ?? {};
    return {
      for (final e in raw.entries)
        int.parse(e.key): {
          'score': (e.value['score'] as num).toInt(),
          'stars': (e.value['stars'] as num).toInt(),
        },
    };
  }

  Future<void> completeLevel(int level, int score, int stars) async {
    final d = await _read();
    final completed = Map<String, dynamic>.from(d['completed'] as Map? ?? {});
    final old = completed['$level'];
    if (old == null || score > (old['score'] as num).toInt()) {
      completed['$level'] = {'score': score, 'stars': stars};
    }
    d['completed'] = completed;
    d['unlockedLevel'] = ((d['unlockedLevel'] as int? ?? 1).clamp(1, 20) > level
        ? d['unlockedLevel']
        : (level + 1).clamp(1, 20));
    await _write(d);
  }

  Future<int> get coins async => (await _read())['coins'] as int? ?? 0;
  Future<int> get diamonds async => (await _read())['diamonds'] as int? ?? 0;
  Future<void> addRewards(int coins, int diamonds, {int wins = 0}) async {
    final d = await _read();
    d['coins'] = (d['coins'] as int? ?? 0) + coins;
    d['diamonds'] = (d['diamonds'] as int? ?? 0) + diamonds;
    d['games'] = (d['games'] as int? ?? 0) + 1;
    d['wins'] = (d['wins'] as int? ?? 0) + wins;
    await _write(d);
  }

  Future<bool> spendCoins(int amount) async {
    final d = await _read();
    final balance = d['coins'] as int? ?? 0;
    if (balance < amount) return false;
    d['coins'] = balance - amount;
    await _write(d);
    return true;
  }

  Future<bool> spendDiamonds(int amount) async {
    final d = await _read();
    final balance = d['diamonds'] as int? ?? 0;
    if (balance < amount) return false;
    d['diamonds'] = balance - amount;
    await _write(d);
    return true;
  }

  Future<Set<GameEnvironment>> get environments async {
    final d = await _read();
    return (d['environments'] as List? ?? ['classic'])
        .map(
          (e) => GameEnvironment.values.firstWhere(
            (v) => v.name == e,
            orElse: () => GameEnvironment.classic,
          ),
        )
        .toSet();
  }

  Future<GameEnvironment> get selectedEnvironment async {
    final d = await _read();
    return GameEnvironment.values.firstWhere(
      (e) => e.name == d['selected'],
      orElse: () => GameEnvironment.classic,
    );
  }

  Future<void> selectEnvironment(GameEnvironment env) async {
    final d = await _read();
    if ((d['environments'] as List? ?? ['classic']).contains(env.name)) {
      d['selected'] = env.name;
      await _write(d);
    }
  }

  Future<bool> purchaseEnvironment(GameEnvironment env) async {
    final unlocked = await environments;
    if (unlocked.contains(env)) return true;
    final d = await _read();
    final coins = d['coins'] as int? ?? 0;
    final diamonds = d['diamonds'] as int? ?? 0;
    if (coins < env.coinPrice || diamonds < env.diamondPrice) return false;
    d['coins'] = coins - env.coinPrice;
    d['diamonds'] = diamonds - env.diamondPrice;
    final list = List<String>.from(d['environments'] as List? ?? ['classic'])
      ..add(env.name);
    d['environments'] = list;
    await _write(d);
    return true;
  }
}
