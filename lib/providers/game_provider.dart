import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/country_repository.dart';
import '../models/country.dart';

const _highScoreKey = 'high_score';
const _maxWrongAnswers = 3;

class GameState {
  const GameState({
    required this.score,
    required this.currentQuestionIndex,
    required this.questions,
    required this.selectedAnswer,
    required this.isAnswered,
    required this.isComplete,
    required this.wrongAnswers,
    required this.highScore,
  });

  final int score;
  final int currentQuestionIndex;
  final List<Country> questions;
  final String? selectedAnswer;
  final bool isAnswered;
  final bool isComplete;
  final int wrongAnswers;
  final int highScore;

  GameState copyWith({
    int? score,
    int? currentQuestionIndex,
    List<Country>? questions,
    String? selectedAnswer,
    bool? isAnswered,
    bool? isComplete,
    int? wrongAnswers,
    int? highScore,
  }) {
    return GameState(
      score: score ?? this.score,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      questions: questions ?? this.questions,
      selectedAnswer: selectedAnswer,
      isAnswered: isAnswered ?? this.isAnswered,
      isComplete: isComplete ?? this.isComplete,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      highScore: highScore ?? this.highScore,
    );
  }
}

class QuizController extends Notifier<GameState> {
  late final CountryRepository _repository;
  SharedPreferences? _prefs;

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
      wrongAnswers: 0,
      highScore: 0,
    );
  }

  Future<void> startGame() async {
    final countries = _repository.getCountries();
    final random = Random();
    final shuffled = List<Country>.from(countries)..shuffle(random);
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;

    state = GameState(
      score: 0,
      currentQuestionIndex: 0,
      questions: shuffled,
      selectedAnswer: null,
      isAnswered: false,
      isComplete: false,
      wrongAnswers: 0,
      highScore: prefs.getInt(_highScoreKey) ?? 0,
    );
  }

  void answer(String answer) {
    if (state.isAnswered || state.isComplete || state.questions.isEmpty) {
      return;
    }

    final currentCountry = state.questions[state.currentQuestionIndex];
    final isCorrect = answer == currentCountry.name;
    final nextWrongAnswers = isCorrect
        ? state.wrongAnswers
        : state.wrongAnswers + 1;
    final isGameOver = nextWrongAnswers >= _maxWrongAnswers;

    final nextScore = state.score + (isCorrect ? 1 : 0);
    final nextHighScore = max(nextScore, state.highScore);

    state = state.copyWith(
      score: nextScore,
      selectedAnswer: answer,
      isAnswered: true,
      wrongAnswers: nextWrongAnswers,
      highScore: nextHighScore,
      isComplete: isGameOver,
    );

    if (isGameOver) {
      _persistHighScore();
    }
  }

  void nextQuestion() {
    if (state.questions.isEmpty || state.isComplete) {
      return;
    }

    if (state.wrongAnswers >= _maxWrongAnswers) {
      _persistHighScore();
      state = state.copyWith(
        isComplete: true,
        isAnswered: false,
        selectedAnswer: null,
      );
      return;
    }

    final nextIndex = state.currentQuestionIndex + 1;
    if (nextIndex >= state.questions.length) {
      final random = Random();
      final shuffled = List<Country>.from(_repository.getCountries())
        ..shuffle(random);
      state = state.copyWith(
        questions: shuffled,
        currentQuestionIndex: 0,
        selectedAnswer: null,
        isAnswered: false,
      );
      return;
    }

    state = state.copyWith(
      currentQuestionIndex: nextIndex,
      selectedAnswer: null,
      isAnswered: false,
    );
  }

  Future<void> _persistHighScore() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    final currentHighScore = prefs.getInt(_highScoreKey) ?? 0;
    if (state.score > currentHighScore) {
      await prefs.setInt(_highScoreKey, state.score);
      state = state.copyWith(highScore: state.score);
    }
  }
}

final countryRepositoryProvider = Provider<CountryRepository>((ref) {
  return CountryRepository();
});

final quizControllerProvider = NotifierProvider<QuizController, GameState>(
  QuizController.new,
);
