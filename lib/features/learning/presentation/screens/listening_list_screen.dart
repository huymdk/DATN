// Vị trí: lib/features/learning/presentation/screens/listening_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/learning_repository.dart';
import 'listening_lesson_screen.dart';

class ListeningListScreen extends StatefulWidget {
  // Thêm 2 biến này để nhận dữ liệu
  final String topicId;
  final String? topicName;

  const ListeningListScreen({
    super.key,
    required this.topicId,
    this.topicName,
  });

  @override
  _ListeningListScreenState createState() => _ListeningListScreenState();
}

class _ListeningListScreenState extends State<ListeningListScreen> {
  final LearningRepository _repository = LearningRepository();
  late Future<List<QueryDocumentSnapshot>> _lessonsFuture;

  @override
  void initState() {
    super.initState();
    // Gọi hàm lấy bài học theo Topic ID (đã sửa ở Bước 2)
    _lessonsFuture = _repository.getListeningLessons(widget.topicId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.topicName ?? 'Lesson')),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _lessonsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
                child: Text('There are no lessons on this topic yet.'));
          }

          final lessons = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              final lessonDoc = lessons[index];
              final lessonData = lessonDoc.data() as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.play_circle_fill,
                      color: Colors.teal, size: 32),
                  title: Text(lessonData['title'] ?? 'Lesson',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle:
                      const Text("Practice listening and answering questions."),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                ListeningLessonScreen(lessonData: lessonData)));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
