import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathrush/main.dart';
import 'package:mathrush/services/storage_service.dart';
import 'package:mathrush/widgets/answer_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    // Skip the first-launch tutorial in these flow tests.
    SharedPreferences.setMockInitialValues({'tutorial_seen': true});
    await StorageService.init();
  });

  testWidgets('play, answer, pause and quit', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.pumpWidget(const MathRushApp());
    expect(find.text('MATH RUSH'), findsOneWidget);

    await tester.ensureVisible(find.text('PLAY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PLAY'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byType(AnswerButton), findsNWidgets(4));

    // Timed games open with a 3-2-1 countdown that blocks answering.
    expect(find.text('Get ready!'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Get ready!'), findsNothing);

    await tester.tap(find.byType(AnswerButton).first);
    await tester.pump();
    // A second tap on the same question must be ignored.
    await tester.tap(find.byType(AnswerButton).last, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 800));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('Paused'), findsNothing);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    await tester.tap(find.text('Quit to home'));
    await tester.pumpAndSettle();
    expect(find.text('PLAY'), findsOneWidget);
  });

  testWidgets('practice mode finishes to results', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    await tester.pumpWidget(const MathRushApp());
    await tester.tap(find.text('Practice'));
    await tester.pump();
    await tester.ensureVisible(find.text('PLAY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PLAY'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AnswerButton).first);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(find.byTooltip('Finish practice'));
    await tester.pumpAndSettle();
    expect(find.text('Practice complete'), findsOneWidget);
    expect(find.text('Answered'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('PLAY'), findsOneWidget);
  });

  testWidgets('How to Play shows on first launch only', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    await tester.binding.setSurfaceSize(const Size(400, 860));

    await tester.pumpWidget(const MathRushApp());
    await tester.pumpAndSettle();
    expect(find.text('How to play'), findsOneWidget);

    await tester.tap(find.text("Got it, let's play!"));
    await tester.pumpAndSettle();
    expect(find.text('PLAY'), findsOneWidget);
    expect(StorageService.instance.tutorialSeen, isTrue);

    // Next launch: straight to the home screen.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const MathRushApp());
    await tester.pumpAndSettle();
    expect(find.text("Got it, let's play!"), findsNothing);
  });
}
