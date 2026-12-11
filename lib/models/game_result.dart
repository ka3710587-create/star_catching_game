import 'game_participant.dart';

class PlayerRoundResult {
  const PlayerRoundResult({
    required this.name,
    required this.profileId,
    required this.score,
    required this.stars,
    required this.coins,
    required this.coinsCollected,
    required this.diamonds,
    required this.remainingLives,
    required this.status,
  });

  final String name;
  final String? profileId;
  final int score;
  final int stars;
  final int coins;
  final int coinsCollected;
  final int diamonds;
  final int remainingLives;
  final String status;
}

class GameResult {
  const GameResult({
    required this.player1Name,
    required this.player1Score,
    required this.player2Name,
    required this.player2Score,
  }) : players = const [];

  GameResult.fromPlayers(List<PlayerRoundResult> results)
    : players = List.unmodifiable(results),
      player1Name = results.isEmpty ? '' : results[0].name,
      player1Score = results.isEmpty ? 0 : results[0].score,
      player2Name = results.length < 2 ? '' : results[1].name,
      player2Score = results.length < 2 ? 0 : results[1].score;

  factory GameResult.fromParticipants(List<GameParticipant> participants) {
    final maxScore = participants.fold<int>(
      0,
      (maxScore, player) => player.score > maxScore ? player.score : maxScore,
    );
    final winners = participants
        .where((player) => player.score == maxScore)
        .length;
    return GameResult.fromPlayers([
      for (final player in participants)
        PlayerRoundResult(
          name: player.name,
          profileId: player.profileId,
          score: player.score,
          stars: player.stars,
          coins: player.coins,
          coinsCollected: player.coinsCollected,
          diamonds: player.diamonds,
          remainingLives: player.lives,
          status: participants.length == 1
              ? 'completed'
              : winners > 1
              ? 'draw'
              : player.score == maxScore
              ? 'win'
              : 'loss',
        ),
    ]);
  }

  final List<PlayerRoundResult> players;
  final String player1Name;
  final int player1Score;
  final String player2Name;
  final int player2Score;

  bool get isSinglePlayer => players.isNotEmpty && players.length == 1;
  bool get isDraw => players.length > 1
      ? players.every((player) => player.score == players.first.score)
      : players.isEmpty && player1Score == player2Score;

  String get winner {
    if (isSinglePlayer) return players.first.name;
    if (players.length > 1) {
      if (isDraw) return 'Draw';
      return players.reduce((a, b) => a.score >= b.score ? a : b).name;
    }
    if (player1Score > player2Score) return player1Name;
    if (player2Score > player1Score) return player2Name;
    return 'Draw';
  }

  int get scoreDifference {
    if (players.length > 1) {
      final scores = players.map((player) => player.score).toList()..sort();
      return scores.last - scores.first;
    }
    return (player1Score - player2Score).abs();
  }
}
