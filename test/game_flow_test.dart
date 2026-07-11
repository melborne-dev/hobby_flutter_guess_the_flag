import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guess_the_country/main.dart';
import 'package:guess_the_country/providers/game_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen starts a game and shows quiz options', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    expect(find.text('Guess the Country'), findsOneWidget);
    await tester.tap(find.text('Start Game'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1'), findsOneWidget);
    expect(
      find.text('Which country does this flag belong to?'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsWidgets);
  });

  test('quiz controller completes after three wrong answers', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(quizControllerProvider.notifier);
    await controller.startGame();

    for (var i = 0; i < 3; i++) {
      controller.answer('Wrong answer');
      controller.nextQuestion();
    }

    expect(controller.state.score, 0);
    expect(controller.state.wrongAnswers, 3);
    expect(controller.state.isComplete, isTrue);
  });
}
