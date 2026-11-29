import 'dart:math';

import '../models/game_config.dart';
import '../models/question.dart';

/// Generates random arithmetic questions with four unique options.
///
/// Numbers grow gradually with the player's score inside the bounds of the
/// selected difficulty, so the game gets harder the better the player does.
class QuestionGenerator {
  QuestionGenerator({Random? random}) : _rng = random ?? Random();

  static const add = '+';
  static const sub = '−';
  static const mul = '×';
  static const div = '÷';

  final Random _rng;
  String? _lastText;

  /// 0.0 at score 0, reaching 1.0 at score 300.
  static double progressForScore(int score) => (score / 300).clamp(0.0, 1.0);

  int _range(int lo, int hi) => hi <= lo ? lo : lo + _rng.nextInt(hi - lo + 1);

  Question generate(Difficulty difficulty, {int score = 0}) {
    Question q = _build(difficulty, score);
    var tries = 0;
    while (q.text == _lastText && tries < 5) {
      q = _build(difficulty, score);
      tries++;
    }
    _lastText = q.text;
    return q;
  }

  Question _build(Difficulty difficulty, int score) {
    final p = progressForScore(score);
    int scaled(int start, int end) => (start + (end - start) * p).round();

    final List<String> ops;
    final int maxN;
    switch (difficulty) {
      case Difficulty.easy:
        ops = const [add, sub];
        maxN = scaled(10, 20);
      case Difficulty.medium:
        ops = const [add, sub, mul];
        maxN = scaled(25, 50);
      case Difficulty.hard:
        ops = const [add, sub, mul, div];
        maxN = scaled(50, 100);
    }

    final op = ops[_rng.nextInt(ops.length)];
    late int a, b, answer;
    switch (op) {
      case add:
        a = _range(1, maxN);
        b = _range(1, maxN);
        answer = a + b;
      case sub:
        a = _range(1, maxN);
        b = _range(1, a); // never negative
        answer = a - b;
      case mul:
        if (difficulty == Difficulty.hard) {
          a = _range(2, scaled(12, 20));
          b = _range(2, scaled(9, 12));
        } else {
          a = _range(2, scaled(6, 12));
          b = _range(2, scaled(5, 10));
        }
        answer = a * b;
      case div:
        final divisor = _range(2, scaled(6, 12));
        final quotient = _range(2, max(2, maxN ~/ divisor));
        a = divisor * quotient; // whole-number result, never ÷ 0
        b = divisor;
        answer = quotient;
    }

    return Question(
      left: a,
      right: b,
      operator: op,
      answer: answer,
      options: _options(answer, op, a, b),
    );
  }

  List<int> _options(int answer, String op, int a, int b) {
    final set = <int>{answer};
    final spread = max(3, (answer * 0.15).round());
    final candidates = <int>[
      answer + 1,
      answer - 1,
      answer + 2,
      answer - 2,
      answer + 10,
      answer - 10,
      if (op == mul) ...[answer + a, answer - a, answer + b, answer - b],
    ]..shuffle(_rng);

    var guard = 0;
    while (set.length < 4 && guard < 100) {
      guard++;
      final int c;
      if (candidates.isNotEmpty && _rng.nextBool()) {
        c = candidates.removeLast();
      } else {
        c = answer + (_rng.nextBool() ? 1 : -1) * _range(1, spread);
      }
      if (c >= 0) set.add(c);
    }
    var next = answer + 1;
    while (set.length < 4) {
      set.add(next++);
    }
    return set.toList()..shuffle(_rng);
  }
}
