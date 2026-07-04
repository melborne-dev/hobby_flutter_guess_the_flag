import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guess_the_country/main.dart';
import 'package:guess_the_country/providers/game_provider.dart';

void main() {
  testWidgets('home screen starts a game and shows quiz options', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    expect(find.text('Guess the Country'), findsOneWidget);
    await tester.tap(find.text('Start Game'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 / 5'), findsOneWidget);
    expect(find.text('Which country does this flag belong to?'), findsOneWidget);
    expect(find.byType(FilledButton), findsWidgets);
  });

  test('quiz controller scores correct answers and completes after last question', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(quizControllerProvider.notifier);
    controller.startGame();

    for (var i = 0; i < 5; i++) {
      controller.answer(controller.state.questions[controller.state.currentQuestionIndex].name);
      controller.nextQuestion();
    }

    expect(controller.state.score, 5);
    expect(controller.state.isComplete, isTrue);
  });
}
