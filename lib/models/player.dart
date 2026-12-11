class Player {
  final String name;
  int score;
  int lives;

  Player({required this.name, this.score = 0, this.lives = 3});

  void addPoints(int points) {
    score += points;

    if (score < 0) {
      score = 0;
    }
  }

  void loseLife() {
    if (lives > 0) {
      lives--;
    }
  }

  void reset() {
    score = 0;
    lives = 3;
  }
}
