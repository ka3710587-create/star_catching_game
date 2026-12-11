import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:star_catching_game/models/game_environment.dart';
import 'package:star_catching_game/models/game_level.dart';
import 'package:star_catching_game/models/game_participant.dart';
import 'package:star_catching_game/main.dart';
import 'package:star_catching_game/services/progress_storage.dart';
import 'package:star_catching_game/screens/results/level_progress_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> flushLocalStorage(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('splash opens the mode selection screen', (tester) async {
    await tester.pumpWidget(const NebulumiApp());

    expect(find.text('STAR CATCHING\nGAME'), findsOneWidget);
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();

    expect(find.text('CHOOSE YOUR GAME'), findsOneWidget);
    expect(find.text('SINGLE PLAYER'), findsOneWidget);
    expect(find.text('MULTIPLAYER'), findsOneWidget);
  });

  testWidgets('single player can start a selected level as a guest', (
    tester,
  ) async {
    await tester.pumpWidget(const NebulumiApp());
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SINGLE PLAYER'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('LV 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PLAY'));
    await flushLocalStorage(tester);
    await tester.tap(find.text('START LEVEL 1'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('Ready, Player 1?'), findsOneWidget);
  });

  testWidgets('multiplayer charges 100 coins once before starting', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'star_game_progress_v1': jsonEncode({
        'unlockedLevel': 1,
        'completed': <String, dynamic>{},
        'coins': 100,
        'diamonds': 0,
        'environments': ['classic'],
        'selected': 'classic',
        'games': 0,
        'wins': 0,
      }),
    });
    await tester.pumpWidget(const NebulumiApp());
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MULTIPLAYER'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('LV 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PLAY'));
    await flushLocalStorage(tester);
    await tester.tap(find.text('PAY 100 COINS · START'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('Ready, Player 1?'), findsOneWidget);
    expect(find.text('PLAYER 1 · PLAYER 1'), findsOneWidget);
    expect(find.text('COINS 0/10'), findsOneWidget);
    expect(find.text('STARS 0/15'), findsOneWidget);
    expect(find.text('DIAMONDS 0/5'), findsOneWidget);
    expect(await ProgressStorage().coins, 0);
  });

  testWidgets('Next Level starts the next unlocked level directly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LevelProgressScreen(
          player: GameParticipant(name: 'Ari'),
          level: GameLevel.byNumber(1),
          environment: GameEnvironment.classic,
          completed: true,
          starsAwarded: 1,
        ),
      ),
    );
    await tester.tap(find.text('NEXT LEVEL 2'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('LEVEL 2 · EASY'), findsOneWidget);
    expect(find.text('Ready, Ari?'), findsOneWidget);
  });

  testWidgets('Retry restarts the same level', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LevelProgressScreen(
          player: GameParticipant(name: 'Ari'),
          level: GameLevel.byNumber(3),
          environment: GameEnvironment.classic,
          completed: false,
          starsAwarded: 0,
        ),
      ),
    );
    await tester.tap(find.text('RETRY LEVEL 3'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('LEVEL 3 · EASY'), findsOneWidget);
    expect(find.text('Ready, Ari?'), findsOneWidget);
  });
}
