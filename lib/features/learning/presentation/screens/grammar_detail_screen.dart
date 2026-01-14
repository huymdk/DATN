import 'package:flutter/material.dart';

import 'grammar_quiz_screen.dart'; // Chúng ta sẽ tạo file này ở bước 2

class GrammarDetailScreen extends StatelessWidget {
  final String lessonId; // Thêm lessonId để lấy bài tập tương ứng
  final String title;
  final String content;

  const GrammarDetailScreen({
    super.key,
    required this.lessonId,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Lesson Details',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Thẻ chứa nội dung bài học
            Card(
              elevation: 2,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo),
                    ),
                    const Divider(height: 30),
                    Text(
                      content,
                      style: const TextStyle(
                          fontSize: 16, height: 1.8, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // NÚT BẮT ĐẦU LÀM BÀI TẬP TOEIC PART 5
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GrammarQuizScreen(
                      lessonId: lessonId,
                      lessonTitle: title,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.assignment_turned_in_rounded),
              label: const Text('Take Practice Test (TOEIC Part 5)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 4,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
