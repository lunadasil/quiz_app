import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/api_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _loading = true;
  bool _answered = false;
  String _selectedAnswer = "";
  String _feedbackText = "";
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _loading = true;
      _error = false;
    });

    try {
      final questions = await ApiService.fetchQuestions();
      setState(() {
        _questions = questions;
        _currentQuestionIndex = 0;
        _score = 0;
        _answered = false;
        _selectedAnswer = "";
        _feedbackText = "";
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  void _submitAnswer(String selectedAnswer) {
    if (_answered) return;

    setState(() {
      _answered = true;
      _selectedAnswer = selectedAnswer;

      final correctAnswer = _questions[_currentQuestionIndex].correctAnswer;
      if (selectedAnswer == correctAnswer) {
        _score++;
        _feedbackText = "✅ Correct! The answer is $correctAnswer.";
      } else {
        _feedbackText = "❌ Incorrect. The correct answer is $correctAnswer.";
      }
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _answered = false;
        _selectedAnswer = "";
        _feedbackText = "";
      });
    } else {
      // Quiz finished
      setState(() {
        _answered = false;
        _selectedAnswer = "";
        _feedbackText = "";
      });
    }
  }

  void _restartQuiz() {
    _loadQuestions();
  }

  Widget _buildOptionButton(String option) {
    final isSelected = option == _selectedAnswer;
    final isCorrect =
        _answered && option == _questions[_currentQuestionIndex].correctAnswer;

    Color? bgColor;
    if (_answered) {
      if (isCorrect) {
        bgColor = Colors.green;
      } else if (isSelected && !isCorrect) {
        bgColor = Colors.red;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton(
        onPressed: _answered ? null : () => _submitAnswer(option),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          backgroundColor: bgColor,
        ),
        child: Text(
          option,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz App')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Error loading questions.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadQuestions,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('No questions available')),
      );
    }

    // If quiz is finished, show score screen
    if (_currentQuestionIndex >= _questions.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Finished')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Quiz Finished!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text('Your Score: $_score/${_questions.length}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _restartQuiz,
                child: const Text('Restart Quiz'),
              ),
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz App'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Question ${_currentQuestionIndex + 1}/${_questions.length}',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            Text(
              question.question,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            ...question.options.map(_buildOptionButton),
            const SizedBox(height: 16),
            if (_answered)
              Text(
                _feedbackText,
                style: TextStyle(
                  fontSize: 16,
                  color: _selectedAnswer ==
                          _questions[_currentQuestionIndex].correctAnswer
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            const Spacer(),
            if (_answered)
              ElevatedButton(
                onPressed: _nextQuestion,
                child: Text(
                  _currentQuestionIndex == _questions.length - 1
                      ? 'Finish Quiz'
                      : 'Next Question',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
