// Vị trí: lib/features/learning/presentation/screens/grammar_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/learning_repository.dart';
import 'grammar_detail_screen.dart';

class GrammarListScreen extends StatefulWidget {
  final String topicId;
  final String? topicName;
  const GrammarListScreen({super.key, required this.topicId, this.topicName});

  @override
  State<GrammarListScreen> createState() => _GrammarListScreenState();
}

class _GrammarListScreenState extends State<GrammarListScreen> {
  final LearningRepository _repository = LearningRepository();
  late Future<List<QueryDocumentSnapshot>> _lessonsFuture;

  @override
  void initState() {
    super.initState();
    _lessonsFuture = _repository.getGrammarLessons(widget.topicId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(widget.topicName ?? 'Lessons'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _lessonsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading lessons.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No lessons available for this topic.'),
            );
          }

          final lessons = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              // Lấy DocumentSnapshot
              final lessonDoc = lessons[index];
              // Lấy dữ liệu Map
              final lessonData = lessonDoc.data() as Map<String, dynamic>;
              // Lấy ID của Document (Rất quan trọng)
              final lessonId = lessonDoc.id;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    lessonData['title'] ?? 'Untitled Lesson',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.article_outlined,
                        color: Colors.indigo),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                  onTap: () {
                    // Truyền ID, Title và Content sang màn hình chi tiết
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GrammarDetailScreen(
                          lessonId: lessonId, // ID dùng để query bài tập TOEIC
                          title: lessonData['title'] ?? 'Lesson Details',
                          content: lessonData['content'] ?? '',
                        ),
                      ),
                    );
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
