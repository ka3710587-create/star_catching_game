import 'package:flutter_test/flutter_test.dart';
import 'package:star_catching_game/models/game_participant.dart';
import 'package:star_catching_game/models/game_result.dart';

void main() {
  test('game result recognizes a draw', () {
    const result = GameResult(
      player1Name: 'Ari',
      player1Score: 20,
      player2Name: 'Bo',
      player2Score: 20,
    );

    expect(result.winner, 'Draw');
    expect(result.scoreDifference, 0);
  });

  test('participant results preserve rewards and mark a multiplayer draw', () {
    final first = GameParticipant(name: 'Ari', profileId: 'one')
      ..score = 40
      ..stars = 4
      ..coins = 2
      ..diamonds = 1
      ..lives = 2;
    final second = GameParticipant(name: 'Bo')..score = 40;

    final result = GameResult.fromParticipants([first, second]);

    expect(result.isDraw, isTrue);
    expect(result.winner, 'Draw');
    expect(result.players.first.status, 'draw');
    expect(result.players.last.status, 'draw');
    expect(result.players.first.profileId, 'one');
    expect(result.players.first.stars, 4);
    expect(result.players.first.diamonds, 1);
  });
}
