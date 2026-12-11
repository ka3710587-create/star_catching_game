import 'package:flutter/material.dart';
import '../core/constants/environment_prices.dart';

enum GameEnvironment { classic, dinosaurJungle, underwater, volcano, galaxy }

extension GameEnvironmentDetails on GameEnvironment {
  String get title => switch (this) {
    GameEnvironment.classic => 'Starfield',
    GameEnvironment.dinosaurJungle => 'Dinosaur Jungle',
    GameEnvironment.underwater => 'Underwater World',
    GameEnvironment.volcano => 'Volcano World',
    GameEnvironment.galaxy => 'Galaxy World',
  };
  String get description => switch (this) {
    GameEnvironment.classic => 'The original starry sky with fire hazards.',
    GameEnvironment.dinosaurJungle =>
      'Ancient vines, dinosaurs and tumbling rocks.',
    GameEnvironment.underwater =>
      'Drift through the deep with bubbles and sea life.',
    GameEnvironment.volcano => 'Lava glow and faster falling volcanic rocks.',
    GameEnvironment.galaxy => 'A cosmic run through planets and asteroids.',
  };
  String get preview => switch (this) {
    GameEnvironment.classic => '✨🌌⭐',
    GameEnvironment.dinosaurJungle => '🌿🦖🪨',
    GameEnvironment.underwater => '🌊🐠🫧',
    GameEnvironment.volcano => '🌋🔥🪨',
    GameEnvironment.galaxy => '🪐🌠☄️',
  };
  Color get topColor => switch (this) {
    GameEnvironment.classic => const Color(0xff12102c),
    GameEnvironment.dinosaurJungle => const Color(0xff113f36),
    GameEnvironment.underwater => const Color(0xff075b78),
    GameEnvironment.volcano => const Color(0xff671c20),
    GameEnvironment.galaxy => const Color(0xff241047),
  };
  Color get bottomColor => switch (this) {
    GameEnvironment.classic => const Color(0xff090a1a),
    GameEnvironment.dinosaurJungle => const Color(0xff1f271b),
    GameEnvironment.underwater => const Color(0xff092d55),
    GameEnvironment.volcano => const Color(0xff201126),
    GameEnvironment.galaxy => const Color(0xff090c2d),
  };
  IconData get obstacleIcon => switch (this) {
    GameEnvironment.classic => Icons.local_fire_department_rounded,
    GameEnvironment.dinosaurJungle ||
    GameEnvironment.volcano => Icons.terrain_rounded,
    GameEnvironment.underwater => Icons.bubble_chart_rounded,
    GameEnvironment.galaxy => Icons.rocket_rounded,
  };
  int get coinPrice => switch (this) {
    GameEnvironment.dinosaurJungle => EnvironmentPrices.dinosaurJungleCoins,
    GameEnvironment.underwater => EnvironmentPrices.underwaterCoins,
    _ => 0,
  };
  int get diamondPrice => switch (this) {
    GameEnvironment.volcano => EnvironmentPrices.volcanoDiamonds,
    GameEnvironment.galaxy => EnvironmentPrices.galaxyDiamonds,
    _ => 0,
  };
}
