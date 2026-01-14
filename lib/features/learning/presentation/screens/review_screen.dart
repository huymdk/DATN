// Vị trí: lib/features/learning/presentation/screens/review_screen.dart
import 'package:flutter/material.dart';

import '../../data/repositories/learning_repository.dart';
import 'quiz_screen.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final LearningRepository _repository = LearningRepository();
  late Future<List<Map<String, dynamic>>> _reviewVocabsFuture;

  @override
  void initState() {
    super.initState();
    _reviewVocabsFuture = _repository.getReviewVocabularies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daily Review")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reviewVocabsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading review session."));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Excellent!",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Text("You have completed all reviews for today."),
                ],
              ),
            );
          }

          final reviewVocabs = snapshot.data!;
          // If there are vocabularies to review, show the start button
          return Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: Text("Start Review (${reviewVocabs.length} words)"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                textStyle: Theme.of(context).textTheme.titleLarge,
              ),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuizScreen(
                      topicName: "Daily Review",
                      vocabularies: reviewVocabs,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
