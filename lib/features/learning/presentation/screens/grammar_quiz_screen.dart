import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class GrammarQuizScreen extends StatefulWidget {
  final String lessonId;
  final String lessonTitle;

  const GrammarQuizScreen(
      {super.key, required this.lessonId, required this.lessonTitle});

  @override
  State<GrammarQuizScreen> createState() => _GrammarQuizScreenState();
}

class _GrammarQuizScreenState extends State<GrammarQuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  bool _isAnswered = false;
  int? _selectedIndex;

  // Giả lập dữ liệu hoặc bạn có thể viết hàm gọi từ LearningRepository
  // Cấu trúc này khớp với TOEIC Part 5
  late Future<List<Map<String, dynamic>>> _quizFuture;

  @override
  void initState() {
    super.initState();
    _quizFuture = _fetchQuizzes();
  }

  Future<List<Map<String, dynamic>>> _fetchQuizzes() async {
    // Trong thực tế, bạn sẽ gọi: _repository.getGrammarQuizzes(widget.lessonId)
    // Ở đây mình lấy ví dụ mẫu từ Firestore
    final snapshot = await FirebaseFirestore.instance
        .collection('grammar_tests')
        .where('lesson_id', isEqualTo: widget.lessonId)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  void _handleAnswer(int index, String selectedOption, String correctAnswer) {
    if (_isAnswered) return;
    setState(() {
      _isAnswered = true;
      _selectedIndex = index;
      if (selectedOption == correctAnswer) {
        _score++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(title: Text('Practice: ${widget.lessonTitle}')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _quizFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
                child:
                    Text('No practice questions available for this lesson.'));
          }

          final quizzes = snapshot.data!;
          final currentQuiz = quizzes[_currentIndex];
          final options = List<String>.from(currentQuiz['options']);

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Question ${_currentIndex + 1}/${quizzes.length}',
                    style: const TextStyle(fontSize: 16, color: Colors.grey)),
                const SizedBox(height: 20),
                // Câu hỏi TOEIC Part 5
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16)),
                  child: Text(
                    currentQuiz['question'] ?? '',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600, height: 1.5),
                  ),
                ),
                const SizedBox(height: 30),
                // Danh sách đáp án
                Expanded(
                  child: ListView.builder(
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      bool isCorrect =
                          options[index] == currentQuiz['correct_answer'];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => _handleAnswer(index, options[index],
                              currentQuiz['correct_answer']),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _isAnswered
                                  ? (isCorrect
                                      ? Colors.green.shade50
                                      : (_selectedIndex == index
                                          ? Colors.red.shade50
                                          : Colors.white))
                                  : Colors.white,
                              border: Border.all(
                                color: _isAnswered
                                    ? (isCorrect
                                        ? Colors.green
                                        : (_selectedIndex == index
                                            ? Colors.red
                                            : Colors.grey.shade300))
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Text(String.fromCharCode(65 + index) + '.',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(options[index],
                                        style: const TextStyle(fontSize: 16))),
                                if (_isAnswered && isCorrect)
                                  const Icon(Icons.check_circle,
                                      color: Colors.green),
                                if (_isAnswered &&
                                    _selectedIndex == index &&
                                    !isCorrect)
                                  const Icon(Icons.cancel, color: Colors.red),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Nút Tiếp theo
                if (_isAnswered)
                  ElevatedButton(
                    onPressed: () {
                      if (_currentIndex < quizzes.length - 1) {
                        setState(() {
                          _currentIndex++;
                          _isAnswered = false;
                          _selectedIndex = null;
                        });
                      } else {
                        _showResult(quizzes.length);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50)),
                    child: Text(_currentIndex < quizzes.length - 1
                        ? 'Next Question'
                        : 'Finish'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showResult(int total) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Practice Completed!'),
        content: Text('Your score: $_score / $total'),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Back to Lesson')),
        ],
      ),
    );
  }
}
