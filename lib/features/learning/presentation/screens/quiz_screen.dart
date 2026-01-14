// Vị trí: lib/features/learning/presentation/screens/quiz_screen.dart

import 'package:flutter/material.dart';

// Import repository to update data
import '../../data/repositories/learning_repository.dart';

class QuizScreen extends StatefulWidget {
  final String topicName;
  final List<Map<String, dynamic>> vocabularies;

  const QuizScreen({
    super.key,
    required this.topicName,
    required this.vocabularies,
  });

  @override
  _QuizScreenState createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final LearningRepository _repository = LearningRepository();
  int _currentQuestionIndex = 0;
  int _score = 0;
  List<Map<String, dynamic>> _shuffledVocabularies = [];
  List<String> _currentOptions = [];
  int? _selectedOptionIndex;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _startQuiz();
  }

  void _startQuiz() {
    setState(() {
      _currentQuestionIndex = 0;
      _score = 0;
      if (widget.vocabularies.length < 4) {
        return;
      }
      _shuffledVocabularies = List.from(widget.vocabularies)..shuffle();
      _generateOptions();
    });
  }

  void _generateOptions() {
    final correctAnswer = _shuffledVocabularies[_currentQuestionIndex];

    final wrongAnswers = List.from(widget.vocabularies)
      ..removeWhere((vocab) => vocab['word'] == correctAnswer['word'])
      ..shuffle();

    int neededWrongAnswers = 3;

    _currentOptions = [correctAnswer['meaning']!];
    _currentOptions.addAll(
      wrongAnswers
          .take(neededWrongAnswers)
          .map((vocab) => vocab['meaning']! as String),
    );
    _currentOptions.shuffle();

    _selectedOptionIndex = null;
    _isCorrect = null;
  }

  void _checkAnswer(int selectedIndex) {
    if (_selectedOptionIndex != null) return;

    final correctAnswer = _shuffledVocabularies[_currentQuestionIndex];
    final selectedAnswer = _currentOptions[selectedIndex];
    final bool isAnswerCorrect = selectedAnswer == correctAnswer['meaning'];

    _repository.updateVocabProgress(
      vocabId: correctAnswer['id'],
      isCorrect: isAnswerCorrect,
    );

    setState(() {
      _selectedOptionIndex = selectedIndex;
      if (isAnswerCorrect) {
        _isCorrect = true;
        _score++;
      } else {
        _isCorrect = false;
      }
    });

    if (_currentQuestionIndex < _shuffledVocabularies.length - 1) {
      Future.delayed(const Duration(milliseconds: 1500), () {
        _nextQuestion();
      });
    } else {
      Future.delayed(const Duration(milliseconds: 1500), () {
        _showResultDialog();
      });
    }
  }

  void _nextQuestion() {
    setState(() {
      if (_currentQuestionIndex < _shuffledVocabularies.length - 1) {
        _currentQuestionIndex++;
        _generateOptions();
      }
    });
  }

  void _showResultDialog() {
    if (_score > 0) {
      _repository.updateUserPoints(_score);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Quiz Completed!'),
        content: Text(
          'You answered correctly $_score / ${_shuffledVocabularies.length} questions.\nYou earned $_score reward points.',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startQuiz();
            },
            child: const Text('Play Again',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back to Topic'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_shuffledVocabularies.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.topicName)),
        body: const Center(
            child: Text('Not enough vocabulary to start the quiz.')),
      );
    }

    final currentQuestion = _shuffledVocabularies[_currentQuestionIndex];
    final totalQuestions = _shuffledVocabularies.length;
    final progress = (_currentQuestionIndex + 1) / totalQuestions;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.topicName,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: primaryColor.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            minHeight: 4,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              'Question ${_currentQuestionIndex + 1} / $totalQuestions',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                final offsetAnimation = Tween<Offset>(
                  begin: const Offset(0.0, 0.5),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child:
                      SlideTransition(position: offsetAnimation, child: child),
                );
              },
              child: Container(
                key: ValueKey<int>(_currentQuestionIndex),
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                constraints: const BoxConstraints(minHeight: 180),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Text(
                  currentQuestion['word']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView.builder(
                physics: const ClampingScrollPhysics(),
                itemCount: _currentOptions.length,
                itemBuilder: (context, index) {
                  final isCorrectAnswer =
                      _currentOptions[index] == currentQuestion['meaning'];

                  return _OptionCard(
                    optionText: _currentOptions[index],
                    index: index,
                    onTap: _checkAnswer,
                    isSelected: _selectedOptionIndex == index,
                    isCorrect: isCorrectAnswer,
                    showResult: _selectedOptionIndex != null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String optionText;
  final int index;
  final Function(int) onTap;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;

  const _OptionCard({
    required this.optionText,
    required this.index,
    required this.onTap,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
  });

  Color _getCardColor(BuildContext context) {
    if (!showResult) return Colors.white;
    if (isSelected)
      return isCorrect ? Colors.green.shade50 : Colors.red.shade50;
    if (isCorrect) return Colors.green.shade50;
    return Colors.white;
  }

  Color _getTextColor(BuildContext context) {
    if (!showResult) return Colors.black87;
    if (isSelected)
      return isCorrect ? Colors.green.shade900 : Colors.red.shade900;
    if (isCorrect) return Colors.green.shade900;
    return Colors.black54;
  }

  IconData? _getTrailingIcon() {
    if (!showResult) return null;
    if (isCorrect) return Icons.check_circle_rounded;
    if (isSelected && !isCorrect) return Icons.cancel_rounded;
    return null;
  }

  Color _getIconColor(BuildContext context) {
    if (isCorrect) return Colors.green;
    if (isSelected && !isCorrect) return Colors.red;
    return Colors.transparent;
  }

  Color _getBorderColor(BuildContext context) {
    if (!showResult) return Colors.grey.shade300;
    if (isSelected) return isCorrect ? Colors.green : Colors.red;
    if (isCorrect) return Colors.green;
    return Colors.grey.shade300;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: showResult ? null : () => onTap(index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: _getCardColor(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getBorderColor(context),
              width: showResult ? 2.0 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected && showResult
                      ? _getIconColor(context)
                      : Colors.grey.shade200,
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: isSelected && showResult
                        ? Colors.white
                        : Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  optionText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _getTextColor(context),
                  ),
                ),
              ),
              Icon(
                _getTrailingIcon(),
                color: _getIconColor(context),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
