import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_record.dart';
import '../models/player_profile.dart';

class ProfileStorage {
  static const _storageKey = 'star_catching_profiles_v1';

  Future<List<PlayerProfile>> loadProfiles() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null || encoded.isEmpty) return [];

    try {
      final decoded = jsonDecode(encoded) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PlayerProfile.fromJson)
          .toList(growable: true);
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  Future<PlayerProfile> createProfile(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('A profile name is required.');
    final profiles = await loadProfiles();
    final profile = PlayerProfile(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
    );
    profiles.add(profile);
    await _save(profiles);
    return profile;
  }

  Future<void> recordGame(String profileId, GameRecord record) async {
    final profiles = await loadProfiles();
    final index = profiles.indexWhere((profile) => profile.id == profileId);
    if (index < 0) return;
    profiles[index] = profiles[index].withGame(record);
    await _save(profiles);
  }

  Future<void> deleteProfile(String profileId) async {
    final profiles = await loadProfiles();
    profiles.removeWhere((profile) => profile.id == profileId);
    await _save(profiles);
  }

  Future<void> _save(List<PlayerProfile> profiles) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(profiles.map((profile) => profile.toJson()).toList()),
    );
  }
}
