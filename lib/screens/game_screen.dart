import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/country.dart';
import '../providers/game_provider.dart';
import 'result_screen.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(quizControllerProvider);

    if (gameState.questions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (gameState.isComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ResultScreen(
              score: gameState.score,
              highScore: gameState.highScore,
            ),
          ),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentCountry = gameState.questions[gameState.currentQuestionIndex];
    final options = _buildOptions(currentCountry, gameState.questions);

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${gameState.currentQuestionIndex + 1}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('Score: ${gameState.score}')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                'Which country does this flag belong to?',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Wrong answers: ${gameState.wrongAnswers} / 3',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 180,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: CountryFlag.fromCountryCode(
                    currentCountry.isoCode,
                    height: 120,
                    width: 180,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ...options.map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton(
                    onPressed: gameState.isAnswered
                        ? null
                        : () {
                            ref
                                .read(quizControllerProvider.notifier)
                                .answer(option);
                          },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(option),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (gameState.isAnswered)
                FilledButton(
                  onPressed: () {
                    ref.read(quizControllerProvider.notifier).nextQuestion();
                  },
                  child: const Text('Next Question'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _buildOptions(
    Country currentCountry,
    List<Country> allQuestions,
  ) {
    final options = <String>{currentCountry.name};
    final randomCandidates = List<Country>.from(allQuestions)
      ..removeWhere((country) => country.name == currentCountry.name);

    // Shuffle candidates so the wrong options are chosen randomly
    randomCandidates.shuffle();

    while (options.length < 4 && randomCandidates.isNotEmpty) {
      options.add(randomCandidates.removeAt(0).name);
    }

    final result = options.toList();
    result.shuffle();
    return result;
  }
}
