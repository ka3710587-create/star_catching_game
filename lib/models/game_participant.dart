class GameParticipant {
  GameParticipant({required this.name, this.profileId})
    : isGuest = profileId == null;

  final String name;
  final String? profileId;
  final bool isGuest;
  int score = 0;
  int stars = 0;
  int coinsCollected = 0;
  int coins = 0;
  int diamonds = 0;
  int lives = 3;

  void resetRound() {
    score = 0;
    stars = 0;
    coinsCollected = 0;
    coins = 0;
    diamonds = 0;
    lives = 3;
  }
}
