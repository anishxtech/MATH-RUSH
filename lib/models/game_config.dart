import 'package:flutter/material.dart';

enum GameMode {
  quick('Quick Play', '30-second sprint', Icons.bolt_rounded, 30),
  challenge('Time Challenge', '60 seconds of focus', Icons.timer_rounded, 60),
  practice('Practice', 'No timer, just learn', Icons.school_rounded, null);

  const GameMode(this.label, this.subtitle, this.icon, this.seconds);

  final String label;
  final String subtitle;
  final IconData icon;
  final int? seconds;

  bool get isTimed => seconds != null;
}

enum Difficulty {
  easy('Easy', '+  −  · 1–20'),
  medium('Medium', '+  −  ×  · 1–50'),
  hard('Hard', '+  −  ×  ÷  · 1–100');

  const Difficulty(this.label, this.description);

  final String label;
  final String description;
}

class GameResult {
  const GameResult({
    required this.mode,
    required this.difficulty,
    required this.score,
    required this.bestScore,
    required this.correct,
    required this.wrong,
    required this.bestStreak,
    required this.isNewHighScore,
  });

  final GameMode mode;
  final Difficulty difficulty;
  final int score;
  final int bestScore;
  final int correct;
  final int wrong;
  final int bestStreak;
  final bool isNewHighScore;

  int get total => correct + wrong;

  double get accuracy => total == 0 ? 0 : correct * 100 / total;
}
