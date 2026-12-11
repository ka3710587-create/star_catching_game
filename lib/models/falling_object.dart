import 'package:flutter/material.dart';

enum FallingObjectType {
  star,
  coin,
  diamond,
  heart,
  fire,
  rock,
  bubble,
  asteroid,
}

class FallingObject {
  final FallingObjectType type;
  final double x;
  final double y;
  final double speed;
  final int id;

  const FallingObject({
    required this.type,
    required this.x,
    required this.speed,
    required this.id,
    this.y = -.08,
  });

  FallingObject moveDown() =>
      FallingObject(id: id, type: type, x: x, y: y + speed, speed: speed);

  Color get color {
    switch (type) {
      case FallingObjectType.star:
        return const Color(0xFFFFD740);
      case FallingObjectType.coin:
        return const Color(0xFFFFC857);
      case FallingObjectType.diamond:
        return const Color(0xFF40C4FF);
      case FallingObjectType.heart:
        return const Color(0xFFFF5C93);
      case FallingObjectType.fire:
        return const Color(0xFFFF5252);
      case FallingObjectType.rock:
      case FallingObjectType.asteroid:
        return const Color(0xFFFF7043);
      case FallingObjectType.bubble:
        return const Color(0xFF80DEEA);
    }
  }

  int get points {
    switch (type) {
      case FallingObjectType.star:
        return 10;
      case FallingObjectType.coin:
      case FallingObjectType.diamond:
      case FallingObjectType.heart:
      case FallingObjectType.fire:
      case FallingObjectType.rock:
      case FallingObjectType.bubble:
      case FallingObjectType.asteroid:
        return 0;
    }
  }

  IconData get icon {
    switch (type) {
      case FallingObjectType.star:
        return Icons.star_rounded;
      case FallingObjectType.coin:
        return Icons.monetization_on_rounded;
      case FallingObjectType.diamond:
        return Icons.diamond_rounded;
      case FallingObjectType.heart:
        return Icons.favorite_rounded;
      case FallingObjectType.fire:
        return Icons.local_fire_department_rounded;
      case FallingObjectType.rock:
        return Icons.terrain_rounded;
      case FallingObjectType.bubble:
        return Icons.bubble_chart_rounded;
      case FallingObjectType.asteroid:
        return Icons.rocket_rounded;
    }
  }
}
