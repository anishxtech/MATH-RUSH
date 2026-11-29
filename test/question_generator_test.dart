import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathrush/models/game_config.dart';
import 'package:mathrush/services/question_generator.dart';

void main() {
  group('QuestionGenerator', () {
    for (final d in Difficulty.values) {
      test('${d.label}: valid questions with 4 unique options', () {
        final gen = QuestionGenerator(random: Random(42));
        for (var i = 0; i < 5000; i++) {
          final q = gen.generate(d, score: (i % 40) * 10);
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.options.where((o) => o == q.answer).length, 1);
          expect(q.options.every((o) => o >= 0), isTrue);
          expect(q.answer, greaterThanOrEqualTo(0));

          final expected = switch (q.operator) {
            QuestionGenerator.add => q.left + q.right,
            QuestionGenerator.sub => q.left - q.right,
            QuestionGenerator.mul => q.left * q.right,
            _ => q.left ~/ q.right,
          };
          expect(q.answer, expected);

          final maxN = switch (d) {
            Difficulty.easy => 20,
            Difficulty.medium => 50,
            Difficulty.hard => 100,
          };
          expect(q.left, inInclusiveRange(1, maxN));
          expect(q.right, inInclusiveRange(1, maxN));

          if (q.operator == QuestionGenerator.div) {
            expect(d, Difficulty.hard);
            expect(q.right, isNot(0));
            expect(q.left % q.right, 0);
          }
          if (q.operator == QuestionGenerator.mul) {
            expect(d, isNot(Difficulty.easy));
          }
        }
      });
    }
  });

  test('accuracy calculation', () {
    const r = GameResult(
      mode: GameMode.quick,
      difficulty: Difficulty.easy,
      score: 25,
      bestScore: 25,
      correct: 3,
      wrong: 1,
      bestStreak: 2,
      isNewHighScore: true,
    );
    expect(r.total, 4);
    expect(r.accuracy, 75);
  });
}
