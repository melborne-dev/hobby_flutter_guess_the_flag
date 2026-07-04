import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/country_repository.dart';
import '../models/country.dart';

class GameState {
  const GameState({
    required this.score,
    required this.currentQuestionIndex,
    required this.questions,
    required this.selectedAnswer,
    required this.isAnswered,
    required this.isComplete,
  });

  final int score;
  final int currentQuestionIndex;
  final List<Country> questions;
  final String? selectedAnswer;
  final bool isAnswered;
  final bool isComplete;

  GameState copyWith({
    int? score,
    int? currentQuestionIndex,
    List<Country>? questions,
    String? selectedAnswer,
    bool? isAnswered,
    bool? isComplete,
  }) {
    return GameState(
      score: score ?? this.score,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      questions: questions ?? this.questions,
      selectedAnswer: selectedAnswer,
      isAnswered: isAnswered ?? this.isAnswered,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

class QuizController extends Notifier<GameState> {
  late final CountryRepository _repository;

  @override
  GameState build() {
    _repository = ref.read(countryRepositoryProvider);
    return const GameState(
      score: 0,
      currentQuestionIndex: 0,
      questions: [],
      selectedAnswer: null,
      isAnswered: false,
      isComplete: false,
    );
  }

  void startGame() {
    final countries = _repository.getCountries();
    final random = Random();
    final shuffled = List<Country>.from(countries)..shuffle(random);
    final selectedQuestions = shuffled.take(5).toList();

    state = GameState(
      score: 0,
      currentQuestionIndex: 0,
      questions: selectedQuestions,
      selectedAnswer: null,
      isAnswered: false,
      isComplete: false,
    );
  }

  void answer(String answer) {
    if (state.isAnswered || state.isComplete || state.questions.isEmpty) {
      return;
    }

    final currentCountry = state.questions[state.currentQuestionIndex];
    final isCorrect = answer == currentCountry.name;

    state = state.copyWith(
      score: state.score + (isCorrect ? 1 : 0),
      selectedAnswer: answer,
      isAnswered: true,
    );
  }

  void nextQuestion() {
    if (state.questions.isEmpty) {
      return;
    }

    final nextIndex = state.currentQuestionIndex + 1;
    if (nextIndex >= state.questions.length) {
      state = state.copyWith(isComplete: true, isAnswered: false, selectedAnswer: null);
      return;
    }

    state = state.copyWith(
      currentQuestionIndex: nextIndex,
      selectedAnswer: null,
      isAnswered: false,
    );
  }
}

final countryRepositoryProvider = Provider<CountryRepository>((ref) {
  return CountryRepository();
});

final quizControllerProvider = NotifierProvider<QuizController, GameState>(QuizController.new);
